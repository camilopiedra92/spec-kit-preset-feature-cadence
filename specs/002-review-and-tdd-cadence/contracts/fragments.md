# Contract: what changes in the fragments for 1.1.0

Only the tasks and implement fragments change; specify, plan and converge keep
1.0.2's text. Every fragment keeps its form (001 R5) and anchors (001 R4); no
new core passage is named, so `tests/anchors.tsv` is unchanged.

## speckit.tasks

- **Replaces** "Tests first": a story with logic is laid out as its test list,
  each acceptance scenario a test task (path: the test file) immediately
  followed by its implementation task (path: the code) (R2). It still replaces
  core's "Tests are OPTIONAL" for such a story; a wiring-only story, getters,
  wrappers and one-line delegations get none.
- **Adds**: right after `Close the feature`, an empty `## Review findings`
  section with the table header of data-model.md (R7).
- **Keeps**: close tasks per story with or without review, the foundational
  phase's close, the feature's close, a close task naming no file, and what a
  close runs being implement's.

## speckit.implement

- **Inside a story** gains: tasks run in `tasks.md`'s order, so each case is
  built before the next; a case found while building is added as a pair at the
  end of its story, before its close task (R2). The cycle within a case is the
  project's own rules' and is not restated (R1).
- **A story's close**, step 3: a `with review` close's findings end as in "What
  happens to a finding"; no combined-diff review runs there.
- **The feature's close**, after converge and the whole-diff review: reproduce
  every finding and give it its ending; if any ends fixed, record the base
  (R6), then fix them; if anything was fixed, one combined-diff review, its
  findings ending once; then the final full checks and mutation check.
  Converge and the whole-diff review each still run once.
- **"What happens to a finding"** is rewritten: reproduce first (R3); the four
  endings in R5's order with the run at the feature's start; severity from
  reproduced impact, defined, gating nothing (R4); a fix is done when the fast
  checks pass, undone after a second failed attempt (still open); a regression
  test for a finding not fixed removed once its row records it; each finding a
  row of `## Review findings` (data-model.md); the owner's list as defined
  there. The scoped check and "above LOW / LOW" go.
- **The reviewer's brief** keeps its rules and gains, for the combined-diff
  review: the diff from the base, the fixed findings and the spec, and only
  R6's two questions.
- **Keeps**: the terms, the fast and full checks and when each runs, converge
  in a fresh context, the sorting of converge's tasks, "a fresh reviewer asked
  to find problems finds some every time".
