# shellcheck shell=bash
# Generic helpers for scripts that sign and check Bureau 404 transactions:
# smoke-lib.sh (smoke-test.sh, smoke-finish.sh), seed-pool.sh and
# timed-run.sh. Source after env.sh, with REMOTE and CHAINID set, and B (the
# Bureau package) set before calling render_check, render_absent or solve.
#
# Optional: KEYHOME (gnokey home), LOCAL_PASSWORD (throwaway local keys
# only), GAS_WANTED, GAS_FEE.

require_tool gnokey

: "${REMOTE:?set REMOTE}" "${CHAINID:?set CHAINID}"
# About 2x the most gas any player action used in the local rehearsals
# (25,294,149: Appeal with witness POOL, every launch pool full at 50 offers;
# evidence/gas-results.md), at the floor price of 1ugnot per 1,000 gas.
GAS_WANTED="${GAS_WANTED:-50000000}"
GAS_FEE="${GAS_FEE:-50000ugnot}"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

HOMEFLAG=()
[ -n "${KEYHOME:-}" ] && HOMEFLAG=(-home "$KEYHOME")
TXFLAGS=(-gas-fee "$GAS_FEE" -gas-wanted "$GAS_WANTED" -broadcast -chainid "$CHAINID" -remote "$REMOTE" "${HOMEFLAG[@]}")
[ -n "${LOCAL_PASSWORD:-}" ] && TXFLAGS+=(-insecure-password-stdin)

addr_of() {
	gnokey list "${HOMEFLAG[@]}" | grep -E "^[0-9]+\. $1 " | sed -E 's/.*addr: (g1[0-9a-z]+).*/\1/'
}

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

# On a chain with the "inert" code submission policy an uploaded package
# stays parked until an approver enables it, and every call to it fails
# until then.
pkg_status() {
	rquery vm/qpkgmeta_json -data "$1" | sed -n -E 's/^data: .*"status":"([a-z]+)".*/\1/p' | head -1
}
require_live() { # package paths...
	local p s
	for p in "$@"; do
		s="$(pkg_status "$p")"
		if [ "$s" != "live" ]; then
			echo "error: $p is ${s:-unreadable} on $CHAINID, not live. Wait until scripts/deploy-testnet.sh reports it live." >&2
			exit 1
		fi
	done
}

FAILS=0
STEP=0
NOTES=()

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

# matches result expected: expected is a prefix, or several prefixes joined
# by "|" (result tokens never contain "|").
matches() {
	local alt
	IFS='|' read -ra _alts <<<"$2"
	for alt in "${_alts[@]}"; do
		[[ "$1" == "$alt"* ]] && return 0
	done
	return 1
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
	if matches "$result" "$want"; then check="pass"; else check="**FAIL**"; FAILS=$((FAILS + 1)); fi
	printf '| %s | %s | %s | `%s` | `%s` | `%s…` | %s | %s | %s | %s | `%s` |\n' \
		"$STEP" "$who" "$msg" "$call" "$result" "${want//|/… or }" "$check" "${gas:--}" "${storage:-0 bytes}" "${height:--}" "${hash:--}" >>"$REPORT"
	echo "[$STEP] $who $call -> $result ($check, gas ${gas:--})"
	LAST_RESULT="$result"
	LAST_GAS="$gas"
	LAST_STORAGE="${storage%% *}"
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
	record "$who" call "${pkg##*/[rp]/}.$fn($shown)" "$want" "$out"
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

render_check() { # route expected-substring [package, default $B]
	local route=$1 want=$2 pkg=${3:-$B} out check shown
	out="$(rquery vm/qrender -data "$pkg:$route")"
	if [[ "$out" == *"$want"* ]]; then check="pass"; else check="**FAIL**"; FAILS=$((FAILS + 1)); fi
	STEP=$((STEP + 1))
	shown="$want"
	shown="${shown//|/\\|}"
	printf '| %s | (query) | qrender | `%s:%s` | contains | `%s` | %s | - | - | - | - |\n' "$STEP" "${pkg##*/}" "$route" "$shown" "$check" >>"$REPORT"
	echo "[$STEP] render ${pkg##*/}:$route contains '$want' ($check)"
}

table_header() {
	echo "| # | Signer | Message | Call | Result | Expected | Check | Gas used | Storage delta | Height | Tx hash |"
	echo "|---:|---|---|---|---|---|---|---:|---:|---:|---|"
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

# render_absent route text: passes if the page does NOT contain text. Used to
# prove that gazette-only answers stay off the lawbook pages.
render_absent() { # route text [package, default $B]
	local route=$1 text=$2 pkg=${3:-$B} out check
	out="$(rquery vm/qrender -data "$pkg:$route")"
	if [ -n "$out" ] && [[ "$out" != *"$text"* ]]; then check="pass"; else check="**FAIL**"; FAILS=$((FAILS + 1)); fi
	STEP=$((STEP + 1))
	printf '| %s | (query) | qrender | `%s:%s` | absent | `%s` | %s | - | - | - | - |\n' "$STEP" "${pkg##*/}" "$route" "$text" "$check" >>"$REPORT"
	echo "[$STEP] render ${pkg##*/}:$route lacks '$text' ($check)"
}

# qval data: prints the value of a qeval, e.g. 7 for "(7 int)" or G-4719-8203
# for '("G-4719-8203" string)'.
qval() {
	rquery vm/qeval -data "$1" | sed -n -E 's/^data: \("?([^"]*)"? [a-z0-9]+\)$/\1/p' | head -1
}

# The Bureau v2 solver, worked out the way a player would: the Case
# Reference comes from the Bureau (it is printed on every notice), the
# schedules from schedules.gno as deployed at $B (the Source tab), or from
# SCHEDULES_FILE. Nothing here asks the Bureau for an answer.
SCHED_SRC=""
load_schedules() {
	[ -n "$SCHED_SRC" ] && return 0
	if [ -n "${SCHEDULES_FILE:-}" ]; then
		SCHED_SRC="$(cat "$SCHEDULES_FILE")"
	else
		local out
		out="$(rquery vm/qfile -data "$B/schedules.gno")" || {
			echo "error: cannot read $B/schedules.gno from $REMOTE" >&2
			return 1
		}
		SCHED_SRC="$(printf '%s\n' "$out" | sed -n '/^data: /,$p' | sed '1s/^data: //')"
	fi
}

# schedule NAME ROW: prints entry ROW (0 to 9) of Schedule NAME.
schedule() {
	load_schedules || return 1
	printf '%s\n' "$SCHED_SRC" | awk -v name="schedule$1" -v row="$2" '
		$0 ~ "^var " name " = " { inside = 1; n = 0; next }
		inside && /^}/ { exit }
		inside && match($0, /"[^"]*"/) { if (n == row) { print substr($0, RSTART + 1, RLENGTH - 2); exit } n++ }
	'
}

# solve permit address: sets CASE (the Case Reference), D (its eight digits,
# D[0] being the "first digit" of Definition D-3), FORM and DECL (the
# answers), and the near misses a careless player would file: PRINTED_DECL
# (opinion: Definition D-2 as printed, before Erratum O-1) and
# SUPERSEDED_FORM (grass in winter: G-02's Schedule A, overruled by G-06).
# The grass season is read from this machine's UTC clock, which agrees with
# the block clock except within seconds of a month boundary.
solve() {
	local permit=$1 who=$2 digits month
	CASE="$(qval "$B.GetCaseRef(\"$who\",\"$permit\")")"
	digits="$(printf '%s' "$CASE" | tr -cd '0-9')"
	if [ "${#digits}" -ne 8 ]; then
		echo "error: no Case Reference for $who on $permit (got '$CASE'); apply first" >&2
		return 1
	fi
	D=()
	for i in 0 1 2 3 4 5 6 7; do D+=("${digits:$i:1}"); done
	PRINTED_DECL="" SUPERSEDED_FORM=""
	case $permit in
	grass)
		month="$(date -u +%m)"
		if [ "$month" = "12" ] || [ "$month" = "01" ] || [ "$month" = "02" ]; then
			FORM="$(schedule B "${D[0]}")"            # G-06 prevails over G-02 (§4)
			SUPERSEDED_FORM="$(schedule A "${D[0]}")" # G-02 alone
		else
			FORM="$(schedule A "${D[0]}")" # G-02
		fi
		DECL="$(schedule L "${D[1]}")" # G-03
		;;
	opinion)
		FORM="$(schedule C "${D[2]}")"         # O-02, Definition D-1: third digit
		DECL="$(schedule T "${D[4]}")"         # O-03, Definition D-2 with Erratum O-1: fifth digit
		PRINTED_DECL="$(schedule T "${D[3]}")" # D-2 as printed: fourth digit
		;;
	*)
		echo "error: the scripts solve grass and opinion only, not '$permit'" >&2
		return 1
		;;
	esac
	if [ -z "$FORM" ] || [ -z "$DECL" ]; then
		echo "error: cannot read the schedules for '$permit' from schedules.gno" >&2
		return 1
	fi
}
