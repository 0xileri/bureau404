#!/usr/bin/env bash
# Rewrites the package namespace of every Gno package in this repository.
#
# gno.land only accepts packages under the deployer's own address namespace
# (gno.land/r/<g1 address>/...). The repository uses the namespace of the
# address that deployed v1 and v2 on Onyx. To deploy from another key, set
# the namespace to that key's address and commit the result, so the deployed
# source is exactly the committed source. The read-only demo image sets
# "bureau404dev".
#
# Usage: scripts/set-namespace.sh <namespace> [<root dir>]
#   <namespace>  a g1 address (or a registered name) in lowercase
#   <root dir>   directory containing gno/ and docs/ (default: this repo)
set -euo pipefail
. "$(dirname "$0")/env.sh"

NEW="${1:-}"
ROOT="${2:-$REPO_ROOT}"
if ! [[ "$NEW" =~ ^[a-z][a-z0-9_]{1,63}$ ]]; then
	echo "usage: $0 <namespace> [<root dir>]  (lowercase, e.g. a g1... address)" >&2
	exit 2
fi
OLD="$(sed -n -E 's#^module = "gno\.land/r/([^/]+)/bureau404/v1"#\1#p' "$ROOT/gno/bureau/gnomod.toml")"
if [ -z "$OLD" ]; then
	echo "error: cannot read the current namespace from $ROOT/gno/bureau/gnomod.toml" >&2
	exit 1
fi
if [ "$OLD" = "$NEW" ]; then
	echo "namespace is already $NEW"
	exit 0
fi

mapfile -t TARGETS < <(grep -rlE "/(r|p)/$OLD/" "$ROOT/gno" "$ROOT/docs" "$ROOT/README.md" "$ROOT/JUDGES.md" 2>/dev/null || true)
for f in "${TARGETS[@]}"; do
	sed -i "s#gno\.land/r/$OLD/#gno.land/r/$NEW/#g; s#/r/$OLD/#/r/$NEW/#g; s#gno\.land/p/$OLD/#gno.land/p/$NEW/#g; s#/p/$OLD/#/p/$NEW/#g" "$f"
	echo "updated ${f#"$ROOT"/}"
done
echo "namespace: $OLD -> $NEW"
