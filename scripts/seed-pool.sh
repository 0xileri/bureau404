#!/usr/bin/env bash
# Seeds the Bureau v2 Witness Pool from test wallets, so a new player can
# appeal with the witness POOL right away (DESIGN_V2 section 4.4). For each
# seeder and permit: Apply (a first rejection, or ALREADY_APPLIED /
# ALREADY_ISSUED for a seeder who already holds a file), then
# OfferPoolWitness(permit, COUNT). Two signatures per seeder and permit: with
# three seeders and the four permits open at launch, 24 signatures and 15
# offers per pool.
#
# Run it after smoke-test.sh, which needs keys without files.
#
# Required environment:
#   REMOTE CHAINID   as for smoke-test.sh
#   SEEDERS          gnokey key names, space separated (funded test keys),
#                    e.g. "alice bob charlie"
# Optional:
#   PERMITS          default "grass opinion busy forms" (the permits open at
#                    launch; procrastinate and exit open later)
#   COUNT            offers per seeder and permit, 1 to 5 (default 5)
#   KEYHOME LOCAL_PASSWORD GAS_WANTED GAS_FEE   as for smoke-test.sh
#   REPORT           default evidence/seed-<chainid>-<utc>.md
set -uo pipefail
. "$(dirname "$0")/env.sh"
. "$(dirname "$0")/tx-lib.sh"
: "${SEEDERS:?set SEEDERS to one or more gnokey key names}"
PERMITS="${PERMITS:-grass opinion busy forms}"
COUNT="${COUNT:-5}"
if ! [[ "$COUNT" =~ ^[1-5]$ ]]; then
	echo "error: COUNT must be 1 to 5, not '$COUNT'" >&2
	exit 2
fi
B=$BUREAU2_PKG
REPORT="${REPORT:-$EVIDENCE_DIR/seed-$CHAINID-$STAMP.md}"
require_live "$B"

ADDRS=()
for key in $SEEDERS; do
	addr="$(addr_of "$key")"
	[ -n "$addr" ] || { echo "error: no key named $key" >&2; exit 1; }
	ADDRS+=("$key: \`$addr\`")
done

mkdir -p "$(dirname "$REPORT")"
{
	echo "# Bureau 404 v2 Witness Pool seeding"
	echo
	echo "- Date (UTC): $STAMP"
	echo "- Chain ID: \`$CHAINID\`"
	echo "- RPC: \`$REMOTE\`"
	echo "- Bureau: \`$B\`"
	echo "- Seeders: ${ADDRS[*]}"
	echo "- Offers per seeder and permit: $COUNT"
	echo "- Gas wanted / fee per tx: $GAS_WANTED / $GAS_FEE"
	echo
} >"$REPORT"
for p in $PERMITS; do
	NOTES+=("Pool for $p before seeding: $(qval "$B.PoolSize(\"$p\")") open offers.")
done
table_header >>"$REPORT"

for key in $SEEDERS; do
	for p in $PERMITS; do
		call "$key" "$key" "$B" Apply "REJECTED:PRIOR_REJECTION_REQUIRED|ALREADY_APPLIED:REJECTED|ALREADY_ISSUED:" "$p"
		call "$key" "$key" "$B" OfferPoolWitness "OFFERED permit=$p count=$COUNT" "$p" "$COUNT"
	done
done
for p in $PERMITS; do
	NOTES+=("Pool for $p after seeding: $(qval "$B.PoolSize(\"$p\")") open offers.")
done
report_footer
