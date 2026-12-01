# Contract: the five fragments

What each fragment must say, and the core passages it builds on. A fragment is
plain Markdown with no frontmatter, appended to the core skill; it opens with
`## Feature cadence` and one sentence: it adds to the command above, overrides
what it contradicts above, and yields to the project's constitution (R5).

Rules are the skill's, as merged in dotfiles PR #173, placed by research R2.
Wording may tighten; meaning may not change without an eval run (constitution III).

## speckit.specify

- Anchor: `Readiness for the next phase`.
- Ends the command with a summary of at most ten lines — what will be built,
  the decisions taken, what was left out — and asks the owner to approve the
  spec. `/speckit-plan` does not run until the owner approves.

## speckit.plan

- Anchor: `Command ends after Phase 1 design`.
- The same summary and stop, for the plan; `/speckit-tasks` waits for approval.

## speckit.tasks

- Anchors: `Tests are OPTIONAL`, `Final Phase: Polish & cross-cutting concerns`.
- A story with logic of its own (a branch, a computation, a parse, a state
  change) gets test tasks before its implementation tasks, whatever the spec
  says about tests; a wiring-only story gets none.
- Each story ends with a close task, marked `with review` when later stories
  build on it (a foundational phase, or a story defining an interface, a
  schema or a contract another story consumes) and `without review` otherwise.
- After the final phase comes the feature's close, and converge's tasks below it; what a close runs is
  `/speckit-implement`'s, so the tasks name it and do not restate it.

## speckit.implement

- Anchors: `Validate that tests pass and coverage meets requirements`,
  `mark the task off as [X]`.
- Terms: full checks, fast checks, implementer, fresh context (with which
  kind of fresh context fits which job, and why `/code-review` fits neither a
  story's review nor a scoped check).
- Inside a story: the tests a task or a refactoring step touches; no suite
  inside a story. The red run, simplest code and refactoring on green belong
  to the global instructions (research R12), not this fragment.
- A story's close: fast checks, mutation check if the project has one, mark
  the tasks, a fresh-context review only when the close task says `with review`.
- The feature's close, in order: full checks; a fresh context runs
  `/speckit-converge`; sort what it appended (gaps built tests first;
  undecided behaviour to the owner's list); full checks; one whole-diff review
  with the brief; findings; final full checks and mutation check. Converge
  and the review each run once.
- How a finding ends: above LOW fixed, one scoped check, one more fix at
  most, the rest to the owner's list; LOW to the owner's list; no further full
  review.
- The reviewer's brief: diff, spec, plan, tasks, not the conversation;
  correctness against the spec; every deleted, skipped or weakened test as its
  own finding; severity and failing input per finding; edits nothing.

## speckit.converge

- Anchors: `a follow-up converge`, `MUST run only after`, `Build the Intent
  Inventory`.
- Runs once per feature, at its close, in a fresh context; started from the
  close, implement counts as having run, and the close tasks stay out of its
  inventory. Its handoff is back to the implementer's close; it does not
  recommend a second converge run.
