# shellcheck shell=bash
# The v2 smoke scenario (bureau404/v2, grassclub/v2), sourced by
# smoke-test.sh. Every answer is worked out the way a player would: the
# schedules and the salt are read from rules.gno as deployed, the docket is
# hashed locally and compared with GetDocket. The Bureau is never asked for
# an answer; PreviewAppeal only confirms one.

notice_of() { printf '%s' "$1" | sed -n -E 's/.* notice=([0-9]+).*/\1/p'; }
cred_of() { printf '%s' "$1" | sed -n -E 's/^APPROVED:([A-Z0-9-]+).*/\1/p'; }

# The pools must start empty, or a claim would take someone else's offer
# (the pool hands out the oldest one) and the expected witnesses would be
# wrong. Refuse before signing anything.
for p in grass late; do
	n="$(rquery vm/qeval -data "$B.GetPoolSize(\"$p\")" | sed -n -E 's/^data: \(([0-9]+) int\).*/\1/p')"
	if [ "$n" != "0" ]; then
		echo "error: the $p witness pool of $B holds ${n:-an unreadable number of} offers; this scenario needs it empty (run it before scripts/seed-pool.sh)" >&2
		exit 1
	fi
done

reckon grass "$A_ADDR" || exit 1
A_DOCKET=$DOCKET A_FORM=$FORM A_DECL=$DECL A_WF=$WRONG_FORM A_WD=$WRONG_DECL
reckon grass "$B_ADDR" || exit 1
B_DOCKET=$DOCKET B_FORM=$FORM B_DECL=$DECL
reckon late "$C_ADDR" || exit 1
C_DOCKET=$DOCKET C_FORM=$FORM C_DECL=$DECL C_L03=$DECL_L03

report_header "Bureau 404 v2 smoke test" "Answers were worked out from \`rules.gno\` as deployed (\`vm/qfile\`): Alice grass docket $A_DOCKET -> \`$A_FORM\` / \`$A_DECL\`; Bob grass docket $B_DOCKET -> \`$B_FORM\` / \`$B_DECL\`; Charlie late docket $C_DOCKET -> \`$C_FORM\` / \`$C_DECL\` (law L-03 alone would give \`$C_L03\`)."

# 1. Rejection is progress, and the docket on file is the one the Reckoning
# gives.
call Alice "$ALICE" "$B" Apply "REJECTED:PRIOR_REJECTION_REQUIRED" grass
call Bob "$BOB" "$B" Apply "REJECTED:PRIOR_REJECTION_REQUIRED" grass
query "GetDocket(alice, grass)" "($A_DOCKET int)" "$B.GetDocket(\"$A_ADDR\",\"grass\")"
query "GetDocket(bob, grass)" "($B_DOCKET int)" "$B.GetDocket(\"$B_ADDR\",\"grass\")"
query "GetDocket(charlie, late)" "($C_DOCKET int)" "$B.GetDocket(\"$C_ADDR\",\"late\")"

# 2. Grass Club v2 is closed to the unpermitted.
call Charlie "$CHARLIE" "$C" EnterClub "DENIED:GRASS_PERMIT_REQUIRED"

# 3. Wrong answers get a Clerk's note; an empty pool is a law, not a bug.
call Alice "$ALICE" "$B" Appeal "REJECTED:WRONG_FORM" grass "$A_WF" "$A_DECL" POOL
WRONG_FORM_NOTICE="$(notice_of "$LAST_RESULT")"
call Alice "$ALICE" "$B" Appeal "REJECTED:WRONG_DECLARATION" grass "$A_FORM" "$A_WD" POOL
call Alice "$ALICE" "$B" Appeal "REJECTED:WITNESS_POOL_EMPTY" grass "$A_FORM" "$A_DECL" POOL
POOL_NOTICE="$(notice_of "$LAST_RESULT")"
call Charlie "$CHARLIE" "$B" OfferPublicWitness "ERROR:WITNESS_NOT_REJECTED" grass

# 4. A public offer is explicit, single and withdrawable until used.
call Bob "$BOB" "$B" OfferPublicWitness "OFFERED permit=grass pool=1" grass
call Bob "$BOB" "$B" OfferPublicWitness "OFFERED:ALREADY_OPEN permit=grass pool=1" grass
call Bob "$BOB" "$B" RevokePublicWitness "WITHDRAWN permit=grass pool=0" grass
call Bob "$BOB" "$B" OfferPublicWitness "OFFERED permit=grass pool=1" grass
query "HasOpenOffer(bob, grass)" "true" "$B.HasOpenOffer(\"$B_ADDR\",\"grass\")"
query "PreviewAppeal(alice, POOL)" "WOULD_APPROVE:B404-V2-GRASS-" "$B.PreviewAppeal(\"$A_ADDR\",\"grass\",\"$A_FORM\",\"$A_DECL\",\"POOL\")"

# 5. A stranger's offer is claimed with POOL, once.
call Alice "$ALICE" "$B" Appeal "APPROVED:B404-V2-GRASS-" grass "$A_FORM" "$A_DECL" POOL
CRED="$(cred_of "$LAST_RESULT")"
call Alice "$ALICE" "$B" Appeal "ALREADY_ISSUED:$CRED" grass "$A_FORM" "$A_DECL" POOL
call Bob "$BOB" "$B" RevokePublicWitness "ERROR:NO_OPEN_OFFER" grass

# 6. The club checks the Bureau through permitcheck, for the signer only.
call Alice "$ALICE" "$C" EnterClub "WELCOME"
call Bob "$BOB" "$C" EnterClub "DENIED:GRASS_PERMIT_REQUIRED"

# 7. Paying it forward: the approved Alice still qualifies as a witness.
call Alice "$ALICE" "$B" OfferPublicWitness "OFFERED permit=grass pool=1" grass
call Bob "$BOB" "$B" Appeal "APPROVED:B404-V2-GRASS-" grass "$B_FORM" "$B_DECL" POOL
CRED_B="$(cred_of "$LAST_RESULT")"
call Bob "$BOB" "$C" EnterClub "WELCOME"

# 8. The Department of Punctuality: law L-06 overrides L-03 (General
# provision §9, the later law prevails).
call Charlie "$CHARLIE" "$B" Apply "REJECTED:PRIOR_REJECTION_REQUIRED" late
call Alice "$ALICE" "$B" Apply "REJECTED:PRIOR_REJECTION_REQUIRED" late
call Alice "$ALICE" "$B" OfferPublicWitness "OFFERED permit=late pool=1" late
call Charlie "$CHARLIE" "$B" Appeal "REJECTED:WRONG_DECLARATION" late "$C_FORM" "$C_L03" POOL
call Charlie "$CHARLIE" "$B" Appeal "APPROVED:B404-V2-LATE-" late "$C_FORM" "$C_DECL" POOL
CRED_C="$(cred_of "$LAST_RESULT")"

# 9. MsgRun: the signer's own script acts as the signer.
cat >"$WORK/run_apply.gno" <<GNO
package main

import bureau "$B"

func main(cur realm) {
	println(bureau.Apply(cross(cur), "opinion"))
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
	run_script Bob "$BOB" "run: bureau.Apply(opinion)" "REJECTED:PRIOR_REJECTION_REQUIRED" "$WORK/run_apply.gno"
	run_script Charlie "$CHARLIE" "run: club.EnterClub()" "DENIED:GRASS_PERMIT_REQUIRED" "$WORK/run_enter.gno"
	run_script Alice "$ALICE" "run: club.EnterClub()" "WELCOME" "$WORK/run_enter.gno"
else
	NOTES+=("MsgRun steps skipped: this chain's run_submitters param ($RUN_SUBMITTERS) does not list all three signers, so they cannot send MsgRun. Bob's opinion application was sent as a call instead. The MsgRun path is covered on local chains.")
	echo "note: ${NOTES[-1]}"
	call Bob "$BOB" "$B" Apply "REJECTED:PRIOR_REJECTION_REQUIRED" opinion
fi

# 10. A realm in the middle cannot act for anyone (local fixture only).
if [ "${WITH_PROXY:-0}" = "1" ]; then
	P=$PROXY_PKG
	call Charlie "$CHARLIE" "$P" ProxyApplyV2 "ERROR:USER_SIGNATURE_REQUIRED" grass
	call Charlie "$CHARLIE" "$P" ProxyOfferV2 "ERROR:USER_SIGNATURE_REQUIRED" grass
	call Alice "$ALICE" "$P" ProxyEnterClubV2 "DENIED:USER_SIGNATURE_REQUIRED"
fi

# 11. Public, read-only verification agrees with the register.
final_checks
