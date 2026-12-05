#!/usr/bin/env bash
# Deploys Bureau 404 to a gno.land chain. VERSION=2 (default) deploys the
# V2 set in dependency order: gno.land/p/<ns>/permitcheck, then
# gno.land/r/<ns>/bureau404/v2, then gno.land/r/<ns>/grassclub/v2 (which
# imports both). VERSION=1 deploys the V1 pair: bureau404/v1, then
# grassclub/v1. gno/e2eproxy is a local test fixture and is never deployed.
#
# Dry run by default: checks everything and prints the exact commands.
# With --execute it asks you to type the chain ID before signing anything.
# It never reads, stores or prints a mnemonic or password; gnokey prompts
# for the key password itself.
#
# Chains with the "inert" code submission policy (Onyx, as of 2026-11-26)
# park an uploaded package until an approver enables it; until then the chain
# answers "package not found" for it, and the storage deposit is taken from the
# deployer when it is enabled. So the script uploads one package, waits until
# it is live, and only then uploads the next, which may import it. It can be
# re-run: a package that is already live (deployed by the same key) is
# skipped, and one already parked by the same key is waited for, not resent.
#
# Required environment:
#   CHAINID      e.g. onyx-1 (verified against the RPC before anything else)
#   REMOTE       e.g. https://rpc.onyx.testnets.gno.land:443
#   DEPLOY_KEY   gnokey key name of the deployer (funded from the faucet)
# Optional:
#   VERSION                2 (default, the V2 set) or 1 (the V1 pair)
#   KEYHOME                gnokey home directory
#   GAS_WANTED / GAS_FEE   for every upload (default: per package, below,
#                          1.5x the measured gas, fee 1ugnot per 1,000 gas)
#   MAX_DEPOSIT            cap on the storage deposit per package
#   DEPLOY_CONFIRM         set to the chain ID to confirm non-interactively
#   WAIT_LIVE              seconds to wait for each package to go live
#                          (default 10800, three hours; 0 = do not wait)
#   POLL                   seconds between status checks (default 30)
#   RESUBMIT=1             upload again over a package this key has parked
#                          (replaces the parked source; restarts its review)
#   ALLOW_LOW_BALANCE=1    continue although the balance looks too low
#   SKIP_TESTS=1           skip scripts/test.sh (not recommended)
#   ALLOW_DIRTY=1          allow uncommitted changes (evidence will say so)
#   EXCLUDE_TESTS=1        upload without *_test.gno files: less upload gas,
#                          and the on-chain source omits the tests. The
#                          deposit measured the same either way.
#
# Gas and deposits per package are measured on a local chain at the pinned
# version: see evidence/gas-results.md (V1: evidence/rehearsal-deploy.md;
# V2: evidence/rehearsal-deploy-v2.md).
#
# Exit status: 0 every package live (or dry run), 3 a package is still
# parked when WAIT_LIVE runs out (re-run later to continue), 1 any error.
#
# Usage: scripts/deploy-testnet.sh [--execute]
set -uo pipefail
. "$(dirname "$0")/env.sh"
require_tool gnokey
require_tool gno
require_tool curl

EXECUTE=0
[ "${1:-}" = "--execute" ] && EXECUTE=1

die() { echo "error: $*" >&2; exit 1; }
: "${CHAINID:?set CHAINID (e.g. onyx-1)}"
: "${REMOTE:?set REMOTE (e.g. https://rpc.onyx.testnets.gno.land:443)}"
: "${DEPLOY_KEY:?set DEPLOY_KEY to your gnokey key name}"
VERSION="${VERSION:-2}"
# Per package, in upload order: path, directory under gno/, and the storage
# deposit measured locally plus about 3% for the [addpkg] section the chain
# stamps into gnomod.toml (used only for the balance check).
case "$VERSION" in
1)
	PKGS=("$BUREAU_PKG" "$CLUB_PKG")
	DIRS=(bureau grassclub)
	DEPOSIT_EST=(7600000 1450000)
	GAS_EST=(210000000 210000000)
	;;
2)
	PKGS=("$PERMITCHECK_PKG" "$BUREAU2_PKG" "$CLUB2_PKG")
	DIRS=(permitcheck bureau2 grassclub2)
	DEPOSIT_EST=(1410000 18920000 1720000)
	GAS_EST=(35000000 500000000 55000000)
	;;
*) die "VERSION must be 1 or 2, not '$VERSION'" ;;
esac
# gas_of i / fee_of i: what upload i offers.
gas_of() { echo "${GAS_WANTED:-${GAS_EST[$1]}}"; }
fee_of() { echo "${GAS_FEE:-$(($(gas_of "$1") / 1000))ugnot}"; }
MAX_DEPOSIT="${MAX_DEPOSIT:-}"
WAIT_LIVE="${WAIT_LIVE:-10800}"
POLL="${POLL:-30}"
case "$CHAINID" in
onyx-1) STATUS_PAGE="https://gpas.onyx.testnets.gno.land/?path=" ;;
*) STATUS_PAGE="" ;;
esac

HOMEFLAG=()
[ -n "${KEYHOME:-}" ] && HOMEFLAG=(-home "$KEYHOME")

# 1. The RPC really serves the chain we are about to sign for.
STATUS="$(curl -s --max-time 20 "${REMOTE%/}/status")" || die "cannot reach $REMOTE"
NETWORK="$(printf '%s' "$STATUS" | sed -n -E 's/.*"network": *"([^"]+)".*/\1/p' | head -1)"
HEIGHT="$(printf '%s' "$STATUS" | sed -n -E 's/.*"latest_block_height": *"([0-9]+)".*/\1/p' | head -1)"
[ "$NETWORK" = "$CHAINID" ] || die "RPC $REMOTE reports network '$NETWORK', not '$CHAINID'"

param() { gnokey query "params/vm:p:$1" -remote "$REMOTE" 2>/dev/null | sed -n -E 's/^data: "?([^"]*)"?$/\1/p' | head -1; }
POLICY="$(param code_submission_policy)"
POLICY="${POLICY:-permissionless}"

# 2. The deployer key exists, and the namespace is its own address.
DEPLOYER="$(gnokey list "${HOMEFLAG[@]}" | grep -E "^[0-9]+\. $DEPLOY_KEY " | sed -E 's/.*addr: (g1[0-9a-z]+).*/\1/')"
[ -n "$DEPLOYER" ] || die "key '$DEPLOY_KEY' not found in the gnokey keybase"
NS="$(printf '%s' "$BUREAU_PKG" | sed -n -E 's#^gno\.land/r/([^/]+)/.*#\1#p')"
if [ "$NS" != "$DEPLOYER" ]; then
	die "package namespace is '$NS' but the deployer is $DEPLOYER.
       Run: scripts/set-namespace.sh $DEPLOYER   then run the tests, commit, and retry."
fi
for p in "${PKGS[@]}"; do
	case "$p" in gno.land/[rp]/"$NS"/*) ;; *) die "package path $p is not in namespace $NS" ;; esac
done

# 3. What the chain holds at each path: live, inert (parked) or absent.
# vm/qpkgmeta_json is the one query that sees parked packages; vm/qfile and
# vm/qrender answer "not found" for them.
meta() { gnokey query vm/qpkgmeta_json -remote "$REMOTE" -data "$1" 2>/dev/null | sed -n -E 's/^data: (.*)$/\1/p' | head -1; }
jfield() { printf '%s' "$2" | sed -n -E "s/.*\"$1\":\"([^\"]*)\".*/\1/p" | head -1; }
check_path() { # pkgpath -> sets STATE_<n>
	local m s c
	m="$(meta "$1")"
	s="$(jfield status "$m")"
	c="$(jfield creator "$m")"
	case "$s" in
	absent) ;;
	live | inert)
		[ "$c" = "$DEPLOYER" ] || die "$1 is already $s on $CHAINID, submitted by ${c:-someone else}; realms are immutable, so a new version needs a new path"
		;;
	*) die "cannot read the status of $1 from $REMOTE (vm/qpkgmeta_json answered: ${m:-nothing})" ;;
	esac
	echo "$s"
}
STATES=()
for p in "${PKGS[@]}"; do
	st="$(check_path "$p")" || exit 1
	STATES+=("$st")
done
# Dependencies must already be live. vm/qfile serves live packages only, and
# unlike vm/qpkgmeta_json it also makes gnodev load a lazily loaded example.
for dep in gno.land/p/nt/bptree/v0 gno.land/p/nt/testutils/v0; do
	gnokey query vm/qfile -remote "$REMOTE" -data "$dep" >/dev/null 2>&1 || die "dependency $dep is not live on $CHAINID"
done

# 4. Source state.
COMMIT="(not a git checkout)"
DIRTY=""
if git -C "$REPO_ROOT" rev-parse --git-dir >/dev/null 2>&1; then
	COMMIT="$(git -C "$REPO_ROOT" rev-parse HEAD 2>/dev/null || echo '(no commits)')"
	if [ -n "$(git -C "$REPO_ROOT" status --porcelain -- gno scripts)" ]; then
		DIRTY="yes"
		[ "${ALLOW_DIRTY:-0}" = "1" ] || die "uncommitted changes under gno/ or scripts/. Commit first so the deployed source matches a commit (or set ALLOW_DIRTY=1)."
	fi
fi

# 5. Tests.
if [ "${SKIP_TESTS:-0}" != "1" ]; then
	"$(dirname "$0")/test.sh" >/dev/null 2>&1 || die "scripts/test.sh failed; fix the tests before deploying"
	echo "tests: pass"
fi

# 6. Funds: each upload pays its fee now; each deposit is taken when the
# package goes live (at enable time on an inert chain), so the balance has to
# last until every package is live.
BAL="$(gnokey query "bank/balances/$DEPLOYER" -remote "$REMOTE" 2>/dev/null | sed -n -E 's/^data: "?([^"]*)"?$/\1/p')"
BAL_UGNOT="$(printf '%s' "$BAL" | sed -n -E 's/(^|.*,)([0-9]+)ugnot.*/\2/p')"
BAL_UGNOT="${BAL_UGNOT:-0}"
NEED=0
upload_needed() { [ "$1" = "absent" ] || { [ "$1" = "inert" ] && [ "${RESUBMIT:-0}" = "1" ]; }; }
for i in "${!PKGS[@]}"; do
	FEE_UGNOT="$(fee_of "$i" | sed -n -E 's/^([0-9]+)ugnot$/\1/p')"
	upload_needed "${STATES[$i]}" && NEED=$((NEED + ${FEE_UGNOT:-0}))
	[ "${STATES[$i]}" = "live" ] || NEED=$((NEED + DEPOSIT_EST[i]))
done
LOW=""
if [ "$BAL_UGNOT" -lt "$NEED" ]; then
	LOW="yes"
fi

DEPFLAG=()
[ -n "$MAX_DEPOSIT" ] && DEPFLAG=(-max-deposit "$MAX_DEPOSIT")
PWFLAG=()
[ -n "${LOCAL_PASSWORD:-}" ] && PWFLAG=(-insecure-password-stdin) # local rehearsal keys only
build_cmd() { # pkgpath dir index -> CMD array
	CMD=(gnokey maketx addpkg -pkgpath "$1" -pkgdir "$2" -gas-fee "$(fee_of "$3")" -gas-wanted "$(gas_of "$3")"
		"${DEPFLAG[@]}" -broadcast -chainid "$CHAINID" -remote "$REMOTE" "${HOMEFLAG[@]}" "${PWFLAG[@]}" "$DEPLOY_KEY")
}
cmd_for() { # pkgpath dir index -> printable command
	build_cmd "$1" "$2" "$3"
	printf '%q ' "${CMD[@]}"
}

# Upload directories: the package directories themselves, or copies without
# test files when EXCLUDE_TESTS=1.
UPDIRS=()
for d in "${DIRS[@]}"; do UPDIRS+=("$GNO_DIR/$d"); done
SOURCE_NOTE="full package directories, tests included"
if [ "${EXCLUDE_TESTS:-0}" = "1" ]; then
	STAGE="$(mktemp -d)"
	trap 'rm -rf "$STAGE"' EXIT
	UPDIRS=()
	for d in "${DIRS[@]}"; do
		mkdir -p "$STAGE/$d"
		find "$GNO_DIR/$d" -maxdepth 1 -type f \( -name '*.gno' ! -name '*_test.gno' -o -name 'gnomod.toml' -o -name 'LICENSE' \) \
			-exec cp {} "$STAGE/$d/" \;
		UPDIRS+=("$STAGE/$d")
	done
	SOURCE_NOTE="package directories without *_test.gno files"
fi

action_for() { # state -> what this run will do
	case "$1" in
	live) echo "already live, skip" ;;
	inert) if [ "${RESUBMIT:-0}" = "1" ]; then echo "parked by you; upload again (RESUBMIT=1), then wait"; else echo "parked by you; wait until live"; fi ;;
	*) echo "upload, then wait until live" ;;
	esac
}

cat <<EOF

Deployment plan
  chain:     $CHAINID (RPC $REMOTE, height ${HEIGHT:-?})
  policy:    code_submission_policy = $POLICY
  deployer:  $DEPLOYER ($DEPLOY_KEY), balance ${BAL:-none}
  needs:     about $NEED ugnot for what is left (upload fees + storage deposits)${LOW:+  ** balance too low **}
  commit:    $COMMIT${DIRTY:+ (with uncommitted changes)}
  upload:    $SOURCE_NOTE (each package once the one before it is live)
$(for i in "${!PKGS[@]}"; do
	printf '  %d. %s   from gno/%s, gas %s, fee %s\n     now: %s -> %s\n' "$((i + 1))" "${PKGS[$i]}" "${DIRS[$i]}" \
		"$(gas_of "$i")" "$(fee_of "$i")" "${STATES[$i]}" "$(action_for "${STATES[$i]}")"
done)
  max deposit per upload: ${MAX_DEPOSIT:-none set}
EOF
if [ "$POLICY" = "inert" ]; then
	cat <<EOF

  This chain parks uploads until an approver enables them (seen on Onyx:
  about an hour after the automatic checks pass; some packages wait in a
  review queue). The storage deposit is taken from the deployer at that
  moment, so keep the balance until every package is live. Waiting up to
  ${WAIT_LIVE}s per package; re-run this command to continue after that.${STATUS_PAGE:+
  Status page: ${STATUS_PAGE}<package path>}
EOF
fi
cat <<EOF

Commands:
$(for i in "${!PKGS[@]}"; do printf '  %s\n' "$(cmd_for "${PKGS[$i]}" "${UPDIRS[$i]}" "$i")"; done)
EOF

if [ -n "$LOW" ] && [ "${ALLOW_LOW_BALANCE:-0}" != "1" ]; then
	echo
	die "balance ${BAL:-0} is below the estimated $NEED ugnot. Fund $DEPLOYER from the faucet (or set ALLOW_LOW_BALANCE=1)."
fi

if [ "$EXECUTE" != "1" ]; then
	echo
	echo "Dry run only. Re-run with --execute to deploy."
	exit 0
fi

echo
if [ -n "${DEPLOY_CONFIRM:-}" ]; then
	ANSWER="$DEPLOY_CONFIRM"
else
	read -r -p "Type the chain ID ($CHAINID) to sign and broadcast: " ANSWER
fi
[ "$ANSWER" = "$CHAINID" ] || die "not confirmed; nothing was sent"

STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT="$EVIDENCE_DIR/deploy-$CHAINID-$STAMP.md"
mkdir -p "$EVIDENCE_DIR"
{
	echo "# Deployment to $CHAINID"
	echo
	echo "- Date (UTC): $STAMP"
	echo "- RPC: \`$REMOTE\` (height ${HEIGHT:-?} before deployment)"
	echo "- Code submission policy: \`$POLICY\`"
	echo "- Deployer: \`$DEPLOYER\`"
	echo "- Source commit: \`$COMMIT\`${DIRTY:+ (uncommitted changes present)}"
	echo "- Toolchain: $(gno version) (pin $GNO_PIN_TAG, $GNO_PIN_COMMIT)"
	echo "- Uploaded: $SOURCE_NOTE"
	echo "- Status before this run: $(for i in "${!PKGS[@]}"; do printf '%s %s; ' "${PKGS[$i]##*/[rp]/}" "${STATES[$i]}"; done)"
	echo
	echo "| Package | Result | Gas used | Storage delta | Storage fee | Height | Tx hash |"
	echo "|---|---|---:|---:|---:|---:|---|"
} >"$OUT"

field() { printf '%s\n' "$2" | sed -n -E "s/^$1:[[:space:]]+(.*)$/\1/p" | head -1 | sed -E 's/[[:space:]]+$//'; }
upload() { # pkgpath dir index
	local out
	echo "uploading $1 ..."
	build_cmd "$1" "$2" "$3"
	if [ -n "${LOCAL_PASSWORD:-}" ]; then
		out="$(echo "$LOCAL_PASSWORD" | "${CMD[@]}" 2>&1)"
	else
		# gnokey prompts for the key password on the terminal; tee keeps the
		# prompt and the receipt visible while capturing them.
		out="$("${CMD[@]}" 2>&1 | tee /dev/stderr)"
	fi
	local ok="FAILED"
	printf '%s\n' "$out" | grep -q '^OK!' && ok="OK"
	printf '| `%s` | upload %s | %s | %s | %s | %s | `%s` |\n' "$1" "$ok" "$(field 'GAS USED' "$out")" "$(field 'STORAGE DELTA' "$out")" \
		"$(field 'STORAGE FEE' "$out")" "$(field 'HEIGHT' "$out")" "$(field 'TX HASH' "$out")" >>"$OUT"
	if [ "$ok" != "OK" ]; then
		printf '%s\n' "$out" | grep -vE '^\s+(github|/)' | head -20 >&2
		die "upload of $1 failed; see $OUT"
	fi
}
# Broadcast success is not proof: wait until the chain reports the package
# live. Returns 3 if it is still parked when WAIT_LIVE runs out.
wait_live() { # pkgpath
	local start now s last="" m reason
	start="$(date +%s)"
	while :; do
		m="$(meta "$1")"
		s="$(jfield status "$m")"
		if [ "$s" = "live" ]; then
			echo "  $1 is live"
			printf '| `%s` | live (checked %s UTC) | | | | | |\n' "$1" "$(date -u +%H:%M:%S)" >>"$OUT"
			return 0
		fi
		if [ "$s" != "$last" ]; then
			reason="$(jfield reason "$m")"
			echo "  $1: ${s:-unknown}${reason:+ ($reason)}${STATUS_PAGE:+; see $STATUS_PAGE$1}"
			last="$s"
		fi
		[ "$s" = "inert" ] || [ "$s" = "unknown" ] || [ -z "$s" ] || die "$1 is $s after upload; see $OUT"
		now="$(date +%s)"
		if [ $((now - start)) -ge "$WAIT_LIVE" ]; then
			printf '| `%s` | parked, not live after %ss | | | | | |\n' "$1" "$WAIT_LIVE" >>"$OUT"
			return 3
		fi
		sleep "$POLL"
	done
}
step() { # state pkgpath dir index
	case "$1" in
	live)
		echo "$2 is already live; skipping"
		printf '| `%s` | already live | | | | | |\n' "$2" >>"$OUT"
		return 0
		;;
	inert)
		if [ "${RESUBMIT:-0}" = "1" ]; then upload "$2" "$3" "$4"; else echo "$2 is already parked by $DEPLOYER; waiting"; fi
		;;
	*) upload "$2" "$3" "$4" ;;
	esac
	wait_live "$2"
}
parked_exit() {
	echo "evidence: $OUT"
	echo
	echo "$1 is uploaded but not live yet (an approver has to enable it)."
	[ -n "$STATUS_PAGE" ] && echo "Its status: $STATUS_PAGE$1"
	echo "Keep the deployer's balance, and re-run the same command later; it continues from here."
	exit 3
}

for i in "${!PKGS[@]}"; do
	step "${STATES[$i]}" "${PKGS[$i]}" "${UPDIRS[$i]}" "$i" || parked_exit "${PKGS[$i]}"
done

if [ "$VERSION" = "2" ]; then
	B_MAIN="$BUREAU2_PKG" C_MAIN="$CLUB2_PKG"
else
	B_MAIN="$BUREAU_PKG" C_MAIN="$CLUB_PKG"
fi
HOME_RENDER="$(gnokey query vm/qrender -remote "$REMOTE" -data "$B_MAIN:" 2>&1)"
CLUB_RENDER="$(gnokey query vm/qrender -remote "$REMOTE" -data "$C_MAIN:" 2>&1)"
{
	echo
	echo "Post-deployment render checks:"
	echo
	[[ "$HOME_RENDER" == *"Permission denied. Find the loophole."* ]] && echo "- Bureau home renders: yes" || echo "- Bureau home renders: **NO**"
	[[ "$CLUB_RENDER" == *"The Grass Club"* ]] && echo "- Grass Club renders: yes" || echo "- Grass Club renders: **NO**"
} >>"$OUT"
BAL_AFTER="$(gnokey query "bank/balances/$DEPLOYER" -remote "$REMOTE" 2>/dev/null | sed -n -E 's/^data: "?([^"]*)"?$/\1/p')"
echo "- Deployer balance after: ${BAL_AFTER:-unknown} (before: ${BAL:-none})" >>"$OUT"
echo "all ${#PKGS[@]} packages are live"
echo "evidence: $OUT"
