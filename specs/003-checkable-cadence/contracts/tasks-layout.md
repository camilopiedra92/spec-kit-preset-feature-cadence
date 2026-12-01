# Contract: the layout of `tasks.md`, version 2

What `/speckit-tasks` writes and the extension's commands read. A line not
described here is prose and is ignored.

## Declaration

`**Layout**: feature-cadence 2`, in the header, before the first `## `.

## Phases

A phase is a second-level heading starting `## Phase`. It is a **story
phase** when its heading contains `User Story <n>`, the **foundational
phase** when it contains `Foundational`. A phase runs to the next
second-level heading.

## Tasks

A task is a line `- [ ] T<nnn> …` or `- [x] T<nnn> …` (`X` accepted). After
the id, in order, each optional: `[P]`, `[US<n>]`.

| Kind | Form after the markers | Example |
|---|---|---|
| Test task | `Test <id>[, <id>…]: <what> in <path>` | `- [ ] T010 [US1] Test US1-AS2: a pair out of order is named in tests/check-tasks-test.sh` |
| Implementation task | `Pass T<nnn> in <path>` | `- [ ] T011 [US1] Pass T010 in extension/scripts/bash/check-tasks.sh` |
| Close task | starts `Close ` | `- [ ] T020 [US1] Close User Story 1 (deliverable on its own): …` |
| Owner's-list task | contains `(owner's list)` | |
| Other task | anything else | `- [ ] T019 [US1] Wire check-tasks.sh into extension.yml` |

`<path>` is the last ` in <path>` of the line, a path with no spaces.
`<id>` is `US<n>-AS<m>`, `EC-<nnn>` or `FR-<nnn>`.

A phase is **laid out as pairs** when it holds a test task.

## Rules `check-tasks.sh` enforces

Each violation prints `<file>:<line>: <rule>: <detail>`.

| Rule | Violation |
|---|---|
| `pair` | In a phase laid out as pairs, a test task not immediately followed by an implementation task naming it; an implementation task whose `T<nnn>` is not the test task before it. |
| `test-task` | A test task with no id or no path. |
| `parallel` | `[P]` on any task of a phase laid out as pairs. |
| `close` | A story phase or the foundational phase whose last task is not a close task; no task starting `Close the feature`. |
| `findings` | No `## Review findings` after the `Close the feature` task; a row whose severity, origin or ending is not allowed, whose combination is not allowed, or whose evidence is empty. The allowed values and combinations are the implement fragment's ("What happens to a finding"); the script's tables and the fragment are compared by `tests/check-tasks-test.sh`. |
| `owner` | An owner's-list task that is checked. |

A header row and its separator are not rows. A table with no rows is valid.
Phases appended after `Close the feature` (convergence) follow the same
rules, except `close`.

## Not tested

`## Not tested`, a table `| Id | Reason |`. A row with an empty reason is a
`coverage.sh` violation.
