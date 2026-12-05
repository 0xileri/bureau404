#!/usr/bin/env bash
# Local end-to-end run: starts a fresh gnodev chain with both Bureau and
# Grass Club versions, permitcheck and the hostile e2e proxy, runs
# scripts/smoke-test.sh for v1 and then v2 with three throwaway local keys,
# then checks the pages gnoweb serves. Reports: evidence/local-e2e-report.md
# (v1) and evidence/local-e2e-v2-report.md (v2).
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
	-C "$GNO_DIR" ./bureau ./grassclub ./permitcheck ./bureau2 ./grassclub2 ./e2eproxy >"$LOG" 2>&1 &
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
REPORT2="$EVIDENCE_DIR/local-e2e-v2-report.md"
STATUS=0
for v in 1 2; do
	R="$REPORT"
	[ "$v" = 2 ] && R="$REPORT2"
	REMOTE="$RPC_LISTEN" CHAINID=dev KEYHOME="$LOCAL_KEYHOME" VERSION="$v" \
		ALICE=alice BOB=bob CHARLIE=charlie WITH_PROXY=1 REPORT="$R" \
		"$(dirname "$0")/smoke-test.sh" || STATUS=1
done

# gnoweb serves the pages and the transaction links resolve.
WEBFAILS=0
web_header() { # report
	{
		echo
		echo "## gnoweb pages (http://$WEB_LISTEN)"
		echo
		echo "| URL | HTTP | Contains | Check |"
		echo "|---|---:|---|---|"
	} >>"$1"
}
web() { # report path expected
	local url="http://$WEB_LISTEN$2" body code check
	body="$(curl -s -w '\n%{http_code}' "$url")"
	code="${body##*$'\n'}"
	body="${body%$'\n'*}"
	if [ "$code" = "200" ] && [[ "$body" == *"$3"* ]]; then check="pass"; else check="**FAIL**"; WEBFAILS=$((WEBFAILS + 1)); fi
	printf '| `%s` | %s | `%s` | %s |\n' "$2" "$code" "$3" "$check" >>"$1"
	echo "web $2 -> $code ($check)"
}

BWEB="/${BUREAU_PKG#*/}"
CWEB="/${CLUB_PKG#*/}"
web_header "$REPORT"
web "$REPORT" "$BWEB" "BUREAU 404"
web "$REPORT" "$BWEB:permit/grass" "Permit to Touch Grass"
web "$REPORT" "$BWEB:laws" "The Lawbook"
web "$REPORT" "$BWEB:archive" "Archive of Notices"
web "$REPORT" "$BWEB:verify/B404-V1-GRASS-1" "CERTIFICATE OF ADMINISTRATIVE SURVIVAL"
web "$REPORT" "$BWEB\$source&file=rules.gno" "FORM-404"
web "$REPORT" "$BWEB\$help&func=Apply&permitID=grass" "Apply"
web "$REPORT" "$BWEB\$help&func=Appeal&permitID=grass" "Appeal"
web "$REPORT" "$CWEB" "The Grass Club"

B2WEB="/${BUREAU2_PKG#*/}"
C2WEB="/${CLUB2_PKG#*/}"
PCWEB="/${PERMITCHECK_PKG#*/}"
web_header "$REPORT2"
web "$REPORT2" "$B2WEB" "Permission denied. Find the loophole."
web "$REPORT2" "$B2WEB:start" "Start here"
web "$REPORT2" "$B2WEB:departments" "Department of Deferred Matters"
web "$REPORT2" "$B2WEB:permit/grass" "Permit to Touch Grass"
web "$REPORT2" "$B2WEB:laws" "The Lawbook"
web "$REPORT2" "$B2WEB:laws/grass" "Winter Filing Season"
web "$REPORT2" "$B2WEB:gazette" "The Official Gazette"
web "$REPORT2" "$B2WEB:pool" "The Witness Pool"
web "$REPORT2" "$B2WEB:records" "Hall of Records"
web "$REPORT2" "$B2WEB:archive" "Archive of Notices"
web "$REPORT2" "$B2WEB:verify/B404-V2-GRASS-1" "CERTIFICATE OF ADMINISTRATIVE SURVIVAL"
web "$REPORT2" "$B2WEB:share/B404-V2-GRASS-1" "x.com/intent/post"
# The gazette links use gnoweb's source view, $source&file=<file>
# (DESIGN_V2 section 2.2): check that this URL form serves the file.
web "$REPORT2" "$B2WEB\$source&file=definitions.gno" "formOfChoiceDigit"
web "$REPORT2" "$B2WEB\$source&file=errata.gno" "erratumO1Digit"
web "$REPORT2" "$B2WEB\$source&file=schedules.gno" "FORM-SOLSTICE-10"
web "$REPORT2" "$B2WEB\$help&func=Apply&permitID=grass" "Apply"
web "$REPORT2" "$B2WEB\$help&func=Appeal&permitID=grass&witness=POOL" "Appeal"
web "$REPORT2" "$B2WEB\$help&func=OfferPoolWitness&permitID=grass&count=5" "OfferPoolWitness"
web "$REPORT2" "$B2WEB\$help&func=ReopenFile&permitID=grass" "ReopenFile"
web "$REPORT2" "$C2WEB" "Bureau title"
web "$REPORT2" "$C2WEB\$help&func=EnterClub" "EnterClub"
web "$REPORT2" "$PCWEB" "permitcheck.gno"

[ "$WEBFAILS" -eq 0 ] || { echo "gnoweb checks failed: $WEBFAILS"; STATUS=1; }
echo "reports: $REPORT $REPORT2"
exit "$STATUS"
