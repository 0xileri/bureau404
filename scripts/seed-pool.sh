#!/usr/bin/env bash
# Seeds the Bureau v2 witness pool from test wallets, so a new player can
# appeal with the witness POOL right away. For each seeder and permit: Apply
# (expected REJECTED, or ALREADY_APPLIED for a seeder who already applied),
# then OfferPublicWitness (OFFERED, or OFFERED:ALREADY_OPEN). Two signatures
# per seeder and permit. Run it after smoke-test.sh, which needs empty pools.
#
# Required environment:
#   REMOTE CHAINID   as for smoke-test.sh
#   SEEDERS          gnokey key names, space separated (funded test keys)
# Optional:
#   PERMITS          default "grass late"
#   KEYHOME LOCAL_PASSWORD GAS_WANTED GAS_FEE   as for smoke-test.sh
#   REPORT           default evidence/seed-<chainid>-<utc>.md
set -uo pipefail
. "$(dirname "$0")/env.sh"
. "$(dirname "$0")/tx-lib.sh"
: "${SEEDERS:?set SEEDERS to one or more gnokey key names}"
PERMITS="${PERMITS:-grass late}"
B=$BUREAU2_PKG
REPORT="${REPORT:-$EVIDENCE_DIR/seed-$CHAINID-$STAMP.md}"
require_live "$B"

mkdir -p "$(dirname "$REPORT")"
{
	echo "# Bureau 404 v2 witness pool seeding"
	echo
	echo "- Date (UTC): $STAMP"
	echo "- Chain ID: \`$CHAINID\`"
	echo "- Bureau: \`$B\`"
	echo
	table_header
} >"$REPORT"

for key in $SEEDERS; do
	addr="$(addr_of "$key")"
	[ -n "$addr" ] || { echo "error: no key named $key" >&2; exit 1; }
	for p in $PERMITS; do
		call "$key" "$key" "$B" Apply "REJECTED:PRIOR_REJECTION_REQUIRED|ALREADY_APPLIED:REJECTED" "$p"
		call "$key" "$key" "$B" OfferPublicWitness "OFFERED permit=$p|OFFERED:ALREADY_OPEN permit=$p" "$p"
	done
done
for p in $PERMITS; do
	n="$(rquery vm/qeval -data "$B.GetPoolSize(\"$p\")" | sed -n -E 's/^data: \(([0-9]+) int\).*/\1/p')"
	NOTES+=("Pool for $p after seeding: ${n:-unreadable} open offers.")
done
report_footer
