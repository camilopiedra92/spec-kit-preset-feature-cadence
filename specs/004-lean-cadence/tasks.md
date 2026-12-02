# Tasks: A lean cadence for spec-driven development with agents

**Input**: Design documents from `specs/004-lean-cadence/`

**Prerequisites**: [plan.md](plan.md), [spec.md](spec.md),
[research.md](research.md), [contracts/fragments.md](contracts/fragments.md),
[quickstart.md](quickstart.md)

**Laid out as 2.0.0's contract prescribes** (dogfooding it): one task per
slice, naming what it covers; no `[P]` inside a story; a close task per story
and for the feature. This repository does not install the preset, so the
closes follow [contracts/fragments.md](contracts/fragments.md) by hand.

**Tests**: no task here holds logic of its own by the default of FR-001: the
fragments are prose, the manifest and `tests/anchors.tsv` are data, and
`tests/check.sh` is wiring. The checks that guard them, `tests/compose.sh`
and `tests/compose-test.sh`, exist and have been seen red (README, Verified);
each task ends with them green. Fast checks: `tests/check.sh --fast`; full:
`tests/check.sh`.

**Commits**: one per task, its message starting with the task id (FR-016).

## Phase 1: Foundational (the repository's checks)

**Purpose**: the checks every later task is verified by, without the eval
harness (FR-014).

- [X] T001 Delete the eval and scoring harness: tests/eval.sh, tests/eval-test.sh, tests/score.sh, tests/score-test.sh, tests/fixtures/, and the `/eval-runs/` entry with its comment in .gitignore (FR-014, research R7)
- [X] T002 Make tests/check.sh run only shellcheck, shfmt, tests/compose-test.sh (left out by `--fast`) and tests/compose.sh, its header saying so; update the Commands section of CLAUDE.md to match, without the eval commands (FR-014)
- [X] T003 Close the foundational phase with review

**Checkpoint**: `tests/check.sh` green on 1.2.0's fragments, with no eval
left.

---

## Phase 2: User Story 1 - Tasks are laid out as test-first slices (Priority: P1) 🎯 MVP

**Goal**: `/speckit-tasks` writes stories as slices with case ids, no `[P]`
inside a story, close tasks.

**Independent Test**: read the composed `speckit-tasks` skill against
[contracts/fragments.md § speckit.tasks](contracts/fragments.md); `tests/check.sh` green.

- [X] T004 [US1] Rewrite commands/speckit.tasks.md to the contract's § speckit.tasks rows, ≤ 35 lines, and set the `speckit.tasks` rows of tests/anchors.tsv to the passages it refers to; covers US1-AS1–AS5, FR-001–FR-003, EC-002
- [X] T005 [US1] Close US1 with review

**Checkpoint**: tasks come out as slices.

---

## Phase 3: User Story 2 - A story closes with one scoped review that ends (Priority: P1)

**Goal**: `/speckit-implement` builds each case test-first, commits per task,
and closes a story with one scoped review, capped re-checks and the owner's
list.

**Independent Test**: read the composed `speckit-implement` skill against the
contract's story rows; `tests/check.sh` green.

- [X] T006 [US2] Write commands/speckit.implement.md's opening, terms, "Inside a story" and "A story's close" with the finding rules, to the contract's § speckit.implement rows for FR-003–FR-007 and FR-016, and set the `speckit.implement` rows of tests/anchors.tsv they refer to; covers US2-AS1–AS7, EC-001, EC-003, EC-005, EC-006
- [X] T007 [US2] Close US2 with review

**Checkpoint**: a story's close ends after one review and at most two
re-checks.

---

## Phase 4: User Story 3 - The feature closes with one coverage check and one review (Priority: P1)

**Goal**: the feature's close runs converge once, builds what the spec
decided, reviews the whole branch once and reports the owner's list;
converge hands back to it.

**Independent Test**: read the composed `speckit-implement` and
`speckit-converge` skills against the contract's close and converge rows;
`tests/check.sh` green.

- [X] T008 [US3] Add "The feature's close" to commands/speckit.implement.md, to the contract's rows for FR-008–FR-011, keeping the whole fragment ≤ 70 lines, with its anchor rows; covers US3-AS1–AS6, EC-004
- [X] T009 [US3] Rewrite commands/speckit.converge.md to the contract's § speckit.converge rows, ≤ 12 lines, with its anchor rows; covers US3-AS7, FR-012
- [X] T010 [US3] Remove the speckit.specify and speckit.plan entries from preset.yml, delete commands/speckit.specify.md and commands/speckit.plan.md and their tests/anchors.tsv rows, and rewrite the three remaining descriptions and the preset description in preset.yml; covers FR-013
- [X] T011 [US3] Close US3 with review

**Checkpoint**: the preset composes as three fragments.

---

## Phase 5: User Story 4 - The preset stays small and composes on the pinned CLI (Priority: P2)

**Goal**: version 2.0.0 released with its README and changelog.

**Independent Test**: `tests/check.sh` green; `wc -l commands/*.md` ≤ 120;
every fragment rule found under the README's Sources.

- [X] T012 [US4] Set `version: "2.0.0"` in preset.yml and move the CHANGELOG.md `[Unreleased]` section to `[2.0.0]`: what changed, what was removed, the update command, and that finished features' `## Review findings` tables stay as they are; covers US4-AS4, FR-015
- [X] T013 [US4] Rewrite README.md short: what the preset adds per command, when to use it and when not, install, Verified (the checks, as observed), and Sources with an entry for every rule of the contract, the eval record removed; covers US4-AS1–AS3, FR-015, SC-004
- [X] T014 [US4] Close US4 with review

**Checkpoint**: SC-001, SC-004 and SC-005 met.

---

## Close

- [ ] T015 Close the feature

---

## Dependencies & Execution Order

- Phase 1 first: every later task is verified by `tests/check.sh` as it
  leaves.
- US1 (Phase 2) next; US2 before US3, since US3 extends the fragment US2
  writes; US4 last, since the README's Sources and the changelog describe the
  final fragments.
- T010 removes anchors for the commands it drops in the same commit, or
  `tests/compose.sh` fails on rows naming commands the manifest no longer
  provides.

## Parallel Opportunities

None: each story's tasks run in order (no `[P]` inside a story), and the
stories edit shared files (`tests/anchors.tsv`, `preset.yml`).

## Implementation Strategy

US1 alone is a usable increment (tasks as slices on top of 1.2.0's
implement), but the release ships whole: 2.0.0 is tagged after
`Close the feature`.

## Phase 6: Convergence

- [ ] T016 Add to README.md's Sources an entry for the fragments' checks rule (commands/speckit.implement.md:7-8 and the closes: the fast and full checks are the commands the agent context file names, fast at a story's close, full at the feature's), which no Sources entry covers now that 1.2.0's eval record is gone per SC-004, US4-AS3 (partial)
- [X] T017 State in commands/speckit.implement.md that a deleted or skipped test, like a weakened one, is fixed by restoring it (the fragment says only "a weakened test", lines 41 and 43), keeping the fragment within its 70 lines per EC-003 (partial)
- [X] T018 Reconcile the story-diff range in commands/speckit.implement.md:23-25 ("from the parent of its first task's commit") with EC-006 and FR-016 ("since the previous close's commit"), including EC-006's case of tasks not committed separately from the previous story's, keeping the fragment within its 70 lines per EC-006, FR-016 (partial)
