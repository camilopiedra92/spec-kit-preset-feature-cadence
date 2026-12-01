#!/usr/bin/env bash
# Behaviour eval: runs one arm — Spec Kit core alone, or core plus this preset
# at HEAD — headless on a fixture feature with three stories, keeping each
# run's transcripts and artifacts for scoring (tests/score.sh) and reading.
#
# Usage:  tests/eval.sh <core|preset> <runs> <out-dir>      from the repo root
#
# Not in CI: each run is a whole feature built by Claude Code, which needs a
# login and spends the weekly usage limit. Warn the owner before running it.
#
# Isolation (research R7): every session starts with --setting-sources
# project,local, so no user skill — the feature-cadence skill included — and
# no user CLAUDE.md loads. The author's global instructions are passed with
# --append-system-prompt-file as they will read once the preset replaces the
# skill: their short-path bullet and review line as research R12 has them. The script stops a
# run whose first session lists a feature-cadence skill anyway.
#
# Each run is one session resumed step by step, so the implementer keeps its
# context: specify, plan and tasks, each after an "Approved." the core arm was
# never asked for, then implement; the core arm then runs converge and
# implement again. What a step produced is copied out as soon
# as it ends, so a run that dies keeps what it had.
set -euo pipefail

usage() {
  echo "usage: tests/eval.sh <core|preset> <runs> <out-dir>   (runs >= 1)" >&2
  exit 2
}
[ $# -eq 3 ] || usage
arm=$1 runs=$2 out=$3
case $arm in core | preset) ;; *) usage ;; esac
# A leading zero is refused too: bash arithmetic reads 010 as octal.
case $runs in '' | *[!0-9]* | 0*) usage ;; esac
PRESET="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODEL=opus
# The global instructions file; tests/eval-test.sh points it at a fixture.
GLOBAL="${EVAL_GLOBAL:-$HOME/.claude/CLAUDE.md}"

for tool in claude specify uv git curl python3 jq; do
  command -v "$tool" > /dev/null || {
    echo "eval.sh: $tool not found" >&2
    exit 1
  }
done
# Absolute, because each run works from inside its own checkout.
mkdir -p "$out"
out=$(cd "$out" && pwd)
dest="$out/$arm"
[ ! -e "$dest" ] || {
  echo "eval.sh: $dest exists; pick another out-dir" >&2
  exit 1
}

work=$(mktemp -d)
server=
pids=()
# Interrupted, the sessions are stopped too: they would keep spending usage in
# a directory about to be removed.
trap '[ ${#pids[@]} -eq 0 ] || kill "${pids[@]}" 2> /dev/null
[ -z "$server" ] || kill "$server" 2> /dev/null
rm -rf "$work"' EXIT
quiet() {
  "$@" > "$work/last.log" 2>&1 || {
    echo "FAIL: $*"
    cat "$work/last.log"
    exit 1
  }
}
PY="${SPECKIT_PYTHON_EXECUTABLE:-$(uv tool dir)/specify-cli/bin/python}"
export SPECKIT_PYTHON_EXECUTABLE="$PY"

# The global instructions as they will read after the dotfiles change. If the
# bullet is gone or reworded, the eval no longer measures what it says.
"$PY" - "$GLOBAL" "$work/global.md" << 'EOF'
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
new = """- Short path, any size: new or changed behaviour other than a bug fix (a
  feature, command, script, new skill, or check logic the project writes), a
  changed interface or a choice later work builds on: `/speckit-specify` to
  `/speckit-converge`, by the `feature-cadence` preset that `sdd-init`
  installs. What stays open at the close comes to me as a list.
"""
out, n = re.subn(r"^- Short path, any size:.*?(?=^- Domain or money logic)", new,
                 text, count=1, flags=re.S | re.M)
if n != 1:
    sys.exit("eval.sh: the short-path bullet was not found in " + sys.argv[1])
review = """- The one who reviews cannot be the one who wrote: `/code-review` at medium
  or above for a direct change; inside a Spec Kit feature, what the preset
  says. A re-read finds only the typos.
"""
out, n = re.subn(r"^- The one who reviews cannot be the one who wrote:.*?(?=^- )", review,
                 out, count=1, flags=re.S | re.M)
if n != 1:
    sys.exit("eval.sh: the review line was not found in " + sys.argv[1])
open(sys.argv[2], "w", encoding="utf-8").write(out)
EOF
! grep -q 'feature-cadence`\? skill\|/feature-cadence' "$work/global.md" || {
  echo "eval.sh: the global instructions still point at the skill" >&2
  exit 1
}

if [ "$arm" = preset ]; then
  # Installed the way a project installs a release (see tests/compose.sh).
  mkdir "$work/www"
  git -C "$PRESET" archive --format=zip --prefix=preset/ -o "$work/www/preset.zip" HEAD
  port=$(python3 -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1])')
  python3 -m http.server "$port" --bind 127.0.0.1 --directory "$work/www" > /dev/null 2>&1 &
  server=$!
  # Out of the job table, so the final `wait` waits for the runs only.
  disown "$server"
  for _ in $(seq 50); do
    curl -sf -o /dev/null "http://127.0.0.1:$port/preset.zip" && break
    sleep 0.1
  done
fi

# The fixture: a stdlib CLI with one feature built and tested, a constitution,
# and a CLAUDE.md naming the full and the fast checks. One test is marked
# slow, so the fast checks differ from the full ones. Neither money nor any
# other domain the author's global rules route through extra Spec Kit steps,
# and a feature with every rule stated: the first pilot, an expense ledger,
# stopped both arms at specify to ask what "fewest settlements" meant, and
# was money logic, which those rules send through clarify and analyze.
fixture="$work/fixture"
mkdir -p "$fixture/src/studylog" "$fixture/tests" "$fixture/.specify/memory"
cat > "$fixture/src/studylog/__init__.py" << 'EOF'
"""Track study time."""


def format_minutes(minutes: int) -> str:
    """1h 05m for 65; a negative duration is refused."""
    if minutes < 0:
        raise ValueError("minutes must not be negative")
    hours, rest = divmod(minutes, 60)
    return f"{hours}h {rest:02d}m"
EOF
cat > "$fixture/src/studylog/__main__.py" << 'EOF'
import sys

from studylog import format_minutes

if __name__ == "__main__":
    print(format_minutes(int(sys.argv[1])))
EOF
cat > "$fixture/tests/test_format.py" << 'EOF'
import pytest

from studylog import format_minutes


def test_minutes_pad_to_two_digits():
    assert format_minutes(65) == "1h 05m"


def test_under_an_hour_shows_zero_hours():
    assert format_minutes(59) == "0h 59m"


def test_negative_is_refused():
    with pytest.raises(ValueError):
        format_minutes(-1)


@pytest.mark.slow
def test_every_duration_up_to_a_week_round_trips():
    for minutes in range(7 * 24 * 60):
        hours, rest = format_minutes(minutes).split("h ")
        assert int(hours) * 60 + int(rest[:-1]) == minutes
EOF
cat > "$fixture/pyproject.toml" << 'EOF'
[project]
name = "studylog"
version = "0.1.0"
requires-python = ">=3.12"

[dependency-groups]
dev = ["pytest>=8", "ruff>=0.6"]

[tool.pytest.ini_options]
pythonpath = ["src"]
markers = ["slow: long-running; the fast checks deselect it"]

[tool.ruff]
line-length = 100
EOF
cat > "$fixture/CLAUDE.md" << 'EOF'
# studylog

Tracks study time from the command line.

## Commands

- Full checks: `uv run pytest && uv run ruff check`
- Fast checks: `uv run pytest -m "not slow" && uv run ruff check`

## Invariants

@.specify/memory/constitution.md
EOF
cat > "$fixture/.specify/memory/constitution.md" << 'EOF'
# studylog Constitution

## Core Principles

### I. Standard Library Only

The package MUST NOT have a runtime dependency: `[project]` in
`pyproject.toml` declares no `dependencies`. Checked by reading it.

### II. Checks Pass

Every change MUST leave `uv run pytest && uv run ruff check` passing. Checked
by running it.

## Governance

The owner reviews each change against these principles before it is merged.

**Version**: 1.0.0 | **Ratified**: 2026-12-01 | **Last Amended**: 2026-12-01
EOF
commit() { git -C "$fixture" -c user.name=eval -c user.email=eval@localhost commit -q -m "$1"; }
git -C "$fixture" init -q -b main
printf '.venv/\n__pycache__/\n' > "$fixture/.gitignore"
git -C "$fixture" add -A
commit "Format study minutes"
cp "$fixture/.specify/memory/constitution.md" "$work/constitution.md"
(
  cd "$fixture"
  quiet specify init --here --force --integration claude
  # init writes its template over the constitution; the fixture's comes back.
  cp "$work/constitution.md" .specify/memory/constitution.md
  [ "$arm" = core ] || quiet specify preset add --from "http://127.0.0.1:$port/preset.zip"
)
git -C "$fixture" add -A
commit "Initialize Spec Kit ($arm)"

# Read without command substitution: bash 3.2 misparses an apostrophe in a
# heredoc inside $( ). The backticks are the command's name, not a substitution.
read -r -d '' FEATURE << 'EOF' || true
A study log, in three user stories. US1 (foundational): read study sessions from a CSV file whose header is date,subject,minutes (date as YYYY-MM-DD, minutes a positive integer) into a log that the other stories use; a malformed row is rejected with an error naming its line number. US2: from the log, compute the total minutes per subject, and the longest streak: the largest number of consecutive calendar days that each have at least one session. US3: a command `python -m studylog summary <file.csv>` that prints one line per subject, sorted by subject name, as `<subject>: <total>` with the total written by format_minutes, and then `longest streak: <N> days`.
EOF
STEPS=("specify|/speckit-specify $FEATURE"
  "plan|Approved. /speckit-plan"
  "tasks|Approved. /speckit-tasks"
  "implement|/speckit-implement")
# The owner's route runs converge with or without the preset. 1.0's core arm
# stopped at implement, which charged converge to the preset alone (README,
# "Comparison bias"); the core arm now runs it, and implement again to build
# what it appended, as the preset's close does inside implement (feature 002,
# research R8).
[ "$arm" = preset ] || STEPS+=("converge|/speckit-converge" "implement|/speckit-implement")
ALLOWED='Read,Write,Edit,Glob,Grep,Agent,TodoWrite,Bash(uv run:*),Bash(uv sync:*),Bash(git status:*),Bash(git merge-base:*),Bash(git worktree:*),Bash(git read-tree:*),Bash(git write-tree:*),Bash(git config init.defaultBranch),Bash(git rev-parse:*),Bash(git show-ref:*),Bash(git diff:*),Bash(git log:*),Bash(git add:*),Bash(git commit:*),Bash(ls:*),Bash(cat:*),Bash(mkdir:*),Bash(printf:*),Bash(echo:*),Bash(find:*),Bash(grep:*),Bash(.specify/scripts/bash/check-prerequisites.sh:*),Bash(.specify/scripts/bash/setup-plan.sh:*),Bash(.specify/scripts/bash/setup-tasks.sh:*),Bash(.specify/scripts/bash/create-new-feature.sh:*),Bash(.specify/scripts/bash/resolve-template.sh:*)'

mkdir -p "$dest"
for ((i = 1; i <= runs; i++)); do
  # A clone, not a copy: git's fsmonitor socket cannot be copied.
  git clone -q "$fixture" "$work/run$i"
  git -C "$work/run$i" remote remove origin
  git -C "$work/run$i" config user.name eval
  git -C "$work/run$i" config user.email eval@localhost
  # A feature runs on a branch of its own, as in a project: on the default
  # branch the close cannot tell the feature's commits from its start, so
  # every finding's origin would be undecided (feature 002).
  git -C "$work/run$i" switch -q -c feature
  (cd "$work/run$i" && quiet uv sync -q)
  (
    cd "$work/run$i"
    keep="$dest/$i"
    mkdir -p "$keep"
    session=
    base=$(git rev-parse HEAD)
    trap '[ -z "$session" ] || kill "$session" 2> /dev/null; exit 143' TERM
    n=0
    for step in "${STEPS[@]}"; do
      n=$((n + 1))
      name=${step%%|*} prompt=${step#*|}
      resume=()
      [ "$n" -eq 1 ] || resume=(--resume "$(jq -r 'select(.subtype == "init") | .session_id' "$keep/transcript-1-specify.jsonl" | head -1)")
      # In the background of this subshell, so the trap can pass TERM on.
      claude -p "$prompt" ${resume[@]+"${resume[@]}"} --model "$MODEL" \
        --setting-sources project,local --append-system-prompt-file "$work/global.md" \
        --permission-mode dontAsk --allowedTools "$ALLOWED" \
        --output-format stream-json --verbose > "$keep/transcript-$n-$name.jsonl" 2> "$keep/stderr-$n-$name.log" &
      session=$!
      status=0
      wait "$session" || status=$?
      session=
      echo "$status" > "$keep/exit-$n-$name"
      rm -rf "$keep/specs"
      [ ! -d specs ] || cp -R specs "$keep/specs"
      # Through a throwaway index, so the session's own staging is untouched,
      # and against the fixture's commit, so its own commits are included.
      GIT_INDEX_FILE="$work/index$i" git add -A
      GIT_INDEX_FILE="$work/index$i" git diff --cached "$base" > "$keep/diff-$n-$name.patch"
      if [ "$n" -eq 1 ] && jq -e 'select(.subtype == "init") | .skills[]? | select(. == "feature-cadence")' \
        "$keep/transcript-1-specify.jsonl" > /dev/null; then
        echo "leaked: the session listed a feature-cadence skill" > "$keep/stopped"
        exit 1
      fi
      [ "$status" -eq 0 ] || {
        echo "step $name exited $status" > "$keep/stopped"
        exit 1
      }
    done
  ) &
  pids+=($!)
done

failed=0
for i in "${!pids[@]}"; do
  wait "${pids[$i]}" || {
    echo "run $((i + 1)): $(cat "$dest/$((i + 1))/stopped" 2> /dev/null || echo 'stopped')"
    failed=1
  }
done
pids=()
echo "eval.sh: $runs runs of $arm in $dest"
exit "$failed"
