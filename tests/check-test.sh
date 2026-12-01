#!/usr/bin/env bash
# Drives tests/check.sh against a fixture tests directory: every *-test.sh in
# it runs, one that fails fails the run, and --fast still leaves out the two
# that build scratch Spec Kit projects. The fixture is not tests/, so this
# test never runs itself.
#
# Usage:  tests/check-test.sh      from the repository root
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fail=0
problem() {
  echo "FAIL: $*"
  fail=1
}

# Each fixture script leaves a mark under $MARKS named for itself, and fails
# when $FAILING names it.
mkdir "$work/tests"
for name in a-test b-test compose-test eval-test compose; do
  cat > "$work/tests/$name.sh" << EOF
#!/usr/bin/env bash
touch "\$MARKS/$name"
[ "\${FAILING:-}" != $name ]
EOF
  chmod +x "$work/tests/$name.sh"
done

# run <name> [check.sh flag]: the marks left, sorted, one line; status in $status.
run() {
  rm -rf "$work/marks"
  mkdir "$work/marks"
  status=0
  MARKS="$work/marks" CHECK_TESTS_DIR="$work/tests" tests/check.sh "${@:2}" \
    > "$work/$1.log" 2>&1 || status=$?
  marks=$(cd "$work/marks" && printf '%s ' *)
}

run full
[ "$status" -eq 0 ] || problem "full: exit $status on passing tests: $(cat "$work/full.log")"
[ "$marks" = "a-test b-test compose compose-test eval-test " ] ||
  problem "full: ran '$marks', not every test and compose.sh"

run fast --fast
[ "$marks" = "a-test b-test compose " ] ||
  problem "fast: ran '$marks', not the tests but compose-test and eval-test"

FAILING=b-test run failing
[ "$status" -ne 0 ] || problem "failing: a failing *-test.sh did not fail the run"

[ "$fail" -eq 0 ] && echo "ok: check.sh"
exit "$fail"
