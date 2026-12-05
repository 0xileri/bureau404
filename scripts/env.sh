# shellcheck shell=bash
# Shared settings for Bureau 404 scripts. Source this file; do not run it.
#
# Toolchain pin: Gno v1.8.0-rc.1, commit fc79041f4, the release the Onyx
# testnet (onyx-1) runs as of 2026-11-26. See docs/deployment.md.

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GNO_DIR="$REPO_ROOT/gno"
EVIDENCE_DIR="$REPO_ROOT/evidence"

GNO_PIN_TAG="v1.8.0-rc.1"
GNO_PIN_COMMIT="fc79041f4cd1a7b3ed4b316dc5ac14162eb78730"

# Common install locations for a source build (make install) and the
# official one-line installer.
export PATH="$HOME/sdk/go/bin:$HOME/go/bin:$HOME/.gno/bin:$PATH"
export GOTOOLCHAIN="${GOTOOLCHAIN:-local}"
if [ -z "${GNOROOT:-}" ] && [ -d "$HOME/src/gno/gnovm" ]; then
	export GNOROOT="$HOME/src/gno"
fi

# Package paths come from the module files, so they follow set-namespace.sh.
module_of() {
	sed -n -E 's/^module = "([^"]+)"/\1/p' "$1/gnomod.toml"
}
BUREAU_PKG="$(module_of "$GNO_DIR/bureau")"
CLUB_PKG="$(module_of "$GNO_DIR/grassclub")"
BUREAU2_PKG="$(module_of "$GNO_DIR/bureau2")"
CLUB2_PKG="$(module_of "$GNO_DIR/grassclub2")"
PERMITCHECK_PKG="$(module_of "$GNO_DIR/permitcheck")"
PROXY_PKG="$(module_of "$GNO_DIR/e2eproxy")"

require_tool() {
	command -v "$1" >/dev/null 2>&1 || {
		echo "error: '$1' not found on PATH. Install the Gno toolchain ($GNO_PIN_TAG); see docs/deployment.md." >&2
		exit 1
	}
}
