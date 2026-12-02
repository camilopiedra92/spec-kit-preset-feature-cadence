# Research: A lean cadence for spec-driven development with agents

Sources read 2026-12-01. Each decision names what it rests on; the README's
Sources carries the same citations per rule (constitution III).

## R1. Which commands the preset appends to

**Decision**: `speckit.tasks`, `speckit.implement`, `speckit.converge`. The
`speckit.specify` and `speckit.plan` fragments are deleted.

**Rationale**: core does not chain commands: the owner runs each one, so the
approval of the spec and of the plan happens when the owner chooses to run the
next. The 1.x fragments only added a ten-line summary and a wait.

**Alternatives**: keep them for the summary — rejected: a convenience that
costs a fragment, an anchor and a description check per command.

## R2. Tasks as test-first slices

**Decision**: one task per slice of behaviour (one acceptance scenario or a
few related ones), listing the ids of the cases it covers; tests required for
code with logic of its own; no `[P]` inside a story; a close task per story
saying whether it gets a review (none when the feature has one story); a
`Close the feature` task.

**Rationale**: Kent Beck, "Canon TDD": writing every test before any passes
is a mistake, since the first to pass can reshape what the rest assumed.
Superpowers' `writing-plans` and Matt Pocock's TDD skill put the failing
test, its run and the code inside one task ("one test, one implementation,
repeat"). "On the risk of coding before testing" (2026): tests written after
faulty code detect 14% of faults against 25% for tests written independently,
so cases come from the spec before the code.

**Alternatives**: 1.2.0's test-task/implementation-task pairs — rejected:
twice the tasks, and the cycle written into the file's format. Core's layout,
all of a story's tests then its code — rejected by Canon TDD.

## R3. A story's review: scoped, two verdicts, capped

**Decision**: at a story's close, after the fast checks, a fresh context
reviews that story's diff only, with two verdicts (meets the story's
acceptance scenarios; is correct) and every test deleted, skipped or
weakened reported. Reproduced HIGH and MEDIUM findings are fixed behind a
regression test; a fresh re-check reviews only the fixes' diff; at most two
fix rounds. A LOW finding is fixed in the same round when its fix changes no
behaviour, and otherwise closed with its reason; the owner's list holds only
decisions: findings still open after two rounds and findings whose fix would
decide behaviour the spec did not.

**Rationale**: Chroma, "Context Rot" (2025): all 18 models tested, Claude
included, lose accuracy as input grows, so smaller diffs are reviewed better.
Superpowers' `subagent-driven-development`: task-scoped reviews with a
spec-compliance and a quality verdict, a capped fix loop, one final review.
Google, "The Standard of Code Review": approve once the change improves code
health even if not perfect; a comment marked "Nit:" is optional for the
author, who decides whether to fix it. Anthropic, Claude Code best
practices: a reviewer asked to find problems "will always find something".
arXiv 2604.10508: two repair rounds capture 76–95% of the achievable gain.
Kent Beck, "Augmented Coding": an agent deleting or disabling tests is a
warning sign.

**Alternatives**: one review at the feature's close only (dotfiles #169) —
rejected: one large diff, against the evidence above. A review per story
repeated until nothing is above LOW (dotfiles #141) — rejected: each round
reviewed the whole diff again and always found something (12 converge passes
over 6 features in `ha`, dotfiles `d650a75`). Every LOW to the owner's list
(this spec's first draft) — rejected on its first use, in this feature's
foundational close: none of its three LOW findings needed the owner (one a
later task covered, one not a defect, one an untracked local directory).

## R4. Reproduce before deciding

**Decision**: a finding is reproduced before it is rated: by a regression
test failing for the reason claimed, or, with no failing input, by the lines
that show it. Unreproduced findings are dismissed with what was run.

**Rationale**: BMAD, "Review a Change": verify the claimed failure before
rating it. The regression test is also what proves the fix.

**Alternatives**: 1.2.0's endings by kind with an origin check at the
feature's start in a temporary worktree — rejected: a procedure whose only
outcome is a label on the owner's list.

## R5. The feature's close: converge once, one whole-branch review

**Decision**: full checks; converge once in a fresh context; build the gaps
the spec decides; `unrequested` gaps and gaps deciding behaviour the spec did
not go to the owner; one whole-branch review in a fresh context, on what the
story reviews could not see; one fix wave with its re-check; full checks;
report the owner's list. Converge hands back to the close and recommends no
follow-up converge.

**Rationale**: converge (core skill) compares the code with spec, plan and
tasks and only appends tasks; on converged it recommends "proceeding to
review", the order this keeps. Core's own handoff recommends a follow-up
converge, a loop with no stop of its own (the incident in R3). Superpowers
ends with one whole-branch review and "its single fix wave".

**Alternatives**: converge repeated until it reports converged (core's
README) — rejected for the loop. No converge, review only — rejected: nothing
else holds the whole feature against the spec.

## R6. A commit per task

**Decision**: each task is committed when its cases pass, its message
starting with the task id; each fix with its finding's regression test. A
story's diff runs from the parent of its first task's commit to the last
commit before its review (EC-006). Amended during the US2 review: "since the
previous close's commit" had no base for the first story, and a close makes
no commit of its own.

**Rationale**: a story's review needs that story's diff. Superpowers commits
per task; 1.2.0 needed a throwaway git index to take a diff without commits.

**Alternatives**: 1.2.0's throwaway-index base — rejected as a workaround for
the missing commits.

## R7. Repository layout and checks

**Decision**: keep `main`'s layout (`commands/` at the root). Keep
`tests/compose.sh` and `tests/compose-test.sh` as they are; `tests/anchors.tsv`
lists only the core passages the new fragments refer to. Delete
`tests/eval.sh`, `eval-test.sh`, `score.sh`, `score-test.sh`,
`tests/fixtures/` and the `.gitignore` entry for `eval-runs/`.

**Rationale**: `compose.sh` already fails on each case of FR-014 (install,
fragment at the end, description unchanged, anchors present) and
`compose-test.sh` has seen each refusal go red. Constitution 2.0.0 no longer
requires evals; behaviour is checked by reading the composed skills and by
one real feature (quickstart).

**Alternatives**: rewrite `compose.sh` smaller — rejected: churn with no
failure it would catch that it does not. 003's `preset/` layout and extension
— archived with 003.

## R8. Version

**Decision**: 2.0.0 (MAJOR): fragments removed, the `## Review findings`
table and the task pairs no longer written. `requires.speckit_version` stays
`>=1.4.6`.

**Alternatives**: 1.3.0 — rejected: a project's `tasks.md` and its close
change shape.
