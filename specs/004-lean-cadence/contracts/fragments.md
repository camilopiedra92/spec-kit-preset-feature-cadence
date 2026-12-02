# Contract: the fragments of 2.0.0

What each fragment carries, the requirement it meets, its source (research
entry) and the core passage it refers to, which goes in `tests/anchors.tsv`.
Every fragment starts with `## Feature cadence`, carries no frontmatter, and
says that where the project's constitution says otherwise, the constitution
wins. Budget: tasks ≤ 35 lines, implement ≤ 70, converge ≤ 12 (SC-001).

## `speckit.tasks`

| Rule | FR | Source | Core passage referred to |
|---|---|---|---|
| Tests are required for code with logic of its own; which code is the project's rule, default "a branch, a computation, a parse or a state change; not wiring, getters, wrappers or one-line delegations" | FR-001 | R2 | `Tests are OPTIONAL` |
| A story with logic is laid out as one task per slice of behaviour, each listing the ids of the cases it covers (`US<n>-AS<m>`, `EC-<nnn>`); the task's path is its code, its test file named with its cases | FR-002 | R2 | `Within each story: Tests (if requested) → Models → Services → Endpoints → Integration` |
| No task inside a story is marked `[P]`, and its parallel example says it has none | FR-003 | R2 | `Create parallel execution examples per user story` |
| Each story ends with `Close US<n> with review` or `without review`: with review unless the feature has a single story | FR-003 | R3 | — |
| After the final phase comes `Close the feature`, no story label | FR-003 | R5 | — |
| A close task names no file: the one exception to the checklist format | FR-003 | R5 | `Checklist Format (REQUIRED)` |

Example of a slice:

```markdown
- [ ] T012 [US1] Reject an expired token in src/auth/token.py
      Cases (tests/auth/test_token.py): US1-AS2 expired → 401; EC-003 expiring now → 401
```

## `speckit.implement`

| Rule | FR | Source | Core passage referred to |
|---|---|---|---|
| Tasks run in order; nothing inside a story runs in parallel | FR-003 | R2 | `parallel tasks [P] can run together` |
| Each case is built test-first by the project's test rules; default when it states none: write the case's test, see it fail for the reason the case predicts, write the simplest code that passes, refactor on green | FR-004 | R2 | — |
| Each task is committed when its cases pass, message starting with its id; each fix with its regression test | FR-005, EC-006 | R6 | — |
| The fast and full checks are the commands the agent context file names; with no fast command, the fast checks are the full ones | FR-005, EC-001 | R3 | `Validate that tests pass and coverage meets requirements` (replaced by the closes) |
| Story close: fast checks; if `with review`, a fresh context gets the story's diff (from the parent of its first task's commit to the last commit before the review), the spec, the plan and `tasks.md`, not the conversation, and returns two verdicts and every test deleted, skipped or weakened, each finding with its failing input; it edits nothing | FR-005 | R3 | — |
| Findings: reproduced first (a regression test failing for the reason claimed, or the lines that show it); unreproduced → dismissed with what was run; rated HIGH (wrong result or error on an acceptance scenario's input; lost data; security), MEDIUM (wrong result or error on other allowed input; a test weakened), LOW (no wrong result) | FR-006 | R3, R4 | — |
| HIGH and MEDIUM fixed behind the regression test, a weakened test fixed by restoring it; then a fresh context re-checks only the fixes' diff: each finding closed? anything broken? nothing new elsewhere; at most two rounds; a fix still failing is undone; a LOW fixed in the same round when its fix changes no behaviour, else closed with its reason in the report; still-open findings and those deciding behaviour the spec did not go to the owner's list | FR-006, FR-007, EC-005 | R3 | — |
| Feature close, in order: full checks; converge once in a fresh context; its `missing`/`partial`/`contradicts` gaps the spec decides built test-first; `unrequested` and undecided gaps left unchecked with `(owner's list)`; one whole-branch review in a fresh context on cross-story integration and code added at the close; one fix wave and its re-check; full checks; report the owner's list | FR-008, FR-009, FR-011, EC-004 | R5 | `All tasks in tasks.md completed and marked` (met when every task not on the owner's list is marked) |
| No review runs twice on the same diff; converge and the whole-branch review run once | FR-010 | R3, R5 | — |

## `speckit.converge`

| Rule | FR | Source | Core passage referred to |
|---|---|---|---|
| Runs once per feature, started by the feature's close in a fresh context, which meets the requirement that implement has run | FR-012 | R5 | `MUST run only after` |
| Leaves close tasks out of its inventory | FR-012 | R5 | — |
| Hands back to the close; recommends no follow-up converge | FR-012 | R5 | `a follow-up converge` |

## `preset.yml`

`version: "2.0.0"`; three templates, each `type: command`, `strategy:
append`; descriptions restating the three fragments in one line each;
`requires.speckit_version: ">=1.4.6"`.
