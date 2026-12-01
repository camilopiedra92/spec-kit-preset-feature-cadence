## Feature cadence

The feature-cadence preset adds this section. It overrides anything above
that it contradicts; where the project's constitution says otherwise, the
constitution wins. It replaces "Validate that tests pass and coverage meets
requirements" above with the checks below, which say when each suite runs.

### Terms

- **Full checks**: the one command the project's CI runs, as its agent
  context file (`CLAUDE.md`, `AGENTS.md`) names it.
- **Fast checks**: the fast command that file names: the full one with the
  long-running tests deselected by a marker or a flag. A project that names
  none has none, and the fast checks are the full checks.
- **Implementer**: the context running this command, which writes the code.
  It never reviews it.
- **Fresh context**: a context that never saw this work: a subagent, or a new
  session. For a story's review and the whole-diff review, it is given the
  reviewer's brief below; the brief is what holds the diff against the spec,
  so a review tool that takes a diff and no brief does not fit. For
  `/speckit-converge` and the scoped check of a fix, it is given only what
  that step names.

### Inside a story

1. Run the story's test tasks once, before its code exists. Each test must
   fail for the reason its case predicts; one that fails on a missing name
   proves only collection, so stub the name and rerun. A test that passes
   guards behaviour that already exists: keep it only once that code, broken
   by hand, turns it red; otherwise tighten it or drop it.
2. Build each task with the simplest code that passes its tests. After the
   task, run the tests it touches.
3. Refactor on green. After each refactoring step, run the tests it touches.

No suite runs inside a story: the fast checks run at its close, the full
checks at the feature's.

### A story's close

At a story's close task:

1. Run the fast checks. If the project has a mutation check, run it on the
   story's code.
2. Mark the story's tasks `[X]`.
3. If the close task says `with review`, a fresh context reviews the story's
   diff with the reviewer's brief, and its findings end as in "What happens to
   a finding". Otherwise the story closes without a review: the feature's
   close reviews its diff.
