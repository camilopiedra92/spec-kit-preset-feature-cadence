#!/usr/bin/env bash
# Drives tests/eval.sh with a fake `claude` that records each call and answers
# with a minimal stream-json transcript: each arm's steps and their order (the
# core arm's ending in converge and implement again), the resumed
# session, the isolation flags, the global instructions it passes, the preset
# installed only in the preset arm, and the stop on a leaked skill. No real
# session runs, so this costs nothing.
#
# Usage:  tests/eval-test.sh      from the repository root
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fail=0
problem() {
  echo "FAIL: $*"
  fail=1
}

mkdir "$work/bin"
cat > "$work/bin/claude" << 'FAKE'
#!/usr/bin/env bash
# One line per call: the prompt's first word, then what this test checks.
n=$(($(wc -l < "$CALLS") + 1))
prompt=$2
resume=- sources=- prompt_file=/dev/null
while [ $# -gt 0 ]; do
  case $1 in
    --resume) resume=$2 ;;
    --setting-sources) sources=$2 ;;
    --append-system-prompt-file) prompt_file=$2 ;;
  esac
  shift
done
cp "$prompt_file" "$CALLS.global"
git branch --show-current >> "$CALLS.branch"
presets=$(find .specify/presets -mindepth 1 -maxdepth 1 -type d -exec basename {} \; 2> /dev/null | tr '\n' ' ')
printf '%s\t%s\t%s\t%s\n' "${prompt%% *}" "$resume" "$sources" "${presets:-none}" >> "$CALLS"
printf '{"type":"system","subtype":"init","session_id":"sess-%s","skills":[%s]}\n' "$n" "$FAKE_SKILLS"
printf '{"type":"result","subtype":"success","total_cost_usd":0.01,"modelUsage":{}}\n'
FAKE
chmod +x "$work/bin/claude"
cat > "$work/global.md" << 'GLOBAL'
# Global

- The one who reviews cannot be the one who wrote: use `/code-review`, or
  another context that never saw the work.
- Direct, no spec: a bug fix.
- Short path, any size: new behaviour: `/speckit-specify` to
  `/speckit-converge`, by `/feature-cadence` from the first command on.
- Domain or money logic adds `/speckit-clarify`.
GLOBAL

# run <name> <arm> [skills]: eval.sh with the fake, one run. The out-dir is
# given relative, as a person types it: each run works inside its own
# checkout, and its output must still land where the caller said.
repo=$PWD
run() {
  CALLS="$work/$1.calls"
  : > "$CALLS"
  : > "$CALLS.branch"
  (cd "$work" && PATH="$work/bin:$PATH" CALLS="$CALLS" FAKE_SKILLS="${3:-\"speckit-plan\"}" \
    EVAL_GLOBAL="$work/global.md" "$repo/tests/eval.sh" "$2" 1 "out-$1") > "$work/$1.log" 2>&1
}

for bad in "nope 1" "core 0" "core 01" "core x"; do
  status=0
  # shellcheck disable=SC2086  # the two arguments, split on purpose
  tests/eval.sh $bad "$work/unused" > /dev/null 2>&1 || status=$?
  [ "$status" -eq 2 ] || problem "accepted arguments '$bad' (exit $status)"
done

for arm in core preset; do
  if run "$arm" "$arm"; then
    want_presets=none
    [ "$arm" = core ] || want_presets='feature-cadence '
    want="/speckit-specify	-	project,local	$want_presets
Approved.	sess-1	project,local	$want_presets
Approved.	sess-1	project,local	$want_presets
/speckit-implement	sess-1	project,local	$want_presets"
    kept="transcript-1-specify.jsonl transcript-4-implement.jsonl diff-4-implement.patch"
    # The core arm then runs converge and implement again, as the owner's
    # route does without the preset; the preset arm's close runs converge
    # itself (research R8 of feature 002).
    [ "$arm" = preset ] || {
      want="$want
/speckit-converge	sess-1	project,local	$want_presets
/speckit-implement	sess-1	project,local	$want_presets"
      kept="$kept transcript-5-converge.jsonl transcript-6-implement.jsonl diff-6-implement.patch"
    }
    [ "$(cat "$work/$arm.calls")" = "$want" ] || {
      problem "$arm: the calls are not the arm's steps resuming session 1:"
      diff <(echo "$want") "$work/$arm.calls" || true
    }
    # The feature runs on a branch of its own, as a project's does: on the
    # default branch every finding's origin would be undecided (feature 002).
    [ "$(sort -u "$work/$arm.calls.branch")" = feature ] ||
      problem "$arm: the sessions ran on '$(sort -u "$work/$arm.calls.branch" | tr '\n' ' ')', not on a feature branch"
    for f in $kept; do
      [ -f "$work/out-$arm/$arm/1/$f" ] || problem "$arm: $f was not kept"
    done
  else
    problem "$arm: eval.sh failed: $(cat "$work/$arm.log")"
  fi
done

# shellcheck disable=SC2016  # backticks are the bullet's literal text
grep -qF 'by the `feature-cadence` preset that `sdd-init`' "$work/core.calls.global" ||
  problem "the global instructions passed lack the preset's bullet"
# An absolute out-dir, the other form a caller gives.
CALLS="$work/abs.calls"
: > "$CALLS"
if PATH="$work/bin:$PATH" CALLS="$CALLS" FAKE_SKILLS='"speckit-plan"' EVAL_GLOBAL="$work/global.md" \
  tests/eval.sh core 1 "$work/out-abs" > "$work/abs.log" 2>&1; then
  [ -f "$work/out-abs/core/1/transcript-4-implement.jsonl" ] || problem "absolute out-dir: transcripts not kept there"
else
  problem "absolute out-dir: eval.sh failed: $(cat "$work/abs.log")"
fi

grep -qF 'at medium' "$work/core.calls.global" ||
  problem "the global instructions passed lack the new review line"
# shellcheck disable=SC2016  # backticks are the old line's literal text
! grep -qF 'use `/code-review`, or' "$work/core.calls.global" ||
  problem "the global instructions passed keep the old review line"
! grep -qF '/feature-cadence' "$work/core.calls.global" ||
  problem "the global instructions passed still point at the skill"
grep -qF -- '- Domain or money logic' "$work/core.calls.global" ||
  problem "the global instructions passed lost what follows the bullet"

# A session that lists the skill stops the run after its first step.
if run leak core '"feature-cadence"'; then
  problem "a run whose session listed feature-cadence succeeded"
fi
[ "$(wc -l < "$work/leak.calls")" -eq 1 ] || problem "a leaked run went on past its first step"
grep -qF leaked "$work/out-leak/core/1/stopped" 2> /dev/null || problem "a leaked run does not say why it stopped"

# Global instructions without the review line: refused the same way.
cp "$work/global.md" "$work/global.full"
sed -i.bak '/The one who reviews/,/never saw the work/d' "$work/global.md"
if run noreview core; then
  problem "ran with global instructions that have no review line"
fi
[ ! -s "$work/noreview.calls" ] || problem "started a session without the review line"
cp "$work/global.full" "$work/global.md"

# Global instructions without the bullet: the eval would measure something
# else, so it refuses before any session.
sed -i.bak '/Short path/,/converge`, by/d' "$work/global.md"
if run nobullet core; then
  problem "ran with global instructions that have no short-path bullet"
fi
[ ! -s "$work/nobullet.calls" ] || problem "started a session without the short-path bullet"

[ "$fail" -eq 0 ] && echo "ok: eval.sh"
exit "$fail"
