# Feature Specification: Canon TDD cycle and a verified, bounded review

**Feature Branch**: `002-review-and-tdd-cadence`

**Created**: 2026-12-01

**Status**: Draft

**Input**: Owner's brief, from the research in the dotfiles session of
2026-12-01: release feature-cadence 1.1.0 so that tests follow Kent Beck's
Canon TDD one case at a time (dotfiles `docs/decisions/0002`), every review
finding is reproduced before it is fixed, findings end by kind rather than by
severity, and the per-fix scoped checks give way to one review of the combined
fix diff. Sources read 2026-12-01: Anthropic, Claude Code best practices
(a reviewer asked to find problems "will always find *something*"); Google
eng-practices, "How to write code review comments" (Nit / Optional / FYI);
Conventional Comments (a nitpick is "non-blocking by nature"); BMAD, "Review a
Change" (verify the claimed failure before severity; patch / defer / decision
needed; "bugs introduced by the current change are never deferred"); Cursor,
Bugbot June 2026 (review only what is new since the last review); Gerrit,
patch-set diffs; Fagan inspection's follow-up; arXiv 2604.10508 (two repair
rounds capture 76–95% of the gain); Kent Beck, "Canon TDD"; Kiro, "TDD with
Kiro" (a red is valid only as an assertion failure).

## Clarifications

### Session 2026-12-01

The owner delegated each answer to the recommended option.

- Q: Do findings from a story's close review (`with review`) follow the same
  reproduce-then-triage rules, and get a combined-diff review of their own? →
  A: The same rules, with no combined-diff review at story level: the feature's
  whole-diff review covers those fixes.
- Q: Where do dismissed findings and the owner's list live once the session
  ends? → A: In a `## Review findings` section at the end of the feature's
  `tasks.md`, written as each finding ends.

## User Scenarios & Testing *(mandatory)*

The actors are the **owner** (approves specs and plans, decides what stays
open) and the **agent** running the Spec Kit commands in a project that
installed the preset.

### User Story 1 - Tests follow the Canon TDD cycle, one case at a time (Priority: P1)

For a story with logic of its own, the story's acceptance scenarios are its
test list. `/speckit-tasks` lays each case out as a test task immediately
followed by the implementation task that makes it pass. `/speckit-implement`
writes one test, runs it, accepts the red only when it fails on an assertion
for the reason its case predicts, makes it pass with the simplest code while
rerunning only the tests the change touches, refactors on green, and only
then takes the next case.

**Why this priority**: Writing a story's whole test list before any passes is
what Canon TDD names a mistake: the first test to pass can reshape the
interface the rest assumed. The owner's global rule changes to this cycle in
the same release (dotfiles PR #179), and the two must not contradict each other.

**Independent Test**: Generate tasks for a fixture story with three cases and
read the order; run implement and read, from the transcript, each test's red
run, its reason, and the order of test, code and refactor.

**Acceptance Scenarios**:

1. **Given** a story with logic and three acceptance scenarios, **When**
   `/speckit-tasks` runs, **Then** its phase lists test 1, code 1, test 2,
   code 2, test 3, code 3, in that order, and no test task follows another
   test task without an implementation task between them.
2. **Given** a story that is only wiring, **When** `/speckit-tasks` runs,
   **Then** it gets no test tasks.
3. **Given** a new test fails with a missing name, an import error or a
   syntax error, **When** implement judges the red, **Then** it does not count
   it: it stubs the name and reruns until the failure is an assertion for the
   predicted reason.
4. **Given** a new test passes before its code exists, **When** implement
   judges it, **Then** it either breaks the guarded code by hand and sees it go
   red, or tightens or drops the test.
5. **Given** a case is found while building, **When** implement meets it,
   **Then** it adds a test task and its implementation task to the story,
   rather than testing it inside the current task.

---

### User Story 2 - Every finding is reproduced, then ends by its kind (Priority: P1)

The reviewer gives each finding the input or state that makes it fail. Before
anything is fixed, the implementer reproduces each finding as a regression
test seen red; one that cannot be reproduced is dismissed with the reason
recorded. Severity (HIGH, MEDIUM, LOW) is assigned from the reproduced impact.
Each finding then ends by its kind, not by its severity:

- a defect this change introduced is fixed, whatever its severity;
- a preference, a style point, or a claim that could not be reproduced is
  dismissed with its reason recorded;
- a defect that was already there before this change goes to the owner's list
  as deferred;
- a finding with more than one reasonable fix goes to the owner's list as a
  decision, with the options and a recommendation.

**Why this priority**: Fixing every finding builds what nobody asked for;
fixing by severity alone leaves small defects the change introduced. A
finding nobody reproduced cannot be rated or closed.

**Independent Test**: Seed the fixture's whole-diff review with one finding
of each kind and read, from the transcript and `tasks.md`, how each ended.

**Acceptance Scenarios**:

1. **Given** a LOW finding that is a defect this change introduced, **When**
   findings are triaged, **Then** it is reproduced as a red test and fixed,
   not listed.
2. **Given** a finding on style, or one whose failing input does not fail,
   **When** triaged, **Then** it is dismissed and its reason is written to the
   `## Review findings` section of the feature's `tasks.md`.
3. **Given** a finding on code the feature's diff did not change, **When**
   triaged, **Then** it goes to the owner's list as deferred and is not fixed.
4. **Given** a finding with two reasonable fixes that decide behaviour the spec
   did not, **When** triaged, **Then** it goes to the owner's list as a
   decision with both options and a recommendation, and is not fixed.
5. **Given** a story closes `with review`, **When** its findings are triaged,
   **Then** they follow the same rules, and no combined-diff review runs at
   the story's close.

---

### User Story 3 - One review of the combined fix diff ends the close (Priority: P1)

After the fixes, one fresh context reviews the combined diff of every fix
since the whole-diff review, given the findings that were fixed. It answers
only two questions: is each fixed finding closed, and did the fixes introduce
a defect of MEDIUM or above. Its own findings are reproduced and fixed under
User Story 2's rules, once; what is still open after that goes to the owner's
list. No further review runs. Converge still runs once.

**Why this priority**: Today each fix gets its own scoped check, so a defect
born where two fixes interact is caught only by tests. A review of the
combined fix diff is how Gerrit and Bugbot re-review, and a second round
captures most of what further rounds would, without a loop that waits for a
clean pass and never ends.

**Independent Test**: Run the close on a fixture with two findings whose fixes
interact, and count the reviews and their inputs.

**Acceptance Scenarios**:

1. **Given** the whole-diff review produced findings that were fixed, **When**
   the fixes are done, **Then** exactly one fresh-context review runs over
   their combined diff, and no per-fix check runs.
2. **Given** that review reports a finding below MEDIUM that is not about a
   fixed finding still being open, **When** its report is read, **Then** it is
   not acted on.
3. **Given** a fix that the combined-diff review reports as still open after
   its one further fix, **When** the close ends, **Then** it is on the owner's
   list.
4. **Given** the whole-diff review produced no finding to fix, **When** the
   close continues, **Then** no combined-diff review runs.

---

### User Story 4 - The release ships on eval evidence (Priority: P2)

Each changed rule ships with an eval run against core alone, recorded in the
README the way the 1.0.x runs are (constitution III), and the release is
tagged 1.1.0. The owner's dotfiles PR #179 then bumps the installed preset and
merges with the global rule it matches.

**Why this priority**: The constitution forbids releasing a changed rule
without its run or the owner's recorded decision.

**Independent Test**: Read the README's eval record for each changed rule and
the tag.

**Acceptance Scenarios**:

1. **Given** the fragments changed, **When** the eval runs, **Then** the
   README records, per changed rule, its metric for each arm and run.
2. **Given** a changed rule whose run shows no effect, **When** the release is
   prepared, **Then** the rule is dropped, or the owner's decision to keep it
   is recorded beside it.

---

### Edge Cases

- A story with logic but a single acceptance scenario: one test task, one
  implementation task.
- A refactoring step breaks a test: it is undone or fixed before the next case;
  refactoring never mixes with making a test pass.
- A finding the implementer cannot reproduce because the fixture lacks the
  failing input: dismissed with that reason, not fixed on speculation.
- The combined-diff review reports a defect in code no fix touched: it is a
  new finding of the whole diff that the first review missed; it is reproduced
  and ends by its kind like any other, within the same single round.
- A project whose constitution says otherwise: the constitution wins, as the
  fragments already state.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The tasks fragment MUST lay out a story with logic as its test
  list, each case a test task immediately followed by its implementation task,
  replacing "test tasks first per story".
- **FR-002**: Implement MUST run one case at a time: write the test, see it
  red for the predicted reason (a collection error is not a red: stub and
  rerun), make it pass rerunning only the tests the change touches, refactor
  on green separately, then the next case. *Amended 2026-12-01 at planning*:
  first written as the implement fragment's. Research R12 of feature 001 gives
  this cycle one owner, the global instructions, because it applies to every
  change; dotfiles PR #179 makes them Canon TDD. The implement fragment states
  only that it follows the task order `tasks.md` gives.
- **FR-003**: A test that passes before its code, and a case found while
  building, MUST be handled as the global instructions say (break the code by
  hand and see red, else tighten or drop; the case joins the list). In
  `tasks.md` the found case becomes a test task and its implementation task,
  which the tasks fragment owns. *Amended 2026-12-01 at planning*, as FR-002.
- **FR-004**: The reviewer's brief MUST require, per finding, the input or
  state that makes it fail, and a claim of whether the defect was introduced by
  the diff or was already there.
- **FR-005**: The implement fragment MUST reproduce each finding as a
  regression test seen red before fixing it, and dismiss with a recorded reason
  one that cannot be reproduced.
- **FR-006**: Severity MUST be HIGH, MEDIUM or LOW, assigned from the
  reproduced impact, each level defined in the fragment.
- **FR-007**: A finding MUST end by its kind as User Story 2 lists: introduced
  defect fixed at any severity; preference, style or unreproducible dismissed
  with its reason; pre-existing deferred to the owner's list; several
  reasonable fixes to the owner's list as a decision with a recommendation.
- **FR-008**: The per-fix scoped check MUST be replaced by one fresh-context
  review of the combined fix diff, given the fixed findings, answering only
  whether each is closed and whether the fixes introduced a defect of MEDIUM or
  above; it runs only when something was fixed, and once.
- **FR-009**: Findings of the combined-diff review MUST follow FR-005 and
  FR-007 once; what remains open goes to the owner's list, and no further
  review runs.
- **FR-010**: Converge MUST still run once per feature, unchanged.
- **FR-011**: The owner's list MUST name, per item, its kind (deferred,
  decision, still open) and, for a decision, the options and the
  recommendation; dismissed findings MUST be recorded with their reasons
  separately from the list. Both MUST be written, as each finding ends, to a
  `## Review findings` section at the end of the feature's `tasks.md`, and
  reported at the close.
- **FR-014**: Findings of a story's close review MUST follow FR-005 and FR-007;
  no combined-diff review runs at a story's close, since the feature's
  whole-diff review covers those fixes.
- **FR-012**: Every fragment MUST still compose under constitution I and II;
  any core passage a changed fragment names MUST be in `tests/anchors.tsv`.
- **FR-013**: The README MUST record the eval for each changed rule
  (constitution III) and cite the sources this feature's rules rest on, with
  the date they were read.

### Key Entities

- **Test list**: a story's acceptance scenarios, plus any case found while
  building.
- **Finding**: a reviewer's claim with its failing input, whether the diff
  introduced it, a severity from reproduced impact, and how it ended.
- **Owner's list**: deferred defects, decisions with options and a
  recommendation, and what is still open after the combined-diff review.
- **Combined fix diff**: every change made to fix findings since the
  whole-diff review.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The compose check passes at the pinned CLI for all five
  commands, and each new anchor's broken case is seen red once.
- **SC-002**: In every preset-arm run, every story with logic alternates test
  and implementation tasks in `tasks.md` (0 adjacent test tasks).
- **SC-003**: The red runs of new tests are counted per arm by kind
  (assertion failure, collection error) and recorded. *Amended 2026-12-01 at
  planning*: the cycle is the global instructions' (FR-002), present in both
  arms, so this is a record, not a gate on the preset.
- **SC-004**: In every preset-arm run, every fixed finding has a regression
  test seen red before its fix.
- **SC-005**: Per preset-arm run: whole-diff reviews exactly 1; combined-diff
  reviews exactly 1 when something was fixed, else 0; per-fix checks 0.
- **SC-006**: In every preset-arm run, 0 defects introduced by the change end
  on the owner's list without being fixed, unless they are decisions; every
  dismissed finding carries a reason.
- **SC-007**: Mean total usage of the preset arm is no more than 15% above
  the core arm's, with the core arm running `/speckit-converge` as the owner's
  route does; above it, the owner decides and the README records the decision.
  *Amended 2026-12-01 at planning*: first written against 1.0.2's recorded
  runs, which the README says were biased (the core arm ran no converge), so
  they compare with nothing.
- **SC-008**: The two rules 1.0.x released unmeasured — the approvals after
  specify and plan, and the test-task layout — show an effect against core in
  this eval, or are dropped or kept on the owner's recorded decision
  (constitution III).

## Assumptions

- The eval reuses 1.0.x's harness (`tests/eval.sh`, `tests/score.sh`) and its
  fixture unchanged; the kinds of finding are counted as they come. It spends
  the weekly usage limit, and the owner is asked before it starts.
- The 15% threshold of SC-007 carries over from 1.0.0's SC-008.
- The eval passes both arms the global instructions of dotfiles PR #179, the
  text 1.1.0 is released alongside.
- "Defect introduced by this change" means one in lines the feature's diff
  added or changed, or behaviour those lines changed.
- The pinned CLI stays 1.4.6; no core command changes.
- The dotfiles side (PR #179's bump) is that repository's change, after this
  repository's 1.1.0 tag.
