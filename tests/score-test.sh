#!/usr/bin/env bash
# Drives tests/score.sh against recorded transcript snippets in
# tests/fixtures/score/, shaped like Claude Code 2.1.333's stream-json (see
# research R9): the countable metrics per run, and the refusal of a run that
# could load the feature-cadence skill.
#
# Usage:  tests/score-test.sh      from the repository root
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
fixtures=tests/fixtures/score
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fail=0

# Isolated runs only: every row, and success.
mkdir -p "$work/isolated/preset"
cp -R "$fixtures/core" "$work/isolated/"
cp -R "$fixtures/preset/2" "$work/isolated/preset/"
if out=$(tests/score.sh "$work/isolated" 2>&1); then
  want=$(sed -n '1,2p;4p' "$fixtures/expected.tsv")
  [ "$out" = "$want" ] || {
    echo "FAIL: isolated rows differ:"
    diff <(echo "$want") <(echo "$out") || true
    fail=1
  }
else
  echo "FAIL: refused isolated runs: $out"
  fail=1
fi

# A run whose session listed the skill: its row still printed, then a refusal
# naming it, so a leaked run cannot be read as a result.
status=0
out=$(tests/score.sh "$fixtures" 2> "$work/err") || status=$?
[ "$status" -ne 0 ] || {
  echo "FAIL: accepted a run that could load the feature-cadence skill"
  fail=1
}
[ "$out" = "$(cat "$fixtures/expected.tsv")" ] || {
  echo "FAIL: rows with a leaked run differ:"
  diff "$fixtures/expected.tsv" <(echo "$out") || true
  fail=1
}
grep -qF 'preset/1' "$work/err" || {
  echo "FAIL: the refusal does not name preset/1: $(cat "$work/err")"
  fail=1
}

[ "$fail" -eq 0 ] && echo "ok: score.sh"
exit "$fail"
