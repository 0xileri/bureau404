# shellcheck shell=bash
# Shared by smoke-test.sh and smoke-finish.sh. Source after env.sh, with
# REMOTE, CHAINID, ALICE, BOB and CHARLIE set (optional settings are listed in
# smoke-test.sh). VERSION picks the pair under test: 2 (default) for
# bureau404/v2 and grassclub/v2, 1 for bureau404/v1 and grassclub/v1.
# Resolves the three signers, refuses to go on unless both packages are
# live, and defines the report header and the final read-only checks.
# Callers set REPORT, then call report_header, their steps, final_checks and
# report_footer. Transaction helpers are in tx-lib.sh.

. "$(dirname "${BASH_SOURCE[0]}")/tx-lib.sh"

: "${ALICE:?set ALICE}" "${BOB:?set BOB}" "${CHARLIE:?set CHARLIE}"
VERSION="${VERSION:-2}"
case "$VERSION" in
1) B=$BUREAU_PKG C=$CLUB_PKG ;;
2) B=$BUREAU2_PKG C=$CLUB2_PKG ;;
*)
	echo "error: VERSION must be 1 or 2, not '$VERSION'" >&2
	exit 2
	;;
esac

A_ADDR="$(addr_of "$ALICE")"
B_ADDR="$(addr_of "$BOB")"
C_ADDR="$(addr_of "$CHARLIE")"
for v in A_ADDR B_ADDR C_ADDR; do
	[ -n "${!v}" ] || { echo "error: could not resolve address for $v" >&2; exit 1; }
done
if [ "$A_ADDR" = "$B_ADDR" ] || [ "$A_ADDR" = "$C_ADDR" ] || [ "$B_ADDR" = "$C_ADDR" ]; then
	echo "error: the three keys must be distinct" >&2
	exit 1
fi

require_live "$B" "$C"

report_header() { # title, then optional intro paragraph
	mkdir -p "$(dirname "$REPORT")"
	{
		echo "# $1"
		echo
		[ -n "${2:-}" ] && { echo "$2"; echo; }
		echo "- Date (UTC): $STAMP"
		echo "- Chain ID: \`$CHAINID\`"
		echo "- RPC: \`$REMOTE\`"
		echo "- Bureau: \`$B\`"
		echo "- Grass Club: \`$C\`"
		echo "- Alice: \`$A_ADDR\`"
		echo "- Bob: \`$B_ADDR\`"
		echo "- Charlie: \`$C_ADDR\`"
		echo "- Gas wanted / fee per tx: $GAS_WANTED / $GAS_FEE"
		echo
		table_header
	} >"$REPORT"
}

# Public, read-only verification agrees with the register. v1 needs CRED
# (Alice's grass credential) and CRED_B (Bob's); v2 also CRED_C (Charlie's
# opinion credential), A_CASE, A_NOTICE1, C_FORM and C_DECL.
final_checks() {
	if [ "$VERSION" = "2" ]; then
		final_checks_v2
		return
	fi
	query "HasPermit(alice, grass)" "true" "$B.HasPermit(\"$A_ADDR\",\"grass\")"
	query "HasPermit(bob, grass)" "true" "$B.HasPermit(\"$B_ADDR\",\"grass\")"
	query "HasPermit(charlie, grass)" "false" "$B.HasPermit(\"$C_ADDR\",\"grass\")"
	query "HasPermit(alice, opinion)" "false" "$B.HasPermit(\"$A_ADDR\",\"opinion\")"
	query "GetCredentialHolder($CRED)" "$A_ADDR" "$B.GetCredentialHolder(\"$CRED\")"
	query "GetCredentialHolder($CRED_B)" "$B_ADDR" "$B.GetCredentialHolder(\"$CRED_B\")"
	query "GetApplicationStatus(charlie, grass)" "NOT_APPLIED" "$B.GetApplicationStatus(\"$C_ADDR\",\"grass\")"
	query "GetApplicationStatus(bob, opinion)" "REJECTED" "$B.GetApplicationStatus(\"$B_ADDR\",\"opinion\")"
	query "club.IsMember(alice)" "true" "$C.IsMember(\"$A_ADDR\")"
	query "club.IsMember(bob)" "true" "$C.IsMember(\"$B_ADDR\")"
	query "club.IsMember(charlie)" "false" "$C.IsMember(\"$C_ADDR\")"
	render_check "verify/$CRED" "Holder:     $A_ADDR"
	render_check "verify/B404-V1-GRASS-999999" "Status: NOT FOUND"
	render_check "citizen/$A_ADDR" "WITNESS_CONSENT_REVOKED"
	render_check "archive" "Archive of Notices"
	render_check "" "Permission denied. Find the loophole."
}

final_checks_v2() {
	query "HasPermit(alice, grass)" "true" "$B.HasPermit(\"$A_ADDR\",\"grass\")"
	query "HasPermit(bob, grass)" "true" "$B.HasPermit(\"$B_ADDR\",\"grass\")"
	query "HasPermit(charlie, grass)" "false" "$B.HasPermit(\"$C_ADDR\",\"grass\")"
	query "HasPermit(charlie, opinion)" "true" "$B.HasPermit(\"$C_ADDR\",\"opinion\")"
	query "HasPermit(alice, opinion)" "false" "$B.HasPermit(\"$A_ADDR\",\"opinion\")"
	query "GetCredentialHolder($CRED)" "$A_ADDR" "$B.GetCredentialHolder(\"$CRED\")"
	query "GetCredentialHolder($CRED_B)" "$B_ADDR" "$B.GetCredentialHolder(\"$CRED_B\")"
	query "GetCredentialHolder($CRED_C)" "$C_ADDR" "$B.GetCredentialHolder(\"$CRED_C\")"
	query "GetApplicationStatus(charlie, grass)" "NOT_APPLIED" "$B.GetApplicationStatus(\"$C_ADDR\",\"grass\")"
	query "GetApplicationStatus(alice, opinion)" "REJECTED" "$B.GetApplicationStatus(\"$A_ADDR\",\"opinion\")"
	query "club.IsMember(alice)" "true" "$C.IsMember(\"$A_ADDR\")"
	query "club.IsMember(bob)" "true" "$C.IsMember(\"$B_ADDR\")"
	query "club.IsMember(charlie)" "false" "$C.IsMember(\"$C_ADDR\")"
	render_check "verify/$CRED" "Holder:     $A_ADDR"
	render_check "verify/$CRED" "(a stranger from the Witness Pool)"
	render_check "verify/$CRED_B" "Clean:      yes"
	render_check "verify/$CRED_C" "Witness:    $A_ADDR"
	render_check "verify/B404-V2-GRASS-999999" "Status: NOT FOUND"
	render_check "share/$CRED" "https://x.com/intent/post?text="
	render_check "notice/$A_NOTICE1" "Your Case Reference is \`$A_CASE\`"
	render_check "citizen/$A_ADDR" "\`$A_CASE\`"
	render_check "laws/grass" "**Schedule B** (Forms, Winter Filing Season)"
	# Gazette-only answers never appear on the lawbook pages.
	for r in laws laws/opinion gazette; do
		render_absent "$r" "$C_FORM"
		render_absent "$r" "$C_DECL"
	done
	render_check "gazette" "definitions.gno"
	render_check "pool" "# The Witness Pool"
	render_check "records" "B404-V2-GRASS-1"
	render_check "start" "# Start here"
	render_check "" "Permission denied. Find the loophole."
	render_check "" "| Licensed Citizen |" "$C"
}
