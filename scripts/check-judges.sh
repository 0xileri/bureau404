#!/usr/bin/env bash
# Runs the commands printed in JUDGES.md and checks their output against the
# Expected column of the same row. Nothing here signs or sends a transaction.
#
#   scripts/check-judges.sh           rows that read Onyx (bash, curl and awk)
#   scripts/check-judges.sh --all     also the local rows (Gno toolchain)
#   scripts/check-judges.sh 4 V1-8    only these rows
#
# In a row, every `command` of the third column runs, and every `text` of the
# fourth column must appear in the output. A command that exits 3 is PENDING:
# a scheduled department that has not opened yet.
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/env.sh" # also puts gno on PATH
cd "$REPO_ROOT"

ALL=0
ONLY=" "
for arg in "$@"; do
	if [ "$arg" = "--all" ]; then ALL=1; else ONLY+="$arg "; fi
done
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

# Prints each `code span` of a table cell on its own line.
spans() { printf '%s\n' "$1" | { grep -oE '`[^`]+`' || true; } | tr -d '`'; }
squeeze() { tr -s ' \t\r\n' ' '; }

PASS=0 FAILED=0 PENDING=0 SKIPPED=0
echo "JUDGES.md, run at $(date -u '+%Y-%m-%d %H:%M UTC')"
echo
while IFS= read -r row; do
	id="$(printf '%s' "$row" | awk -F' [|] ' '{ sub(/^[|] /, "", $1); print $1 }')"
	claim="$(printf '%s' "$row" | awk -F' [|] ' '{ print $2 }')"
	commands="$(spans "$(printf '%s' "$row" | awk -F' [|] ' '{ print $3 }')")"
	expected="$(spans "$(printf '%s' "$row" | awk -F' [|] ' '{ print $4 }')")"
	if [ "$ONLY" != " " ]; then
		[[ "$ONLY" == *" $id "* ]] || continue
	elif [ "$ALL" = 0 ] && printf '%s\n' "$commands" | grep -qE '^(cd gno|scripts/(test|local-e2e|rehearse-onyx)\.sh)'; then
		SKIPPED=$((SKIPPED + 1))
		continue
	fi
	: >"$WORK/out"
	status=0
	while IFS= read -r cmd; do
		case $cmd in
		"scripts/"* | "cd gno && gno test "* | "grep "*) ;;
		*)
			echo "refusing to run '$cmd'" >>"$WORK/out"
			status=1
			continue
			;;
		esac
		# Several rows share a slow command, so each one runs once.
		key="$WORK/$(printf '%s' "$cmd" | cksum | tr ' ' '-')"
		if [ ! -f "$key" ]; then
			bash -c "$cmd" >"$key" 2>&1 </dev/null && echo 0 >"$key.status" || echo $? >"$key.status"
		fi
		cat "$key" >>"$WORK/out"
		[ "$(cat "$key.status")" = 0 ] || status="$(cat "$key.status")"
	done <<<"$commands"
	output="$(squeeze <"$WORK/out")"
	missing=""
	while IFS= read -r want; do
		[ -n "$want" ] || continue
		[[ "$output" == *"$(printf '%s' "$want" | squeeze)"* ]] || missing+="${missing:+; }$want"
	done <<<"$expected"
	if [ "$status" = 3 ]; then
		result=PENDING PENDING=$((PENDING + 1))
	elif [ "$status" = 0 ] && [ -z "$missing" ] && [ -n "$commands" ] && [ -n "$expected" ]; then
		result=PASS PASS=$((PASS + 1))
	else
		result=FAIL FAILED=$((FAILED + 1))
	fi
	printf '%-8s %-6s %s\n' "$result" "$id" "$claim"
	if [ "$result" = FAIL ]; then
		echo "         exit $status; missing from the output: ${missing:-nothing}"
		tail -n 15 "$WORK/out" | sed 's/^/         > /'
	fi
done < <(grep -E '^\| (V1-|L-|M-)?[0-9]+ \| ' JUDGES.md)

echo
echo "$PASS PASS, $FAILED FAIL, $PENDING PENDING$([ "$SKIPPED" = 0 ] || echo ", $SKIPPED local rows skipped (add --all)")"
[ "$FAILED" = 0 ]
