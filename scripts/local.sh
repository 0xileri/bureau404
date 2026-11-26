#!/usr/bin/env bash
# Starts a local gnodev chain with the Bureau and the Grass Club, and serves
# gnoweb at http://127.0.0.1:8888. Ctrl+C to stop. State is in memory.
#
#   scripts/local.sh            Bureau + Grass Club
#   SEED=1 scripts/local.sh     also runs the smoke scenario once, so the
#                               pages have records to show
#
# Keys in the local keybase ($LOCAL_KEYHOME, default ~/.bureau404/local-keys)
# are premined by gnodev. Create alice/bob/charlie there by running
# scripts/local-e2e.sh once.
set -euo pipefail
. "$(dirname "$0")/env.sh"
require_tool gnodev

LOCAL_KEYHOME="${LOCAL_KEYHOME:-$HOME/.bureau404/local-keys}"
mkdir -p "$LOCAL_KEYHOME"
PKGS=(./bureau ./grassclub)
[ "${SEED:-0}" = "1" ] && PKGS+=(./e2eproxy)

if [ "${SEED:-0}" = "1" ]; then
	(
		for _ in $(seq 1 180); do
			curl -s -o /dev/null "http://127.0.0.1:8888/" && break
			sleep 1
		done
		REMOTE=127.0.0.1:26657 CHAINID=dev KEYHOME="$LOCAL_KEYHOME" LOCAL_PASSWORD=local-dev-only \
			ALICE=alice BOB=bob CHARLIE=charlie WITH_PROXY=1 REPORT="$(mktemp)" \
			"$(dirname "$0")/smoke-test.sh" >/dev/null 2>&1 && echo "seeded local chain with the smoke scenario"
	) &
fi

exec gnodev local -home "$LOCAL_KEYHOME" -C "$GNO_DIR" "${PKGS[@]}"
