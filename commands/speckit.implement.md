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

### The feature's close

At the `Close the feature` task, in this order:

1. Run the full checks.
2. A fresh context runs `/speckit-converge`.
3. Read what converge appended and sort it. A task that closes a gap between
   the code and the spec is built, tests first as inside a story. A task that
   would decide behaviour the spec never decided is not built: it goes on the
   owner's list, because converge may not decide what the owner did not. Then
   run the full checks again.
4. A fresh context reviews the whole diff, once, with the reviewer's brief.
5. Its findings end as in "What happens to a finding".
6. After the last change to the code, run the full checks and, if the
   project has a mutation check, run it on the feature's code. This run is the
   one the pull request stands on.

Converge and the whole-diff review each run once. Neither is repeated after
the fixes.

### What happens to a finding

- **Above LOW**: fix it. Each fix then gets a scoped check in a fresh
  context, given the finding and the fix's diff, which answers two questions
  only: is the finding closed, and did the fix break what it touched.
  - Closed and nothing broken: done.
  - Not closed, or the fix broke something it touched: fix that, once, and
    the scoped check runs again. What it still reports goes on the owner's
    list.
  - The scoped check raises nothing else: what it notices outside the finding
    and the fix is not reported.
- **LOW**: on the owner's list.

The owner's list also holds what a second scoped check left open and the
undecided tasks from converge. Report it at the end; the owner fixes, defers
or dismisses each item, and a fix the owner picks gets the same scoped check.

There is no further full review. A fresh reviewer asked to find problems
finds some every time, so a loop that waits for a clean pass does not end.

### The reviewer's brief

Give the reviewer the diff, the spec, the plan and `tasks.md`, and not the
conversation that produced them. The reviewer:

- judges correctness and whether the diff does what the spec says; style
  belongs to the formatter and the linter;
- reports every test that was deleted, skipped or made weaker, each as a
  finding of its own;
- gives each finding a severity, and the input or state that makes it fail;
- edits nothing.
