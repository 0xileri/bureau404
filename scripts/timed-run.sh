#!/usr/bin/env bash
# Timed live run of the 60-second judge flow (DESIGN_V2 section 6.1) with
# one fresh wallet and three signatures:
#   1. Apply("grass")                                -> REJECTED:PRIOR_REJECTION_REQUIRED, case=...
#   2. Appeal("grass", <form>, <declaration>, "POOL") -> APPROVED:B404-V2-GRASS-<k>
#   3. grassclub/v2 EnterClub()                      -> WELCOME
# The answers are solved between steps 1 and 2 from the Case Reference and
# schedules.gno, as a player who has read the law would. The report records
# the wall time of each step and in total, and the gas, storage delta, height
# and transaction hash of each transaction, in evidence/timed-run-<chain>-<utc>.md.
#
# Without LOCAL_PASSWORD, gnokey asks for the key password at each signature
# and the times include your typing (the report says so).
#
# Required environment:
#   REMOTE CHAINID   as for smoke-test.sh
#   PLAYER           gnokey key name of a funded key without a grass file
# Optional:
#   KEYHOME LOCAL_PASSWORD GAS_WANTED GAS_FEE   as for smoke-test.sh
#   REPORT           default evidence/timed-run-<chainid>-<utc>.md
set -uo pipefail
. "$(dirname "$0")/env.sh"
. "$(dirname "$0")/tx-lib.sh"
: "${PLAYER:?set PLAYER to a funded gnokey key name}"
B=$BUREAU2_PKG
C=$CLUB2_PKG
REPORT="${REPORT:-$EVIDENCE_DIR/timed-run-$CHAINID-$STAMP.md}"
require_live "$B" "$C"

P_ADDR="$(addr_of "$PLAYER")"
[ -n "$P_ADDR" ] || { echo "error: no key named $PLAYER" >&2; exit 1; }
st="$(qval "$B.GetApplicationStatus(\"$P_ADDR\",\"grass\")")"
if [ "$st" != "NOT_APPLIED" ]; then
	echo "error: $P_ADDR already has a grass file at $B (${st:-unreadable}); use a fresh key" >&2
	exit 1
fi
POOL0="$(qval "$B.PoolSize(\"grass\")")"
if [ -z "$POOL0" ] || [ "$POOL0" = "0" ]; then
	echo "error: the grass Witness Pool is empty (${POOL0:-unreadable}); run scripts/seed-pool.sh first" >&2
	exit 1
fi
STORAGE_PRICE="$(rquery params/vm:p:storage_price | sed -n -E 's/^data: "?([^"]*)"?$/\1/p' | head -1)"

mkdir -p "$(dirname "$REPORT")"
{
	echo "# Bureau 404 v2 timed run (one wallet, three signatures)"
	echo
	echo "- Date (UTC): $STAMP"
	echo "- Chain ID: \`$CHAINID\`"
	echo "- RPC: \`$REMOTE\`"
	echo "- Bureau: \`$B\`"
	echo "- Grass Club: \`$C\`"
	echo "- Player: \`$P_ADDR\`"
	echo "- Grass Witness Pool at the start: $POOL0 open offers"
	echo "- Gas wanted / fee per tx: $GAS_WANTED / $GAS_FEE"
	echo "- Storage price (params/vm:p:storage_price): ${STORAGE_PRICE:-unreadable}"
	if [ -n "${LOCAL_PASSWORD:-}" ]; then
		echo "- Signing: scripted (no typing)"
	else
		echo "- Signing: gnokey asked for the password at each signature; the times include typing it"
	fi
	echo
	table_header
} >"$REPORT"

now_ms() { echo $(($(date +%s%N) / 1000000)); }
secs() { printf '%d.%03d' "$(($1 / 1000))" "$(($1 % 1000))"; }
TOTAL_GAS=0
TOTAL_STORAGE=0
add_cost() {
	[[ "${LAST_GAS:-}" =~ ^[0-9]+$ ]] && TOTAL_GAS=$((TOTAL_GAS + LAST_GAS))
	[[ "${LAST_STORAGE:-}" =~ ^-?[0-9]+$ ]] && TOTAL_STORAGE=$((TOTAL_STORAGE + LAST_STORAGE))
}

T0="$(now_ms)"
call Player "$PLAYER" "$B" Apply "REJECTED:PRIOR_REJECTION_REQUIRED" grass
add_cost
T1="$(now_ms)"
solve grass "$P_ADDR" || exit 1
NOTES+=("Case Reference $CASE; solved form \`$FORM\`, declaration \`$DECL\` (grass, from schedules.gno and the UTC month).")
T2="$(now_ms)"
call Player "$PLAYER" "$B" Appeal "APPROVED:B404-V2-GRASS-" grass "$FORM" "$DECL" POOL
add_cost
CRED="$(printf '%s' "$LAST_RESULT" | sed -n -E 's/^APPROVED:([A-Z0-9-]+).*/\1/p')"
T3="$(now_ms)"
call Player "$PLAYER" "$C" EnterClub "WELCOME"
add_cost
T4="$(now_ms)"

query "HasPermit(player, grass)" "true" "$B.HasPermit(\"$P_ADDR\",\"grass\")"
render_check "share/$CRED" "https://x.com/intent/post?text="

NOTES+=("Wall time: Apply $(secs $((T1 - T0))) s, solving $(secs $((T2 - T1))) s, Appeal $(secs $((T3 - T2))) s, EnterClub $(secs $((T4 - T3))) s; **total $(secs $((T4 - T0))) s** from the first signature to WELCOME.")
NOTES+=("Cost of the three transactions: $TOTAL_GAS gas used in total, $TOTAL_STORAGE bytes of storage added (the deposit locked is this times the storage price above), plus the fee offered per transaction ($GAS_FEE each).")
report_footer
