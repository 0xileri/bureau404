# shellcheck shell=bash
# The v1 smoke scenario (bureau404/v1, grassclub/v1), sourced by
# smoke-test.sh with VERSION=1. This is the scenario that ran on Onyx on
# 2026-12-04; keep its steps unchanged so reports stay comparable.

report_header "Bureau 404 smoke test"

# 1. Rejection is progress.
call Alice "$ALICE" "$B" Apply "REJECTED:PRIOR_REJECTION_REQUIRED" grass
call Alice "$ALICE" "$B" Apply "ALREADY_APPLIED:REJECTED" grass
call Bob "$BOB" "$B" Apply "REJECTED:PRIOR_REJECTION_REQUIRED" grass

# 2. The club is closed to the unpermitted.
call Charlie "$CHARLIE" "$C" EnterClub "DENIED:GRASS_PERMIT_REQUIRED"
call Alice "$ALICE" "$C" EnterClub "DENIED:GRASS_PERMIT_REQUIRED"

# 3. Wrong appeals are recorded with deterministic reasons.
call Alice "$ALICE" "$B" Appeal "REJECTED:WRONG_FORM" grass FORM-1 OUTDOORS ""
call Alice "$ALICE" "$B" Appeal "REJECTED:WRONG_DECLARATION" grass FORM-404 INDOORS ""
call Alice "$ALICE" "$B" Appeal "REJECTED:NO_WITNESS_CONSENT" grass FORM-404 OUTDOORS "$B_ADDR"
call Charlie "$CHARLIE" "$B" AuthorizeWitness "ERROR:WITNESS_NOT_REJECTED" grass "$A_ADDR"

# 4. Consent is explicit and revocable.
call Bob "$BOB" "$B" AuthorizeWitness "AUTHORIZED" grass "$A_ADDR"
call Bob "$BOB" "$B" RevokeWitness "REVOKED" grass "$A_ADDR"
call Alice "$ALICE" "$B" Appeal "REJECTED:WITNESS_CONSENT_REVOKED" grass FORM-404 OUTDOORS "$B_ADDR"
call Bob "$BOB" "$B" AuthorizeWitness "AUTHORIZED:REACTIVATED" grass "$A_ADDR"
query "PreviewAppeal(alice)" "WOULD_APPROVE:B404-V1-GRASS-" "$B.PreviewAppeal(\"$A_ADDR\",\"grass\",\"FORM-404\",\"OUTDOORS\",\"$B_ADDR\")"

# 5. A conforming appeal is approved once.
call Alice "$ALICE" "$B" Appeal "APPROVED:B404-V1-GRASS-" grass FORM-404 OUTDOORS "$B_ADDR"
CRED="$(printf '%s' "$LAST_RESULT" | sed -n -E 's/^APPROVED:([A-Z0-9-]+).*/\1/p')"
call Alice "$ALICE" "$B" Appeal "ALREADY_ISSUED:$CRED" grass FORM-404 OUTDOORS "$B_ADDR"
call Bob "$BOB" "$B" RevokeWitness "ERROR:CONSENT_ALREADY_USED" grass "$A_ADDR"

# 6. The permit opens the club, for its holder only.
call Alice "$ALICE" "$C" EnterClub "WELCOME"
call Alice "$ALICE" "$C" EnterClub "WELCOME"
call Charlie "$CHARLIE" "$C" EnterClub "DENIED:GRASS_PERMIT_REQUIRED"
call Bob "$BOB" "$C" EnterClub "DENIED:GRASS_PERMIT_REQUIRED"

# 7. MsgRun: the signer's own script acts as the signer.
cat >"$WORK/run_apply.gno" <<EOF
package main

import bureau "$B"

func main(cur realm) {
	println(bureau.Apply(cross(cur), "opinion"))
}
EOF
cat >"$WORK/run_enter.gno" <<EOF
package main

import club "$C"

func main(cur realm) {
	println(club.EnterClub(cross(cur)))
}
EOF
if [ "$WITH_RUN" = "1" ]; then
	run_script Bob "$BOB" "run: bureau.Apply(opinion)" "REJECTED:PRIOR_REJECTION_REQUIRED" "$WORK/run_apply.gno"
	run_script Charlie "$CHARLIE" "run: club.EnterClub()" "DENIED:GRASS_PERMIT_REQUIRED" "$WORK/run_enter.gno"
	run_script Alice "$ALICE" "run: club.EnterClub()" "WELCOME" "$WORK/run_enter.gno"
else
	# Section 10 expects Bob's opinion application, so send it as a call.
	NOTES+=("MsgRun steps skipped: this chain's run_submitters param ($RUN_SUBMITTERS) does not list all three signers, so they cannot send MsgRun. Bob's opinion application was sent as a call instead. The MsgRun path is covered on local chains.")
	echo "note: ${NOTES[-1]}"
	call Bob "$BOB" "$B" Apply "REJECTED:PRIOR_REJECTION_REQUIRED" opinion
fi

# 8. A realm in the middle cannot act for anyone (local fixture only).
if [ "${WITH_PROXY:-0}" = "1" ]; then
	P=$PROXY_PKG
	call Charlie "$CHARLIE" "$P" ProxyApply "ERROR:USER_SIGNATURE_REQUIRED" grass
	call Charlie "$CHARLIE" "$P" ProxyAuthorize "ERROR:USER_SIGNATURE_REQUIRED" grass "$A_ADDR"
	call Alice "$ALICE" "$P" ProxyEnterClub "DENIED:USER_SIGNATURE_REQUIRED"
fi

# 9. Mutual aid: the approved Alice still qualifies as a witness, and
# returns the favour to Bob.
call Alice "$ALICE" "$B" AuthorizeWitness "AUTHORIZED" grass "$B_ADDR"
call Bob "$BOB" "$B" Appeal "APPROVED:B404-V1-GRASS-" grass FORM-404 OUTDOORS "$A_ADDR"
CRED_B="$(printf '%s' "$LAST_RESULT" | sed -n -E 's/^APPROVED:([A-Z0-9-]+).*/\1/p')"
call Bob "$BOB" "$C" EnterClub "WELCOME"

# 10. Public, read-only verification agrees with the register.
final_checks
