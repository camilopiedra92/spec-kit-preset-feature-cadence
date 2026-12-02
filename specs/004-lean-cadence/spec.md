# Feature Specification: A lean cadence for spec-driven development with agents

**Feature Branch**: `004-lean-cadence`

**Created**: 2026-12-01

**Status**: Draft

**Input**: The owner's decisions of 2026-12-01, from a review of the preset
against published practice: Thoughtworks Technology Radar vol. 35 ("AI-driven
documentation sprawl", Caution), Anthropic's Claude Code best practices, Kent
Beck's Canon TDD, Superpowers' `subagent-driven-development`, Chroma's
*Context Rot* report and Google's code review standard. Release 1.2.0 carried
the cadence in 331 lines of fragments plus a findings procedure; 2.0.0 keeps
what that review found supported and drops the rest. Numbered 004 because the
archived feature 003 (`archive/003-checkable-cadence`) used 003.

## User Scenarios & Testing *(mandatory)*

The actors are the **owner** (approves the spec and the plan by running each
command, decides what is on the owner's list), the **agent** running the Spec
Kit commands in a project that installed the preset, and the **project's
checks** (the full checks its CI runs, and the fast checks its agent context
file names).

### User Story 1 - Tasks are laid out as test-first slices (Priority: P1)

The owner runs `/speckit-tasks` on a feature whose stories hold logic of their
own. Each such story comes out as a short list of tasks, one per slice of
behaviour, each naming the test cases it covers by their spec ids, followed by
a close task; the feature ends with its own close task.

**Why this priority**: the layout is what every later step works from; it
replaces 1.2.0's test-task/implementation-task pairs, which doubled the task
list and wrote the TDD cycle into the file's format.

**Independent Test**: run `/speckit-tasks` with the preset on a spec with one
story of logic and one story of wiring, and read `tasks.md`.

**Acceptance Scenarios**:

1. **Given** a story with logic of its own, **When** tasks are generated,
   **Then** each of its tasks covers one acceptance scenario or a few related
   ones and lists the ids of the cases it covers (`US<n>-AS<m>`, edge case
   ids), and no case appears as a task of its own apart from its code.
2. **Given** a story whose code is only wiring, getters or configuration by
   the project's rules (or the default when it states none), **When** tasks
   are generated, **Then** its tasks list no test cases.
3. **Given** any story, **When** tasks are generated, **Then** none of its
   tasks is marked `[P]`, and it ends with a close task that says whether the
   story gets a review.
4. **Given** a feature with a single story, **When** tasks are generated,
   **Then** that story's close task says it gets no review.
5. **Given** any feature, **When** tasks are generated, **Then** the last
   phase is followed by a `Close the feature` task.

---

### User Story 2 - A story closes with one scoped review that ends (Priority: P1)

While `/speckit-implement` runs, each task is built test-first, and at a
story's close the agent runs the fast checks and has a context that never saw
the work review that story's diff. Findings that matter are fixed, the fixes
are re-checked on their own diff, and the loop cannot run past two rounds.

**Why this priority**: a review of a small diff finds more than one of a large
diff, for models as for people (Chroma, *Context Rot*: all 18 models tested
lose accuracy as input grows); and a reviewer asked to find problems always
finds some (Anthropic), so the review needs a bar and a limit to end.

**Independent Test**: read the composed `speckit-implement` skill for each
scenario's rule, then run one real feature with stories in a project that
installs the release, and compare what was fixed, re-checked and listed with
these scenarios.

**Acceptance Scenarios**:

1. **Given** a task with test cases, **When** it is built, **Then** each
   case's test is written and seen failing before the code that makes it pass,
   as the project's own test rules say, or by the default when it states none.
2. **Given** a story's close marked for review, **When** the fast checks pass,
   **Then** a fresh context reviews only that story's diff against the spec
   and returns two verdicts — does it meet the story's acceptance scenarios,
   and is it correct — and reports every test deleted, skipped or weakened.
3. **Given** a finding the agent reproduces and rates HIGH or MEDIUM, **When**
   it is handled, **Then** it is fixed behind a regression test that fails
   before the fix and passes after it.
4. **Given** fixes were made, **When** they are re-checked, **Then** a fresh
   context reviews only the diff of the fixes, says whether each finding is
   closed and whether the fixes broke something, and raises nothing about
   code the fixes did not touch.
5. **Given** a LOW finding, **When** it is handled, **Then** it is fixed in
   the same fix round when its fix changes no behaviour, and otherwise closed
   with its reason in the close's report (a later task covers it, or it is not
   a defect); it never blocks the story or reaches the owner's list.
6. **Given** a finding still open after the second fix round, or one whose
   fix would decide behaviour the spec did not, **When** the story closes,
   **Then** it is on the owner's list and the story is not blocked by it.
7. **Given** a finding the agent cannot reproduce, **When** it is handled,
   **Then** it is dismissed with what was run, and nothing is changed for it.

---

### User Story 3 - The feature closes with one coverage check and one review (Priority: P1)

At `Close the feature`, the agent runs the full checks, has a fresh context
run `/speckit-converge` once, builds the gaps it appends that the spec
decided, has a fresh context review the whole branch once, fixes what matters
in one wave, runs the full checks again and reports the owner's list.

**Why this priority**: converge is the only step that holds the whole feature
against the spec, and the whole-branch review the only one that sees how the
stories fit together; each runs once so the close ends.

**Independent Test**: read the composed `speckit-implement` and
`speckit-converge` skills for each scenario's rule, then run the close of one
real feature and compare what was built and listed with these scenarios.

**Acceptance Scenarios**:

1. **Given** the feature's tasks are done, **When** the close starts, **Then**
   the full checks run first, and converge runs once in a context that never
   saw the work.
2. **Given** converge appends a `missing`, `partial` or `contradicts` gap that
   the spec decides, **When** the close continues, **Then** it is built
   test-first like any task.
3. **Given** converge appends an `unrequested` gap, or one that would decide
   behaviour the spec never decided, **When** the close continues, **Then** it
   is not built and is on the owner's list.
4. **Given** converge's gaps are handled, **When** the review runs, **Then** a
   fresh context reviews the whole branch once, looking at what the story
   reviews could not see: how stories fit together, and code added at the
   close.
5. **Given** that review's findings, **When** they are handled, **Then** they
   follow User Story 2's rules with a single fix wave and its re-check, and
   neither converge nor the whole-branch review runs again.
6. **Given** the last change is made, **When** the close ends, **Then** the
   full checks pass and the agent reports the owner's list: findings still
   open or deciding behaviour the spec did not, and converge's gaps left to
   the owner; each LOW closed unfixed appears once, with its reason.
7. **Given** converge runs with the preset installed, **When** it reports,
   **Then** it hands back to the feature's close instead of recommending
   another implement pass.

---

### User Story 4 - The preset stays small and composes on the pinned CLI (Priority: P2)

A maintainer changes the preset and its checks tell them whether it still
installs and composes on the pinned Spec Kit release; a project on 1.2.0
learns from the changelog how to move to 2.0.0; anyone reading the README
finds, for every rule, the source that motivates it.

**Why this priority**: the preset reaches projects only if it composes; the
size is the point of the release.

**Independent Test**: run the repository's checks on the release, then remove
one fragment from its composed skill, or change a core passage a fragment
refers to, and see the checks fail naming it.

**Acceptance Scenarios**:

1. **Given** the release, **When** the repository's checks run against the
   pinned Spec Kit release, **Then** the preset installs, each fragment
   appears at the end of its composed skill, and no composed skill's
   description differs from core's.
2. **Given** a core passage that a fragment refers to (such as the text it
   replaces) no longer exists in the pinned release, **When** the checks run,
   **Then** they fail and name the passage.
3. **Given** the README, **When** a reader looks up any rule the fragments
   carry, **Then** it has an entry under Sources naming a published practice
   or an observed incident.
4. **Given** a project on 1.2.0, **When** its owner reads the changelog,
   **Then** it says what changed, the update command, and that the
   `## Review findings` tables of finished features stay as they are.

### Edge Cases

- **EC-001**: A project names no fast checks: the fast checks are the full
  checks.
- **EC-002**: A project states no rule on which code deserves a test or how a
  test is seen to fail: the preset's default applies, worded as that default.
- **EC-003**: The reviewer reports a finding with no failing input (a deleted
  test, dead code, a misleading name): it is shown by the lines that hold it,
  and a deleted or weakened test is fixed by restoring it.
- **EC-004**: Converge reports nothing to build: the close goes straight to
  the whole-branch review.
- **EC-005**: The second fix round still fails: the fix is undone, so the
  checks are green, and the finding is on the owner's list.
- **EC-006**: A story's tasks were not committed separately from the previous
  story's: the review takes the diff from the parent of the first commit
  holding the story's work, which may include the end of the previous story's.
  The first story's diff starts at the branch's base the same way.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: `/speckit-tasks` MUST require tests for code with logic of its
  own, replacing core's "Tests are OPTIONAL"; which code that is MUST be the
  project's rule, with the default "a branch, a computation, a parse or a
  state change; not wiring, getters, wrappers or one-line delegations" when
  the project states none.
- **FR-002**: `/speckit-tasks` MUST lay out each story with logic as one task
  per slice of behaviour, each listing the ids of the cases it covers, with no
  separate test task per case.
- **FR-003**: `/speckit-tasks` MUST mark no task `[P]` inside a story, end
  each story with a close task saying whether it gets a review, and end the
  feature with a `Close the feature` task.
- **FR-004**: `/speckit-implement` MUST build each task's cases test-first by
  the project's test rules, or by the default when it states none: write the
  case's test, see it fail for the reason the case predicts, write the
  simplest code that passes, refactor on green.
- **FR-005**: At a story's close, `/speckit-implement` MUST run the fast
  checks and, when the close task says so, have a fresh context review only
  that story's diff with the two verdicts of US2-AS2.
- **FR-006**: The agent MUST reproduce each finding before deciding it, rate
  a reproduced finding HIGH, MEDIUM or LOW, fix HIGH and MEDIUM findings
  behind a regression test, fix a LOW finding in the same round when its fix
  changes no behaviour and otherwise close it with its reason, and dismiss an
  unreproduced finding with what was run. Only a decision the owner must make
  goes to the owner's list.
- **FR-007**: After fixes, a fresh context MUST re-check only the fixes'
  diff; a story's close MUST run at most two fix rounds, and what is still
  open MUST go to the owner's list.
- **FR-008**: At `Close the feature`, `/speckit-implement` MUST run, in
  order: the full checks; converge once in a fresh context; the gaps
  converge appends that the spec decides, built test-first; one whole-branch
  review in a fresh context; one fix wave with its re-check; the full checks.
- **FR-009**: `unrequested` gaps and gaps that would decide behaviour the
  spec never decided MUST NOT be built; they go to the owner's list.
- **FR-010**: A review MUST NOT run twice on the same diff, and converge and
  the whole-branch review MUST each run at most once per feature.
- **FR-011**: The feature's close MUST end with a report of the owner's list.
- **FR-012**: With the preset installed, `/speckit-converge` MUST hand back to
  the feature's close rather than recommend another implement pass.
- **FR-013**: The preset MUST NOT ship fragments for `/speckit-specify` or
  `/speckit-plan`, the `## Review findings` table, the origin check, the
  throwaway-index base or the combined-diff review of 1.2.0.
- **FR-014**: The repository MUST keep a check, run by CI against the pinned
  Spec Kit release, that fails when the preset does not install, a fragment
  is missing from its composed skill, a composed skill's description differs
  from core's, or a core passage a fragment refers to no longer exists; and
  MUST NOT keep the eval and scoring harness.
- **FR-015**: The README MUST give, for every rule, a source under Sources;
  the changelog MUST describe the move from 1.2.0.
- **FR-016**: `/speckit-implement` MUST commit each task when its cases pass,
  its message starting with the task's id, and each fix with its regression
  test, so that a story's diff runs from the parent of its first task's
  commit to the last commit before its review.

### Key Entities

- **Slice**: a task covering one acceptance scenario or a few related ones,
  with the ids of the cases it covers.
- **Finding**: what a review reports, with the input or lines that show it;
  once reproduced it has a rating (HIGH, MEDIUM, LOW) and ends fixed,
  closed with its reason, dismissed or on the owner's list.
- **Owner's list**: what needs the owner's decision: findings still open
  after two rounds, findings whose fix would decide behaviour the spec did
  not, and converge's gaps left to the owner, reported at the feature's close.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The fragments total at most 120 lines, against 1.2.0's 331.
- **SC-002**: For a feature of three stories with logic, `tasks.md` holds at
  most half the tasks 1.2.0 lays out for the same spec.
- **SC-003**: A feature's close runs converge exactly once and the
  whole-branch review exactly once; a story's close runs at most one review
  and two re-checks.
- **SC-004**: Every rule in the fragments has a Sources entry in the README
  (100%).
- **SC-005**: The repository's checks pass on the release and fail, naming
  the cause, on each of: a fragment removed, a composed description changed,
  a referenced core passage changed.

## Assumptions

- The owner approves the spec and the plan by choosing to run the next
  command; no fragment is needed for that.
- "Fresh context" is a subagent or a new session that never saw the work,
  given the diff, the spec, the plan and `tasks.md`, not the conversation.
- The fast and full checks are named in the project's agent context file, as
  in 1.2.0.
- Delivering each story as its own pull request is out of scope: the feature
  stays one pull request.
- Spec Kit 1.4.6 remains the pinned release.
