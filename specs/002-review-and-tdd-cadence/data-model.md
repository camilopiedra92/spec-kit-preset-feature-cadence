# Data model: the `## Review findings` section

`/speckit-tasks` places it right after `Close the feature`, before the
sections that follow the phases (research R7). Implement adds one row per
finding when the finding ends, and the base line before the first fix of the
feature's close.

```markdown
## Review findings

Base: 3be22be7… (tree, before the first fix of the feature's close)

| # | Review | Finding | Severity | Origin | Ending | Evidence or reason |
|---|---|---|---|---|---|---|
| F1 | story US1 | parse_row accepts minutes "0" | MEDIUM | introduced | fixed | tests/test_log.py::test_zero_minutes failed on its assertion, then passed |
| F2 | whole diff | format_minutes(-0.5) prints "-1h 59m" | MEDIUM | pre-existing | deferred | `format_minutes(-0.5)` returns "-1h 59m" instead of refusing; `uv run pytest tests/test_format.py::test_fraction` failed the same way at a1b2c3d; test removed |
| F3 | whole diff | streak ignores timezones | — | — | dismissed | dates are calendar dates (spec US2); the failing input given passes |
| F4 | whole diff | duplicate rows: count or reject? | LOW | introduced | decision | A count (recommended: the spec sums sessions); B reject |
| F5 | combined diff | the F1 fix rejects "00" | MEDIUM | introduced | still open | two fixes left the fast checks red; undone |
```

| Field | Values | Rule |
|---|---|---|
| `#` | `F1`, `F2`, … | numbered across the feature |
| Review | `story US<n>`, `foundational`, `whole diff`, `combined diff` | which review reported it |
| Finding | one line | the reviewer's claim |
| Severity | `HIGH`, `MEDIUM`, `LOW`, `—` | from reproduced impact (R4); `—` when dismissed |
| Origin | `introduced`, `pre-existing`, `undecided`, `—` | from the run at the feature's start, or for a finding about the tests from the feature's diff (R5); `undecided` when the setup failed, HEAD is on the default branch, no default branch is found, or the environment cannot run the test at the start (its ending is then `decision`); `—` when dismissed |
| Ending | `fixed`, `dismissed`, `deferred`, `decision`, `still open` | R5's order; `still open`: a fix undone after its second failed attempt, its regression test or the fast checks still failing |
| Evidence or reason | text | `fixed`: the regression test failing then passing, or for a finding about tests the restored test passing; `dismissed`: what was run and why; `deferred`: the test's input, assertion and command, failing at the feature's start, with its commit (the test itself removed); `decision`: the options and the recommendation, and the test's input, assertion and command (the test removed); `still open`: what failed after its last attempt, with the test's input, assertion and command; a finding reproduced by the lines that show it gives those lines instead of a test |

The owner's list: rows ending `deferred`, `decision` or `still open`, and
converge's tasks marked `(owner's list)`. Dismissed rows are reported apart,
with their reasons.
