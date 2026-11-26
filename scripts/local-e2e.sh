#!/usr/bin/env bash
# Local end-to-end run: starts a fresh gnodev chain with the Bureau, the
# Grass Club and the hostile e2e proxy, then runs scripts/smoke-test.sh with
# three throwaway local keys, then checks the pages gnoweb serves.
#
# Keys live in a dedicated local keybase ($LOCAL_KEYHOME, default
# ~/.bureau404/local-keys) with a fixed, public, local-only password. Never
# use these keys on a shared network.
set -uo pipefail
. "$(dirname "$0")/env.sh"
require_tool gno
require_tool gnokey
require_tool gnodev
require_tool curl

LOCAL_KEYHOME="${LOCAL_KEYHOME:-$HOME/.bureau404/local-keys}"
export LOCAL_PASSWORD="local-dev-only"
RPC_LISTEN="127.0.0.1:${RPC_PORT:-26657}"
WEB_LISTEN="127.0.0.1:${WEB_PORT:-8888}"
mkdir -p "$LOCAL_KEYHOME" "$EVIDENCE_DIR"

for k in alice bob charlie; do
	if ! gnokey list -home "$LOCAL_KEYHOME" 2>/dev/null | grep -qE "^[0-9]+\. $k "; then
		printf '%s\n%s\n' "$LOCAL_PASSWORD" "$LOCAL_PASSWORD" |
			gnokey add "$k" -home "$LOCAL_KEYHOME" -insecure-password-stdin -nobackup -quiet >/dev/null
	fi
done

LOG="$(mktemp)"
gnodev local -home "$LOCAL_KEYHOME" -no-watch -node-rpc-listener "$RPC_LISTEN" -web-listener "$WEB_LISTEN" \
	-C "$GNO_DIR" ./bureau ./grassclub ./e2eproxy >"$LOG" 2>&1 &
DEVPID=$!
cleanup() { kill "$DEVPID" 2>/dev/null; wait "$DEVPID" 2>/dev/null; rm -f "$LOG"; }
trap cleanup EXIT
for _ in $(seq 1 180); do
	grep -q "node is ready" "$LOG" && break
	kill -0 "$DEVPID" 2>/dev/null || break
	sleep 1
done
if ! grep -q "node is ready" "$LOG"; then
	echo "gnodev did not start:" >&2
	tail -40 "$LOG" >&2
	exit 1
fi
echo "gnodev ready ($(gno version))"

REPORT="$EVIDENCE_DIR/local-e2e-report.md"
REMOTE="$RPC_LISTEN" CHAINID=dev KEYHOME="$LOCAL_KEYHOME" \
	ALICE=alice BOB=bob CHARLIE=charlie WITH_PROXY=1 REPORT="$REPORT" \
	"$(dirname "$0")/smoke-test.sh"
STATUS=$?

# gnoweb serves the pages and the transaction links resolve.
WEBFAILS=0
{
	echo
	echo "## gnoweb pages (http://$WEB_LISTEN)"
	echo
	echo "| URL | HTTP | Contains | Check |"
	echo "|---|---:|---|---|"
} >>"$REPORT"
web() { # path expected
	local url="http://$WEB_LISTEN$1" body code check
	body="$(curl -s -w '\n%{http_code}' "$url")"
	code="${body##*$'\n'}"
	body="${body%$'\n'*}"
	if [ "$code" = "200" ] && [[ "$body" == *"$2"* ]]; then check="pass"; else check="**FAIL**"; WEBFAILS=$((WEBFAILS + 1)); fi
	printf '| `%s` | %s | `%s` | %s |\n' "$1" "$code" "$2" "$check" >>"$REPORT"
	echo "web $1 -> $code ($check)"
}
BWEB="/${BUREAU_PKG#*/}"
CWEB="/${CLUB_PKG#*/}"
web "$BWEB" "BUREAU 404"
web "$BWEB:permit/grass" "Permit to Touch Grass"
web "$BWEB:laws" "The Lawbook"
web "$BWEB:archive" "Archive of Notices"
web "$BWEB:verify/B404-V1-GRASS-1" "CERTIFICATE OF ADMINISTRATIVE SURVIVAL"
web "$BWEB\$source&file=rules.gno" "FORM-404"
web "$BWEB\$help&func=Apply&permitID=grass" "Apply"
web "$BWEB\$help&func=Appeal&permitID=grass" "Appeal"
web "$CWEB" "The Grass Club"

[ "$WEBFAILS" -eq 0 ] || { echo "gnoweb checks failed: $WEBFAILS"; STATUS=1; }
echo "report: $REPORT"
exit "$STATUS"
