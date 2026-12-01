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

# CHECK_TESTS_DIR stands in for tests/ so tests/check-test.sh can drive this
# script against a fixture directory without running itself.
dir=${CHECK_TESTS_DIR:-tests}

# The extension's commands are shell too, and ship to projects: same linters.
# nullglob: before the first command exists, its glob names nothing.
shopt -s nullglob
scripts=("$dir"/*.sh extension/scripts/bash/*.sh)
shopt -u nullglob
uvx --from shellcheck-py==0.11.0.1 shellcheck "${scripts[@]}"
uvx --from shfmt-py==4.2.0 shfmt -d "${scripts[@]}"
echo "ok: shellcheck and shfmt"
# Every test is found rather than listed, so a new one cannot be left out
# (constitution V).
for test in "$dir"/*-test.sh; do
  case $(basename "$test") in
    compose-test.sh | eval-test.sh) [ "$fast" -eq 1 ] && continue ;;
  esac
  "$test"
done
"$dir/compose.sh"
