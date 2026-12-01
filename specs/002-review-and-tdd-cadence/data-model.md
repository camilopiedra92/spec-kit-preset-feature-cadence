# Data model: the `## Review findings` section

The last section of a feature's `tasks.md`, after the convergence phase. One
row per finding, written when the finding ends (research R7).

```markdown
## Review findings

| # | Review | Finding | Severity | Origin | Ending | Evidence or reason |
|---|---|---|---|---|---|---|
| F1 | Story review: US1 | parse_row accepts minutes "0" | MEDIUM | introduced | fixed | tests/test_log.py::test_zero_minutes red, then green |
| F2 | Whole-diff review | format_minutes(0) prints "" | MEDIUM | pre-existing | deferred | tests/test_format.py::test_zero red on main |
| F3 | Whole-diff review | streak ignores timezones | — | — | dismissed | dates are calendar dates (spec US2); no failing input |
| F4 | Whole-diff review | duplicate rows: count or reject? | LOW | introduced | decision | A count (recommended: the spec sums sessions), B reject |
```

| Field | Values | Rule |
|---|---|---|
| `#` | `F1`, `F2`, … | numbered across the feature |
| Review | `Story review: US<n>`, `Whole-diff review`, `Combined-diff review` | the brief's first line (R8) |
| Finding | one line | the reviewer's claim |
| Severity | `HIGH`, `MEDIUM`, `LOW`, `—` | from reproduced impact (R4); `—` when not reproduced |
| Origin | `introduced`, `pre-existing`, `—` | `—` when not reproduced |
| Ending | `fixed`, `dismissed`, `deferred`, `decision`, `still open` | R5; `still open` only after the combined-diff review |
| Evidence or reason | text | `fixed`: the regression test seen red; `dismissed`: what was run and why; `deferred`: the red test or the line on the base; `decision`: the options with the recommendation; `still open`: what the combined-diff review reported |

The owner's list is the rows whose ending is `deferred`, `decision` or `still
open`, plus converge's tasks marked `(owner's list)`.
