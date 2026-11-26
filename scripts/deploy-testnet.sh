#!/usr/bin/env bash
# Deploys the Bureau realm, then the Grass Club realm, to a gno.land chain.
#
# Dry run by default: checks everything and prints the exact commands.
# With --execute it asks you to type the chain ID before signing anything.
# It never reads, stores or prints a mnemonic or password; gnokey prompts
# for the key password itself.
#
# Required environment:
#   CHAINID      e.g. onyx-1 (verified against the RPC before anything else)
#   REMOTE       e.g. https://rpc.onyx.testnets.gno.land:443
#   DEPLOY_KEY   gnokey key name of the deployer (funded from the faucet)
# Optional:
#   KEYHOME                gnokey home directory
#   GAS_WANTED / GAS_FEE   per deployment (defaults below, from measurements)
#   MAX_DEPOSIT            cap on the storage deposit per package
#   DEPLOY_CONFIRM         set to the chain ID to confirm non-interactively
#   SKIP_TESTS=1           skip scripts/test.sh (not recommended)
#   ALLOW_DIRTY=1          allow uncommitted changes (evidence will say so)
#   EXCLUDE_TESTS=1        upload without *_test.gno files (smaller deposit;
#                          the on-chain source then omits the tests)
#
# Measured on a local chain at the pinned version (evidence/rehearsal-deploy.md):
# the Bureau used 140.2M gas and 73,796 bytes of storage (7.38 GNOT deposit at
# 100ugnot/byte), the Grass Club 22.7M gas and 13,870 bytes (1.39 GNOT).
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
GAS_WANTED="${GAS_WANTED:-210000000}"
GAS_FEE="${GAS_FEE:-210000ugnot}"
MAX_DEPOSIT="${MAX_DEPOSIT:-}"

HOMEFLAG=()
[ -n "${KEYHOME:-}" ] && HOMEFLAG=(-home "$KEYHOME")

# 1. The RPC really serves the chain we are about to sign for.
STATUS="$(curl -s --max-time 20 "${REMOTE%/}/status")" || die "cannot reach $REMOTE"
NETWORK="$(printf '%s' "$STATUS" | sed -n -E 's/.*"network": *"([^"]+)".*/\1/p' | head -1)"
HEIGHT="$(printf '%s' "$STATUS" | sed -n -E 's/.*"latest_block_height": *"([0-9]+)".*/\1/p' | head -1)"
[ "$NETWORK" = "$CHAINID" ] || die "RPC $REMOTE reports network '$NETWORK', not '$CHAINID'"

# 2. The deployer key exists, and the namespace is its own address.
DEPLOYER="$(gnokey list "${HOMEFLAG[@]}" | grep -E "^[0-9]+\. $DEPLOY_KEY " | sed -E 's/.*addr: (g1[0-9a-z]+).*/\1/')"
[ -n "$DEPLOYER" ] || die "key '$DEPLOY_KEY' not found in the gnokey keybase"
NS="$(printf '%s' "$BUREAU_PKG" | sed -n -E 's#^gno\.land/r/([^/]+)/.*#\1#p')"
if [ "$NS" != "$DEPLOYER" ]; then
	die "package namespace is '$NS' but the deployer is $DEPLOYER.
       Run: scripts/set-namespace.sh $DEPLOYER   then run the tests, commit, and retry."
fi
case "$CLUB_PKG" in gno.land/r/"$NS"/*) ;; *) die "Grass Club path $CLUB_PKG is not in namespace $NS" ;; esac

# 3. Neither path is taken (realms are immutable; a new version needs a new path).
exists() { gnokey query vm/qfile -remote "$REMOTE" -data "$1" >/dev/null 2>&1; }
exists "$BUREAU_PKG" && die "$BUREAU_PKG already exists on $CHAINID"
exists "$CLUB_PKG" && die "$CLUB_PKG already exists on $CHAINID"
# Dependencies must already be on chain.
for dep in gno.land/p/nt/bptree/v0; do
	exists "$dep" || die "dependency $dep is not deployed on $CHAINID"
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

BAL="$(gnokey query "bank/balances/$DEPLOYER" -remote "$REMOTE" 2>/dev/null | sed -n -E 's/^data: "?([^"]*)"?$/\1/p')"
DEPFLAG=()
[ -n "$MAX_DEPOSIT" ] && DEPFLAG=(-max-deposit "$MAX_DEPOSIT")
PWFLAG=()
[ -n "${LOCAL_PASSWORD:-}" ] && PWFLAG=(-insecure-password-stdin) # local rehearsal keys only
build_cmd() { # pkgpath dir -> CMD array
	CMD=(gnokey maketx addpkg -pkgpath "$1" -pkgdir "$2" -gas-fee "$GAS_FEE" -gas-wanted "$GAS_WANTED"
		"${DEPFLAG[@]}" -broadcast -chainid "$CHAINID" -remote "$REMOTE" "${HOMEFLAG[@]}" "${PWFLAG[@]}" "$DEPLOY_KEY")
}
cmd_for() { # pkgpath dir -> printable command
	build_cmd "$1" "$2"
	printf '%q ' "${CMD[@]}"
}

# Upload directories: the package directories themselves, or copies without
# test files when EXCLUDE_TESTS=1.
BUREAU_DIR="$GNO_DIR/bureau"
CLUB_DIR="$GNO_DIR/grassclub"
SOURCE_NOTE="full package directories, tests included"
if [ "${EXCLUDE_TESTS:-0}" = "1" ]; then
	STAGE="$(mktemp -d)"
	trap 'rm -rf "$STAGE"' EXIT
	for d in bureau grassclub; do
		mkdir -p "$STAGE/$d"
		find "$GNO_DIR/$d" -maxdepth 1 -type f \( -name '*.gno' ! -name '*_test.gno' -o -name 'gnomod.toml' -o -name 'LICENSE' \) \
			-exec cp {} "$STAGE/$d/" \;
	done
	BUREAU_DIR="$STAGE/bureau"
	CLUB_DIR="$STAGE/grassclub"
	SOURCE_NOTE="package directories without *_test.gno files"
fi

cat <<EOF

Deployment plan
  chain:     $CHAINID (RPC $REMOTE, height ${HEIGHT:-?})
  deployer:  $DEPLOYER ($DEPLOY_KEY), balance ${BAL:-unknown}
  commit:    $COMMIT${DIRTY:+ (with uncommitted changes)}
  upload:    $SOURCE_NOTE
  1. $BUREAU_PKG   from gno/bureau
  2. $CLUB_PKG   from gno/grassclub   (imports 1)
  gas per package: $GAS_WANTED wanted, fee $GAS_FEE${MAX_DEPOSIT:+, max deposit $MAX_DEPOSIT}
  The storage deposit for each package is locked from the deployer's balance
  (measured locally: about 7.4 GNOT for the Bureau and 1.4 GNOT for the club).

Commands:
  $(cmd_for "$BUREAU_PKG" "$BUREAU_DIR")
  $(cmd_for "$CLUB_PKG" "$CLUB_DIR")
EOF

if [ "$EXECUTE" != "1" ]; then
	echo
	echo "Dry run only. Re-run with --execute to deploy."
	exit 0
fi

echo
if [ -n "${DEPLOY_CONFIRM:-}" ]; then
	ANSWER="$DEPLOY_CONFIRM"
else
	read -r -p "Type the chain ID ($CHAINID) to sign and broadcast both deployments: " ANSWER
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
	echo "- Deployer: \`$DEPLOYER\`"
	echo "- Source commit: \`$COMMIT\`${DIRTY:+ (uncommitted changes present)}"
	echo "- Toolchain: $(gno version) (pin $GNO_PIN_TAG, $GNO_PIN_COMMIT)"
	echo "- Uploaded: $SOURCE_NOTE"
	echo
	echo "| Package | Result | Gas used | Storage delta | Storage fee | Height | Tx hash |"
	echo "|---|---|---:|---:|---:|---:|---|"
} >"$OUT"

field() { printf '%s\n' "$2" | sed -n -E "s/^$1:[[:space:]]+(.*)$/\1/p" | head -1 | sed -E 's/[[:space:]]+$//'; }
deploy() { # pkgpath dir
	local out
	echo "deploying $1 ..."
	build_cmd "$1" "$2"
	if [ -n "${LOCAL_PASSWORD:-}" ]; then
		out="$(echo "$LOCAL_PASSWORD" | "${CMD[@]}" 2>&1)"
	else
		# gnokey prompts for the key password on the terminal; tee keeps the
		# prompt and the receipt visible while capturing them.
		out="$("${CMD[@]}" 2>&1 | tee /dev/stderr)"
	fi
	local ok="FAILED"
	printf '%s\n' "$out" | grep -q '^OK!' && ok="OK"
	printf '| `%s` | %s | %s | %s | %s | %s | `%s` |\n' "$1" "$ok" "$(field 'GAS USED' "$out")" "$(field 'STORAGE DELTA' "$out")" \
		"$(field 'STORAGE FEE' "$out")" "$(field 'HEIGHT' "$out")" "$(field 'TX HASH' "$out")" >>"$OUT"
	if [ "$ok" != "OK" ]; then
		printf '%s\n' "$out" | grep -vE '^\s+(github|/)' | head -20 >&2
		die "deployment of $1 failed; see $OUT"
	fi
	# Broadcast success is not proof: wait until the package is served.
	for _ in $(seq 1 30); do
		exists "$1" && { echo "  $1 is live"; return 0; }
		sleep 2
	done
	die "$1 was accepted but is not served yet; check https://gpas.latest.testnets.gno.land and retry the verification"
}
deploy "$BUREAU_PKG" "$BUREAU_DIR"
deploy "$CLUB_PKG" "$CLUB_DIR"

HOME_RENDER="$(gnokey query vm/qrender -remote "$REMOTE" -data "$BUREAU_PKG:" 2>&1)"
CLUB_RENDER="$(gnokey query vm/qrender -remote "$REMOTE" -data "$CLUB_PKG:" 2>&1)"
{
	echo
	echo "Post-deployment render checks:"
	echo
	[[ "$HOME_RENDER" == *"Permission denied. Find the loophole."* ]] && echo "- Bureau home renders: yes" || echo "- Bureau home renders: **NO**"
	[[ "$CLUB_RENDER" == *"The Grass Club"* ]] && echo "- Grass Club renders: yes" || echo "- Grass Club renders: **NO**"
} >>"$OUT"
echo "evidence: $OUT"
