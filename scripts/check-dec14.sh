#!/usr/bin/env bash
# Checks that a scheduled department opened by itself, with no transaction
# and no admin. Read-only: no key, wallet or Gno toolchain needed.
#
#   scripts/check-dec14.sh        # Licence to Procrastinate, 2026-12-14 00:00 UTC
#   scripts/check-dec14.sh exit   # Exit Visa, 2026-12-18 01:00 UTC
#
# It compares the opening time in the source on chain with the clock of the
# latest block, then reads the permit's page. Before the opening time it
# prints PENDING and exits 3. After it, PASS (exit 0) or FAIL (exit 1).
. "$(dirname "${BASH_SOURCE[0]}")/onyx.sh"

ID="${1:-procrastinate}"
case $ID in
procrastinate) OPENS=1797206400 OPENS_TEXT="2026-12-14 00:00 UTC" ;;
exit) OPENS=1797555600 OPENS_TEXT="2026-12-18 01:00 UTC" ;;
*)
	echo "usage: $0 [procrastinate|exit]" >&2
	exit 2
	;;
esac

onyx_status
PAGE="$(onyx_page v2 "permit/$ID")"
SOURCE="$(abci vm/qfile "$BUREAU2_PKG/rules.gno" | grep -n "OpensAt: *$OPENS," || true)"
STATUS="$(printf '%s\n' "$PAGE" | sed -n -E 's/^\| Status \| (.*) \|$/\1/p')"
APPLY="$(printf '%s\n' "$PAGE" | grep -c "func=Apply&permitID=$ID" || true)"
# Block times are UTC, so they compare as text: "2026-12-14T00:00".
NOW="${TIME:0:16}"
DUE="${OPENS_TEXT:0:10}T${OPENS_TEXT:11:5}"

echo "Scheduled department: $ID"
echo "Latest block:    $HEIGHT, $TIME"
echo "Opens at:        $OPENS_TEXT (unix $OPENS)"
echo "Source on chain: rules.gno:${SOURCE:-line not found}"
echo "Page:            https://onyx.testnets.gno.land/${BUREAU2_PKG#*/}:permit/$ID"
echo "Page status:     ${STATUS:-unreadable}"
echo "Apply link:      $([ "$APPLY" -gt 0 ] && echo shown || echo 'not shown')"
echo

if [ -z "$SOURCE" ] || [ -z "$STATUS" ]; then
	echo "FAIL: could not read the source or the page"
	exit 1
fi
if [[ "$NOW" < "$DUE" ]]; then
	if [ "$STATUS" = "opens $OPENS_TEXT" ] && [ "$APPLY" = 0 ]; then
		echo "PENDING: closed, as it should be until $OPENS_TEXT. Run this again after that."
		exit 3
	fi
	echo "FAIL: the page should say it opens at $OPENS_TEXT"
	exit 1
fi
if [ "$STATUS" = "open" ] && [ "$APPLY" -gt 0 ]; then
	echo "PASS: open, and nobody sent a transaction to open it."
	exit 0
fi
echo "FAIL: past $OPENS_TEXT, but the page says '$STATUS'"
exit 1
