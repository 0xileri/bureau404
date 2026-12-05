#!/usr/bin/env bash
# Finishes a smoke-test.sh run on a shared chain that stopped short because
# some signatures were never sent, as on Onyx on 2026-12-04 (wrong passwords:
# nothing was broadcast for those steps). The same keys cannot run the
# scenario again, since Alice and Bob now have records, so this sends only
# what the scenario still lacks, then repeats its read-only checks:
#
#   Charlie  EnterClub                      -> DENIED (Charlie holds no permit)
#   Charlie  AuthorizeWitness(grass, Alice) -> ERROR:WITNESS_NOT_REJECTED
#   Alice    AuthorizeWitness(grass, Bob)   -> AUTHORIZED
#   Bob      Appeal with Alice as witness   -> APPROVED
#   Bob      EnterClub                      -> WELCOME
#
# It refuses to start unless the chain is in the state such a run leaves
# behind: Alice approved for grass and a club member; Bob rejected for grass,
# with appeals left, not a member; Charlie with no grass application.
#
# Same environment as smoke-test.sh (REMOTE, CHAINID, ALICE, BOB, CHARLIE,
# optional KEYHOME, LOCAL_PASSWORD, GAS_WANTED, GAS_FEE). Report in
# evidence/smoke-finish-<chainid>-<utc>.md unless REPORT is set.
set -uo pipefail
. "$(dirname "$0")/env.sh"
VERSION=1 # this finishes the v1 run of 2026-12-04
. "$(dirname "$0")/smoke-lib.sh"
REPORT="${REPORT:-$EVIDENCE_DIR/smoke-finish-$CHAINID-$STAMP.md}"

qval() { # qeval data -> value line, or nothing
	rquery vm/qeval -data "$1" | sed -n -E 's/^data: (.*)$/\1/p' | head -1
}
BAD=0
expect_state() { # label, qeval data, expected value
	local v
	v="$(qval "$2")"
	if [ "$v" != "$3" ]; then
		echo "error: $1 is ${v:-unreadable}, expected $3" >&2
		BAD=1
	fi
}
expect_state "Alice's grass application" "$B.GetApplicationStatus(\"$A_ADDR\",\"grass\")" '("APPROVED" string)'
expect_state "Alice's club membership" "$C.IsMember(\"$A_ADDR\")" '(true bool)'
expect_state "Bob's grass application" "$B.GetApplicationStatus(\"$B_ADDR\",\"grass\")" '("REJECTED" string)'
expect_state "Bob's club membership" "$C.IsMember(\"$B_ADDR\")" '(false bool)'
expect_state "Charlie's grass application" "$B.GetApplicationStatus(\"$C_ADDR\",\"grass\")" '("NOT_APPLIED" string)'
LEFT="$(qval "$B.GetAppealsRemaining(\"$B_ADDR\",\"grass\")" | sed -n -E 's/^\(([0-9]+) int\)$/\1/p')"
if [ -z "$LEFT" ] || [ "$LEFT" -lt 1 ]; then
	echo "error: Bob has ${LEFT:-an unreadable number of} grass appeals left, needs at least 1" >&2
	BAD=1
fi
CRED="$(qval "$B.GetCredentialID(\"$A_ADDR\",\"grass\")" | sed -n -E 's/^\("([A-Z0-9-]+)" string\)$/\1/p')"
[ -n "$CRED" ] || { echo "error: cannot read Alice's grass credential" >&2; BAD=1; }
if [ "$BAD" -ne 0 ]; then
	echo "Nothing was sent: this chain is not in the state an interrupted smoke test leaves." >&2
	exit 1
fi

report_header "Bureau 404 smoke test: finishing run" \
	"Sends the signatures an earlier smoke-test.sh run with the same keys did not send, then repeats that run's read-only checks. Alice's credential from the earlier run: \`$CRED\`."

# Charlie, who never applied, is still turned away and cannot be a witness.
call Charlie "$CHARLIE" "$C" EnterClub "DENIED:GRASS_PERMIT_REQUIRED"
call Charlie "$CHARLIE" "$B" AuthorizeWitness "ERROR:WITNESS_NOT_REJECTED" grass "$A_ADDR"

# Mutual aid: the approved Alice still qualifies as a witness, and returns
# the favour to Bob.
call Alice "$ALICE" "$B" AuthorizeWitness "AUTHORIZED" grass "$B_ADDR"
call Bob "$BOB" "$B" Appeal "APPROVED:B404-V1-GRASS-" grass FORM-404 OUTDOORS "$A_ADDR"
CRED_B="$(printf '%s' "$LAST_RESULT" | sed -n -E 's/^APPROVED:([A-Z0-9-]+).*/\1/p')"
call Bob "$BOB" "$C" EnterClub "WELCOME"

final_checks
report_footer
