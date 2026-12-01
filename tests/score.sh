#!/usr/bin/env bash
# Extracts the countable metrics from tests/eval.sh's output: one TSV row per
# run, read from that run's transcript-*.jsonl files (one per resumed step).
#
# Usage:  tests/score.sh <out-dir>      the directory eval.sh wrote into
#
# Columns:
#   isolated         no when a step's session listed a feature-cadence skill:
#                    that run had the procedure from outside the preset, and
#                    the script exits 1 after printing every row
#   suite_full       the implementer's pytest runs with no path, test id or
#                    marker: the whole suite (the full checks, or part of them)
#   suite_fast       the implementer's pytest runs deselecting `slow`
#   pytest_targeted  the implementer's pytest runs given a path, ::id or -k
#   agents           subagents the implementer launched
#   cost_usd, tokens_in, tokens_out
#                    the session's totals. Claude Code reports them cumulative
#                    across resumes and including subagents (2.1.333, research
#                    R9), so the largest result wins rather than a sum.
# "The implementer" is the main thread: a subagent's own commands are its
# work, not the implementer's cadence.
set -euo pipefail

[ $# -eq 1 ] && [ -d "$1" ] || {
  echo "usage: tests/score.sh <out-dir>" >&2
  exit 2
}
out=$1
leaked=()

printf 'arm\trun\tisolated\tsuite_full\tsuite_fast\tpytest_targeted\tagents\tcost_usd\ttokens_in\ttokens_out\n'
for dir in "$out"/*/*/; do
  dir=${dir%/}
  run=${dir##*/}
  arm=${dir%/*}
  arm=${arm##*/}
  compgen -G "$dir/transcript-*.jsonl" > /dev/null || continue
  # shellcheck disable=SC2016  # a jq program, not shell
  row=$(cat "$dir"/transcript-*.jsonl | jq -rs --arg arm "$arm" --arg run "$run" '
    def calls(name): [.[] | select(.type == "assistant" and .parent_tool_use_id == null)
      | .message.content[]? | select(.type == "tool_use" and .name == name) | .input];
    def kind: if test("not slow") then "fast"
      elif test("pytest[^&;|]*(\\s(tests?/|\\S+\\.py)|::|\\s-k\\s)") then "targeted"
      else "full" end;
    ([calls("Bash")[].command | select(test("pytest")) | kind]) as $runs
    | ([.[] | select(.type == "result")] | max_by(.total_cost_usd)) as $last
    | ([$last.modelUsage[]?]) as $m
    | [$arm, $run,
       (if any(.[]; .type == "system" and .subtype == "init"
                and any(.skills[]?; . == "feature-cadence")) then "no" else "yes" end),
       ($runs | map(select(. == "full")) | length),
       ($runs | map(select(. == "fast")) | length),
       ($runs | map(select(. == "targeted")) | length),
       (calls("Agent") + calls("Task") | length),
       ($last.total_cost_usd // 0),
       ($m | map(.inputTokens + .cacheReadInputTokens + .cacheCreationInputTokens) | add // 0),
       ($m | map(.outputTokens) | add // 0)]
    | @tsv')
  echo "$row"
  [ "$(cut -f3 <<< "$row")" = yes ] || leaked+=("$arm/$run")
done

[ ${#leaked[@]} -eq 0 ] || {
  echo "score.sh: these runs could load the feature-cadence skill, so they measure nothing: ${leaked[*]}" >&2
  exit 1
}
