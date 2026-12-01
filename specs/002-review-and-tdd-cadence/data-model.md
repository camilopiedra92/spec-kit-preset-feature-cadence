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
| F2 | whole diff | format_minutes(-0.5) prints "-1h 59m" | MEDIUM | pre-existing | deferred | tests/test_format.py::test_fraction fails at the feature's start a1b2c3d |
| F3 | whole diff | streak ignores timezones | — | — | dismissed | dates are calendar dates (spec US2); the failing input given passes |
| F4 | whole diff | duplicate rows: count or reject? | LOW | introduced | decision | A count (recommended: the spec sums sessions); B reject |
| F5 | combined diff | the F1 fix rejects "00" | MEDIUM | introduced | still open | its fix reproduced and failed once more |
```

| Field | Values | Rule |
|---|---|---|
| `#` | `F1`, `F2`, … | numbered across the feature |
| Review | `story US<n>`, `whole diff`, `combined diff` | which review reported it |
| Finding | one line | the reviewer's claim |
| Severity | `HIGH`, `MEDIUM`, `LOW`, `—` | from reproduced impact (R4); `—` when not reproduced |
| Origin | `introduced`, `pre-existing`, `—` | from the run at the feature's start (R5); `—` when not reproduced |
| Ending | `fixed`, `dismissed`, `deferred`, `decision`, `still open` | R5's order; `still open` only for the combined diff's findings |
| Evidence or reason | text | `fixed`: the regression test failing then passing, or the diff lines for a finding about tests; `dismissed`: what was run and why; `deferred`: the test failing at the feature's start, with its commit; `decision`: the options and the recommendation; `still open`: what failed after its one fix |

The owner's list: rows ending `deferred`, `decision` or `still open`, and
converge's tasks marked `(owner's list)`. Dismissed rows are reported apart,
with their reasons.
