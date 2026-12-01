# Feature Specification: Canon TDD layout and a verified, bounded review

**Feature Branch**: `002-review-and-tdd-cadence`

**Created**: 2026-12-01

**Status**: Draft

**Input**: Owner's brief, from the research in the dotfiles session of
2026-12-01: release feature-cadence 1.1.0 so that a story's tasks follow Kent
Beck's Canon TDD one case at a time (dotfiles `docs/decisions/0002`), every
review finding is reproduced before it is fixed, findings end by kind rather
than by severity, and the per-fix scoped checks give way to one review of the
combined fix diff. The owner decided on 2026-12-01 that no eval runs for this
release (constitution III, the owner's decision); the sources each rule rests
on are in research.md.

## Clarifications

### Session 2026-12-01

The owner delegated each answer to the recommended option.

- Q: Do findings from a story's close review (`with review`) follow the same
  reproduce-then-triage rules, and get a combined-diff review of their own? →
  A: The same rules, with no combined-diff review at story level: the feature's
  whole-diff review covers those fixes.
- Q: Where do dismissed findings and the owner's list live once the session
  ends? → A: In a `## Review findings` section of the feature's `tasks.md`,
  written as each finding ends.

### Amendments 2026-12-01, at planning and after the checklist review

- The Canon TDD cycle inside a case (the red for the predicted reason, stub
  and rerun, a test passing before its code, refactoring on green) is the
  global instructions' (feature 001's research R12; dotfiles PR #179). The
  preset owns the layout of `tasks.md` and the order implement follows.
- No eval runs: the owner releases the changed rules unmeasured, recorded in
  the README as constitution III requires. The eval harness's known bias (the
  core arm ran no converge) is fixed so the next eval measures them first.
- From the checklist review: one test separates introduced from pre-existing;
  severity no longer gates any ending; the combined-diff review reports
  defects the fixes introduced at any severity and nothing else; the base is a
  tree object; `## Review findings` sits after the feature's close task.

## User Scenarios & Testing *(mandatory)*

The actors are the **owner** (approves specs and plans, decides what stays
open) and the **agent** running the Spec Kit commands in a project that
installed the preset. The project is a git repository.

### User Story 1 - A story's tasks follow Canon TDD, one case at a time (Priority: P1)

For a story with logic of its own, `/speckit-tasks` lays out the story's
acceptance scenarios as its test list: each case a test task immediately
followed by the implementation task that makes it pass. `/speckit-implement`
runs the tasks in that order, so each case is tested and built before the next
begins. How a case's test is seen red and made to pass is the project's own
rules (for the owner, the global instructions of PR #179).

**Why this priority**: Writing a story's whole test list before any test
passes is what Canon TDD names a mistake: the first to pass can reshape the
interface the rest assumed. The global rule moves to this cycle in the same
release, and `tasks.md` must not lay out the opposite.

**Independent Test**: Read the composed `speckit-tasks` and
`speckit-implement` of a project with the preset installed and walk each
acceptance scenario through their text.

**Acceptance Scenarios**:

1. **Given** a story with logic and three acceptance scenarios, **When**
   `/speckit-tasks` runs, **Then** its phase lists test 1, code 1, test 2,
   code 2, test 3, code 3, then its close task.
2. **Given** a story that is only wiring, **When** `/speckit-tasks` runs,
   **Then** it gets no test tasks.
3. **Given** a case is found while building, **When** implement meets it,
   **Then** it adds a test task and its implementation task at the end of the
   story, before the story's close task, and builds them in turn.

---

### User Story 2 - Every finding is reproduced, then ends by its kind (Priority: P1)

The reviewer gives each finding the input or state that makes it fail. Before
anything is fixed, the implementer reproduces it: a regression test that fails
on an assertion for the reason the finding claims, or, for a finding about the
tests themselves (deleted, skipped, weakened), the diff lines that show it.
Then the first ending that applies, in this order:

1. not reproduced, or a preference or style point → **dismissed**, with what
   was run and why;
2. its regression test also fails at the feature's start, on an assertion
   for the same reason → **pre-existing**, **deferred** to the owner's list;
3. more than one reasonable fix, each deciding behaviour the spec did not →
   **decision** on the owner's list, with the options and a recommendation;
4. otherwise → **fixed** behind its regression test (for a finding about the
   tests, by restoring the test), whatever its severity.

A regression test for a finding that is not fixed is removed after its row
records its input, its assertion and the command that ran it, so the suite
stays green without a skipped or expected-to-fail test. Severity (HIGH,
MEDIUM, LOW) is recorded from the reproduced impact; it orders the owner's
list and gates no ending.

**Why this priority**: Fixing every finding builds what nobody asked for;
fixing by severity alone leaves small defects the change introduced. A finding
nobody reproduced can be neither rated nor closed.

**Independent Test**: Walk one finding of each kind through the composed
implement skill's text and the `## Review findings` row it produces.

**Acceptance Scenarios**:

1. **Given** a LOW finding that reproduces and passes at the feature's start,
   **When** it is triaged, **Then** it is fixed behind its regression test, not
   listed.
2. **Given** a finding on style, or one whose failing input does not fail,
   **When** it is triaged, **Then** it is dismissed and its row records what
   was run and why.
3. **Given** a finding whose regression test also fails at the feature's
   start, **When** it is triaged, **Then** it is deferred to the owner's list
   and not fixed.
4. **Given** a reproduced finding with two reasonable fixes that each decide
   behaviour the spec did not, **When** it is triaged, **Then** it goes to the
   owner's list as a decision with both options and a recommendation.
5. **Given** a finding that a test was deleted, **When** it is triaged,
   **Then** the diff lines that show it reproduce it, and it ends by the same
   order.
6. **Given** a story closes `with review`, **When** its findings are triaged,
   **Then** they follow the same rules, and no combined-diff review runs at the
   story's close.

---

### User Story 3 - One review of the combined fix diff ends the close (Priority: P1)

After the whole-diff review's findings are all reproduced and have their
endings, and before the first fix, the implementer records the base: the tree
of the working copy, written through a throwaway index started from `HEAD`, so
neither a branch nor the owner's index changes. After the last fix, one fresh
context reviews the diff from that base to the working copy, given the fixed
findings and the spec, and is asked two things: is each fixed finding closed,
and did the fixes introduce a defect (any severity, with its failing input).
Every finding it reports is reproduced and ends by User Story 2's order, once;
one still failing after its fix attempts goes to the owner's list. No further
review runs. Converge still runs once.

**Why this priority**: 1.0 checked each fix alone, so a defect born where two
fixes interact was caught only by tests. Reviewing what changed since the last
review is how Gerrit's patch-set diffs and Bugbot's incremental review work,
and a second round is where most of the gain of repeated rounds lies, without
a loop that waits for a clean pass and never ends: the bound is that it runs
once, not what it may report.

**Independent Test**: Walk a close with two interacting fixes through the
composed implement skill and count the reviews it prescribes and their inputs.

**Acceptance Scenarios**:

1. **Given** the whole-diff review produced findings that were fixed, **When**
   the fixes are done, **Then** exactly one fresh-context review runs over the
   diff from the base, and no scoped check runs (the fast checks after each fix
   are not one).
2. **Given** the combined-diff review reports a defect outside the fixes'
   lines, **When** it is triaged, **Then** it is reproduced and ends by User
   Story 2's order like any finding, within the same single round.
3. **Given** a finding of the combined-diff review whose regression test or
   the fast checks still fail after its second fix attempt, **When** the close
   ends, **Then** the fix is undone and the finding is on the owner's list as
   still open.
4. **Given** the whole-diff review produced nothing to fix, **When** the close
   continues, **Then** no base is recorded and no combined-diff review runs.

---

### User Story 4 - The release records what was not measured (Priority: P2)

1.1.0 ships without an eval, on the owner's decision. The README names each
changed rule, says its effect is unknown because no eval ran, records the
owner's decision, and names the metric the next eval measures it by. The two
rules 1.0 released unmeasured are listed the same way. The eval harness's core
arm runs converge and implement again after implement, as the owner's route
does, so the next eval compares like with like. The release is tagged 1.1.0,
and dotfiles PR #179 bumps the installed preset and merges with it.

**Why this priority**: Constitution III allows an unmeasured release only
when the README records it; the known bias would make the next eval wrong.

**Independent Test**: Read the README record and run `tests/eval-test.sh`.

**Acceptance Scenarios**:

1. **Given** the release, **When** the README is read, **Then** every changed
   rule and both 1.0 rules kept unmeasured appear with "not run", the owner's
   decision and date, and the metric of the next eval.
2. **Given** the eval harness test, **When** it runs, **Then** it shows the
   core arm's steps after implement are converge and implement, and it fails
   when they are removed.

---

### Edge Cases

- A story with logic but a single acceptance scenario: one test task, one
  implementation task.
- A fix turns another test red: the fix is done only when the fast checks
  fail on nothing but the regression tests of findings not fixed yet, each for
  its recorded reason. A fix that still fails them after a second attempt is
  undone, and its finding ends still open on the owner's list.
- A regression test cannot run at the feature's start because what it calls
  did not exist then: the defect is not pre-existing.
- The working copy is clean when the base is recorded: the base is the tree of
  `HEAD`, which the same command yields, tracked files that match `.gitignore`
  included.
- A project whose constitution says otherwise: the constitution wins, as the
  fragments already state.
- A project outside git: out of scope; the reviews already need a diff.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The tasks fragment MUST lay out a story with logic as its test
  list, each case a test task (its path the test file) immediately followed by
  its implementation task (its path the code), replacing the fragment's "Tests
  first".
- **FR-002**: The implement fragment MUST state that tasks run in the order
  `tasks.md` gives, so each case is built before the next, and MUST NOT
  restate the cycle inside a case, which is the project's own rules'.
- **FR-003**: A case found while building MUST be added as a test task and its
  implementation task at the end of its story, before the story's close task.
- **FR-004**: The reviewer's brief MUST require, per finding, the input or
  state that makes it fail.
- **FR-005**: The implement fragment MUST reproduce each finding before any
  fix: a regression test that fails for the reason the finding claims (on an
  assertion, or with the unhandled error it names), or, for a finding with no
  failing input (about the tests, dead code, a name or message, a cost), the
  lines that show it. *Amended 2026-12-01 at US2's story review*: "an
  assertion" alone left unhandled errors and LOW findings unreproducible.
- **FR-006**: The implement fragment MUST end each finding by the first that
  applies of: dismissed (not reproduced, or a preference or style point);
  deferred (its regression test also fails at the feature's start for the
  same reason, the same assertion or the same unhandled error, run in a temporary worktree of that commit
  with the regression test written in alone and the project's setup run (the
  install command the agent context file names, or none); when that setup
  fails, HEAD is on the default branch, no default branch is found, or the
  environment cannot run the test, the origin is undecided and the finding
  ends decision);
  decision (more than one reasonable fix, each deciding behaviour the spec did
  not); fixed (otherwise), at any severity. A finding about the tests is
  introduced when the feature's diff holds the lines that show it, and is fixed
  by restoring the test.
- **FR-006a**: A regression test for a finding not fixed MUST be removed once
  its row records its input, its assertion and the command that ran it.
- **FR-006b**: Findings MUST be fixed one at a time. A fix is done only when
  its regression test passes and the fast checks fail on nothing but the
  regression tests of findings not fixed yet, each failing for its recorded
  reason; one still failing after a second attempt is undone, and its finding
  ends still open. This holds for every review's findings. A fix
  the owner later picks from the list follows the same rule.
- **FR-007**: Severity MUST be HIGH, MEDIUM or LOW from the reproduced impact,
  as research R4 defines them, stated in the fragment, assigned by the
  implementer (not the reviewer), recorded per finding except dismissed ones,
  and gating no ending.
- **FR-008**: The scoped check MUST be replaced by one fresh-context review of
  the diff from the base to the working copy, given the reviewer's brief, the
  fixed findings, the regression tests removed under FR-006a, and the spec,
  asking whether each fixed finding is closed and whether the fixes introduced
  a defect; it runs once, only when at least one fix stands.
- **FR-009**: The base MUST be recorded after every whole-diff finding is
  reproduced and has its ending, and before the first fix: the tree of the
  working copy written through a throwaway index started from `HEAD`, recorded
  in `## Review findings`. The combined diff MUST be taken the same way, so
  files the fixes create are included and the owner's index never changes.
- **FR-010**: Every finding of the combined-diff review MUST end by FR-005,
  FR-006 and FR-006b, once; no further review runs.
- **FR-011**: Findings of a story's close review MUST end by FR-005 and FR-006;
  no combined-diff review runs at a story's close.
- **FR-012**: Converge MUST still run once per feature, unchanged.
- **FR-013**: `/speckit-tasks` MUST place an empty `## Review findings` section
  right after the feature's close task; implement MUST add a row there as each
  finding ends, with the fields in data-model.md, and report the section at
  the close.
- **FR-014**: The owner's list MUST be the rows ending deferred, decision or
  still open, plus converge's tasks marked `(owner's list)`; dismissed rows are
  reported with their reasons, apart from the list.
- **FR-015**: Every fragment MUST still compose under constitution I and II.
- **FR-016**: The README MUST record, per changed rule and for 1.0's two
  unmeasured rules (the approvals after specify and plan; test tasks in
  `tasks.md`), "not run", the owner's decision and date, and the metric the
  next eval uses; and cite the sources the rules rest on with their dates.
- **FR-017**: The eval harness's core arm MUST run `/speckit-converge` and
  `/speckit-implement` after implement, and its test MUST show it.

### Key Entities

- **Test list**: a story's acceptance scenarios, plus any case found while
  building.
- **Finding**: a reviewer's claim with its failing input; once reproduced, a
  severity, an origin (introduced or pre-existing) and an ending.
- **Base**: the tree of the working copy before the first fix of the feature's
  close.
- **Feature's start**: `git merge-base HEAD <default branch>`, the default
  branch being `origin/HEAD` when it resolves, else the existing local branch
  `init.defaultBranch` names, else an existing `main`; where a regression test
  decides whether a defect is pre-existing. Undecided when HEAD is on the
  default branch, when no default branch is found, or when the environment
  cannot run the test there.
- **Owner's list**: deferred, decision and still-open rows, and converge's
  `(owner's list)` tasks.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The compose check passes at the pinned CLI for all five
  commands.
- **SC-002**: Every acceptance scenario of User Stories 1 to 3 maps to a
  sentence of the composed tasks or implement skill, in a review by a fresh
  context: 100% mapped, 0 contradicted.
- **SC-003**: The implement fragment restates none of the cycle inside a case
  (the red, stub and rerun, refactoring on green): 0 such sentences in the
  same review.
- **SC-004**: The README's record lists every changed rule and 1.0's two
  unmeasured rules with "not run", the decision, its date and the next eval's
  metric: 100% of them.
- **SC-005**: `tests/eval-test.sh` fails with the core arm's converge steps
  removed and passes with them: seen red once, then green.

## Assumptions

- The pinned CLI stays 1.4.6; no core command changes. Two core passages the
  fragments now quote are anchored: the per-story order in `speckit.tasks` and
  "parallel tasks [P] can run together" in `speckit.implement`.
- 1.1.0's layout assumes a cycle per case in the project's own rules; for the
  owner that is dotfiles PR #179, which in turn merges only with the bump to
  1.1.0, so neither contradicts the other on any `main`.
