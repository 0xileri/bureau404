#!/usr/bin/env bash
# Reads Bureau 404 on Onyx. Read-only: it asks the public RPC and never signs,
# so it needs no key, wallet or Gno toolchain, only bash, curl and awk.
#
# Usage:
#   scripts/onyx.sh eval <package> '<expression>'   a free vm/qeval query
#   scripts/onyx.sh page <package> [route]          a page, as Markdown
#   scripts/onyx.sh tx <hex hash>...                what each transaction did
#   scripts/onyx.sh source <package>                compare gno/ with the chain
#   scripts/onyx.sh live <package>                  live, or exit 3 if not yet
#   scripts/onyx.sh status                          chain, height and time
#
# <package> is v2, club2, permitcheck, v1, club1 or a full package path.
# The same eval with gnokey:
#   gnokey query vm/qeval -remote https://rpc.onyx.testnets.gno.land:443 \
#     -data '<package path>.<expression>'
#
# Set REMOTE to read another node, and WEB for the gnoweb links it prints.
# scripts/mainnet.sh sets both for gno.land mainnet. players.sh and
# check-dec14.sh source this file for its functions.
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"

REMOTE="${REMOTE:-https://rpc.onyx.testnets.gno.land}"
WEB="${WEB:-https://onyx.testnets.gno.land}"

pkg_path() { # short name or full path
	case $1 in
	v2) echo "$BUREAU2_PKG" ;;
	club2) echo "$CLUB2_PKG" ;;
	permitcheck) echo "$PERMITCHECK_PKG" ;;
	v1) echo "$BUREAU_PKG" ;;
	club1) echo "$CLUB_PKG" ;;
	gno.land/*) echo "$1" ;;
	*)
		echo "error: unknown package '$1' (v2, club2, permitcheck, v1, club1 or a path)" >&2
		return 2
		;;
	esac
}

# Prints the first string value of a JSON key. The RPC answers one key per
# line, so no JSON parser is needed.
json_str() { # key, reads JSON on stdin
	awk -v k="\"$1\":" '{ i = index($0, k) } i && !done {
		v = substr($0, i + length(k)); sub(/^ *"/, "", v); if (v ~ /"/) { sub(/".*$/, "", v); print v; done = 1 } }'
}

# The public RPC now and then answers a query without data, so reads retry.
abci() { # query path, data
	local body out data try
	body="{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"abci_query\",\"params\":[\"$1\",\"$(printf '%s' "$2" | base64 | tr -d '\n')\",\"0\",false]}"
	for try in 1 2 3 4; do
		out="$(curl -sS --max-time 30 -H 'content-type: application/json' -d "$body" "$REMOTE" 2>&1)" || out=""
		data="$(printf '%s\n' "$out" | json_str Data)"
		if [ -n "$data" ]; then
			printf '%s' "$data" | base64 -d
			echo
			return 0
		fi
		[ "$try" -lt 4 ] && sleep 2
	done
	echo "error: no data for $1 $2 from $REMOTE" >&2
	return 1
}

# Says whether a package is live. Exit 3 means the chain answered that it has
# no such package (for example one still waiting for approval).
onyx_live() { # short name or path
	local pkg body out try
	pkg="$(pkg_path "$1")"
	body="{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"abci_query\",\"params\":[\"vm/qfile\",\"$(printf '%s' "$pkg" | base64 | tr -d '\n')\",\"0\",false]}"
	for try in 1 2 3 4; do
		out="$(curl -sS --max-time 30 -H 'content-type: application/json' -d "$body" "$REMOTE" 2>&1)" || out=""
		if [ -n "$(printf '%s\n' "$out" | json_str Data)" ]; then
			echo "live: $pkg"
			return 0
		fi
		if [[ "$out" == *InvalidPackageError* ]]; then
			echo "not live yet: $pkg"
			return 3
		fi
		[ "$try" -lt 4 ] && sleep 2
	done
	echo "error: no answer about $pkg from $REMOTE" >&2
	return 1
}

onyx_eval() { abci vm/qeval "$(pkg_path "$1").$2"; }
onyx_page() { abci vm/qrender "$(pkg_path "$1"):${2:-}"; }

# Compares every .gno file of a deployed package with this repository.
onyx_source() { # short name
	local pkg dir f n=0 bad=0 list
	case $1 in
	v2) dir=bureau2 ;;
	club2) dir=grassclub2 ;;
	permitcheck) dir=permitcheck ;;
	v1) dir=bureau ;;
	club1) dir=grassclub ;;
	*)
		echo "error: source takes v2, club2, permitcheck, v1 or club1" >&2
		return 2
		;;
	esac
	pkg="$(pkg_path "$1")"
	list="$(abci vm/qfile "$pkg" | grep '\.gno$')"
	for f in $list; do
		n=$((n + 1))
		if [ "$(abci vm/qfile "$pkg/$f")" != "$(cat "$GNO_DIR/$dir/$f" 2>/dev/null)" ]; then
			echo "DIFFERENT: $f"
			bad=$((bad + 1))
		fi
	done
	echo "$pkg: $n files on chain, $((n - bad)) identical to gno/$dir, $bad different"
	[ "$bad" = 0 ] && [ "$n" -gt 0 ]
}

# Sets CHAIN, HEIGHT and TIME of the latest block.
onyx_status() {
	local out try
	for try in 1 2 3 4; do
		out="$(curl -sS --max-time 30 "${REMOTE%/}/status" 2>&1)" || out=""
		CHAIN="$(printf '%s\n' "$out" | json_str network)"
		HEIGHT="$(printf '%s\n' "$out" | json_str latest_block_height)"
		TIME="$(printf '%s\n' "$out" | json_str latest_block_time)"
		[ -n "$HEIGHT" ] && return 0
		[ "$try" -lt 4 ] && sleep 2
	done
	echo "error: no status from $REMOTE" >&2
	return 1
}

# Decodes the messages of a transaction (Amino binary, which is protobuf):
# who signed which call with which arguments, or which package was uploaded.
tx_messages() { # reads the base64 transaction on stdin
	base64 -d | od -An -v -tu1 | awk '
		{ for (i = 1; i <= NF; i++) b[n++] = $i }
		function varint(  v, m) { v = 0; m = 1; while (b[p] >= 128) { v += (b[p++] - 128) * m; m *= 128 } return v + b[p++] * m }
		function text(from, len,  s, i) { s = ""; for (i = 0; i < len; i++) s = s sprintf("%c", b[from + i]); return s }
		# Reads one field at p: sets F (number), A (start) and L (length).
		function field(  t) { t = varint(); F = int(t / 8); if (t % 8 == 2) { L = varint(); A = p; p += L } else { varint(); L = -1 } }
		function message(start, end,  type, body, blen, caller, pkg, fn, args) {
			p = start
			while (p < end) { field(); if (F == 1) type = text(A, L); if (F == 2) { body = A; blen = L } }
			p = body
			if (type == "/vm.m_call") {
				while (p < body + blen) {
					field()
					if (F == 1) caller = text(A, L)
					if (F == 4) pkg = text(A, L)
					if (F == 5) fn = text(A, L)
					if (F == 6) args = args (args == "" ? "" : ", ") "\"" text(A, L) "\""
				}
				print "signer:  " caller; print "package: " pkg; print "call:    " fn "(" args ")"
			} else if (type == "/vm.m_addpkg") {
				field(); caller = text(A, L)
				field(); p = A; field(); field(); pkg = text(A, L)
				print "signer:  " caller; print "upload:  " pkg
			} else print "message: " type
		}
		END { p = 0; while (p < n) { field(); if (F == 1) { next_p = p; message(A, A + L); p = next_p } else break } }'
}

onyx_tx() { # hex hash
	local hash=${1#0x} out try height data
	for try in 1 2 3 4; do
		out="$(curl -sS --max-time 30 "${REMOTE%/}/tx?hash=0x$hash" 2>&1)" || out=""
		height="$(printf '%s\n' "$out" | json_str height)"
		[ -n "$height" ] && break
		if [ "$try" = 4 ]; then
			echo "error: no transaction 0x$hash at $REMOTE" >&2
			return 1
		fi
		sleep 2
	done
	echo "tx:      0x$hash"
	echo "height:  $height"
	printf '%s\n' "$out" | json_str tx | tx_messages
	if [[ "$out" == *'"Error": null'* ]]; then
		data="$(printf '%s\n' "$out" | json_str Data | base64 -d | sed -n -E 's/^\("(.*)" string\)$/\1/p' | head -1)"
		echo "result:  ${data:-OK}"
	else
		echo "result:  TX FAILED"
	fi
	echo "gas:     $(printf '%s\n' "$out" | json_str GasUsed)"
	printf '%s\n' "$out" | awk -F'"' '$2 == "bytes_delta" { s += $4; n++ } END { if (n) print "storage: " s " bytes" }'
}

# Everything below runs only when this file is executed, not sourced.
if [ "${BASH_SOURCE[0]}" = "$0" ]; then
	cmd="${1:-}"
	[ $# -gt 0 ] && shift
	case $cmd in
	eval) onyx_eval "${1:?package}" "${2:?expression}" ;;
	page) onyx_page "${1:?package}" "${2:-}" ;;
	tx)
		[ $# -gt 0 ] || { echo "usage: $0 tx <hex hash>..." >&2; exit 2; }
		for h in "$@"; do onyx_tx "$h"; done | awk '
			{ print }
			/^tx:/ { n++ }
			/^gas:/ { g += $2 }
			/^storage:/ { s += $2 }
			END { if (n > 1) print "total:   " n " transactions, " g " gas, " s " bytes" }'
		;;
	source) onyx_source "${1:?package}" ;;
	live) onyx_live "${1:?package}" ;;
	status)
		onyx_status
		echo "$CHAIN, block $HEIGHT, $TIME"
		;;
	*)
		sed -n '2,20p' "${BASH_SOURCE[0]}" | sed -E 's/^# ?//'
		exit 2
		;;
	esac
fi
