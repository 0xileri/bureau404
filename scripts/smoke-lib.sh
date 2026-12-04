# shellcheck shell=bash
# Shared by smoke-test.sh and smoke-finish.sh. Source after env.sh, with
# REMOTE, CHAINID, ALICE, BOB and CHARLIE set (optional settings are listed in
# smoke-test.sh). Resolves the three signers, refuses to go on unless both
# packages are live, and defines the report helpers and the final read-only
# checks. Callers set REPORT, then call report_header, their steps,
# final_checks and report_footer.

require_tool gnokey

: "${REMOTE:?set REMOTE}" "${CHAINID:?set CHAINID}"
: "${ALICE:?set ALICE}" "${BOB:?set BOB}" "${CHARLIE:?set CHARLIE}"
GAS_WANTED="${GAS_WANTED:-20000000}"
GAS_FEE="${GAS_FEE:-20000ugnot}"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
B=$BUREAU_PKG
C=$CLUB_PKG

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

FAILS=0
STEP=0
NOTES=()

report_header() { # title, then optional intro paragraph
	mkdir -p "$(dirname "$REPORT")"
	{
		echo "# $1"
		echo
		[ -n "${2:-}" ] && { echo "$2"; echo; }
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
}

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
	local who=$1 msg=$2 call=$3 want=$4 out=$5 result check gas storage height hash why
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
		if printf '%s\n' "$out" | grep -q 'invalid account password'; then
			result="NOT SENT: wrong password, 3 attempts"
		else
			# gnokey puts the cause on the line after "--= Error =--". A
			# client-side error (a timeout, say) does not prove the
			# transaction was dropped: check the signer's account sequence.
			why="$(printf '%s\n' "$out" | sed -n -E 's/^[[:space:]]*Data:[[:space:]]*//p' | head -1)"
			[ -n "$why" ] || why="$(printf '%s\n' "$out" | grep -m1 -E 'Error|error|panic')"
			result="TX FAILED: $(printf '%s' "$why" | tr '|`' '/'"'" | cut -c1-120)"
		fi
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

# Public, read-only verification agrees with the register. Needs CRED
# (Alice's grass credential) and CRED_B (Bob's).
final_checks() {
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

report_footer() {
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
}
