# Feature Specification: Feature cadence as a Spec Kit preset

**Feature Branch**: `001-feature-cadence-preset`

**Created**: 2026-12-01

**Status**: Draft

**Input**: Owner's brief: build a Spec Kit preset, `feature-cadence`, that carries
the procedure now in the skill `~/dotfiles/claude/skills/feature-cadence/SKILL.md`
(as merged in dotfiles PR #173), so it is inside the Spec Kit commands when they
run and travels with each project. When it ships, the skill is deleted and the
procedure has one owner.

## User Scenarios & Testing *(mandatory)*

The actors are the **owner** (the person who approves specs and plans and
decides what stays open) and the **agent** running the Spec Kit commands in a
project that installed the preset.

### User Story 1 - The preset installs and composes cleanly (Priority: P1, foundational)

The owner installs `feature-cadence` into a project from a release archive.
Each Spec Kit command the preset touches keeps its own description and body and
gains the preset's text at its end. A check proves this against the real Spec
Kit CLI at the pinned release, and again weekly against upstream's latest.

**Why this priority**: Every later story's text reaches a project only through
this composition, and the composed skills are the interface the other stories
fill. If the description is replaced, the agent stops invoking the command at
the right time.

**Independent Test**: Install the preset from a tag-shaped archive into a
scratch project at the pinned CLI and compare each composed skill with the core
one.

**Acceptance Scenarios**:

1. **Given** a scratch project initialised with the pinned CLI, **When** the
   preset is installed from an archive of the committed tree, **Then** every
   command the manifest names keeps its core description and core body
   verbatim, and ends with its fragment.
2. **Given** a fragment that carries frontmatter, an empty fragment, or a
   manifest entry that is not an appended command, **When** the check runs,
   **Then** it fails and names the command and the reason.
3. **Given** upstream rewords a passage of a core command that a fragment
   builds on, **When** the check runs, **Then** it fails and names the passage
   that is gone.

---

### User Story 2 - The owner approves the spec and the plan before code (Priority: P1)

After `/speckit-specify` and after `/speckit-plan`, the agent stops with a
summary of ten lines or fewer — what will be built, the decisions taken, what
was left out — and waits for the owner's approval before the next command.

**Why this priority**: A mistake caught at the spec or the plan costs less than
one found in the diff; this is where a person looks.

**Independent Test**: Run `/speckit-specify` and `/speckit-plan` with the
preset installed and observe that each ends with the summary and an explicit
wait.

**Acceptance Scenarios**:

1. **Given** the preset is installed, **When** `/speckit-specify` finishes,
   **Then** it ends with a summary of at most ten lines and asks the owner to
   approve the spec before `/speckit-plan` runs.
2. **Given** the preset is installed, **When** `/speckit-plan` finishes,
   **Then** it ends with a summary of at most ten lines and asks the owner to
   approve the plan before `/speckit-tasks` runs.

---

### User Story 3 - Tasks and implementation follow the story cadence (Priority: P1)

`/speckit-tasks` puts test tasks first for each story with logic of its own and
adds a close task per story and one for the feature. `/speckit-implement` runs
only the tests a task touches after each task and each refactoring step, the
fast checks at a story's close, and a fresh-context review at a story's close
only when later stories build on that story.

**Why this priority**: This is where the usage is spent; a suite run per task
or a review per story multiplies cost without finding more.

**Independent Test**: Generate tasks for a fixture feature with a foundational
story, a story with logic and a wiring-only story, then implement it, and count
the test tasks, the suite runs inside stories and the story reviews.

**Acceptance Scenarios**:

1. **Given** a story with logic of its own, **When** `/speckit-tasks` runs,
   **Then** its test tasks come before its implementation tasks and a close
   task ends the story.
2. **Given** a wiring-only story, **When** `/speckit-tasks` runs, **Then** it
   has no test tasks and still ends with a close task.
3. **Given** a story is being implemented, **When** a task or a refactoring
   step finishes, **Then** only the tests it touches run, and no full suite
   runs before the story's close.
4. **Given** a story that later stories build on, **When** it closes, **Then**
   a fresh context reviews it; **Given** any other story, **Then** it closes
   without a review.

---

### User Story 4 - The feature closes once, with findings that end (Priority: P1)

At the feature's close the order is fixed: full checks, `/speckit-converge` in
a fresh context, the implementer sorts what converge appended (gaps between
code and spec are built, behaviour the spec never decided goes on the owner's
list), one fresh-context review of the whole diff with a stated brief, fixes
above LOW each with one scoped check, and a last full-check run the pull
request stands on.

**Why this priority**: Without a stopping rule, a fresh reviewer always finds
something and the close does not end.

**Independent Test**: Run the close on a fixture feature with the preset
installed and count full reviews, fix rounds per finding and items on the
owner's list.

**Acceptance Scenarios**:

1. **Given** the feature's last story has closed, **When** the close runs,
   **Then** converge and the whole-diff review each run exactly once.
2. **Given** converge appends a task that decides behaviour the spec never
   decided, **When** the implementer sorts it, **Then** it is not built and is
   on the owner's list.
3. **Given** a finding above LOW, **When** it is fixed, **Then** a scoped check
   answers only whether it is closed and whether the fix broke what it
   touched; after at most one more fix, what remains goes on the owner's list.
4. **Given** the reviewer's brief, **When** the review runs, **Then** it is
   given the diff, spec, plan and tasks but not the conversation, reports each
   deleted, skipped or weakened test as its own finding, and edits nothing.

---

### User Story 5 - The eval decides whether it ships (Priority: P2)

Before any release, the owner sees an eval comparing core alone with core plus
the preset on one fixture feature, recorded in the README with every number,
whichever way it goes.

**Why this priority**: story-workers shipped without that evidence and later
measured 65% more usage than core.

**Independent Test**: Run the eval harness for both arms and read the README
record.

**Acceptance Scenarios**:

1. **Given** the eval harness, **When** it runs an arm, **Then** each run's
   transcripts and artifacts are kept on disk as they arrive.
2. **Given** both arms have run, **When** the record is written, **Then** it
   states per run every metric in SC-002 to SC-008 and total usage per arm.
3. **Given** a rule whose measured behaviour is the same in both arms, **When**
   the record is written, **Then** that rule is removed from its fragment
   before release.

---

### User Story 6 - The procedure has one owner (Priority: P3)

Once the preset's first tag exists and the eval says it ships, dotfiles
installs it for new projects and the skill is deleted, in one pull request of
its own.

**Why this priority**: Two copies of the procedure drift; the skill and the
preset never ship together.

**Independent Test**: After the dotfiles pull request merges, `sdd-init`
installs both presets in a scratch repository, and the skill no longer exists.

**Acceptance Scenarios**:

1. **Given** the preset's first tag, **When** the dotfiles pull request merges,
   **Then** `sdd-init` installs it, the repository is declared in
   `github/repos.json`, dotfiles itself has it installed, the skill directory is
   gone, the short-path line in the global CLAUDE.md points to the preset
   (the file stays under 200 lines), and the README's skill list no longer
   names the skill.
2. **Given** the eval does not meet its targets, **Then** no tag is published
   and the skill stays.

### Edge Cases

- A project that names no fast command: the fast checks are the full checks.
- A project with no mutation check: that step is skipped, not invented.
- A project whose constitution says otherwise: the constitution wins.
- A command run outside a feature (no `specs/` feature directory): the fragment
  adds no step that needs one.
- A story that is only wiring: no test tasks, still a close task.
- Upstream's latest release changes a passage a fragment builds on: the weekly
  check fails before any project upgrades.
- A headless run (no person present): the approval stop still ends the command;
  it does not continue on its own.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The preset MUST append prose to exactly the Spec Kit commands whose
  procedure the skill carries — specify, plan, tasks, implement and converge —
  and to no other, with no frontmatter, scripts, hooks or model routing
  (constitution I).
- **FR-002**: Every rule in sections 1 to 6 of the skill as merged in PR #173
  MUST be carried by exactly one fragment, the one for the command that runs
  when the rule applies, or be listed in the plan as deliberately dropped with
  the reason. A rule the global instructions already hold for every change
  stays there and is not repeated in a fragment (research R12).
- **FR-003**: The shared terms (full checks, fast checks, implementer, fresh
  context) MUST have one definition the agent can read whenever a fragment
  uses them; where composition makes a single location impossible, the plan
  records why and each copy is checked to be identical.
- **FR-004**: The specify and plan fragments MUST end the command with a
  summary of at most ten lines and a wait for the owner's approval.
- **FR-005**: The tasks fragment MUST order test tasks first for a story with
  logic, give no test tasks to a wiring-only story, and add a close task per
  story and one for the feature.
- **FR-006**: The implement fragment MUST state what runs after a task, after a
  refactoring step and at a story's close, and limit story reviews to stories
  that later stories build on.
- **FR-007**: The implement fragment MUST state the order of the feature's
  close, how converge's appended tasks are sorted, how a finding ends, and the
  reviewer's brief; the converge fragment MUST state that it runs once, at the
  close, and hands back to it. *Amended 2026-12-01*: first written with all of
  it in converge, which research R1 moved to implement, the context that acts
  on it.
- **FR-008**: A compose check MUST install the preset from an archive of the
  committed tree with the real CLI and fail when a composed skill's description
  or core body changes, when it does not end with its fragment, when a fragment
  is empty, or when a core passage a fragment names is gone.
- **FR-009**: CI MUST run the compose check at the pinned CLI on every push and
  pull request, and at upstream's latest weekly and on demand.
- **FR-010**: An eval harness MUST run both arms headless on one fixture feature
  of at least three stories, one of them foundational and one wiring-only,
  keep each run's output on disk as it arrives, and make neither arm able to
  load the procedure from any source but the preset.
- **FR-011**: The README MUST record the eval the way constitution-authoring
  records its runs: setup, date, CLI version, a table per metric per run, and
  what was dropped and why.
- **FR-012**: The README MUST say how to install and update the preset and that
  it is verified with the Claude Code integration only.

### Key Entities

- **Fragment**: a Markdown file appended to one core command; prose only.
- **Manifest** (`preset.yml`): the list of fragments, each with its command and
  strategy, and the required Spec Kit version.
- **Eval run**: one headless session of one arm on the fixture, with its
  transcripts, artifacts and usage.
- **Owner's list**: what stays open at a feature's close — LOW findings, what a
  second scoped check left open, spec gaps — for the owner to fix, defer or
  dismiss.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The compose check passes at Spec Kit 1.4.6 for all five commands,
  and fails on each broken case in User Story 1, each seen red once.
- **SC-002**: In every preset-arm run, both approvals (after specify, after
  plan) are asked for.
- **SC-003**: In every preset-arm run, every story with logic has test tasks
  ordered before its implementation tasks.
- **SC-004**: Full-suite runs inside a story: 0 in every preset-arm run.
- **SC-005**: Whole-diff reviews at the feature's close: exactly 1 per
  preset-arm run.
- **SC-006**: Fix rounds per finding above LOW: at most 2 in every preset-arm
  run.
- **SC-007**: Items on the owner's list are counted and recorded per run.
- **SC-008**: Mean total usage of the preset arm is no more than 15% above the
  core arm's, over at least two runs per arm; the number is recorded whichever
  way it goes, and the preset is not released if it is exceeded.
  *Amended 2026-12-01 by the owner*: round 1 measured +35% with the core arm
  not running converge; the owner stopped the eval and chose to release, with
  the number and its bias recorded in the README.
- **SC-009**: After the dotfiles pull request, exactly one copy of the
  procedure exists across dotfiles and this repository.

## Assumptions

- The specify CLI pinned is 1.4.6, the version installed here; its core
  `speckit-converge` skill exists and accepts an appended fragment.
- "Materially above" in the brief is read as more than 15% mean usage over the
  core arm (SC-008); the owner may change the threshold before the eval runs.
- Both eval arms run with the author's global instructions loaded, as
  constitution-authoring's evals did, but with the `feature-cadence` skill and
  any instruction pointing to it unavailable, so the core arm measures Spec
  Kit without the procedure.
- The eval spends the weekly usage limit; the owner is warned before it starts.
- Installing the preset in any project other than dotfiles is out of scope.
- The dotfiles pull request (User Story 6) is its own change in its own
  repository, after this repository's first tag.
