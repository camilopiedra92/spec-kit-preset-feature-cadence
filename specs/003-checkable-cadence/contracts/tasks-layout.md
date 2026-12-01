# Contract: the layout of `tasks.md`, version 2

What `/speckit-tasks` writes and the extension's commands read. A line not
described here is prose and is ignored, so blank lines, prose and indented
sub-bullets between two tasks do not separate them. A trailing carriage
return is stripped from every line, and a last line with no newline is read.

## Declaration

`**Layout**: feature-cadence 2`, in the header, before the first `## `.

Version 1 is the layout preset 1.x wrote, which declares nothing. The
version rises when a rule is added or tightened so that a file valid before
could fail. A command checks each version it knows by that version's rules;
this release knows 2.

## Phases

A phase is a second-level heading starting `## Phase`. It is a **story
phase** when its heading contains `User Story <n>`, the **foundational
phase** when it contains `Foundational`. A phase runs to the next
second-level heading. A phase after the `Close the feature` task is a
**convergence phase**, whatever its heading says.

## Tasks

A task is a line starting at column one, `- [ ] T<nnn> …` or `- [x] T<nnn> …`
(`X` accepted). After the id, in order, each optional: `[P]`, `[US<n>]`. What
follows the markers is the task's text.

| Kind | Its text | Example |
|---|---|---|
| Test task | starts `Test `; well formed as `Test <id>[, <id>…]: <what> in <path>` | `- [ ] T010 [US1] Test US1-AS2, FR-002: a pair out of order is named in tests/check-tasks-test.sh` |
| Implementation task | the task directly after a test task; well formed as `Pass T<nnn> in <path>` | `- [ ] T011 [US1] Pass T010 in extension/scripts/bash/check-tasks.sh` |
| Close task | starts `Close ` | `- [ ] T020 [US1] Close User Story 1 (deliverable on its own): …` |
| Owner's-list task | contains `(owner's list)` | |
| Other task | anything else | `- [ ] T019 [US1] Wire check-tasks.sh into extension.yml` |

A task has one kind, the first that applies of: owner's-list, close, test,
implementation, other. So a test task directly after a test task is a test
task: the first has no implementation task, and `pair` reports the second's
line.

`<path>` is what follows the last ` in ` of the line, a path with no spaces.
`<id>` is `US<n>-AS<m>`, `EC-<nnn>` or `FR-<nnn>`. A test task names every id
its test exercises: its case, and each requirement that case exercises.
Several test tasks may name one path: a test file grows a case at a time.

A story's close task carries `(deliverable on its own)` after the story's
name when no later story is needed for it, and nothing otherwise. It is for
the person and the agent; no command reads it.

A phase is **laid out as pairs** when it holds a test task. A story phase
with none is valid for `check-tasks.sh`: its ids must then be in `## Not
tested`, which `coverage.sh` enforces.

## Rules `check-tasks.sh` enforces

Each violation prints `<file>:<line>: <rule>: <detail>`.

| Rule | Violation | Line reported |
|---|---|---|
| `test-task` | A test task that is not well formed: no id, an id of no known form, or no path. | the task |
| `pair` | The task directly after a test task is not well formed as its implementation task, or names another `T<nnn>`; a test task is the last task of its phase; a task well formed as `Pass T<nnn> in <path>` that does not directly follow test task `T<nnn>`, in any phase. | the task after the test task; the test task when it is the last; the stray `Pass` task |
| `order` | In a phase laid out as pairs, an other task before the phase's last pair. | the task |
| `parallel` | `[P]` on any task of a phase laid out as pairs. | the task |
| `close` | A story phase or the foundational phase whose last task is not a close task; no task starting `Close the feature`. | the phase's heading; line 1 for the feature |
| `findings` | No `## Review findings` after the `Close the feature` task; a row that breaks the table below, or whose evidence cell is empty. | the `Close the feature` task; the row |
| `owner` | An owner's-list task that is checked. | the task |

Convergence phases follow every rule but `close`.

### Review findings rows

The columns are the implement fragment's ("Record each finding"): `#`,
Review, Finding, Severity, Origin, Ending, Evidence or reason. A header row
and its separator are not rows. A table with no rows is valid.

| Ending | Severity | Origin |
|---|---|---|
| `dismissed` | `—` | `—` |
| `deferred` | `HIGH`, `MEDIUM` or `LOW` | `pre-existing` |
| `fixed`, `decision`, `still open` | `HIGH`, `MEDIUM` or `LOW` | `introduced`, `pre-existing` or `undecided` |

The fragment states the same table; `tests/check-tasks-test.sh` compares the
two, so neither moves alone.

## Not tested

`## Not tested`, a table `| Id | Reason |`, one id per row. A row with an
empty reason is a `coverage.sh` violation.
