#!/usr/bin/env bash
# The full checks: what CI runs and what a change is done against.
#
# Usage:  tests/check.sh [--fast]      from the repository root
#
# --fast leaves out tests/compose-test.sh and tests/eval-test.sh, which build
# a scratch Spec Kit project per case; it is for a story's close. The full run is for the feature's close and
# CI.
#
# The linters run through uvx at pinned versions, so this machine and CI run
# the same ones. uv is required anyway: it is how the specify CLI installs.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

fast=0
case "${1:-}" in
  --fast) fast=1 ;;
  '') ;;
  *)
    echo "usage: tests/check.sh [--fast]" >&2
    exit 2
    ;;
esac

# The extension's commands are shell too, and ship to projects: same linters.
# nullglob: before the first command exists, its glob names nothing.
shopt -s nullglob
scripts=(tests/*.sh extension/scripts/bash/*.sh)
shopt -u nullglob
uvx --from shellcheck-py==0.11.0.1 shellcheck "${scripts[@]}"
uvx --from shfmt-py==4.2.0 shfmt -d "${scripts[@]}"
echo "ok: shellcheck and shfmt"
tests/score-test.sh
[ "$fast" -eq 1 ] || tests/compose-test.sh
[ "$fast" -eq 1 ] || tests/eval-test.sh
tests/compose.sh
