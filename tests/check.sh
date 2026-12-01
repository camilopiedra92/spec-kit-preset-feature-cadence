#!/usr/bin/env bash
# The full checks: what CI runs and what a change is done against.
#
# Usage:  tests/check.sh      from the repository root
#
# The linters run through uvx at pinned versions, so this machine and CI run
# the same ones. uv is required anyway: it is how the specify CLI installs.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

scripts=(tests/*.sh)
uvx --from shellcheck-py==0.11.0.1 shellcheck "${scripts[@]}"
uvx --from shfmt-py==4.2.0 shfmt -d -i 2 -ci "${scripts[@]}"
echo "ok: shellcheck and shfmt"
