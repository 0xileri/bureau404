#!/usr/bin/env bash
# Hosted demo of Bureau 404: a single-node gno.land dev chain (gnodev) with
# the Bureau and the Grass Club preloaded, gnoweb served on $PORT, and the
# smoke scenario replayed once so the pages have records to show.
#
# This is a demo, not the gno.land testnet: the chain is in memory, starts
# fresh on every boot, and its RPC is not exposed, so visitors can browse
# but not sign. The keys it creates are throwaway keys that exist only
# inside this container.
set -uo pipefail

APP_DIR="${APP_DIR:-/app}"
export GNOROOT="${GNOROOT:-/gno}"
PORT="${PORT:-8888}"
CHAIN_ID="${CHAIN_ID:-bureau404-demo}"
RPC_LISTEN="127.0.0.1:${RPC_PORT:-26657}"
KEYHOME="$(mktemp -d)"
PW="local-dev-only"

log() { echo "[demo] $*"; }

for k in alice bob charlie; do
	printf '%s\n%s\n' "$PW" "$PW" |
		gnokey add "$k" -home "$KEYHOME" -insecure-password-stdin -nobackup -quiet >/dev/null 2>&1 ||
		{ log "could not create key $k"; exit 1; }
done
log "created throwaway demo keys"

# Local mode lazy-loads the examples (the Bureau needs p/nt/bptree) instead
# of eager-loading all of them like staging mode. Interactive mode, file
# watching and the unsafe /reset and /reload endpoints are all off.
gnodev local \
	-root "$GNOROOT" \
	-home "$KEYHOME" \
	-chain-id "$CHAIN_ID" \
	-node-rpc-listener "$RPC_LISTEN" \
	-web-listener "0.0.0.0:$PORT" \
	-interactive=false \
	-no-watch \
	-unsafe-api=false \
	-C "$APP_DIR/gno" ./bureau ./grassclub &
DEVPID=$!
trap 'kill -TERM "$DEVPID" 2>/dev/null' TERM INT

for _ in $(seq 1 300); do
	curl -s -o /dev/null "http://127.0.0.1:$PORT/" && break
	kill -0 "$DEVPID" 2>/dev/null || { log "gnodev exited during startup"; exit 1; }
	sleep 1
done
log "gnoweb is up on port $PORT"

if [ "${SEED:-1}" = "1" ]; then
	# The demo loads the v1 pair above, so it replays the v1 scenario
	# (smoke-test.sh defaults to v2).
	(
		if VERSION=1 REMOTE="$RPC_LISTEN" CHAINID="$CHAIN_ID" KEYHOME="$KEYHOME" LOCAL_PASSWORD="$PW" \
			ALICE=alice BOB=bob CHARLIE=charlie REPORT="$KEYHOME/seed-report.md" \
			"$APP_DIR/scripts/smoke-test.sh" >"$KEYHOME/seed.log" 2>&1; then
			log "seeded the demo with the smoke scenario ($(tail -1 "$KEYHOME/seed.log"))"
		else
			log "seeding failed; last lines:"
			tail -20 "$KEYHOME/seed.log"
		fi
	) &
fi

wait "$DEVPID"
STATUS=$?
log "gnodev exited with status $STATUS"
exit "$STATUS"
