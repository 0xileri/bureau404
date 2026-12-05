# shellcheck shell=bash
# Generic helpers for scripts that sign and check Bureau 404 transactions:
# smoke-lib.sh (smoke-test.sh, smoke-finish.sh), seed-pool.sh and
# judge-run.sh. Source after env.sh, with REMOTE and CHAINID set, and B (the
# Bureau package) set before calling render_check.
#
# Optional: KEYHOME (gnokey home), LOCAL_PASSWORD (throwaway local keys
# only), GAS_WANTED, GAS_FEE.

require_tool gnokey

: "${REMOTE:?set REMOTE}" "${CHAINID:?set CHAINID}"
GAS_WANTED="${GAS_WANTED:-20000000}"
GAS_FEE="${GAS_FEE:-20000ugnot}"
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

# The Clerk's Reckoning (Bureau v2), worked out the way a player would: read
# the schedules and the salt from rules.gno as deployed at $B (or from
# RULES_FILE), hash locally, look up the entries. Nothing here asks the
# Bureau for an answer; callers compare DOCKET with GetDocket.
RULES_SRC=""
load_rules() {
	[ -n "$RULES_SRC" ] && return 0
	if [ -n "${RULES_FILE:-}" ]; then
		RULES_SRC="$(cat "$RULES_FILE")"
	else
		local out
		out="$(rquery vm/qfile -data "$B/rules.gno")" || {
			echo "error: cannot read $B/rules.gno from $REMOTE" >&2
			return 1
		}
		RULES_SRC="$(printf '%s\n' "$out" | sed -n '/^data: /,$p' | sed '1s/^data: //')"
	fi
}

# reckon permit address: sets DOCKET, FORM, DECL (the answers), DECL_L03 (the
# declaration law X-03 alone would give, before law L-06), WRONG_FORM and
# WRONG_DECL (entries that are not the answer).
reckon() {
	local permit=$1 who=$2 salt hex d b sh=0 kind val
	local -a sa=() sb=()
	load_rules || return 1
	salt="$(printf '%s\n' "$RULES_SRC" | sed -n -E 's/^const reckoningSalt = "([^"]+)".*/\1/p' | head -1)"
	while read -r kind val; do
		case $kind in
		A) sa+=("$val") ;;
		B) sb+=("$val") ;;
		S) sh=$val ;;
		esac
	done < <(printf '%s\n' "$RULES_SRC" | awk -v id="$permit" '
		$0 ~ "^[ \t]*ID:[ \t]+\"" id "\"," { inp = 1; next }
		!inp { next }
		/^[ \t]*Laws:/ { exit }
		/^[ \t]*ScheduleA:/ { sec = "A"; next }
		/^[ \t]*ScheduleB:/ { sec = "B"; next }
		sec != "" && /^[ \t]*},/ { sec = ""; next }
		sec != "" {
			s = $0
			while (match(s, /"[^"]*"/)) { print sec, substr(s, RSTART + 1, RLENGTH - 2); s = substr(s, RSTART + RLENGTH) }
			next
		}
		/^[ \t]*LaterDeclarationShift:[ \t]*[0-9]+/ { match($0, /[0-9]+/); print "S", substr($0, RSTART, RLENGTH) }
	')
	if [ -z "$salt" ] || [ "${#sa[@]}" -ne 8 ] || [ "${#sb[@]}" -ne 8 ]; then
		echo "error: cannot read the salt and Schedules A and B for '$permit' from rules.gno" >&2
		return 1
	fi
	hex="$(printf '%s' "$salt/$permit/$who" | sha256sum | cut -c1-4)"
	d=$((16#$hex % 10000))
	b=$(((d / 8) % 8))
	DOCKET=$d
	FORM=${sa[d % 8]}
	DECL=${sb[(b + sh) % 8]}
	DECL_L03=${sb[b]}
	WRONG_FORM=${sa[(d + 1) % 8]}
	WRONG_DECL=${sb[(b + sh + 1) % 8]}
}
