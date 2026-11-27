#!/usr/bin/env bash
# Deployment rehearsal on a local chain configured like the Onyx testnet:
#
#   - code_submission_policy = "inert": an upload is parked until an approver
#     enables it, and its storage deposit is taken from the deployer then;
#   - pkg_approvers = [the local test1 key], played by a small approver loop
#     in this script that enables each parked package after ENABLE_DELAY
#     seconds, the way Onyx's approval service does after its checks;
#   - run_submitters = [an unrelated key], so the players cannot send MsgRun.
#
# It runs the real scripts in a copy of the repository whose namespace is a
# fresh deployer key, funded with the budget docs/deployment.md recommends:
#   1. deploy-testnet.sh with a short WAIT_LIVE: the Bureau is still parked,
#      so it must stop with status 3;
#   2. deploy-testnet.sh again: it must wait for the Bureau, upload the Club,
#      wait for it, and finish with both live;
#   3. deploy-testnet.sh a third time: nothing left to do;
#   4. smoke-test.sh with the deployer as Alice (MsgRun steps skipped).
# The report goes to evidence/rehearsal-onyx.md (enable gas included).
#
# Needs gnoland (make -C $GNOROOT/gno.land install.gnoland), gnokey, gno.
# Uses ports 26656/26657, so stop any local chain first.
set -uo pipefail
. "$(dirname "$0")/env.sh"
require_tool gnoland
require_tool gnokey
require_tool curl
: "${GNOROOT:?set GNOROOT to the pinned gno checkout}"

ENABLE_DELAY="${ENABLE_DELAY:-30}"
RPC=127.0.0.1:26657
PW=local-dev-only
# The public development account every gno.land test chain funds (see
# gno.land/pkg/integration/node_testing.go). Never use it on a shared network.
TEST1_SEED="source bonus chronic canvas draft south burst lottery vacant surface solve popular case indicate oppose farm nothing bullet exhibit title speed wink action roast"
TEST1_ADDR=g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5

WORK="$(mktemp -d)"
NODE="$WORK/node"
KEYS="$WORK/keys"
REPORT="$EVIDENCE_DIR/rehearsal-onyx.md"
NODEPID=""
APPROVERPID=""
cleanup() {
	[ -n "$APPROVERPID" ] && kill "$APPROVERPID" 2>/dev/null
	[ -n "$NODEPID" ] && kill "$NODEPID" 2>/dev/null
	wait 2>/dev/null
	rm -rf "$WORK"
}
trap cleanup EXIT
die() { echo "error: $*" >&2; exit 1; }
curl -s --max-time 2 "http://$RPC/status" >/dev/null && die "something already listens on $RPC; stop it first"

# Keys: test1 (approver), the deployer (also Alice), Bob, Charlie, and an
# unrelated key that alone may send MsgRun.
mkdir -p "$KEYS"
printf '%s\n%s\n%s\n' "$TEST1_SEED" "$PW" "$PW" |
	gnokey add test1 -recover -home "$KEYS" -insecure-password-stdin -quiet >/dev/null 2>&1
for k in deployer bob charlie runner; do
	printf '%s\n%s\n' "$PW" "$PW" | gnokey add "$k" -home "$KEYS" -insecure-password-stdin -nobackup -quiet >/dev/null
done
addr() { gnokey list -home "$KEYS" | grep -E "^[0-9]+\. $1 " | sed -E 's/.*addr: (g1[0-9a-z]+).*/\1/'; }
[ "$(addr test1)" = "$TEST1_ADDR" ] || die "test1 key did not recover to $TEST1_ADDR"
DEPLOYER="$(addr deployer)"
RUNNER="$(addr runner)"

# The repository copy, namespaced to the deployer.
mkdir -p "$WORK/repo"
cp -r "$REPO_ROOT/gno" "$REPO_ROOT/scripts" "$WORK/repo/"
mkdir -p "$WORK/repo/docs" "$WORK/repo/evidence"
touch "$WORK/repo/README.md"
"$WORK/repo/scripts/set-namespace.sh" "$DEPLOYER" "$WORK/repo" >/dev/null
BUREAU_PKG="$(module_of "$WORK/repo/gno/bureau")"
CLUB_PKG="$(module_of "$WORK/repo/gno/grassclub")"

# Genesis: let gnoland generate one (examples included), then switch the VM
# params to Onyx's and reset the node to height 0.
: >"$WORK/empty-txs.jsonl"
start_node() { # extra flags...
	(cd "$WORK" && exec gnoland start -data-dir "$NODE" -skip-genesis-sig-verification \
		-genesis-txs-file "$WORK/empty-txs.jsonl" "$@" >>"$WORK/node.log" 2>&1) &
	NODEPID=$!
	# Wait for the first block: queries answer nothing at height 0.
	for _ in $(seq 1 300); do
		curl -s --max-time 2 "http://$RPC/status" | grep -qE '"latest_block_height": *"[1-9]' && return 0
		kill -0 "$NODEPID" 2>/dev/null || break
		sleep 1
	done
	tail -30 "$WORK/node.log" >&2
	die "gnoland did not start"
}
start_node -lazy
kill "$NODEPID"
wait "$NODEPID" 2>/dev/null
NODEPID=""
G="$WORK/genesis.json"
for pat in '"code_submission_policy": "permissionless"' '"pkg_approvers": null' '"run_submitters": null'; do
	[ "$(grep -c "$pat" "$G")" = "1" ] || die "genesis does not contain exactly one $pat"
done
sed -i \
	-e 's/"code_submission_policy": "permissionless"/"code_submission_policy": "inert"/' \
	-e "s/\"pkg_approvers\": null/\"pkg_approvers\": [\"$TEST1_ADDR\"]/" \
	-e "s/\"run_submitters\": null/\"run_submitters\": [\"$RUNNER\"]/" "$G"
rm -rf "$NODE/db" "$NODE/wal"
printf '{\n  "height": "0",\n  "round": "0",\n  "step": 0\n}\n' >"$NODE/secrets/priv_validator_state.json"
start_node -genesis "$G"

param() { gnokey query "params/vm:p:$1" -remote "$RPC" 2>/dev/null | sed -n -E 's/^data: (.*)$/\1/p'; }
echo "chain: policy $(param code_submission_policy), approvers $(param pkg_approvers), run_submitters $(param run_submitters)"
[ "$(param code_submission_policy)" = '"inert"' ] || die "the chain is not running the inert policy"

TX=(-gas-fee 10000ugnot -gas-wanted 10000000 -broadcast -chainid dev -remote "$RPC" -home "$KEYS" -insecure-password-stdin)
fund() { # address ugnot
	echo "$PW" | gnokey maketx send -to "$1" -send "$2" "${TX[@]}" test1 >/dev/null 2>&1 || die "could not fund $1"
}
# The budget from docs/deployment.md: deployer 15 GNOT, Bob 2, Charlie 1.
fund "$DEPLOYER" 15000000ugnot
fund "$(addr bob)" 2000000ugnot
fund "$(addr charlie)" 1000000ugnot

# The approver: enables each parked package of this namespace ENABLE_DELAY
# seconds after first seeing it, approving the source in the repository copy.
ENABLES="$WORK/enables.md"
: >"$ENABLES"
approver() {
	local seen_b="" seen_c="" tried_b="" tried_c="" now p dir out s first
	while :; do
		for p in "$BUREAU_PKG" "$CLUB_PKG"; do
			s="$(gnokey query vm/qpkgmeta_json -remote "$RPC" -data "$p" 2>/dev/null | sed -n -E 's/^data: .*"status":"([a-z]+)".*/\1/p')"
			[ "$s" = "inert" ] || continue
			now="$(date +%s)"
			if [ "$p" = "$BUREAU_PKG" ]; then
				[ -z "$tried_b" ] || continue
				dir="$WORK/repo/gno/bureau"; seen_b="${seen_b:-$now}"; first="$seen_b"
			else
				[ -z "$tried_c" ] || continue
				dir="$WORK/repo/gno/grassclub"; seen_c="${seen_c:-$now}"; first="$seen_c"
			fi
			[ $((now - first)) -ge "$ENABLE_DELAY" ] || continue
			# One attempt per package: a failure is reported, not retried.
			if [ "$p" = "$BUREAU_PKG" ]; then tried_b=1; else tried_c=1; fi
			out="$(echo "$PW" | gnokey maketx enablepkg -pkgpath "$p" -pkgdir "$dir" -gas-fee 1000000ugnot -gas-wanted 1000000000 \
				-broadcast -chainid dev -remote "$RPC" -home "$KEYS" -insecure-password-stdin test1 2>&1)"
			{
				printf '| `%s` | %s | %s | %s | %s | %s |\n' "$p" \
					"$(printf '%s\n' "$out" | grep -q '^OK!' && echo OK || echo FAILED)" \
					"$(printf '%s\n' "$out" | sed -n -E 's/^GAS USED:[[:space:]]+([0-9]+).*/\1/p')" \
					"$(printf '%s\n' "$out" | sed -n -E 's/^STORAGE DELTA:[[:space:]]+(.*)$/\1/p')" \
					"$(printf '%s\n' "$out" | sed -n -E 's/^STORAGE FEE:[[:space:]]+(.*)$/\1/p')" \
					"$(printf '%s\n' "$out" | sed -n -E 's/^HEIGHT:[[:space:]]+([0-9]+).*/\1/p')"
			} >>"$ENABLES"
			printf '%s\n' "$out" | grep -q '^OK!' || printf '%s\n' "$out" | grep -vE '^\s+(github|/)' | head -15 >"$WORK/enable-error-$(basename "$dir").log"
		done
		sleep 2
	done
}
approver &
APPROVERPID=$!

D=(env CHAINID=dev REMOTE="$RPC" DEPLOY_KEY=deployer KEYHOME="$KEYS" LOCAL_PASSWORD="$PW" DEPLOY_CONFIRM=dev POLL=3)
FAIL=0
expect() { # description wanted-status actual-status
	if [ "$2" = "$3" ]; then echo "PASS $1 (exit $3)"; RESULTS+=("- pass: $1 (exit $3)")
	else echo "FAIL $1 (wanted exit $2, got $3)"; RESULTS+=("- **FAIL**: $1 (wanted exit $2, got $3)"); FAIL=1; fi
}
RESULTS=()
BAL0="$(gnokey query "bank/balances/$DEPLOYER" -remote "$RPC" | sed -n -E 's/^data: "?([^"]*)"?$/\1/p')"

echo "=== run 1: upload the Bureau, give up waiting after 5s"
"${D[@]}" WAIT_LIVE=5 "$WORK/repo/scripts/deploy-testnet.sh" --execute
expect "run 1 stops while the Bureau is parked" 3 $?
echo "=== run 2: continue until both are live"
"${D[@]}" WAIT_LIVE=300 SKIP_TESTS=1 "$WORK/repo/scripts/deploy-testnet.sh" --execute
expect "run 2 finishes with both packages live" 0 $?
echo "=== run 3: nothing left to do"
"${D[@]}" WAIT_LIVE=60 SKIP_TESTS=1 "$WORK/repo/scripts/deploy-testnet.sh" --execute
expect "run 3 skips both live packages" 0 $?
BAL1="$(gnokey query "bank/balances/$DEPLOYER" -remote "$RPC" | sed -n -E 's/^data: "?([^"]*)"?$/\1/p')"

echo "=== smoke test"
SMOKE="$EVIDENCE_DIR/rehearsal-onyx-smoke.md"
REMOTE="$RPC" CHAINID=dev KEYHOME="$KEYS" LOCAL_PASSWORD="$PW" ALICE=deployer BOB=bob CHARLIE=charlie \
	REPORT="$SMOKE" "$WORK/repo/scripts/smoke-test.sh"
expect "smoke test on the inert chain" 0 $?
BAL2="$(gnokey query "bank/balances/$DEPLOYER" -remote "$RPC" | sed -n -E 's/^data: "?([^"]*)"?$/\1/p')"

{
	echo "# Rehearsal on a local chain configured like Onyx"
	echo
	echo "- Date (UTC): $(date -u +%Y-%m-%dT%H:%M:%SZ)"
	echo "- Node: \`gnoland\` $(gnoland version 2>/dev/null | head -1) built from the pin ($GNO_PIN_TAG, $GNO_PIN_COMMIT)"
	echo "- VM params: code_submission_policy \`inert\`, pkg_approvers \`[test1]\`, run_submitters \`[an unrelated key]\`"
	echo "- Approver: this script, enabling each parked package ${ENABLE_DELAY}s after it appears"
	echo "- Deployer (also Alice): \`$DEPLOYER\`, funded with 15 GNOT; Bob 2 GNOT; Charlie 1 GNOT"
	echo "- Deployer balance: $BAL0 before, $BAL1 after deployment, $BAL2 after the smoke test"
	echo
	echo "## Results"
	echo
	printf '%s\n' "${RESULTS[@]}"
	echo
	echo "## Enable transactions (signed by the approver; the deposit is the deployer's)"
	echo
	echo "| Package | Result | Gas used | Storage delta | Storage fee | Height |"
	echo "|---|---|---:|---:|---:|---:|"
	cat "$ENABLES"
	for f in "$WORK"/enable-error-*.log; do
		[ -f "$f" ] || continue
		echo
		echo "Enable error ($(basename "$f")):"
		echo
		echo '```'
		cat "$f"
		echo '```'
	done
	echo
	echo "## Deploy script runs"
	for f in "$WORK"/repo/evidence/deploy-dev-*.md; do
		echo
		sed -e 's/^# /### /' "$f"
	done
	echo
	echo "## Smoke test"
	echo
	echo "See [rehearsal-onyx-smoke.md](rehearsal-onyx-smoke.md)."
} >"$REPORT"
echo "report: $REPORT"
exit "$FAIL"
