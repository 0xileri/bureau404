#!/usr/bin/env bash
# Three-wallet end-to-end scenario against a running chain, for Bureau v2
# and Grass Club v2 (default) or v1. The steps are in smoke-v2.sh and
# smoke-v1.sh.
#
# Signs real transactions with three keys (Alice, Bob, Charlie), checks every
# result token, and writes a Markdown report with gas used, storage delta,
# block height and transaction hash for each step.
#
# Required environment:
#   REMOTE     RPC endpoint, e.g. 127.0.0.1:26657 or https://rpc.onyx.testnets.gno.land:443
#   CHAINID    chain ID, e.g. dev or onyx-1
#   ALICE BOB CHARLIE   gnokey key names (three distinct, funded keys)
# Optional:
#   VERSION        2 (default): bureau404/v2 and grassclub/v2, about 27
#                  signatures on a chain that restricts MsgRun; 1: the v1 pair
#   KEYHOME        gnokey home directory (default: gnokey's default)
#   LOCAL_PASSWORD password piped to gnokey; only for throwaway local keys.
#                  If unset, each signature asks for the key's password,
#                  naming the key, and asks again (up to 3 times) after a
#                  wrong password, which sends nothing.
#   GAS_WANTED     per-transaction gas limit (default 50000000, see tx-lib.sh)
#   GAS_FEE        per-transaction fee (default 50000ugnot, i.e. 1ugnot/1000 gas)
#   WITH_PROXY=1   also run the hostile-proxy checks (needs gno/e2eproxy deployed)
#   WITH_RUN       auto (default): run the MsgRun steps only if the chain's
#                  run_submitters param allows all three signers; 0 or 1 to force
#   REPORT         output file (default evidence/smoke-v2-<chainid>-<utc>.md,
#                  or evidence/smoke-<chainid>-<utc>.md for v1)
#
# Expects Alice, Bob and Charlie to have no prior records in the Bureau under
# test on this chain (v1 and v2 keep separate records): for v2, run it before
# scripts/seed-pool.sh, which gives the seeders files. Other players' Witness
# Pool offers do not matter.
# If a run on a shared chain stops short (a signature never sent), the same
# keys cannot run it again (scripts/smoke-finish.sh finished the v1 run of
# 2026-12-04). Helpers live in scripts/smoke-lib.sh and scripts/tx-lib.sh.
set -uo pipefail
. "$(dirname "$0")/env.sh"
. "$(dirname "$0")/smoke-lib.sh"
if [ "$VERSION" = "2" ]; then
	REPORT="${REPORT:-$EVIDENCE_DIR/smoke-v2-$CHAINID-$STAMP.md}"
else
	REPORT="${REPORT:-$EVIDENCE_DIR/smoke-$CHAINID-$STAMP.md}"
fi

# MsgRun is open to everyone when the run_submitters param is empty; once it
# lists an address, only listed signers may send MsgRun (Onyx lists one, as
# of 2026-11-26). WITH_RUN=0 skips the MsgRun steps, WITH_RUN=1 forces them.
# An unreadable param must not be taken for an empty (open) list.
if ! RS_OUT="$(rquery params/vm:p:run_submitters)"; then
	echo "error: cannot read params/vm:p:run_submitters from $REMOTE:" >&2
	printf '%s\n' "$RS_OUT" | head -5 >&2
	exit 1
fi
RUN_SUBMITTERS="$(printf '%s\n' "$RS_OUT" | sed -n -E 's/^data: (.*)$/\1/p' | head -1)"
run_open_to() {
	case "$RUN_SUBMITTERS" in "" | null | "[]" | '""') return 0 ;; esac
	[[ "$RUN_SUBMITTERS" == *"$1"* ]]
}
WITH_RUN="${WITH_RUN:-auto}"
if [ "$WITH_RUN" = "auto" ]; then
	if run_open_to "$A_ADDR" && run_open_to "$B_ADDR" && run_open_to "$C_ADDR"; then WITH_RUN=1; else WITH_RUN=0; fi
fi


. "$(dirname "$0")/smoke-v$VERSION.sh"
report_footer
