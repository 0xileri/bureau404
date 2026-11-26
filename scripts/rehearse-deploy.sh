#!/usr/bin/env bash
# Full deployment rehearsal on a fresh local chain, with no shared network
# involved:
#   1. copies the repository to a temporary directory,
#   2. sets the namespace of the copy to the local "alice" key's address,
#   3. starts an empty gnodev chain,
#   4. deploys with scripts/deploy-testnet.sh --execute (as on a testnet),
#   5. runs scripts/smoke-test.sh against the deployed packages.
# Reports are copied to evidence/rehearsal-*.md.
set -uo pipefail
. "$(dirname "$0")/env.sh"
require_tool gnodev
require_tool gnokey

LOCAL_KEYHOME="${LOCAL_KEYHOME:-$HOME/.bureau404/local-keys}"
export LOCAL_PASSWORD="local-dev-only"
for k in alice bob charlie; do
	if ! gnokey list -home "$LOCAL_KEYHOME" 2>/dev/null | grep -qE "^[0-9]+\. $k "; then
		mkdir -p "$LOCAL_KEYHOME"
		printf '%s\n%s\n' "$LOCAL_PASSWORD" "$LOCAL_PASSWORD" |
			gnokey add "$k" -home "$LOCAL_KEYHOME" -insecure-password-stdin -nobackup -quiet >/dev/null
	fi
done
ALICE_ADDR="$(gnokey list -home "$LOCAL_KEYHOME" | grep -E '^[0-9]+\. alice ' | sed -E 's/.*addr: (g1[0-9a-z]+).*/\1/')"

WORK="$(mktemp -d)"
EMPTY="$(mktemp -d)"
cp -r "$REPO_ROOT/gno" "$REPO_ROOT/scripts" "$WORK/"
mkdir -p "$WORK/docs" "$WORK/evidence"
touch "$WORK/README.md"
"$WORK/scripts/set-namespace.sh" "$ALICE_ADDR" "$WORK" >/dev/null

LOG="$(mktemp)"
gnodev local -home "$LOCAL_KEYHOME" -no-watch -C "$EMPTY" >"$LOG" 2>&1 &
DEVPID=$!
cleanup() { kill "$DEVPID" 2>/dev/null; wait "$DEVPID" 2>/dev/null; rm -rf "$WORK" "$EMPTY" "$LOG"; }
trap cleanup EXIT
for _ in $(seq 1 180); do
	grep -q "node is ready" "$LOG" && break
	kill -0 "$DEVPID" 2>/dev/null || break
	sleep 1
done
grep -q "node is ready" "$LOG" || { tail -30 "$LOG" >&2; echo "gnodev did not start" >&2; exit 1; }

STATUS=0
CHAINID=dev REMOTE=127.0.0.1:26657 DEPLOY_KEY=alice KEYHOME="$LOCAL_KEYHOME" DEPLOY_CONFIRM=dev \
	"$WORK/scripts/deploy-testnet.sh" --execute || STATUS=1
cp "$WORK"/evidence/deploy-dev-*.md "$EVIDENCE_DIR/rehearsal-deploy.md" 2>/dev/null

if [ "$STATUS" = "0" ]; then
	REMOTE=127.0.0.1:26657 CHAINID=dev KEYHOME="$LOCAL_KEYHOME" ALICE=alice BOB=bob CHARLIE=charlie \
		REPORT="$EVIDENCE_DIR/rehearsal-smoke.md" "$WORK/scripts/smoke-test.sh" || STATUS=1
fi
echo "rehearsal reports: evidence/rehearsal-deploy.md, evidence/rehearsal-smoke.md"
exit "$STATUS"
