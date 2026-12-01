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
#   suite_in_story   the suite_full and suite_fast runs made inside a story,
#                    read against the run's final tasks.md. A run is inside a
#                    story when, at that moment, some task is marked, the
#                    first unmarked task among the story and close tasks is
#                    not a close task, and the task marked last is not one
#                    either. So a run before any task (a baseline) is not
#                    counted, nor one right after a close is marked: the
#                    implement fragment marks a story's tasks before its
#                    review, and checks after a review fix belong to that
#                    close. A task counts as marked once an Edit or Write to
#                    tasks.md wrote "[X] T<n>".
#                    Polish and convergence tasks, which carry no story label,
#                    are left out. "-" for a run whose tasks.md has no close
#                    task (core's has none), where the split is not defined.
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

printf 'arm\trun\tisolated\tsuite_full\tsuite_fast\tpytest_targeted\tagents\tcost_usd\ttokens_in\ttokens_out\tsuite_in_story\n'
for dir in "$out"/*/*/; do
  dir=${dir%/}
  run=${dir##*/}
  arm=${dir%/*}
  arm=${arm##*/}
  compgen -G "$dir/transcript-*.jsonl" > /dev/null || continue
  tasks=/dev/null
  for f in "$dir"/specs/*/tasks.md; do [ -f "$f" ] && tasks=$f; done
  # shellcheck disable=SC2016  # a jq program, not shell
  row=$(cat "$dir"/transcript-*.jsonl | jq -rs --arg arm "$arm" --arg run "$run" --rawfile tasks "$tasks" '
    def calls(name): [.[] | select(.type == "assistant" and .parent_tool_use_id == null)
      | .message.content[]? | select(.type == "tool_use" and .name == name) | .input];
    def kind: if test("not slow") then "fast"
      elif test("pytest[^&;|]*(\\s(tests?/|\\S+\\.py)|::|\\s-k\\s)") then "targeted"
      else "full" end;
    ([calls("Bash")[].command | select(test("pytest")) | kind]) as $runs
    | ($tasks | split("\n") | map(capture("^- \\[.\\] (?<id>T[0-9]+)(?<rest>.*)$")? )
       | map({id, close: (.rest | test("\\bClose\\b"))}
             + {story: (.rest | test("\\[US[0-9]+\\]"))})
       | map(select(.story or .close))) as $order
    | (if any($order[]; .close) | not then "-" else
        reduce ([.[] | select(.type == "assistant" and .parent_tool_use_id == null)
                 | .message.content[]? | select(.type == "tool_use")][]) as $t
          ({marked: {}, last: null, inside: 0};
           if ($t.name == "Edit" or $t.name == "Write" or $t.name == "MultiEdit")
              and (($t.input.file_path // "") | endswith("tasks.md")) then
             reduce (([$t.input.new_string, $t.input.content, ($t.input.edits[]?.new_string)]
                      | map(select(. != null)) | join("\n"))
                     | [scan("\\[[xX]\\] (T[0-9]+)")[0]][]) as $id (.; .marked[$id] = true | .last = $id)
           elif $t.name == "Bash" and (($t.input.command // "") | test("pytest"))
                and (($t.input.command | kind) != "targeted") then
             (.marked) as $m
             | (.last) as $last
             | ([$order[] | select($m[.id] | not)][0]) as $first
             | if $last != null and $first != null and ($first.close | not)
                  and ([$order[] | select(.id == $last and .close)] | length == 0)
               then .inside += 1 else . end
           else . end)
        | .inside end) as $in_story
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
       ($m | map(.outputTokens) | add // 0),
       $in_story]
    | @tsv')
  echo "$row"
  [ "$(cut -f3 <<< "$row")" = yes ] || leaked+=("$arm/$run")
done

[ ${#leaked[@]} -eq 0 ] || {
  echo "score.sh: these runs could load the feature-cadence skill, so they measure nothing: ${leaked[*]}" >&2
  exit 1
}
