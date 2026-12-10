#!/usr/bin/env bash
# The one definition of green, run by `pnpm check`, the pre-push hook
# (tool/pre_push.json) and CI: Biome (check only), then the typecheck and the
# Node suites, which need the engine under engine/.
#
#   tool/check.sh
#
# Locally an engine/ already there is used as it is (a tree's, UNVERIFIED,
# included), and `pnpm engine` runs only when there is none. In CI (CI set)
# the pinned release is always fetched and verified. Until engine.json pins a
# published release there is nothing to fetch: the typecheck and the suites
# are skipped with a notice, and Biome still runs.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

die() {
  echo "check: $*" >&2
  exit 1
}

for tool in node pnpm jq; do
  command -v "$tool" >/dev/null 2>&1 || die "$tool is not on PATH; run \`mise install\` (pnpm follows package.json's packageManager)"
done

pnpm exec biome check .

if ! jq -e '.keyId != null and ([.archives[].sha256] | all(. != null))' engine.json >/dev/null; then
  echo "::notice::engine.json pins no published release yet, so the typecheck and the tests are skipped."
  exit 0
fi

if [[ -n ${CI:-} || ! -d engine ]]; then
  pnpm engine
fi
pnpm typecheck
pnpm test
