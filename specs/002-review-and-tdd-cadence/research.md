# Research: Canon TDD cycle and a verified, bounded review

Sources read 2026-12-01, cited where a decision rests on them: Anthropic,
Claude Code best practices (code.claude.com/docs/en/best-practices); Google
eng-practices, "How to write code review comments"; Conventional Comments
(conventionalcomments.org); BMAD, "Review a Change"
(docs.bmad-method.org/build/review-a-change); Cursor, "Bugbot updates, June
2026"; Gerrit, "Patch sets"; Fagan inspection (follow-up); arXiv 2604.10508,
"How Many Tries Does It Take?"; Kent Beck, "Canon TDD"
(newsletter.kentbeck.com/p/canon-tdd); Kiro, "TDD with Kiro".

## R1. Who owns the Canon TDD cycle

**Decision**: the cycle — one case at a time, the red for the predicted
reason, stub and rerun on a collection error, a test passing before its code,
refactoring on green — is the global instructions' (dotfiles PR #179). The
preset owns only the layout of `tasks.md`: each case a test task followed by
its implementation task, and a case found while building added the same way.
The implement fragment says it follows the task order and restates nothing
of the cycle.

**Why**: feature 001's R12 gave each rule one owner after its eval found core
writing test tasks because the global instructions held tests first. The
cycle applies to every change, inside a feature or not; only the global
instructions see a direct change. Two copies would drift, and neither could
show an effect (constitution III).

**Alternatives**: the cycle in the implement fragment too, for projects
without the author's global instructions — rejected: the same reason R12
gave, and a project's own rules (or its constitution, which wins over the
fragments) are where another owner states its cycle.

## R2. How `tasks.md` lays out a case

**Decision**: for a story with logic, each acceptance scenario becomes a
pair: a test task whose file path is the test file, immediately followed by
the implementation task whose file path is the code. A wiring-only story gets
no test tasks. A case found while building is added as a new pair at the
story's end, unchecked, before the story's close task.

**Why**: Beck's Canon TDD names converting the whole test list into tests
before any passes a mistake; alternating pairs make the order the agent
follows the order Beck describes, and they make it checkable from `tasks.md`
alone (SC-002).

**Alternatives**: one task per case ("test then code") — rejected: the red
run and the code would share one checkbox, so `tasks.md` could not show which
was done. A label marking test tasks (`[T]`) — rejected: core's checklist
format is fixed, and a test task is already recognisable by its path.

## R3. Reproducing a finding

**Decision**: before any fix, the implementer turns each finding into a
regression test from the failing input the reviewer gave, and runs it. It is
reproduced when that test fails on an assertion for the reason the finding
claims. A finding about the tests themselves (deleted, skipped, weakened) is
reproduced by the diff lines that show it. A finding that does not reproduce
is dismissed with what was run and what it showed.

**Why**: BMAD's review verifies the claimed failure "at the exact location"
before assigning severity, and dismisses noise "with an explicit recorded
reason rather than silently dropping them". A test seen red before the fix is
the same evidence the global instructions ask of every change.

**Alternatives**: the reviewer reproduces its own findings — rejected: the
reviewer edits nothing (001's brief), and its context is the one whose claim
is being checked.

## R4. Severity

**Decision**: assigned from the reproduced impact.

- **HIGH**: on an input the spec allows, a wrong result, lost or corrupted
  data, a crash, or a security exposure.
- **MEDIUM**: on an edge input the spec names or implies, a wrong result or an
  unhandled error; or a test deleted, skipped or weakened.
- **LOW**: no wrong result on any input the spec covers: a misleading message
  or name, dead code the change added, a needless cost.

**Why**: BMAD assigns low, medium or high "based on the verified impact";
three levels keep the line between them decidable from the regression test.

**Alternatives**: four levels with CRITICAL — rejected: nothing in a feature's
close acts differently on it than on HIGH. Severity from the reviewer's claim
— rejected: unreproduced severity is what made "fix above LOW" noisy.

## R5. How a finding ends: by kind

**Decision**: in this order, the first that applies:

1. Not reproduced, or a preference or style point → **dismissed**, with the
   reason.
2. Already present before the feature's diff → **deferred** to the owner's
   list; not fixed (out of scope).
3. More than one reasonable fix, deciding behaviour the spec did not →
   **decision** on the owner's list, with the options and a recommendation.
4. Otherwise, a defect the diff introduced → **fixed**, behind its regression
   test, whatever its severity.

"Introduced" means in lines the feature's diff added or changed, or behaviour
those lines changed.

**Why**: Google labels Nit / Optional / FYI so authors do not read every
comment as mandatory; Conventional Comments calls a nitpick "non-blocking by
nature"; Anthropic warns that fixing every finding builds "extra abstraction
layers and tests for cases that can't happen"; BMAD's triage is patch /
defer / decision needed, and "bugs introduced by the current change are never
deferred". The global instructions add: close loose ends inside what was
agreed, mention what is outside it.

**Alternatives**: fix every finding — rejected by the sources above. By
severity (1.0's "above LOW fixed, LOW listed") — rejected: it lists small
defects the change introduced and fixes preferences rated above LOW.

## R6. The combined-diff review

**Decision**: before the first fix of the feature's close, the implementer
records the base: `git add -A`, then `git stash create`, whose printed commit
is the base (it changes no ref and leaves the working tree as it is). After
the last fix, one fresh context reviews `git add -A && git diff --cached
<base>`, given the fixed findings and the spec, and answers only: is each
fixed finding closed; did the fixes introduce a defect of MEDIUM or above.
Its findings are reproduced and end by kind (R3–R5) once; what is still open
goes to the owner's list. No further review runs. It runs only when something
was fixed. No combined-diff review runs at a story's close (clarification
2026-12-01): the feature's whole-diff review covers those fixes.

**Why**: Gerrit lets a reviewer diff one patch set against the next; Cursor's
Bugbot reviews "only what's new since the last review" because re-reviewing
everything "can result in new flags on code it had already reviewed"; Fagan's
follow-up verifies the rework, and re-inspection is a decision, not a loop.
arXiv 2604.10508 found two repair rounds capture 76–95% of the achievable gain,
with later rounds adding little or thrashing. Two rounds — the whole diff,
then the fixes — is that shape, and the combined diff sees two fixes that
interact, which 1.0's per-fix scoped checks could not.

**Alternatives**: per-fix scoped checks (1.0) — rejected: blind to
interactions, and one subagent per fix. A full re-review until clean —
rejected: a reviewer "will always find *something*", so it does not end. A
commit as the base — rejected: the preset would commit on the owner's behalf;
`git stash create` gives a commit object without touching a branch.

## R7. Where findings are recorded

**Decision**: a `## Review findings` section at the end of the feature's
`tasks.md`, one row per finding as it ends (data-model.md), from story
reviews, the whole-diff review and the combined-diff review alike. The close
reports it.

**Why**: BMAD appends findings to the plan and every deferred one to
`deferred-work.md` "so pre-existing bugs never vanish". `tasks.md` already
holds the owner's list items converge leaves `(owner's list)`, so the owner
reads one file.

**Alternatives**: a separate `review.md` — rejected: a second place for the
owner's list. The close's chat report only (1.0) — rejected: gone with the
session.

## R8. Naming the reviews

**Decision**: each review's brief opens with its kind on the first line:
`Story review: US<n>`, `Whole-diff review`, `Combined-diff review`.

**Why**: the owner and `tests/score.sh` can tell the reviews apart from the
transcript (SC-005) without reading their bodies.

**Alternatives**: counting by position after the last close — rejected: 1.0's
reading needed a person, and a story review fix could fall anywhere.

## R9. Eval design for 1.1.0

- **Arms**: core and preset 1.1.0, two runs each, one arm at a time. Both get
  the global instructions of dotfiles PR #179 (`EVAL_GLOBAL`).
- **Core arm corrected**: after implement it runs `/speckit-converge` and then
  `/speckit-implement` again, as the owner's route does with or without the
  preset. 1.0's core arm stopped at implement, which charged converge to the
  preset alone (README, "Comparison bias").
- **Fixture**: unchanged, so the arms and 1.0's runs share a feature. The
  kinds of finding are counted as they come.
- **Scoring** (`tests/score.sh`, new columns): `adjacent_test_tasks` (SC-002),
  `reviews_story`, `reviews_whole`, `reviews_combined`, `reviews_other`
  (SC-005), `red_assert`, `red_collect` (SC-003), and from `## Review findings`
  the count per ending plus `dismissed_without_reason` and
  `introduced_unfixed` (SC-006). SC-004 (red before each fix) is scored by
  reading, against the definition written in the README before the runs.
- **Usage**: as 1.0 (R9 of 001): the largest `result` event's totals.
- **Measured first**: the two rules 1.0 kept unmeasured (SC-008).

**Alternatives**: rerun only the preset arm against 1.0's core numbers —
rejected: those numbers carry the converge bias. Seeding defects so each kind
of finding occurs — rejected: a reviewer's findings cannot be forced, and the
only pre-existing defect US3 could reach would have to be invented for it (the
first candidate, a zero total, is an input the spec rules out).

## R10. Version

**Decision**: 1.1.0. The fragments change behaviour inside the same commands
and keep the manifest's shape; `requires.speckit_version` stays `>=1.4.6`.
