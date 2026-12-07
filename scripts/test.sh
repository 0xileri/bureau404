#!/usr/bin/env bash
# Format check, lint and unit tests for every Gno package.
# Usage: scripts/test.sh            (prints results)
#        scripts/test.sh --record   (also writes evidence/test-run.log)
set -euo pipefail
. "$(dirname "$0")/env.sh"
require_tool gno

run() {
	cd "$GNO_DIR"
	echo "# gno version: $(gno version)"
	echo "# gno pin: $GNO_PIN_TAG ($GNO_PIN_COMMIT)"
	echo "# date: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
	echo
	echo "## gno fmt -diff ./..."
	gno fmt -diff ./...
	echo "ok"
	echo
	echo "## gno lint ./..."
	gno lint ./...
	echo "ok"
	echo
	echo "## gno test -v ./..."
	local log status=0
	log="$(mktemp)"
	gno test -v ./... 2>&1 | tee "$log" || status=$?
	echo
	echo "$(grep -c '^--- PASS' "$log" || true) passed, $(grep -c '^--- FAIL' "$log" || true) failed"
	rm -f "$log"
	return "$status"
}

if [ "${1:-}" = "--record" ]; then
	mkdir -p "$EVIDENCE_DIR"
	run 2>&1 | tee "$EVIDENCE_DIR/test-run.log"
	exit "${PIPESTATUS[0]}"
fi
run
