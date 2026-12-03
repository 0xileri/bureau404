#!/usr/bin/env bash
# Three-wallet end-to-end scenario against a running chain.
#
# Signs real transactions with three keys (Alice, Bob, Charlie), checks every
# result token, and writes a Markdown report with gas used, storage delta,
# block height and transaction hash for each step.
#
# Required environment:
#   REMOTE     RPC endpoint, e.g. 127.0.0.1:26657 or https://rpc.onyx.testnets.gno.land:443
#   CHAINID    chain ID, e.g. dev or onyx-1
#   ALICE BOB CHARLIE   gnokey key names (three distinct, funded keys)
# Optional:
#   KEYHOME        gnokey home directory (default: gnokey's default)
#   LOCAL_PASSWORD password piped to gnokey; only for throwaway local keys.
#                  If unset, each signature asks for the key's password,
#                  naming the key, and asks again (up to 3 times) after a
#                  wrong password, which sends nothing.
#   GAS_WANTED     per-transaction gas limit (default 20000000)
#   GAS_FEE        per-transaction fee (default 20000ugnot, i.e. 1ugnot/1000 gas)
#   WITH_PROXY=1   also run the hostile-proxy checks (needs gno/e2eproxy deployed)
#   WITH_RUN       auto (default): run the MsgRun steps only if the chain's
#                  run_submitters param allows all three signers; 0 or 1 to force
#   REPORT         output file (default evidence/smoke-<chainid>-<utc>.md)
#
# Expects Alice, Bob and Charlie to have no prior Bureau records on this chain.
set -uo pipefail
. "$(dirname "$0")/env.sh"
require_tool gnokey

: "${REMOTE:?set REMOTE}" "${CHAINID:?set CHAINID}"
: "${ALICE:?set ALICE}" "${BOB:?set BOB}" "${CHARLIE:?set CHARLIE}"
GAS_WANTED="${GAS_WANTED:-20000000}"
GAS_FEE="${GAS_FEE:-20000ugnot}"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
REPORT="${REPORT:-$EVIDENCE_DIR/smoke-$CHAINID-$STAMP.md}"
mkdir -p "$(dirname "$REPORT")"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

HOMEFLAG=()
[ -n "${KEYHOME:-}" ] && HOMEFLAG=(-home "$KEYHOME")
TXFLAGS=(-gas-fee "$GAS_FEE" -gas-wanted "$GAS_WANTED" -broadcast -chainid "$CHAINID" -remote "$REMOTE" "${HOMEFLAG[@]}")
[ -n "${LOCAL_PASSWORD:-}" ] && TXFLAGS+=(-insecure-password-stdin)

addr_of() {
	gnokey list "${HOMEFLAG[@]}" | grep -E "^[0-9]+\. $1 " | sed -E 's/.*addr: (g1[0-9a-z]+).*/\1/'
}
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

# Read-only queries are retried: Onyx's RPC now and then answers one without
# data (seen on 2026-11-30), and a false FAIL in a report that these keys
# cannot run again would be misleading. Transactions are never retried, since
# a retry could apply one twice. Prints gnokey's output; fails if no attempt
# returned a data line.
rquery() { # query path, then gnokey query flags
	local path=$1 out try
	shift
	for try in 1 2 3; do
		out="$(gnokey query "$path" -remote "$REMOTE" "$@" 2>&1)" &&
			printf '%s\n' "$out" | grep -q '^data:' && { printf '%s\n' "$out"; return 0; }
		[ "$try" -lt 3 ] && sleep 2
	done
	printf '%s\n' "$out"
	return 1
}

# Both packages must be live. On a chain with the "inert" code submission
# policy an uploaded package stays parked until an approver enables it, and
# every call to it fails until then.
pkg_status() {
	rquery vm/qpkgmeta_json -data "$1" | sed -n -E 's/^data: .*"status":"([a-z]+)".*/\1/p' | head -1
}
for p in "$BUREAU_PKG" "$CLUB_PKG"; do
	s="$(pkg_status "$p")"
	if [ "$s" != "live" ]; then
		echo "error: $p is ${s:-unreadable} on $CHAINID, not live. Wait until scripts/deploy-testnet.sh reports both packages live." >&2
		exit 1
	fi
done

# MsgRun is open to everyone when the run_submitters param is empty; once it
# lists an address, only listed signers may send MsgRun (Onyx lists one, as
# of 2026-11-26). WITH_RUN=0 skips the MsgRun steps, WITH_RUN=1 forces them.
# An unreadable param must not be taken for an empty (open) list.
if ! RS_OUT="$(rquery params/vm:p:run_submitters)"; then
	echo "error: cannot read params/vm:p:run_submitters from $REMOTE:" >&2
	printf '%s\n' "$RS_OUT" | head -5 >&2
	exit 1
fi
RUN_SUBMITTERS="$(printf '%s\n' "$RS_OUT" | sed -n -E 's/^data: (.*)$/\1/p' | head -1)"
run_open_to() {
	case "$RUN_SUBMITTERS" in "" | null | "[]" | '""') return 0 ;; esac
	[[ "$RUN_SUBMITTERS" == *"$1"* ]]
}
WITH_RUN="${WITH_RUN:-auto}"
if [ "$WITH_RUN" = "auto" ]; then
	if run_open_to "$A_ADDR" && run_open_to "$B_ADDR" && run_open_to "$C_ADDR"; then WITH_RUN=1; else WITH_RUN=0; fi
fi
NOTES=()

FAILS=0
STEP=0
{
	echo "# Bureau 404 smoke test"
	echo
	echo "- Date (UTC): $STAMP"
	echo "- Chain ID: \`$CHAINID\`"
	echo "- RPC: \`$REMOTE\`"
	echo "- Bureau: \`$BUREAU_PKG\`"
	echo "- Grass Club: \`$CLUB_PKG\`"
	echo "- Alice: \`$A_ADDR\`"
	echo "- Bob: \`$B_ADDR\`"
	echo "- Charlie: \`$C_ADDR\`"
	echo "- Gas wanted / fee per tx: $GAS_WANTED / $GAS_FEE"
	echo
	echo "| # | Signer | Message | Call | Result | Expected | Check | Gas used | Storage delta | Height | Tx hash |"
	echo "|---:|---|---|---|---|---|---|---:|---:|---:|---|"
} >"$REPORT"

sign() { # label, then the gnokey command
	local label=$1 out try
	shift
	if [ -n "${LOCAL_PASSWORD:-}" ]; then
		echo "$LOCAL_PASSWORD" | "$@" 2>&1
		return
	fi
	# gnokey prints its password prompt on stderr, which the caller captures,
	# so name the key on the terminal instead. A wrong password sends nothing,
	# so ask again rather than let one typo break the scenario.
	for try in 1 2 3; do
		echo "[$((STEP + 1))] $label: enter the password for this key (typing stays hidden)" >&2
		out="$("$@" 2>&1)"
		printf '%s\n' "$out" | grep -q 'invalid account password' || break
		echo "    wrong password, nothing was sent (attempt $try of 3)" >&2
	done
	printf '%s\n' "$out"
}

field() { # name, output
	printf '%s\n' "$2" | sed -n -E "s/^$1:[[:space:]]+(.*)$/\1/p" | head -1 | sed -E 's/[[:space:]]+$//'
}

# record signer msgtype call expected-prefix output
record() {
	local who=$1 msg=$2 call=$3 want=$4 out=$5 result check gas storage height hash
	STEP=$((STEP + 1))
	if [ "$msg" = "call" ]; then
		result="$(printf '%s\n' "$out" | sed -n -E 's/^\("(.*)" string\)$/\1/p' | head -1)"
	else
		result="$(printf '%s\n' "$out" | grep -vE '^(Enter password|$)' | head -1)"
	fi
	gas="$(field 'GAS USED' "$out")"
	storage="$(field 'STORAGE DELTA' "$out")"
	height="$(field 'HEIGHT' "$out")"
	hash="$(field 'TX HASH' "$out")"
	if ! printf '%s\n' "$out" | grep -q '^OK!'; then
		result="TX FAILED: $(printf '%s\n' "$out" | grep -m1 -E 'Error|error|panic' | cut -c1-120)"
	fi
	if [[ "$result" == "$want"* ]]; then check="pass"; else check="**FAIL**"; FAILS=$((FAILS + 1)); fi
	printf '| %s | %s | %s | `%s` | `%s` | `%s…` | %s | %s | %s | %s | `%s` |\n' \
		"$STEP" "$who" "$msg" "$call" "$result" "$want" "$check" "${gas:--}" "${storage:-0 bytes}" "${height:--}" "${hash:--}" >>"$REPORT"
	echo "[$STEP] $who $call -> $result ($check, gas ${gas:--})"
	LAST_RESULT="$result"
}

call() { # signer-name key pkg func expected args...
	local who=$1 key=$2 pkg=$3 fn=$4 want=$5
	shift 5
	local args=() shown=""
	for a in "$@"; do
		args+=(-args "$a")
		shown+="${shown:+, }\"${a:0:12}$([ ${#a} -gt 12 ] && echo …)\""
	done
	local out
	out="$(sign "$who ($key) $fn" gnokey maketx call -pkgpath "$pkg" -func "$fn" "${args[@]}" "${TXFLAGS[@]}" "$key")"
	record "$who" call "${pkg##*/r/}.$fn($shown)" "$want" "$out"
}

run_script() { # signer-name key label expected file
	local who=$1 key=$2 label=$3 want=$4 file=$5 out
	out="$(sign "$who ($key) $label" gnokey maketx run "${TXFLAGS[@]}" "$key" "$file")"
	record "$who" run "$label" "$want" "$out"
}

query() { # label expected data
	local label=$1 want=$2 data=$3 out val check
	out="$(rquery vm/qeval -data "$data")"
	val="$(printf '%s\n' "$out" | sed -n -E 's/^data: (.*)$/\1/p' | head -1)"
	if [[ "$val" == *"$want"* ]]; then check="pass"; else check="**FAIL**"; FAILS=$((FAILS + 1)); fi
	STEP=$((STEP + 1))
	printf '| %s | (query) | qeval | `%s` | `%s` | `%s` | %s | - | - | - | - |\n' "$STEP" "$label" "$val" "$want" "$check" >>"$REPORT"
	echo "[$STEP] query $label -> $val ($check)"
}

render_check() { # route expected-substring
	local route=$1 want=$2 out check
	out="$(rquery vm/qrender -data "$BUREAU_PKG:$route")"
	if [[ "$out" == *"$want"* ]]; then check="pass"; else check="**FAIL**"; FAILS=$((FAILS + 1)); fi
	STEP=$((STEP + 1))
	printf '| %s | (query) | qrender | `:%s` | contains | `%s` | %s | - | - | - | - |\n' "$STEP" "$route" "$want" "$check" >>"$REPORT"
	echo "[$STEP] render :$route contains '$want' ($check)"
}

B=$BUREAU_PKG
C=$CLUB_PKG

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

{
	echo
	for n in "${NOTES[@]}"; do
		echo "Note: $n"
		echo
	done
	if [ "$FAILS" -eq 0 ]; then
		echo "**Result: all $STEP checks passed.**"
	else
		echo "**Result: $FAILS of $STEP checks FAILED.**"
	fi
} >>"$REPORT"
echo
echo "report: $REPORT"
[ "$FAILS" -eq 0 ] || { echo "FAILED: $FAILS checks"; exit 1; }
echo "all $STEP checks passed"
