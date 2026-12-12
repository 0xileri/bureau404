#!/usr/bin/env bash
# Lists who has played Bureau 404 v2, read from the chain. Read-only: it uses
# the public RPC through onyx.sh and never signs.
#
#   scripts/players.sh
#   scripts/players.sh | tee "evidence/players-$(date -u +%F).txt"
#
# Every application, appeal and reopening leaves a numbered notice in the
# on-chain archive, so the archive names every address that has applied. The
# script reads every archive page, then compares its own counts with the
# counters the contract keeps. It fails if they differ.
#
# evidence/own-wallets.txt lists our own wallets, one address per line. Until
# it lists at least one, the script does not claim any outside player.
. "$(dirname "${BASH_SOURCE[0]}")/onyx.sh"

OWN_FILE="${OWN_FILE:-$EVIDENCE_DIR/own-wallets.txt}"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

sed -E 's/#.*//' "$OWN_FILE" 2>/dev/null | tr -s ' \t\r' '\n' | { grep -E '^g1[0-9a-z]+$' || true; } | sort -u >"$WORK/own"

onyx_status
onyx_page v2 "" >"$WORK/home"
onyx_eval v2 'Stats()' | tr -d '()' | awk '{ print $1 }' >"$WORK/stats"
onyx_eval v2 'PoolStats()' | tr -d '()' | awk '{ print $1 }' >"$WORK/poolstats"
CITIZENS="$(sed -n 2p "$WORK/stats")"
NOTICES="$(sed -n 3p "$WORK/stats")"

# One line per notice: "<notice> <permit> <address> <action> <result>".
page=1
pages=1
while [ "$page" -le "$pages" ]; do
	onyx_page v2 "archive/$page" >"$WORK/page"
	pages="$(sed -n -E 's/.*Page [0-9]+ of ([0-9]+)\..*/\1/p' "$WORK/page" | head -1)"
	awk -F'|' '/^\| \[#/ {
		match($2, /#[0-9]+/); id = substr($2, RSTART + 1, RLENGTH - 1) + 0
		match($4, /citizen\/g1[0-9a-z]+/); who = substr($4, RSTART + 8, RLENGTH - 8)
		gsub(/ /, "", $3); gsub(/ /, "", $5)
		print id, $3, who, $5, ($6 ~ /APPROVED/ ? "APPROVED" : "OTHER")
	}' "$WORK/page" >>"$WORK/rows"
	page=$((page + 1))
done
sort -n -u "$WORK/rows" >"$WORK/notices"

# One line per open or scheduled permit: "<id> <applicants> <rejections>
# <issued> <pool>", from the table on the home page.
awk -F'|' '/:permit\// && NF >= 9 {
	match($3, /:permit\/[a-z]+/); print substr($3, RSTART + 8, RLENGTH - 8), $4 + 0, $5 + 0, $6 + 0, $7 + 0
}' "$WORK/home" >"$WORK/permits"

echo "Bureau 404 v2: who has played"
echo
echo "Command:  scripts/players.sh"
echo "Run at:   $(date -u '+%Y-%m-%d %H:%M UTC')"
# The block time matters: a public node can be hours behind the chain.
echo "Chain:    $CHAIN, block $HEIGHT of ${TIME:0:10} ${TIME:11:5} UTC"
echo "Realm:    $BUREAU2_PKG"
echo "Source:   $REMOTE (archive pages 1 to $pages, home page, Stats, PoolStats)"
echo
echo "PLAYERS (addresses that have applied, oldest first)"
echo

awk -v ownfile="$WORK/own" '
	BEGIN { while ((getline a < ownfile) > 0) { own[a] = 1; haveown = 1 } }
	{
		who = $3
		if (!(who in seen)) { seen[who] = 1; order[++n] = who }
		if ($4 == "APPLY") files[who] = files[who] (files[who] == "" ? "" : ",") $2
		if ($5 == "APPROVED") { solved[who] = solved[who] (solved[who] == "" ? "" : ",") $2; nsolved[who]++ }
	}
	END {
		printf "%-3s %-42s %-8s %-28s %s\n", "#", "address", "owner", "applied for", "loopholes solved"
		for (i = 1; i <= n; i++) {
			w = order[i]
			if (w in own) { tag = "own"; mine++ } else tag = haveown ? "outside" : "?"
			if (nsolved[w]) { winners++; if (tag == "outside") outwin++ }
			printf "%-3d %-42s %-8s %-28s %s\n", i, w, tag, files[w], (solved[w] == "" ? "none yet" : solved[w])
		}
		print ""
		print "Total players:    " n
		if (haveown) {
			print "Our own wallets:  " mine + 0
			print "Outside players:  " n - mine " (" outwin + 0 " solved at least one loophole)"
		} else {
			print "Our own wallets:  not listed yet (evidence/own-wallets.txt is empty)"
			print "Outside players:  unknown until that file is filled in"
		}
		print "Solved something: " winners + 0
	}' "$WORK/notices"

echo
echo "PERMITS"
echo
awk '
	BEGIN { printf "%-14s %10s %10s %14s %12s\n", "type", "applicants", "rejections", "permits issued", "pool offers" }
	{ printf "%-14s %10d %10d %14d %12d\n", $1, $2, $3, $4, $5; a += $2; r += $3; i += $4; p += $5 }
	END { printf "%-14s %10d %10d %14d %12d\n", "total", a, r, i, p }' "$WORK/permits"
echo
echo "Witness Pool: $(sed -n 1p "$WORK/poolstats") open offers, $(sed -n 2p "$WORK/poolstats") used by approvals so far."

# The archive must agree with the contract's own counters.
echo
FAIL=0
check() { # label, counted here, counted by the contract
	if [ "$2" = "$3" ]; then echo "check ok:   $1 ($2)"; else echo "check FAIL: $1 (archive $2, contract $3)"; FAIL=1; fi
}
check "notices read" "$(wc -l <"$WORK/notices" | tr -d ' ')" "$NOTICES"
check "addresses" "$(awk '{ print $3 }' "$WORK/notices" | sort -u | wc -l | tr -d ' ')" "$CITIZENS"
while read -r id _ _ issued _; do
	check "$id permits issued" "$(awk -v p="$id" '$2 == p && $5 == "APPROVED"' "$WORK/notices" | wc -l | tr -d ' ')" "$issued"
done <"$WORK/permits"
[ "$FAIL" = 0 ] || { echo "The archive changed while it was being read, or a page was incomplete. Run it again." >&2; exit 1; }
