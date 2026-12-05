# shellcheck shell=bash
# The v2 smoke scenario (bureau404/v2, grassclub/v2), sourced by
# smoke-test.sh. Every answer is worked out the way a player would: the Case
# Reference is read from the Bureau (it is printed on every notice), the
# schedules from schedules.gno as deployed. The Bureau is never asked for an
# answer, and PreviewAppeal is shown not to judge one.
#
# Needs Alice, Bob and Charlie without files for grass and opinion (and Bob
# without one for forms when MsgRun is allowed). The Witness Pool may hold
# other players' offers: no step depends on whose offer is claimed.

notice_of() { printf '%s' "$1" | sed -n -E 's/.* notice=([0-9]+).*/\1/p'; }
case_of() { printf '%s' "$1" | sed -n -E 's/.* case=([A-Z]-[0-9]{4}-[0-9]{4}).*/\1/p'; }
cred_of() { printf '%s' "$1" | sed -n -E 's/^APPROVED:([A-Z0-9-]+).*/\1/p'; }
pool_size() { qval "$B.PoolSize(\"$1\")"; }

# Refuse before signing anything if a key already has a file here: its
# Apply would not be a first rejection and its answers would differ.
for who in "$A_ADDR" "$B_ADDR" "$C_ADDR"; do
	for p in grass opinion; do
		st="$(qval "$B.GetApplicationStatus(\"$who\",\"$p\")")"
		if [ "$st" != "NOT_APPLIED" ]; then
			echo "error: $who already has a $p file at $B (${st:-unreadable}); this scenario needs fresh keys" >&2
			exit 1
		fi
	done
done
GRASS_POOL_START="$(pool_size grass)"
if [ -z "$GRASS_POOL_START" ]; then
	echo "error: cannot read PoolSize(\"grass\") from $B" >&2
	exit 1
fi

report_header "Bureau 404 v2 smoke test" "Answers are solved from each signer's Case Reference and \`schedules.gno\` as deployed (\`vm/qfile\`), as a player would. The grass Witness Pool held $GRASS_POOL_START offers at the start."

# 1. Rejection is progress: the first application is refused under G-01 and
# returns the Case Reference, which differs per citizen.
call Alice "$ALICE" "$B" Apply "REJECTED:PRIOR_REJECTION_REQUIRED" grass
A_NOTICE1="$(notice_of "$LAST_RESULT")" A_CASE="$(case_of "$LAST_RESULT")"
call Bob "$BOB" "$B" Apply "REJECTED:PRIOR_REJECTION_REQUIRED" grass
B_CASE="$(case_of "$LAST_RESULT")"
query "GetCaseRef(alice, grass)" "$A_CASE" "$B.GetCaseRef(\"$A_ADDR\",\"grass\")"
query "GetCaseRef(bob, grass)" "$B_CASE" "$B.GetCaseRef(\"$B_ADDR\",\"grass\")"
if [ -z "$A_CASE" ] || [ "$A_CASE" = "$B_CASE" ]; then
	NOTES+=("Alice's and Bob's Case References were expected to differ: '$A_CASE' and '$B_CASE'.")
	FAILS=$((FAILS + 1))
fi
solve grass "$A_ADDR" || exit 1
A_FORM=$FORM A_DECL=$DECL A_SUPERSEDED=$SUPERSEDED_FORM
solve grass "$B_ADDR" || exit 1
B_FORM=$FORM B_DECL=$DECL
NOTES+=("Alice: case $A_CASE -> \`$A_FORM\` / \`$A_DECL\`. Bob: case $B_CASE -> \`$B_FORM\` / \`$B_DECL\`.")

# 2. Grass Club v2 is closed to the unpermitted.
call Charlie "$CHARLIE" "$C" EnterClub "DENIED:GRASS_PERMIT_REQUIRED"

# 3. An empty pool is an error that costs nothing (only if it is empty now).
if [ "$(pool_size grass)" = "0" ]; then
	call Alice "$ALICE" "$B" Appeal "ERROR:POOL_EMPTY" grass "$A_FORM" "$A_DECL" POOL
	query "GetAppealsRemaining(alice, grass)" "(8 int)" "$B.GetAppealsRemaining(\"$A_ADDR\",\"grass\")"
else
	NOTES+=("The grass pool was not empty, so the ERROR:POOL_EMPTY step was skipped (covered by unit tests).")
fi

# 4. Paying it forward: a rejected citizen offers two single-use witnesses.
call Bob "$BOB" "$B" OfferPoolWitness "OFFERED permit=grass count=2 active=2" grass 2
call Charlie "$CHARLIE" "$B" OfferPoolWitness "ERROR:WITNESS_NOT_REJECTED" grass 1

# 5. The preview is not an oracle: wrong answers are READY_TO_FILE too.
query "PreviewAppeal(alice, wrong answers, POOL)" "READY_TO_FILE" "$B.PreviewAppeal(\"$A_ADDR\",\"grass\",\"FORM-WRONG\",\"NOWHERE\",\"POOL\")"

# 6. Wrong answers are rejected with the law broken, and never use an offer.
POOL_BEFORE="$(pool_size grass)"
call Alice "$ALICE" "$B" Appeal "REJECTED:WRONG_FORM" grass "FORM-WRONG" "$A_DECL" POOL
if [ -n "$A_SUPERSEDED" ]; then
	call Alice "$ALICE" "$B" Appeal "REJECTED:SUPERSEDED_FORM" grass "$A_SUPERSEDED" "$A_DECL" POOL
fi
if [ "$B_FORM" != "$A_FORM" ]; then
	call Alice "$ALICE" "$B" Appeal "REJECTED:BORROWED_PAPERWORK" grass "$B_FORM" "$B_DECL" POOL
else
	NOTES+=("Alice and Bob share a grass form this time, so the BORROWED_PAPERWORK step was skipped (covered by unit tests).")
fi
query "PoolSize(grass) after wrong appeals" "($POOL_BEFORE int)" "$B.PoolSize(\"grass\")"

# 7. The right answers, with a stranger from the pool as witness.
call Alice "$ALICE" "$B" Appeal "APPROVED:B404-V2-GRASS-" grass "$A_FORM" "$A_DECL" POOL
CRED="$(cred_of "$LAST_RESULT")"
query "PoolSize(grass) after the approval" "($((POOL_BEFORE - 1)) int)" "$B.PoolSize(\"grass\")"
call Alice "$ALICE" "$B" Appeal "ALREADY_ISSUED:$CRED" grass "$A_FORM" "$A_DECL" POOL
call Alice "$ALICE" "$B" ReopenFile "ALREADY_ISSUED:$CRED" grass

# 8. The club checks the Bureau through permitcheck, for the signer only.
call Alice "$ALICE" "$C" EnterClub "WELCOME"
call Bob "$BOB" "$C" EnterClub "DENIED:GRASS_PERMIT_REQUIRED"

# 9. An approved citizen may offer too; Bob is approved on his first appeal
# (a clean appeal), never with his own offer, then withdraws what is left.
call Alice "$ALICE" "$B" OfferPoolWitness "OFFERED permit=grass count=1 active=1" grass 1
call Bob "$BOB" "$B" Appeal "APPROVED:B404-V2-GRASS-" grass "$B_FORM" "$B_DECL" POOL
CRED_B="$(cred_of "$LAST_RESULT")"
call Bob "$BOB" "$C" EnterClub "WELCOME"
call Bob "$BOB" "$B" RevokePoolWitness "REVOKED count=" grass

# 10. A named witness, and an erratum: Definition D-2 as printed is wrong.
call Charlie "$CHARLIE" "$B" Apply "REJECTED:PRIOR_REJECTION_REQUIRED" opinion
call Alice "$ALICE" "$B" Apply "REJECTED:PRIOR_REJECTION_REQUIRED" opinion
call Alice "$ALICE" "$B" AuthorizeWitness "AUTHORIZED permit=opinion" opinion "$C_ADDR"
solve opinion "$C_ADDR" || exit 1
C_FORM=$FORM C_DECL=$DECL C_PRINTED=$PRINTED_DECL
NOTES+=("Charlie: opinion case $CASE -> \`$C_FORM\` / \`$C_DECL\` (D-2 as printed would give \`$C_PRINTED\`).")
if [ "$C_PRINTED" != "$C_DECL" ]; then
	call Charlie "$CHARLIE" "$B" Appeal "REJECTED:UNCORRECTED_TEXT" opinion "$C_FORM" "$C_PRINTED" "$A_ADDR"
else
	NOTES+=("Charlie's fourth and fifth digits give the same entry, so the UNCORRECTED_TEXT step was skipped (covered by unit tests).")
fi
call Charlie "$CHARLIE" "$B" Appeal "APPROVED:B404-V2-OPINION-" opinion "$C_FORM" "$C_DECL" "$A_ADDR"
CRED_C="$(cred_of "$LAST_RESULT")"
call Charlie "$CHARLIE" "$B" ReopenFile "ERROR:NOT_APPLIED" grass

# 11. MsgRun: the signer's own script acts as the signer.
cat >"$WORK/run_apply.gno" <<GNO
package main

import bureau "$B"

func main(cur realm) {
	println(bureau.Apply(cross(cur), "forms"))
}
GNO
cat >"$WORK/run_enter.gno" <<GNO
package main

import club "$C"

func main(cur realm) {
	println(club.EnterClub(cross(cur)))
}
GNO
if [ "$WITH_RUN" = "1" ]; then
	run_script Bob "$BOB" "run: bureau.Apply(forms)" "REJECTED:PRIOR_REJECTION_REQUIRED" "$WORK/run_apply.gno"
	run_script Charlie "$CHARLIE" "run: club.EnterClub()" "DENIED:GRASS_PERMIT_REQUIRED" "$WORK/run_enter.gno"
	run_script Alice "$ALICE" "run: club.EnterClub()" "WELCOME" "$WORK/run_enter.gno"
else
	NOTES+=("MsgRun steps skipped: this chain's run_submitters param ($RUN_SUBMITTERS) does not list all three signers, so they cannot send MsgRun. The MsgRun path is covered on local chains.")
	echo "note: ${NOTES[-1]}"
fi

# 12. A realm in the middle cannot act for anyone (local fixture only).
if [ "${WITH_PROXY:-0}" = "1" ]; then
	P=$PROXY_PKG
	call Charlie "$CHARLIE" "$P" ProxyApplyV2 "ERROR:USER_SIGNATURE_REQUIRED" grass
	call Bob "$BOB" "$P" ProxyOfferPoolWitnessV2 "ERROR:USER_SIGNATURE_REQUIRED" grass 1
	call Bob "$BOB" "$P" ProxyRevokePoolWitnessV2 "ERROR:USER_SIGNATURE_REQUIRED" grass
	call Bob "$BOB" "$P" ProxyReopenFileV2 "ERROR:USER_SIGNATURE_REQUIRED" opinion
	call Charlie "$CHARLIE" "$P" ProxyAppealPoolV2 "ERROR:USER_SIGNATURE_REQUIRED" grass "$A_FORM" "$A_DECL"
	call Alice "$ALICE" "$P" ProxyEnterClubV2 "DENIED:USER_SIGNATURE_REQUIRED"
fi

# 13. Public, read-only verification agrees with the register.
final_checks
