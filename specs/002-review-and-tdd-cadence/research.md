# Research: Canon TDD layout and a verified, bounded review

Sources, each read 2026-12-01:

- Anthropic, "Best practices for Claude Code", code.claude.com/docs/en/best-practices
- Google, "How to write code review comments",
  google.github.io/eng-practices/review/reviewer/comments.html
- Conventional Comments, conventionalcomments.org
- BMAD Method, "Review a Change", docs.bmad-method.org/build/review-a-change/
- Cursor, "Bugbot is now over 3x faster…", cursor.com/blog/bugbot-updates-june-2026
- Gerrit, "Patch Sets", gerrit-review.googlesource.com/Documentation/concept-patch-sets.html
- Wikipedia, "Fagan inspection" (follow-up phase), en.wikipedia.org/wiki/Fagan_inspection
- arXiv 2604.10508, "How Many Tries Does It Take? Iterative Self-Repair in LLM
  Code Generation", arxiv.org/html/2604.10508
- Kent Beck, "Canon TDD", newsletter.kentbeck.com/p/canon-tdd
- Kiro, "Test Driven Development (TDD) with Kiro", kiro.dev/blog/how-tdd-should-feel/

## R1. Who owns the Canon TDD cycle

**Decision**: the cycle inside a case — the red for the predicted reason, stub
and rerun on a collection error, a test passing before its code, refactoring
on green — is the global instructions' (dotfiles PR #179). The preset owns the
layout of `tasks.md` and states that implement follows its order.

**Why**: feature 001's R12 gave each rule one owner after its eval found core
writing test tasks because the global instructions held tests first. The cycle
applies to every change; only the global instructions see a direct change.
Two copies drift, and neither can show an effect (constitution III).

**Alternatives**: the cycle in the implement fragment too, for projects
without the author's global instructions — rejected for R12's reason; a
project's own rules or constitution state its cycle.

## R2. How `tasks.md` lays out a case

**Decision**: for a story with logic, each acceptance scenario becomes a pair:
a test task whose path is the test file, immediately followed by the
implementation task whose path is the code. A wiring-only story gets no test
tasks. A case found while building is a new pair at the end of its story,
before its close task.

**Why**: Canon TDD: "Mistake: convert all the items on the Test List into
concrete tests, then make them pass one at a time." Alternating pairs make the
order implement follows the order Beck describes.

**Alternatives**: one task per case — rejected: the test and the code would
share a checkbox. A label for test tasks — rejected: core's checklist format
is fixed, and the path already shows it.

## R3. Reproducing a finding

**Decision**: before any fix, a regression test from the reviewer's failing
input, run, failing on an assertion for the reason the finding claims. A
finding about the tests themselves (deleted, skipped, weakened) is reproduced
by the diff lines that show it. Neither → not reproduced.

**Why**: BMAD verifies "the claimed failure at the exact location" before
assigning severity, and dismisses noise "with an explicit recorded reason
rather than silently dropping them". Kiro counts a red only as an assertion
failure, not an import or syntax error.

**Alternatives**: the reviewer reproduces its own findings — rejected: the
reviewer edits nothing, and its claim is what is being checked.

## R4. Severity

**Decision**: from the reproduced impact; it orders the owner's list and gates
no ending (R5).

- **HIGH**: on an input an acceptance scenario uses, a wrong result or an
  unhandled error; on any input, lost or corrupted data, or a security
  exposure.
- **MEDIUM**: on any other input the spec allows, a wrong result or an
  unhandled error; or a test deleted, skipped or weakened.
- **LOW**: no wrong result on any input the spec allows: a misleading message
  or name, dead code, a needless cost.

**Why**: BMAD assigns low, medium or high "based on the verified impact". Tying
HIGH to the acceptance scenarios makes the levels disjoint and decidable.

**Alternatives**: severity gating the ending (1.0's "above LOW fixed") —
rejected, R5.

## R5. How a finding ends: by kind, first that applies

1. Not reproduced, or a preference or style point → **dismissed**, with what
   was run and why.
2. Its regression test also fails at the feature's start, on an assertion for
   the same reason → **deferred** (pre-existing). The feature's start is
   `git merge-base HEAD <default branch>`, the default branch being
   `origin/HEAD` when it resolves, else `git config init.defaultBranch`, else
   `main`. When HEAD is on the default branch itself, the feature's commits
   cannot be told from the start, so the origin is undecided; the test runs in a
   temporary worktree of it (`git worktree add --detach`, removed after),
   with the regression test copied in and the project's setup run there: the
   install command the agent context file names, as the checks are named;
   when it names none, none runs and the test is run with the fast checks'
   command. A test that cannot run there
   because what it calls did not exist, or that fails for another reason, is
   not a reproduction at the start: the defect is the feature's. When the
   setup itself fails, or HEAD is on the default branch, the origin is
   undecided (`undecided` in its row), and the finding ends **decision** with
   that reason. A finding about the tests is the feature's when its diff
   holds the lines that show it.
3. More than one reasonable fix, each deciding behaviour the spec did not →
   **decision**, with the options and a recommendation.
4. Otherwise → **fixed** behind its regression test, at any severity; a
   finding about the tests is fixed by restoring the test. A fix is done when
   the fast checks pass; one still failing them after a second attempt is
   undone and ends **still open** (the global instructions: a third failed fix
   is a design conversation).

A regression test for a finding that is not fixed is removed once its row
records the input, the assertion and the command: kept, it would fail every
later run of the checks, and kept as skipped or expected-to-fail it would be
an escape hatch without a fix in sight.

**Why**: Google labels comments Nit / Optional / FYI so "authors may [not]
interpret all comments as mandatory"; Conventional Comments: a nitpick is
"non-blocking by nature"; Anthropic: "If you fix every finding, you end up with
extra abstraction layers and tests for cases that can't happen"; BMAD: patch /
defer / decision needed, and "bugs introduced by the current change are never
deferred". One test at the feature's start decides introduced against
pre-existing, which "lines the diff changed" could not: a defect on a touched
line may predate the feature.

**Alternatives**: fix every finding; by severity — both rejected above. Origin
by changed lines — rejected: ambiguous on touched lines.

## R6. The combined-diff review and its base

**Decision**: before the first fix of the feature's close, record the base:
the tree of the working copy, written through a throwaway index —

```sh
idx="$(git rev-parse --absolute-git-dir)/feature-cadence.index"
GIT_INDEX_FILE="$idx" git read-tree HEAD
GIT_INDEX_FILE="$idx" git add -A && GIT_INDEX_FILE="$idx" git write-tree
```

(First written with `mktemp` and `rm`; the whole-diff review found that this
needed `rm` and `cp` allowed unscoped in the eval. An index at a fixed path in
the git directory, reset by `read-tree` on each use, needs neither: proved
2026-12-01 in a scratch repository, with a stale untracked file removed between
two uses leaving the base equal to `HEAD^{tree}`.)

— taken after every whole-diff finding is reproduced and has its ending
(so their regression tests are in it) and before the first fix, and written in
`## Review findings`. After the last fix, the combined diff is taken the same
way, ending in `git diff --cached <base>`. One fresh context reviews it, given
the fixed findings and the spec, and is asked: is each fixed finding closed,
did the fixes introduce a defect (any severity, with its failing input). Every
finding it reports ends by R3–R5, once; still open → owner's list. No further
review. None at a story's close.

**Proved** (2026-12-01, git 2.56, scratch repositories): on a clean tree the
base equals `HEAD^{tree}`, including a tracked file that matches `.gitignore`
(without `read-tree HEAD` first it was left out: a fresh-context review found
this, and a scratch run confirmed it); a file created after the base and an
edit to the tracked ignored file both appear in the combined diff; the owner's
index and untracked files are unchanged.

**Why**: Gerrit diffs one patch set against the next; Bugbot reviews "only
what's new since the last review", because a full re-review "can result in
new flags on code it had already reviewed and approved"; Fagan's follow-up
verifies the rework. arXiv 2604.10508: "two repair rounds capture the majority
(76–95%) of achievable gains". Two rounds — the whole diff, then the fixes —
is that shape, and the combined diff sees fixes that interact. No severity
threshold, and no limit on what it may report: an introduced defect is fixed at
any severity (R5), and the round is bounded by running once.

**Alternatives**: per-fix scoped checks (1.0) — blind to interactions.
Re-review until clean — does not end. `git stash create` — prints nothing on a
clean tree, and with `git add -A` it stages the owner's files. A commit — the
preset would commit for the owner.

## R7. Where findings are recorded

**Decision**: `/speckit-tasks` places an empty `## Review findings` section
right after `Close the feature`, before the sections that follow the phases;
converge appends after it. Implement adds a row as each finding ends
(data-model.md) and reports the section at the close.

**Why**: BMAD appends findings to the plan and deferred ones to
`deferred-work.md` "so pre-existing bugs never vanish"; `tasks.md` already
holds converge's `(owner's list)` tasks, so the owner reads one file.

**Alternatives**: a separate file — a second place for the owner's list. The
end of `tasks.md` — converge appends there, after rows already written.

## R8. No eval for 1.1.0

**Decision**: on the owner's decision (2026-12-01), no eval runs. The README
records each changed rule and 1.0's two unmeasured rules as "not run", with
the decision, its date and the metric the next eval uses:

| Rule | Next eval's metric |
|---|---|
| Approvals after specify and plan (1.0) | the step stops and asks, per arm |
| Test tasks in `tasks.md` (1.0, now pairs) | pairs alternate in each story with logic, per arm |
| Implement follows the task order | a case's code is written after its test and before the next test |
| A case found while building, and converge's gap tasks, added as test-then-code pairs (a found case before its story's close) | found cases and gap tasks appear as pairs in the final `tasks.md` |
| Reproduce before fixing | each `fixed` row's test fails before the first edit to its code |
| Ending by kind | rows per ending; introduced defects never deferred |
| Combined-diff review | reviews after the fixes: 1 when something was fixed, else 0 |
| `## Review findings` | present, after the close task, a row per finding |
| Severity by the implementer from reproduced impact, gating nothing (replaces 1.0's reviewer severity and "LOW to the owner's list") | rows' severities against their regression tests; LOW introduced defects fixed |
| Unfixed findings' regression tests removed once recorded | the suite green at the close with deferred or decision rows present |
| A fix done when its test and the fast checks pass, undone after a second failed attempt (replaces 1.0's "at most two fix rounds" with a scoped check) | attempts per fixed or still-open row; 0 fixes left failing |
| "The tests it touches" defined as every test exercising the changed code (implement; 1.0's in-story rule, meaning changed) | pytest runs after a task select the tests of the code it changed |
| A story's close task marked only after its review (implement) | the close task's `[X]` follows its review's last row |
| No `[P]` within a story with logic or a Foundational phase laid out as pairs (tasks, implement) | 0 `[P]` tasks inside such phases; no parallel runs there |
| Pairs are a story's only test tasks; a contract test becomes a case (tasks) | 0 test tasks outside pairs in stories with logic |
| The Foundational phase with logic laid out as pairs (tasks) | pairs in a Foundational phase that parses or computes |
| Setup term, and an environment that cannot run the test at the start making the origin undecided (implement) | rows with origin `undecided` and their reasons |
| Fixes one at a time; the fast checks judged apart from other open findings' regression tests (implement) | 0 fixes undone only because another finding's test was red |
| A converge gap that is an open finding's defect joins it on the owner's list (implement) | 0 gap tasks built for a deferred, decision or still-open row |

This table is the full list of rules 1.1.0 changes or leaves unmeasured; the
README's record has one row per line (SC-004).

The harness's known bias is fixed now. After tasks, the arms run:

- core: `/speckit-implement`, `/speckit-converge`, `/speckit-implement`, as the
  owner's route does without the preset;
- preset: `/speckit-implement`, whose feature close runs converge in a fresh
  context and the reviews.

Both now run converge, the cost 1.0 charged to the preset alone. The reviews
remain the preset's only: they are among the rules being measured. `score.sh`
reads every `transcript-*.jsonl` of a run, so the core arm's converge and
second implement now count among its pytest runs and usage, as intended: the
comparison is of whole routes. Scoring columns for these metrics are left
to that eval: nothing reads them before it.

The eval's allowed tools gain the commands the 1.1.0 close runs, scoped:
`git merge-base`, `worktree`, `read-tree`, `write-tree`, `rev-parse`,
`show-ref`, and `git config init.defaultBranch` alone. Each run works on a
branch `feature`, as a project does: on the default branch every finding's
origin would be undecided. Whether a pattern such as `Bash(git read-tree:*)` admits
a command prefixed by `GIT_INDEX_FILE=` is not tested; the next eval checks it
first, in one headless step.

**Alternatives**: run the eval — the owner declined, for the weekly usage
limit. Leave the bias — the README already names it; the next eval would
repeat it.

## R9. Version

**Decision**: 1.1.0: behaviour changes in the same commands; the manifest's
shape and `requires.speckit_version: ">=1.4.6"` stay.
