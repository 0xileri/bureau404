#!/usr/bin/env bash
# Runs a read-only script against gno.land mainnet (chain ID gnoland-1)
# instead of Onyx. Like the scripts it runs, it never signs anything.
#
#   scripts/mainnet.sh onyx.sh page v2
#   scripts/mainnet.sh onyx.sh source v2
#   scripts/mainnet.sh check-dec14.sh
#   scripts/mainnet.sh players.sh
#
# The same v2 packages run on both chains, at the same paths.
set -euo pipefail

case "${1:-}" in
onyx.sh | check-dec14.sh | players.sh) ;;
*)
	echo "usage: $0 onyx.sh|check-dec14.sh|players.sh [arguments]" >&2
	exit 2
	;;
esac

export REMOTE="https://rpc.gno.land" WEB="https://gno.land"
script="$1"
shift
exec bash "$(dirname "${BASH_SOURCE[0]}")/$script" "$@"
