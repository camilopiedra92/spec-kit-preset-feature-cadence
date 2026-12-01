# Contract: what changes in the fragments for 1.1.0

Only the tasks and implement fragments change; specify, plan and converge keep
1.0.2's text. Every fragment keeps its form (001 R5) and anchors (001 R4).
Two core passages are named and anchored in `tests/anchors.tsv` (US1's story
review): `speckit.tasks`'s "Within each story: Tests (if requested) → Models →
Services → Endpoints → Integration", which pairs replace for a story with
logic, and `speckit.implement`'s "parallel tasks [P] can run together", which
no longer holds within such a story.

## Manifest descriptions (`preset.yml`)

- `preset.description`: "What runs when in a Spec Kit feature: the owner's
  approval of spec and plan, a test task then its code per case, checks per
  task, story and feature, findings reproduced and ended by kind, and one
  review of the combined fixes at the close"
- `speckit.tasks`: "A story's cases as test-then-code pairs; a close task per
  story, with or without review, one for the feature, and the Review findings
  section after it"
- `speckit.implement`: "Tasks in order, the tests a task touches, fast checks
  per story, findings reproduced and ended by kind, one combined-diff review,
  and the feature's close"

## speckit.tasks

- **Replaces** "Tests first": a story with logic is laid out as its test list,
  each acceptance scenario a test task (path: the test file) immediately
  followed by its implementation task (path: the code) (R2). It still replaces
  core's "Tests are OPTIONAL" for such a story; a wiring-only story, getters,
  wrappers and one-line delegations get none.
- **Adds**: right after `Close the feature`, an empty `## Review findings`
  section with exactly this header row and separator (R7):
  `| # | Review | Finding | Severity | Origin | Ending | Evidence or reason |`
  and `|---|---|---|---|---|---|---|`.
- **Keeps**: close tasks per story with or without review, the foundational
  phase's close, the feature's close, a close task naming no file, and what a
  close runs being implement's.

## speckit.implement

- **Inside a story** gains: tasks run in `tasks.md`'s order, so each case is
  built before the next; a case found while building is added as a pair at the
  end of its story, before its close task (R2). The cycle within a case is the
  project's own rules' and is not restated (R1). "After each refactoring step,
  run only the tests it touches" stays: it says which tests run, the preset's
  rule, not how a case is made to pass.
- **Terms**, "Fresh context": the brief goes to a story's review, the
  whole-diff review and the combined-diff review; the scoped check goes.
  **Terms** gains "Setup": the install command the agent context file names,
  as it names the checks; none when it names none.
- **Inside a story** and converge's sorting: a found case and a gap task are
  pairs (the row "A case found while building…" of research R8).
- **Sorting converge's tasks**: "is built, tests first" becomes "is built as a
  test task and its implementation task".
- **A story's close**, step 3: a `with review` close's findings end as in "What
  happens to a finding"; no combined-diff review runs there.
- **The feature's close**, after converge and the whole-diff review: reproduce
  every finding and give it its ending; if any ends fixed, record the base
  (R6), then fix them; if anything was fixed, one combined-diff review, its
  findings ending once; then the final full checks and mutation check.
  Converge and the whole-diff review each still run once.
- **"What happens to a finding"** is rewritten: reproduce first (R3); the four
  endings in R5's order with the run at the feature's start; severity from
  reproduced impact, defined, gating nothing (R4); fixes one at a time, each
  done when its test passes and the fast checks fail on nothing but the other
  open findings' regression tests, each for its recorded reason, undone after
  a second failed attempt (still open); a converge gap that is an open
  finding's defect joins it on the owner's list; a Foundational phase with
  logic laid out as pairs (tasks) and run in order (implement); a regression
  test for a finding not fixed removed once its row records it; each finding a
  row of `## Review findings` with data-model.md's fields and their allowed
  values; the owner's list as defined there, reported with the section at the
  close; a fix the owner later picks follows the same attempts rule. The scoped
  check and "above LOW / LOW" go.
- **The reviewer's brief**: the reviewer no longer assigns severity; it gives
  each finding the input or state that makes it fail, and the implementer
  rates it (R4). The combined-diff review gets the whole brief plus the diff
  from the base, the fixed findings, the regression tests removed under the
  unfixed-findings rule (not to be reported as deleted tests), and R6's two
  questions.
- **Owner-picked fixes of 1.0.2 text** (F16, F17 in `tasks.md`): Terms
  defines "the tests it touches" as every test exercising the changed code; a
  story's close marks all its tasks but the close task, which is marked after
  its review.
- **Keeps**: the terms, the fast and full checks and when each runs, converge
  in a fresh context, the sorting of converge's tasks, "a fresh reviewer asked
  to find problems finds some every time".
