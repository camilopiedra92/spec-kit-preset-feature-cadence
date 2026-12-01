# Contract: what changes in the fragments for 1.1.0

Only the tasks and implement fragments change. Specify, plan and converge keep
1.0.2's text. Every fragment keeps its form (001 R5) and its anchors (001 R4);
no new core passage is named, so `tests/anchors.tsv` is unchanged.

## speckit.tasks

- **Replaces** "Tests first": a story with logic of its own is laid out as its
  test list. Each acceptance scenario becomes a pair: a test task whose path is
  the test file, immediately followed by the implementation task whose path is
  the code (R2). It still replaces core's "Tests are OPTIONAL" for such a
  story; a wiring-only story, getters, wrappers and one-line delegations still
  get none.
- **Adds**: a case found while building is added as a new pair at the end of
  its story, before the story's close task (R2).
- **Keeps**: close tasks per story, with or without review, the foundational
  phase's close, the feature's close, and a close task naming no file.

## speckit.implement

- **Inside a story** gains one sentence: the tasks run in the order `tasks.md`
  gives, so a story's cases are built one at a time; the cycle within a case
  is the project's own rules' (R1).
- **A story's close**, step 3: a `with review` close's findings are reproduced
  and end as in "What happens to a finding"; no combined-diff review runs
  there.
- **The feature's close**, steps 4 to 6 become: the whole-diff review; record
  the base and end its findings; if anything was fixed, one combined-diff
  review and its findings ending once; the final full checks and mutation
  check. Converge and the whole-diff review each still run once (R6).
- **"What happens to a finding"** is rewritten: reproduce first (R3);
  severity from reproduced impact with the three definitions (R4); the four
  endings in order (R5); each written as a row of `## Review findings` when it
  ends (R7, data-model.md); the owner's list is the deferred, decision and
  still-open rows plus converge's `(owner's list)` tasks. The scoped check and
  "above LOW / LOW" go.
- **The reviewer's brief** gains: the first line names the review (R8); each
  finding states whether the diff introduced it or it was there before; the
  combined-diff review's brief adds the fixed findings and asks only R6's two
  questions, MEDIUM and above.
- **Keeps**: the terms, the fast and full checks and when each runs, converge
  in a fresh context, the sorting of converge's tasks, "a fresh reviewer asked
  to find problems finds some every time".
