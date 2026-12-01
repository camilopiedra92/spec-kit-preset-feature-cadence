# Feature Specification: A checkable cadence, and tighter practices inside it

**Feature Branch**: `003-checkable-cadence`

**Created**: 2026-12-01

**Status**: Approved

**Input**: Owner's brief, from the review in the dotfiles session of
2026-12-01. That review found that the cadence lives in prose nothing reads
(19 rules shipped unmeasured, and the one verification designed is an eval
the owner's usage budget rules out); that a test and its code come from one
context with nothing protecting the test afterwards; that tasks dictate code
before any test exists (dotfiles `specs/006-check-lock/tasks.md`, T013); that
the test list is the acceptance scenarios alone; that converge and the
whole-diff review both judge the spec against the code; that nothing says
when to commit or how a story's diff is taken; that a feature integrates as
one pull request at its end; and that the fragments countermand core text
instead of replacing it. The owner asked for the recommended fix to each.

## Clarifications

### Session 2026-12-01

The owner approved the spec and delegated each answer to the recommended
option.

- Q: How does a command know which files are tests, in a project of any
  language? → A: From `tasks.md`: every test task names its test file, and
  those paths are the feature's tests. No project configuration.
- Q: Where does a command read which id a test covers? → A: In the test
  task's line in `tasks.md`. The test itself also carries the id, in its
  name or a comment, for a person reading it; no command reads test code.
- Q: What form do ids take? → A: `US<n>-AS<m>` for a story's acceptance
  scenarios, `EC-<nnn>` for edge cases, `FR-<nnn>` for functional
  requirements. Success criteria are measured at the close, not covered by
  the test list.
- Q: How is a commit tied to its task? → A: Its message starts with the
  task's id (`T012: ...`); a close commit starts with the close task's id.
- Q: When a project states no rule on delivering per story, what happens? →
  A: One pull request for the feature, as today. A story marked deliverable
  is delivered on its own only where the project's rules say so.

## User Scenarios & Testing *(mandatory)*

The actors are the **owner** (approves specs, plans and amendments, decides
what stays open), the **agent** running the Spec Kit commands in a project
that installed the preset, and the **project's checks** (the command its CI
runs). The project is a git repository.

### User Story 1 - A command says whether a feature follows the cadence (Priority: P1)

The project's checks run one command that reads a feature's `tasks.md` and
says, with no model involved, whether it has the cadence's shape: stories
with logic laid out as test-then-code pairs, no parallel marker inside them,
a close task per story and one for the feature, a `## Review findings` table
whose rows carry valid values and their evidence, and owner's-list tasks left
unchecked. Each violation is named with a line, and the command fails.

**Why this priority**: every other rule in the preset is prose an agent may
or may not follow, and the eval that would show it costs the owner's weekly
usage. This is the one mechanism that turns rules into checks that can be
seen red, at no usage.

**Independent Test**: run the command on a `tasks.md` the cadence produced
and see it pass; break the file one way at a time and see each break named
with its line and the run fail.

**Acceptance Scenarios**:

1. **Given** a `tasks.md` laid out by this version of `/speckit-tasks`,
   **When** the command runs on it, **Then** it reports no violation and
   succeeds.
2. **Given** a story laid out as pairs in which a test task is not
   immediately followed by its implementation task, **When** the command
   runs, **Then** it names the line of the task that follows it, or the test
   task's own line when it is the last of its phase, and fails.
3. **Given** a task marked `[P]` inside a story laid out as pairs, **When**
   the command runs, **Then** it names that line and fails.
4. **Given** a story's phase with no close task, or a file with no `Close the
   feature` task, **When** the command runs, **Then** it names the phase's
   heading line, or the file's first line, and fails.
5. **Given** a `## Review findings` row whose severity, origin or ending is
   not one of the allowed values, whose combination is not allowed (a
   dismissed row with a severity or an origin; a deferred row whose origin is
   not `pre-existing`, since only a defect shown to predate the feature is
   deferred), or
   whose evidence is empty, **When** the command runs, **Then** it names the
   row's line and what is wrong, and fails.
6. **Given** a task marked `(owner's list)` that is checked, **When** the
   command runs, **Then** it names that line and fails.
7. **Given** a file with several violations, **When** the command runs,
   **Then** it reports every one, not only the first.
8. **Given** a `tasks.md` that does not declare this cadence's layout (one an
   earlier version or core wrote), **When** the command runs, **Then** it
   says the file was not checked and why, and does not fail.
9. **Given** a path that is missing or cannot be read, **When** the command
   runs, **Then** it fails with a status that differs from a violation's, and
   says what it could not read.

---

### User Story 2 - Work is committed as it is built (Priority: P1)

While `/speckit-implement` runs, each case's test is committed before its
code, and its code as a commit of its own; each close is a commit. A story's
diff and the feature's diff are therefore ranges of commits anyone can name.
One command checks that the history has that shape; another lists every
change to a test file that is not a test task's own commit, so a reviewer is
handed the list instead of finding it by reading.

**Why this priority**: the fragments review "the story's diff" without
saying how it is taken, and nothing deterministic protects a test once it has
been seen red. Agent-written tests drifting to confirm the code is the
failure the research names most often (README, "Sources").

**Independent Test**: build a fixture feature with the cadence and read the
history: a test commit precedes each code commit and the command that
checks commits passes; the command that lists changed tests prints nothing;
change a test inside a code commit and it names the file and the commit.

**Acceptance Scenarios**:

1. **Given** a case laid out as a pair, **When** the agent builds it, **Then**
   the test task's commit holds the test and not the code, the
   implementation task's commit follows it, and each message starts with its
   task's id.
2. **Given** a story's close task, **When** it completes, **Then** a commit
   marks it, and the story's diff is the range from the previous close (or
   the feature's start) to that commit.
3. **Given** a test file changed by a commit that is not the commit of a
   test task naming that file, **When** the listing command runs over the
   feature's range, **Then** it names the file and that commit.
4. **Given** a test changed as its own step (the project's rule for a wrong
   test), committed under its test task's id with the reason in the commit's
   subject, **When** the listing command runs, **Then** it still lists it,
   and the reviewer's brief carries the list, subjects included.
5. **Given** a feature whose test files were changed only by their own test
   tasks' commits, **When** the listing command runs, **Then** it prints
   nothing and succeeds.
6. **Given** the working tree holds changes the agent did not make when a
   task's commit is due, **When** the agent commits, **Then** only the task's
   own paths are in the commit.
7. **Given** a checked test or implementation task with no commit in the
   feature's range, an implementation task committed before its test task,
   or a test task's commit that changes its implementation task's file,
   **When** the command that checks commits runs, **Then** it names the
   task's line and fails.

---

### User Story 3 - The test list covers the whole spec, by id (Priority: P1)

`/speckit-specify` gives every acceptance scenario, edge case and functional
requirement an id. `/speckit-tasks` builds a story's test list from its
acceptance scenarios, the edge cases that belong to it, and each functional
requirement no scenario exercises. A story that is only wiring gets one test
through its outermost interface. Each test task, and the test it writes,
names every id it exercises, so a command reads which ids have a test and
which do not.

**Why this priority**: scenarios alone leave edge cases and requirements to
judgement, a wiring story is never exercised end to end, and coverage of the
spec is today re-derived by a model reading everything, which was the
costliest step measured (README, "Results").

**Independent Test**: specify and task a fixture feature with an edge case, a
requirement no scenario exercises, and a wiring-only story; the test list
holds a pair for each and one test for the wiring story; the coverage command
lists no id without a test; delete one test task and it names that id.

**Acceptance Scenarios**:

1. **Given** a new spec, **When** `/speckit-specify` writes it, **Then** every
   acceptance scenario, edge case and functional requirement has an id unique
   in the spec.
2. **Given** a story with logic, **When** `/speckit-tasks` lays it out,
   **Then** its pairs cover its acceptance scenarios, its edge cases and each
   functional requirement no scenario exercises, and each test task names
   every id its test exercises: its case, and each requirement that case
   exercises.
3. **Given** a story that is only wiring, **When** `/speckit-tasks` lays it
   out, **Then** it has one test task, through the story's outermost
   interface, naming the ids that test exercises; the story's other ids are
   recorded as not tested, with the reason.
4. **Given** an id the project's rules say deserves no test, **When**
   `/speckit-tasks` leaves it out, **Then** `tasks.md` records the id as not
   tested, with the reason.
5. **Given** a feature's spec and `tasks.md`, **When** the coverage command
   runs, **Then** it lists every id that has neither a test task nor a
   not-tested record, and fails if there is one.
6. **Given** a case found while building, **When** it is added, **Then** it
   gets an id in the spec through an amendment (User Story 6) before its
   pair is added.

---

### User Story 4 - An implementation task names its test, not the code (Priority: P2)

An implementation task says which test it makes pass and which file it
changes. It carries no code, no names of functions or variables to write, no
steps. Design constraints stay in the plan and its contracts.

**Why this priority**: a task that dictates the code fixes the design before
the first test runs, which is the rework Canon TDD's one-case-at-a-time
exists to avoid.

**Independent Test**: task a fixture feature and read each implementation
task: it names a test task's id and a path and nothing that prescribes the
code; the cadence command (User Story 1) fails on one that names no test.

**Acceptance Scenarios**:

1. **Given** a pair, **When** `/speckit-tasks` writes its implementation
   task, **Then** the task names the test task it makes pass and the file it
   changes.
2. **Given** an implementation task that names no test task, in a story laid
   out as pairs, **When** the cadence command runs, **Then** it names the
   line and fails.
3. **Given** a task no case needs (wiring, logging), **When** it is written,
   **Then** it names the file and what it wires, and follows the last pair.

---

### User Story 5 - Converge owns coverage, the reviews own correctness (Priority: P2)

Converge answers one question: is everything the spec asks for built, and
was anything built that it did not ask for. The story, whole-diff and
combined-diff reviews answer another: does the code do what it was built to
do, correctly. Neither is asked the other's question. Converge starts from
the coverage command's output, not from reading everything.

**Why this priority**: two fresh contexts judging the spec against the code
pay twice for one answer, and the reviewer told to judge both reports gaps
converge already owns.

**Independent Test**: read the reviewer's brief and converge's fragment: no
sentence gives the same judgement to both; in a fixture feature with one
requirement unbuilt and one defect, converge reports the first and not the
second, the review the second and not the first.

**Acceptance Scenarios**:

1. **Given** the reviewer's brief, **When** a review runs, **Then** it
   reports defects, each with its failing input, and does not report a
   requirement as unbuilt or code as unrequested.
2. **Given** a requirement with no code, **When** converge runs, **Then** it
   reports the gap; a reviewer that notices it says only that it is
   converge's.
3. **Given** the coverage command's output, **When** converge runs, **Then**
   it is given that output and judges what a command cannot: whether a
   covered id is built in full, and what was built that no id asks for.

---

### User Story 6 - The spec is amended, with approval, when building proves it wrong (Priority: P2)

When building shows the spec is wrong, contradicts itself or is silent on
behaviour the code must decide, the agent stops, writes the amendment into
the spec under a dated heading with what was observed, and asks the owner to
approve it. Building continues only after the approval. The plan and
`tasks.md` are then brought in line before any code that depends on it.

**Why this priority**: today the spec is corrected after the fact to match
the code (dotfiles `specs/002-gate-judges-commit/tasks.md`, T017), which
makes the code the source of truth and the approval of the spec a formality.

**Independent Test**: in a fixture feature whose spec contradicts itself,
`/speckit-implement` stops at the case that meets the contradiction, the
spec gains a dated amendment, and no code for that case exists until the
approval is given.

**Acceptance Scenarios**:

1. **Given** a case whose expected result the spec states two ways, **When**
   the agent reaches it, **Then** it stops before writing that case's code,
   writes the amendment and asks for approval.
2. **Given** an approved amendment, **When** building resumes, **Then** the
   plan and `tasks.md` are updated first, and the amendment's cases join the
   test list with ids.
3. **Given** a finding or a converge task that would decide behaviour the
   spec never decided, **When** it is sorted, **Then** it goes to the owner's
   list as today, and what the owner decides is written as an amendment.
4. **Given** a wording fix that changes no behaviour, **When** the agent
   makes it, **Then** no approval is asked, and the amendment heading records
   it.

---

### User Story 7 - Each story's close asks what can be removed (Priority: P3)

At a story's close, on green, the agent looks at the story's diff for what
can be deleted or made simpler without changing behaviour: duplication the
story introduced, code no test needs, an abstraction with one caller. What
it changes is a commit of its own, and the fast checks run again.

**Why this priority**: refactoring is a step of the cycle that no task asks
for, and what no task asks for is skipped; and no reviewer owns structure,
since style belongs to the linter and the reviewer judges correctness.

**Independent Test**: in a fixture story built with a duplicated helper, the
close removes the duplicate in a commit that changes no test, and the fast
checks pass after it.

**Acceptance Scenarios**:

1. **Given** a story's tasks marked done and the fast checks green, **When**
   the close runs, **Then** it includes a step that looks for what can be
   deleted or simplified, before any review.
2. **Given** that step changes code, **When** it commits, **Then** the commit
   changes no test file, and the fast checks pass after it.
3. **Given** that step finds nothing, **When** the close continues, **Then**
   the close records that nothing was removed.
4. **Given** a simplification that would change behaviour, **When** the agent
   considers it, **Then** it is not made: it is a finding or an amendment.

---

### User Story 8 - An independent story can ship as its own pull request (Priority: P3)

`/speckit-tasks` marks each story as deliverable on its own or not. A story
marked deliverable can be closed, reviewed and merged on green before the
next begins; the feature's close then covers what remains. The project's own
rules say whether it does so.

**Why this priority**: a feature that integrates once, at its end, grows
until it cannot be reviewed or abandoned cheaply (dotfiles decision 0001:
124 commits, about 16,100 lines, never merged).

**Independent Test**: task a fixture feature with one independent story and
one that builds on it; the first is marked deliverable on its own, and
building it alone leaves the project's full checks green.

**Acceptance Scenarios**:

1. **Given** a story no later story is needed for, **When** `/speckit-tasks`
   writes its phase, **Then** the close task says the story can be delivered
   on its own.
2. **Given** such a story and a project whose rules deliver per story,
   **When** its close completes, **Then** the full checks run and the story
   is offered as a pull request before the next story begins; in a project
   that states no such rule, the feature is one pull request.
3. **Given** a story delivered on its own, **When** the feature's close runs,
   **Then** converge covers the whole feature, and the whole-diff review's
   range starts where the delivered story ended: that story was reviewed at
   its own close.

---

### User Story 9 - The composed text holds no countermanded passage (Priority: P2)

A project that installs the preset reads, in each composed command and in
the tasks template, one statement of each rule. The passages the fragments
countermand today — tests optional, a story's tests all first, the order
models then services, the parallel markers and examples inside a story — are
no longer in the composed text. Core text that stays is written to, not
against. The default for which code deserves a
test is stated once.

**Why this priority**: an instruction followed by its own contradiction
leaves the outcome to which sentence the agent weighs, and the template the
agent fills in still shows the layout the fragment forbids.

**Independent Test**: install the preset in a scratch project and search the
composed skills and the resolved tasks template for each countermanded
passage: none is found, and each fragment no longer says it overrides what
is above it.

**Acceptance Scenarios**:

1. **Given** the preset installed on the pinned CLI, **When** the composed
   skills and the resolved tasks template are searched for each passage this
   version replaces, **Then** none is present.
2. **Given** the composed text, **When** it is searched for the default of
   which code deserves a test, **Then** it is stated in one place and
   referred to elsewhere.
3. **Given** a later release of the CLI that renames or removes a passage
   this version replaces, **When** the composition check runs, **Then** it
   fails and names the passage.
4. **Given** the composed skills, **When** their descriptions are compared
   with core's, **Then** they are unchanged.

---

### User Story 10 - The release records what was not measured (Priority: P2)

The README lists each rule this version adds or changes, whether a command
now checks it, and for the rest that it ships unmeasured on the owner's
decision, with the metric the next eval uses.

**Why this priority**: constitution III; and a reader of the README must be
able to tell a rule a command checks from one that rests on the agent.

**Independent Test**: read the README's record against the changelog: every
changed rule has a row saying checked by which command, or unmeasured with
its metric.

**Acceptance Scenarios**:

1. **Given** the release, **When** the README's record is read, **Then**
   every rule this version adds or changes has a row.
2. **Given** a rule a command checks, **When** its row is read, **Then** it
   names the command and the test case that was seen to fail.

---

### Edge Cases

- **EC-001**: a story's code deserves no test by the project's rules, and it
  is not wiring through an interface (documentation, a configuration value):
  it gets no test task, and its ids are recorded as not tested with the
  reason.
- **EC-002**: a feature built on the default branch, or in a repository
  where the agent may not commit: the commit rules cannot hold; the agent
  says so at the start and stops rather than build without them.
- **EC-003**: a test file renamed or moved by a commit that is not a test
  task's own: the listing command reports it as changed, with both paths.
- **EC-004**: a `tasks.md` with a `## Review findings` table and no rows yet:
  valid.
- **EC-005**: a convergence phase appended after `Close the feature`: its
  tasks are checked by the same rules as any other phase's, except that it
  needs no close task.
- **EC-006**: an id present in the spec and in two test tasks: valid; the
  coverage command asks for at least one.
- **EC-007**: an id named by a test task that the spec does not hold: the
  coverage command names it and fails.
- **EC-008**: a test task that names no file: the commands cannot tell which
  file is its test; the cadence command names the line and fails, and the
  other commands skip that task rather than fail it a second time.
- **EC-009**: an amendment the owner rejects: the spec keeps its text, the
  rejected amendment stays recorded as rejected, and the case goes to the
  owner's list.
- **EC-010**: the preset installed without the extension: a fragment that
  needs a command's output finds the script missing, says the extension is
  not installed, and stops; it does not go on without the output.
- **EC-011**: a `tasks.md` that declares a layout newer than the installed
  commands know: reported as not checked, like one that declares none.
- **EC-012**: a commit in the range that starts with no task's id, or a merge
  commit: the first is read as a commit with no task, so a test it changes
  is listed; the second is not read.
- **EC-013**: the commands that read history, run outside a repository or in
  a shallow clone: they fail with the unreadable status and say why.
- **EC-014**: an id defined twice in the spec: the coverage command names it
  and fails.
- **EC-015**: a `tasks.md` with CRLF line endings, or with no newline after
  its last line: read the same as one without either.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The preset MUST provide a command that checks a feature's
  `tasks.md` against the cadence's layout with no model involved, reports
  every violation with its line, succeeds on none, fails on any, and fails
  with a different status when it cannot read its input.
- **FR-002**: That command MUST check: pairs alternate in a story laid out as
  pairs, with tasks no case needs after the last pair; a test task names its
  test file and the ids it covers; no `[P]` inside such a story; an implementation task of a pair names
  its test task; a close task ends each story's phase and the foundational
  phase; `Close the feature` exists; `## Review findings` follows it; each
  row's values and combinations are allowed and its evidence is not empty;
  an `(owner's list)` task is unchecked.
- **FR-003**: `/speckit-tasks` MUST write into `tasks.md` a declaration of
  the layout version it used, and the command MUST check only files that
  declare a version it knows, reporting any other as not checked. Every
  command that reads `tasks.md` MUST do the same.
- **FR-004**: The implement fragment MUST have each test task and each
  implementation task committed on its own, the test's first, each commit
  holding only that task's paths and its checkbox in `tasks.md`, and its
  message starting with the task's id; each close, and its refactor step,
  committed under the close task's id; a finding's fix under the finding's
  number (`F<n>: `); a wrong test corrected as its own step under its test
  task's id, the reason in the subject.
- **FR-005**: The implement fragment MUST define a story's diff and the
  feature's diff as commit ranges, and hand each review its range.
- **FR-006**: The preset MUST provide a command that lists, over a commit
  range, every change to a test file (the files the feature's test tasks
  name) made by a commit that is not the commit of a test task naming that
  file, with that commit; the reviewer's brief MUST carry its
  output.
- **FR-007**: The specify fragment MUST have every acceptance scenario, edge
  case and functional requirement carry an id unique in the spec:
  `US<n>-AS<m>`, `EC-<nnn>` and `FR-<nnn>`.
- **FR-008**: The tasks fragment MUST build a story's test list from its
  acceptance scenarios, its edge cases and each functional requirement no
  scenario exercises; MUST give a wiring-only story one test through its
  outermost interface; and MUST have each test task name every id its test
  exercises. A requirement no scenario exercises goes to the story it
  serves, or to the foundational phase when it serves none. A story is
  wiring-only when, by the project's rule for which
  code deserves a test, none of its code has logic of its own, and it is
  reached through an interface a test can call.
- **FR-009**: An id left without a test MUST be recorded in `tasks.md` as not
  tested, with the reason.
- **FR-010**: The preset MUST provide a command that reads a feature's spec
  and `tasks.md` and lists every id with neither a test task nor a
  not-tested record, every id a task names that the spec lacks, and every id
  the spec defines twice, failing if there is one.
- **FR-011**: The tasks fragment MUST have an implementation task name the
  test task it makes pass and the file it changes, and nothing that
  prescribes the code.
- **FR-012**: The reviewer's brief MUST limit every review to correctness,
  and the converge fragment MUST limit converge to what is built against
  what the spec asks; no sentence may give one judgement to both.
- **FR-013**: Converge MUST be given the coverage command's output.
- **FR-014**: The implement fragment MUST stop the build when the spec is
  wrong, self-contradictory or silent on behaviour the code must decide,
  have the amendment written into the spec under a dated heading, and
  resume only on the owner's approval; a wording fix that changes no
  behaviour needs none.
- **FR-015**: A story's close MUST include, on green and before any review, a
  step that removes or simplifies without changing behaviour, committed on
  its own with no test file changed, followed by the fast checks.
- **FR-016**: The tasks fragment MUST mark each story as deliverable on its
  own or not, and the implement fragment MUST run the full checks at the
  close of a story delivered on its own. Whether a deliverable story is
  delivered on its own is the project's rule; with none, the feature is one
  pull request.
- **FR-017**: The composed commands and the resolved tasks template MUST NOT
  contain a passage this version replaces, and no fragment may state that it
  overrides text above it.
- **FR-018**: The default for which code deserves a test MUST be stated once
  in the composed text.
- **FR-019**: The composition check MUST fail, naming the passage, the
  section or the template, when one this version replaces or builds on is
  absent from, or changed in, core at the release the check runs on: the
  pinned one on every change, the latest weekly.
- **FR-020**: Each command the preset provides MUST have a check that drives
  it against fixtures and has been seen to fail with the behaviour broken by
  hand.
- **FR-021**: The README MUST record each rule added or changed: the command
  that checks it with the test case seen to fail, or that it ships unmeasured on the owner's decision of
  2026-12-01, with the next eval's metric.
- **FR-022**: Which tests run after a step, how a red is judged and which
  code deserves a test MUST stay the installing project's rules
  (constitution IV); this version adds no restatement of them.
- **FR-023**: The preset MUST provide a command that checks, over a commit
  range, that every checked test task and implementation task has a commit
  starting with its id, that an implementation task's commit follows its
  test task's, and that a test task's commit changes its test file and not
  its implementation task's file, naming each task's line that fails.

### Key Entities

- **Id**: the name of one acceptance scenario (`US<n>-AS<m>`), edge case
  (`EC-<nnn>`) or functional requirement (`FR-<nnn>`), unique in its spec; what a test task and a not-tested record
  refer to.
- **Layout declaration**: the line in `tasks.md` naming the layout version
  `/speckit-tasks` used; what decides whether the cadence command checks the
  file.
- **Pair**: a test task naming an id, immediately followed by the
  implementation task naming that test task.
- **Not-tested record**: an id with the reason it has no test.
- **Amendment**: a dated entry in the spec with what was observed, what
  changes, and the owner's approval or rejection.
- **Range**: the commits that make up a story's diff or the feature's.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Every acceptance scenario of User Stories 1 to 3 that names a
  command's behaviour has a check that was seen to fail with that behaviour
  broken by hand.
- **SC-002**: Of the rules the README listed as unmeasured at 1.2.0, each
  that a file's shape or the history can show is now checked by a command:
  the ones the plan's table "Evidence per rule" marks so, decided before
  building. The README names which, and which remain unmeasured.
- **SC-003**: The composed skills and the resolved tasks template contain
  none of the replaced passages, at the pinned CLI and at the latest.
- **SC-004**: Each of the four commands runs in under one second, with no
  network and no model, measured by its own test on the CI runner against
  the fixture `tests/fixtures/fifty` (fifty tasks, and a history of one
  commit per task).
- **SC-005**: No sentence of the reviewer's brief and of the converge
  fragment assigns the same judgement to both. Verified by a reviewer
  reading both texts: the brief has no instruction to report an unbuilt
  requirement or unrequested code other than to hand it to converge, and the
  converge fragment has none to report a defect.
- **SC-006**: A project that installed 1.2.0 can move to this version with
  the commands its README gives, and its features tasked before the move
  still pass the project's checks.

## Assumptions

- No behaviour eval runs for this release: the owner's standing decision of
  2026-12-01. What a command can check is checked; the rest is recorded as
  unmeasured.
- The repository's constitution is not a constraint on this feature: the
  owner said so on 2026-12-01. Principle I (append-only prose, no scripts)
  and principle III (a rule ships on eval evidence) are amended to what this
  spec needs, in this feature's first pull request, together with the checks
  the amended text names, so the constitution never describes a check that
  does not exist: fragments that replace the text they change instead of
  countermanding it, commands shipped the way Spec Kit ships them, and a
  rule shown by a check seen red wherever a file's shape or the history can
  show it, with an eval only for what no command can read. How the commands
  are packaged is the
  plan's to decide.
- A project runs the commands from its own checks; the preset does not add
  them to a project's CI by itself.
- Committing during `/speckit-implement` is authorized by the owner's
  running that command; pushing and opening pull requests stay the
  project's rules.
- Whether a project delivers per story is the project's rule; the preset
  marks which stories allow it.
- Model routing stays out of scope (dotfiles decision 0001).
