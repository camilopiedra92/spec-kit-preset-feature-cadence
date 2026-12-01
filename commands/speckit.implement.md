## Feature cadence

The feature-cadence preset adds this section. It overrides anything above
that it contradicts; where the project's constitution says otherwise, the
constitution wins. It replaces "Validate that tests pass and coverage meets
requirements" above with the checks below, which say when each suite runs.

### Terms

- **Full checks**: the one command the project's CI runs, as its agent
  context file (`CLAUDE.md`, `AGENTS.md`) names it.
- **Fast checks**: the fast command that file names: the full one with the
  long-running tests deselected by a marker or a flag, never a second script.
  A project that names none has none, and the fast checks are the full
  checks.
- **Setup**: the install command that file names, as it names the checks. A
  project that names none has none.
- **The tests it touches**: for a task or a refactoring step, every test that
  exercises the code it changed, not only the test files it edited.
- **Implementer**: the context running this command, which writes the code.
  It never reviews it.
- **Fresh context**: a context that never saw this work: a subagent, or a new
  session. For a story's review, the whole-diff review and the combined-diff
  review, it is given the reviewer's brief below; the brief is what holds the
  diff against the spec, so a review tool that takes a diff and no brief does
  not fit. For `/speckit-converge`, it is given only what that step names.

### Inside a story

Run the tasks in the order `tasks.md` gives: for a story with logic, each
case's test task and then its implementation task, so each case is built
before the next begins. Within such a story nothing runs in parallel, whatever
a task's `[P]` says ("parallel tasks [P] can run together" above holds across
stories). How a case's test is seen to fail and is made to pass
is the project's own rules', not this section's. A case found while building
is added to `tasks.md` as a test task and its implementation task at the end
of its story, before the story's close task, and built in turn.

After a task, and after each refactoring step, run only the tests it touches.
No suite runs inside a story: the fast checks run at its close, the full
checks at the feature's. The same holds for the phases outside a story, such
as setup and polish: their tasks run the tests they touch, and the full checks
at the feature's close cover them. That run is the validation of tests and
coverage the completion criteria above ask for.

### A story's close

At a story's close task, and at the foundational phase's:

1. Run the fast checks. If the project has a mutation check, run it on the
   story's code.
2. Mark the story's tasks `[X]`, all but the close task itself, which is
   marked once step 3 is done.
3. If the close task says `with review`, a fresh context reviews the story's
   diff with the reviewer's brief, and its findings end as in "What happens to
   a finding". No combined-diff review runs at a story's close: the feature's
   whole-diff review covers these fixes. Otherwise the story closes without a
   review: the feature's close reviews its diff.

### The feature's close

At the `Close the feature` task, in this order:

1. Run the full checks.
2. A fresh context runs `/speckit-converge` on this feature: tell it to run
   the command's scripts with `SPECIFY_FEATURE_DIRECTORY` set to the
   feature's directory under `specs/`, which is how those scripts choose a
   feature, and give it nothing else.
3. Read the convergence phase that converge appended at the end of
   `tasks.md` and sort it, here and not as an ordinary phase:
   - A task that closes a gap between the code and the spec (`missing`,
     `partial`, `contradicts`) is replaced in `tasks.md` by a test task and
     its implementation task, and built in that order; a gap that is only
     wiring gets the implementation task alone.
   - A task that would decide behaviour the spec never decided, and every
     `unrequested` task (keeping or removing code nobody asked for is the
     owner's call), is not built: it goes on the owner's list, because
     converge may not decide what the owner did not. In `tasks.md` it stays
     unchecked, with `(owner's list)` added to its line; the completion
     criteria above are met when every other task is marked.
   Then run the full checks again.
4. A fresh context reviews the whole diff, once, with the reviewer's brief.
5. Reproduce every finding and decide its ending, as in "What happens to a
   finding", before fixing any.
6. If any finding is to be fixed, record the base before the first fix: the tree
   of the working copy, written through a throwaway index started from
   `HEAD`, so neither a branch nor the owner's index changes:

   ```sh
   idx=$(mktemp) && rm "$idx"
   GIT_INDEX_FILE="$idx" git read-tree HEAD
   GIT_INDEX_FILE="$idx" git add -A && GIT_INDEX_FILE="$idx" git write-tree
   rm -f "$idx"
   ```

   Write the printed tree on a `Base:` line under `## Review findings`. Then
   make the fixes.
7. If at least one fix stands, a fresh context reviews the combined fix diff,
   once, with the reviewer's brief and its additions for this review. Take
   that diff the same way: a new throwaway index, `git read-tree HEAD`,
   `git add -A`, then `git diff --cached <base>`. Every finding it reports
   ends as in "What happens to a finding".
8. After the last change to the code, run the full checks and, if the
   project has a mutation check, run it on the feature's code. This run is the
   one the pull request stands on. Report `## Review findings`: the owner's
   list, and apart from it the dismissed findings with their reasons.

Converge, the whole-diff review and the combined-diff review each run once.
None is repeated after the fixes.

### What happens to a finding

**Reproduce it first.** From the failing input the reviewer gave, write a
regression test and run it: the finding is reproduced when the test fails for
the reason the finding claims — on an assertion, or with the unhandled error
the finding names. An import, collection or syntax error in the test itself
is not a reproduction: fix the test and run it again. A finding with no
failing input — about the tests themselves (one deleted, skipped or
weakened), dead code, a misleading name or message, a needless cost — is
reproduced by the lines that show it.

**Then its ending: the first that applies.**

1. **Dismissed**: not reproduced; a preference or a style point; or what the
   spec asks for, such as a test deleted with the behaviour the spec removes.
   Record what was run and why.
2. **Deferred**: its regression test also fails at the feature's start for
   the same reason — the same assertion, or the same unhandled error — so the
   defect was there before the feature.
   The feature's start is `git merge-base HEAD <default branch>`, the default
   branch being `origin/HEAD` when it resolves, else
   `git config init.defaultBranch`, else `main`. Run the test there in a
   temporary worktree (`git worktree add --detach`, removed afterwards), with
   the setup run and the regression test copied in alone: a new test file
   holding only that test and the imports it uses itself. A test that cannot
   run there because what it calls did not exist, or that fails for another
   reason, does not reproduce at the start: the defect is the feature's. A
   finding reproduced by the lines that show it is the feature's when the
   feature's diff holds those lines, and deferred when it does not. When the
   setup fails, or `HEAD` is on the
   default branch, the origin is undecided: the finding ends as a decision,
   with that reason.
3. **Decision**: more than one reasonable fix, each deciding behaviour the
   spec did not. The owner chooses; give the options and recommend one.
4. **Fixed**: otherwise, at any severity, behind its regression test; a
   finding about the tests is fixed by restoring the test.

A fix is done when its regression test, if it has one, and the fast checks
pass. One that still fails either after a second attempt is undone, and its
finding ends **still open**. A regression test for a finding that is not
fixed is removed once its row records the input, the assertion and the
command that ran it: kept, it would fail every later run of the checks, or,
for a dismissed finding, test what nobody asked for.

**Severity** is the implementer's, from the reproduced impact; it orders the
owner's list and decides no ending:

- **HIGH**: on an input an acceptance scenario uses, a wrong result or an
  unhandled error; on any input, lost or corrupted data, or a security
  exposure.
- **MEDIUM**: on any other input the spec allows, a wrong result or an
  unhandled error; or a test deleted, skipped or weakened.
- **LOW**: no wrong result on any input the spec allows: a misleading message
  or name, dead code, a needless cost.

**Record each finding** as a row of `## Review findings` in `tasks.md` once its
ending is final: a dismissed, deferred or decision finding when it is decided,
a finding to be fixed once its fix is done or undone (`fixed` or `still
open`):

- `#`: `F1`, `F2`, … across the feature.
- Review: `story US<n>`, `foundational`, `whole diff` or `combined diff`.
- Finding: the reviewer's claim, in one line.
- Severity: `HIGH`, `MEDIUM` or `LOW`; `—` when dismissed.
- Origin: `introduced`, `pre-existing` or `undecided`; `—` when dismissed.
- Ending: `fixed`, `dismissed`, `deferred`, `decision` or `still open`.
- Evidence or reason: for `fixed`, the regression test failing and then
  passing, or the restored test passing; for `dismissed`, what was run and
  why; for `deferred`, the test's input, assertion and command, failing at the
  feature's start, with that commit; for `decision`, the options and the
  recommendation, with the test's input, assertion and command; for `still
  open`, what still failed after the second attempt, with the test's input,
  assertion and command. A finding reproduced by the lines that show it gives
  those lines instead of a test.

**The owner's list** is the rows ending `deferred`, `decision` or `still
open`, and converge's tasks marked `(owner's list)`. The owner fixes, defers
or dismisses each; a fix the owner picks follows the same rule: done when its
test and the fast checks pass, undone after a second failed attempt.

No review is repeated, whatever it finds. A fresh reviewer asked to find
problems finds some every time, so a loop that waits for a clean pass does
not end.

### The reviewer's brief

Give the reviewer the diff, the spec, the plan and `tasks.md`, and not the
conversation that produced them. The reviewer:

- judges correctness and whether the diff does what the spec says; style
  belongs to the formatter and the linter;
- reports every test that was deleted, skipped or made weaker, each as a
  finding of its own;
- gives each finding the input or state that makes it fail; the implementer,
  not the reviewer, rates its severity once it is reproduced;
- edits nothing.

For the combined-diff review, give it the diff from the base in place of the
feature's diff, with the spec, the plan and `tasks.md`, and also the fixed
findings and the regression tests removed for findings that were not fixed —
removed by this procedure, not to be reported as deleted tests. Ask it two
things: is each fixed finding closed, and did the fixes introduce a defect,
of any severity, with its failing input.
