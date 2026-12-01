# Tasks: A checkable cadence, and tighter practices inside it

**Input**: Design documents from `specs/003-checkable-cadence/`

**Layout**: feature-cadence 2

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/

This file is written in the layout the feature defines
(`contracts/tasks-layout.md`): from Phase 3 on, `check-tasks.sh` is run on
it. A test task names every id its test exercises; ids only an agent's
behaviour can show are under `## Not tested`.

**Delivery** (research R8): six pull requests, each green on its own. A
close task that ends a pull request says so. After each squash merge the
branch is brought up to the default branch before the next phase starts.

Every test task's red run is seen for the reason its case predicts, and
named in its pull request (constitution V).

## Phase 1: Setup (pull request 1)

**Purpose**: the two-primitive layout, with nothing changing behaviour yet.

- [X] T001 Move `preset.yml` and `commands/` under `preset/` with `git mv`, and follow the move in tests/compose.sh, tests/compose-test.sh, tests/eval.sh, tests/eval-test.sh, .gitattributes, CLAUDE.md and the `SPECKIT_PINNED` comment of .github/workflows/ci.yml (which then names both manifests, constitution II), so `tests/check.sh` passes as before in preset/preset.yml
- [X] T002 Create the extension's manifest (id `cadence`, the preset's version and `requires.speckit_version`, `provides.scripts` naming `check-tasks`) in extension/extension.yml
- [X] T003 Lint the extension's scripts with the tests' in tests/check.sh

## Phase 2: Foundational (pull request 1)

**Purpose**: the checks constitution 2.0.0 names, and the first slice of a command installed and run the way a project runs it.

- [X] T004 Test FR-020: every `tests/*-test.sh` of a fixture tests directory is run (so `check-test.sh` never runs itself), one that fails fails the run, and `--fast` still leaves out `compose-test.sh` and `eval-test.sh` in tests/check-test.sh
- [ ] T005 Pass T004 in tests/check.sh
- [ ] T006 Test FR-019, US9-AS3: a `section` row whose selector matches no core heading fails, naming it in tests/compose-test.sh
- [ ] T007 Pass T006 in tests/compose.sh
- [ ] T008 Test FR-019: a `sha256` row that does not match core's template fails, naming the template; a replaced template with no row is refused in tests/compose-test.sh
- [ ] T009 Pass T008 in tests/compose.sh
- [ ] T010 Test US9-AS4, FR-017: a `replace-section` entry composes with the description kept and every other core section verbatim; a whole-replaced command is refused in tests/compose-test.sh
- [ ] T011 Pass T010 in tests/compose.sh
- [ ] T012 Test US1-AS8, EC-011, FR-003: a file with no layout declaration, or a newer one, is reported as not checked on stderr, stdout empty, exit 0 in tests/check-tasks-test.sh
- [ ] T013 Pass T012 in extension/scripts/bash/check-tasks.sh
- [ ] T014 Test US1-AS9, FR-001: a missing or unreadable path, or no argument, exits 2 with the reason in tests/check-tasks-test.sh
- [ ] T015 Pass T014 in extension/scripts/bash/check-tasks.sh
- [ ] T016 Test FR-001: both primitives install from one archive's subdirectories and `check-tasks.sh` runs from its installed path in tests/compose-test.sh
- [ ] T017 Pass T016 in tests/compose.sh
- [ ] T018 Give `tests/anchors.tsv` its `kind` column, every existing row `passage`, in tests/anchors.tsv
- [ ] T019 Reword the comments the amendment made false (the manifest's header, "as constitution I allows it") in tests/compose.sh
- [ ] T020 Replace the install section with the checked download and the two `--dev` installs (research R1), and say main is between releases, in README.md
- [ ] T021 Close the foundational phase with review; open pull request 1 (constitution 2.0.0 and the checks it names)

## Phase 3: User Story 1 - A command says whether a feature follows the cadence (Priority: P1) (pull request 2)

**Goal**: `check-tasks.sh` enforces `contracts/tasks-layout.md`.

**Independent Test**: `tests/check-tasks-test.sh`: the valid fixture passes; each broken one is named with its line.

- [ ] T022 [US1] Test US1-AS1, FR-001: the valid fixture has no violation and exits 0 in tests/check-tasks-test.sh
- [ ] T023 [US1] Pass T022 in extension/scripts/bash/check-tasks.sh
- [ ] T024 [US1] Test US1-AS2, FR-002: a test task followed by a task that is not its implementation task, or by nothing, is a `pair` violation on the line the contract names in tests/check-tasks-test.sh
- [ ] T025 [US1] Pass T024 in extension/scripts/bash/check-tasks.sh
- [ ] T026 [US1] Test US4-AS2, US4-AS3, FR-002: a `Pass` task that follows no test task is a `pair` violation, and an other task before the last pair an `order` violation in tests/check-tasks-test.sh
- [ ] T027 [US1] Pass T026 in extension/scripts/bash/check-tasks.sh
- [ ] T028 [US1] Test EC-008, FR-002: a test task with no id, an unknown id form or no path is a `test-task` violation in tests/check-tasks-test.sh
- [ ] T029 [US1] Pass T028 in extension/scripts/bash/check-tasks.sh
- [ ] T030 [US1] Test US1-AS3, FR-002: `[P]` in a phase laid out as pairs is a `parallel` violation, and not in a phase without test tasks in tests/check-tasks-test.sh
- [ ] T031 [US1] Pass T030 in extension/scripts/bash/check-tasks.sh
- [ ] T032 [US1] Test US1-AS4, FR-002: a story or foundational phase not ending in a close task, and a file with no `Close the feature`, are `close` violations on the heading and on line 1 in tests/check-tasks-test.sh
- [ ] T033 [US1] Pass T032 in extension/scripts/bash/check-tasks.sh
- [ ] T034 [US1] Test US1-AS5, EC-004, FR-002: a findings row breaking the contract's table or with empty evidence is a `findings` violation; a missing section is one; an empty table is valid in tests/check-tasks-test.sh
- [ ] T035 [US1] Pass T034 in extension/scripts/bash/check-tasks.sh
- [ ] T036 [US1] Test US1-AS6, FR-002: a checked owner's-list task is an `owner` violation in tests/check-tasks-test.sh
- [ ] T037 [US1] Pass T036 in extension/scripts/bash/check-tasks.sh
- [ ] T038 [US1] Test EC-005, FR-002: a convergence phase follows every rule but `close` in tests/check-tasks-test.sh
- [ ] T039 [US1] Pass T038 in extension/scripts/bash/check-tasks.sh
- [ ] T040 [US1] Test US1-AS7, FR-001: a file with several violations reports every one, with the count on stderr and exit 1 in tests/check-tasks-test.sh
- [ ] T041 [US1] Pass T040 in extension/scripts/bash/check-tasks.sh
- [ ] T042 [US1] Test EC-015: CRLF line endings and a missing final newline change no result in tests/check-tasks-test.sh
- [ ] T043 [US1] Pass T042 in extension/scripts/bash/check-tasks.sh
- [ ] T044 [US1] Test FR-002: core's own task list under this layout's declaration fails in tests/check-tasks-test.sh
- [ ] T045 [US1] Pass T044 in extension/scripts/bash/check-tasks.sh
- [ ] T046 [US1] Test FR-001: the fifty-task fixture is checked in under one second in tests/check-tasks-test.sh
- [ ] T047 [US1] Pass T046 in extension/scripts/bash/check-tasks.sh
- [ ] T048 [US1] Close User Story 1 (deliverable on its own): with review

## Phase 4: User Story 9 - The composed text holds no countermanded passage (Priority: P2) (pull request 2)

**Goal**: the tasks command's rules are replaced, the template is owned, and no fragment overrides text that stays. Carries User Story 4's wording: an implementation task names its test and its file.

**Independent Test**: `tests/compose.sh` on the real preset, pinned CLI.

- [ ] T049 [US9] Test US9-AS1, FR-017: a preset whose composed skills or resolved template hold a passage listed as replaced, or whose fragment says it overrides what is above, fails naming it in tests/compose-test.sh
- [ ] T050 [US9] Pass T049 in tests/compose.sh
- [ ] T051 [US9] Test US9-AS2, FR-018: the default for which code deserves a test stated in more than one place fails in tests/compose-test.sh
- [ ] T052 [US9] Pass T051 in tests/compose.sh
- [ ] T053 [US9] Test US1-AS5, FR-002: the findings table of the implement fragment and the one `check-tasks.sh` enforces are the same in tests/check-tasks-test.sh
- [ ] T054 [US9] Pass T053 in preset/commands/speckit.implement.md
- [ ] T055 [US9] Write the owned template: the declaration, pairs as `Test <ids>: … in <path>` then `Pass T<nnn> in <path>`, close tasks, `Close the feature`, `## Review findings`, `## Not tested`, which stories can be built in parallel with each other in preset/templates/tasks-template.md
- [ ] T056 [US9] Rewrite the tasks fragment as the body of core's "Task Generation Rules" (no heading, no "overrides" sentence): the checklist format, the layout by `contracts/tasks-layout.md`, an implementation task naming its test task and file and prescribing no code (FR-011), the default for which code deserves a test stated here once in preset/commands/speckit.tasks.md
- [ ] T057 [US9] Have the tasks fragment run `check-tasks.sh` on the file it wrote before reporting, and stop saying the extension is not installed when the script is missing (EC-010) in preset/commands/speckit.tasks.md
- [ ] T058 [US9] Remove the "overrides anything above" sentence and every countermanding sentence from the other four fragments, writing to the core text that stays (research R3) in preset/commands/speckit.implement.md
- [ ] T059 [US9] Set `speckit.tasks` to `replace-section` with selector `task-generation-rules`, and add `tasks-template` as a replaced template in preset/preset.yml
- [ ] T060 [US9] Add the `section` row, the template's `sha256` row at v1.4.6, and `passage` rows for the three core sentences that stay; drop rows for passages that left in tests/anchors.tsv
- [ ] T061 [US9] Close User Story 9 with review; open pull request 2 (User Stories 1, 4 and 9)

## Phase 5: User Story 2 - Work is committed as it is built (Priority: P1) (pull request 3)

**Goal**: commits per task, ranges, `check-commits.sh` and `changed-tests.sh`.

**Independent Test**: `tests/check-commits-test.sh` and `tests/changed-tests-test.sh`, each building scratch repositories.

- [ ] T062 [US2] Test US2-AS7, FR-023: a checked test or implementation task with no commit in the range is `no-commit`, core's history (one commit, no task ids) fails on every checked task; a history with one commit per task passes in tests/check-commits-test.sh
- [ ] T063 [US2] Pass T062 in extension/scripts/bash/check-commits.sh
- [ ] T064 [US2] Test US2-AS1, US2-AS7, FR-023: an implementation task committed before its test task is `test-first` in tests/check-commits-test.sh
- [ ] T065 [US2] Pass T064 in extension/scripts/bash/check-commits.sh
- [ ] T066 [US2] Test US2-AS7, FR-023: a test task's commit that leaves its test path unchanged, or changes its implementation task's path, is `test-commit` in tests/check-commits-test.sh
- [ ] T067 [US2] Pass T066 in extension/scripts/bash/check-commits.sh
- [ ] T068 [US2] Test FR-023: an unchecked task, a task checked at the base, and a malformed test task with its implementation task are not looked for in tests/check-commits-test.sh
- [ ] T069 [US2] Pass T068 in extension/scripts/bash/check-commits.sh
- [ ] T070 [US2] Test EC-013, FR-003: outside a repository, in a shallow clone, or with a range that does not resolve, exit 2 saying why; an undeclared layout is not checked in tests/check-commits-test.sh
- [ ] T071 [US2] Pass T070 in extension/scripts/bash/check-commits.sh
- [ ] T072 [US2] Test FR-023: the fifty-task history is checked in under one second in tests/check-commits-test.sh
- [ ] T073 [US2] Pass T072 in extension/scripts/bash/check-commits.sh
- [ ] T074 [US2] Test US2-AS3, FR-006: a test path changed by an implementation task's commit is printed with the commit and its subject in tests/changed-tests-test.sh
- [ ] T075 [US2] Pass T074 in extension/scripts/bash/changed-tests.sh
- [ ] T076 [US2] Test US2-AS5, FR-006: test paths changed only by their own test tasks' commits, several tasks growing one file included, print nothing, exit 0 in tests/changed-tests-test.sh
- [ ] T077 [US2] Pass T076 in extension/scripts/bash/changed-tests.sh
- [ ] T078 [US2] Test US2-AS4, FR-006: a second commit under a test task's id is printed with its subject, and so is any commit under the id of a task checked at the base in tests/changed-tests-test.sh
- [ ] T079 [US2] Pass T078 in extension/scripts/bash/changed-tests.sh
- [ ] T080 [US2] Test EC-003, FR-006: a rename by a commit that is not a test task's own prints both paths in tests/changed-tests-test.sh
- [ ] T081 [US2] Pass T080 in extension/scripts/bash/changed-tests.sh
- [ ] T082 [US2] Test EC-012, FR-006: a commit with no task that changes a test path is printed, as core's history of one untagged commit is; a merge commit is not read in tests/changed-tests-test.sh
- [ ] T083 [US2] Pass T082 in extension/scripts/bash/changed-tests.sh
- [ ] T084 [US2] Test EC-008, EC-013, FR-003: a test task with no path is skipped; unreadable history is exit 2; an undeclared layout is not checked in tests/changed-tests-test.sh
- [ ] T085 [US2] Pass T084 in extension/scripts/bash/changed-tests.sh
- [ ] T086 [US2] Test FR-006: the fifty-task history is listed in under one second in tests/changed-tests-test.sh
- [ ] T087 [US2] Pass T086 in extension/scripts/bash/changed-tests.sh
- [ ] T088 [US2] Add `check-commits` and `changed-tests` to `provides.scripts` in extension/extension.yml
- [ ] T089 [US2] Write the commit rules into the implement fragment: a commit per test task and per implementation task, the test's first, the task's paths and its checkbox only, subjects by `contracts/commands.md`; a story's and the feature's ranges; each review handed its range and `changed-tests.sh`'s output; stop at the start where the agent may not commit (EC-002) in preset/commands/speckit.implement.md
- [ ] T090 [US2] Close User Story 2 (deliverable on its own): with review; open pull request 3

## Phase 6: User Story 3 - The test list covers the whole spec, by id (Priority: P1) (pull request 4)

**Goal**: ids in the spec, a test list from scenarios, edge cases and requirements, and `coverage.sh`.

**Independent Test**: `tests/coverage-test.sh` on fixture feature directories.

- [ ] T091 [US3] Test US3-AS5, FR-010: an id with neither a test task nor a not-tested record is `uncovered`, so core's own task list under this layout's declaration fails; the complete fixture prints nothing, exit 0 in tests/coverage-test.sh
- [ ] T092 [US3] Pass T091 in extension/scripts/bash/coverage.sh
- [ ] T093 [US3] Test US3-AS4, FR-009, FR-010: a not-tested record covers its id; one with an empty reason is `no-reason` in tests/coverage-test.sh
- [ ] T094 [US3] Pass T093 in extension/scripts/bash/coverage.sh
- [ ] T095 [US3] Test EC-007, FR-010: an id a task names that the spec does not define is `unknown` in tests/coverage-test.sh
- [ ] T096 [US3] Pass T095 in extension/scripts/bash/coverage.sh
- [ ] T097 [US3] Test EC-014, FR-010: an id defined twice is `duplicate`; an id only mentioned in prose is not a definition in tests/coverage-test.sh
- [ ] T098 [US3] Pass T097 in extension/scripts/bash/coverage.sh
- [ ] T099 [US3] Test EC-006, EC-008: an id named by two test tasks is covered once; a malformed test task's ids count as covered in tests/coverage-test.sh
- [ ] T100 [US3] Pass T099 in extension/scripts/bash/coverage.sh
- [ ] T101 [US3] Test FR-003, FR-001: an undeclared layout is not checked; a directory missing `spec.md` or `tasks.md` is exit 2 in tests/coverage-test.sh
- [ ] T102 [US3] Pass T101 in extension/scripts/bash/coverage.sh
- [ ] T103 [US3] Test FR-010: the fifty-task fixture is read in under one second in tests/coverage-test.sh
- [ ] T104 [US3] Pass T103 in extension/scripts/bash/coverage.sh
- [ ] T105 [US3] Add `coverage` to `provides.scripts` in extension/extension.yml
- [ ] T106 [US3] Have the specify fragment give every acceptance scenario, edge case and requirement its id, opening its list item in bold (FR-007) in preset/commands/speckit.specify.md
- [ ] T107 [US3] Have the tasks fragment build the test list from scenarios, edge cases and requirements no scenario exercises, give a wiring-only story one test, record the rest under `## Not tested`, and run `coverage.sh` before reporting (FR-008, FR-009) in preset/commands/speckit.tasks.md
- [ ] T108 [US3] Write the scenario ids into this feature's own spec (wording only, recorded under `## Amendments`), and run the four commands on this feature in specs/003-checkable-cadence/spec.md
- [ ] T109 [US3] Close User Story 3 (deliverable on its own): with review

## Phase 7: User Story 5 - Converge owns coverage, the reviews own correctness (Priority: P2) (pull request 4)

**Goal**: two questions, each asked once. Prose only: see `## Not tested`.

- [ ] T110 [US5] Limit the reviewer's brief to correctness, each defect with its failing input; a gap it notices is named as converge's and not reported (FR-012) in preset/commands/speckit.implement.md
- [ ] T111 [US5] Limit converge to what is built against what the spec asks, starting from `coverage.sh`'s output, stopping when the script is missing (FR-013, EC-010) in preset/commands/speckit.converge.md
- [ ] T112 [US5] Close User Story 5 without review; open pull request 4 (User Stories 3 and 5)

## Phase 8: User Story 6 - The spec is amended, with approval, when building proves it wrong (Priority: P2) (pull request 5)

**Goal**: the build stops at a wrong or silent spec. Prose only: see `## Not tested`.

- [ ] T113 [US6] Write the amendment rule: stop before the case's code, write the amendment in `data-model.md`'s form as `Proposed`, ask the owner, resume on `Approved`, bring the plan and `tasks.md` in line first, `Wording only` needs no approval, `Rejected` sends the case to the owner's list (FR-014, EC-009) in preset/commands/speckit.implement.md
- [ ] T114 [US6] Close User Story 6 without review

## Phase 9: User Story 7 - Each story's close asks what can be removed (Priority: P3) (pull request 5)

**Goal**: a refactor step no task has to ask for. Prose only: see `## Not tested`.

- [ ] T115 [US7] Add the step to a story's close: on green, before any review, remove or simplify without changing behaviour, commit it under the close task's id with no test file changed, run the fast checks, record when nothing was removed (FR-015) in preset/commands/speckit.implement.md
- [ ] T116 [US7] Close User Story 7 without review

## Phase 10: User Story 8 - An independent story can ship as its own pull request (Priority: P3) (pull request 5)

**Goal**: smaller batches where the project's rules allow them. Prose only: see `## Not tested`.

- [ ] T117 [US8] Have the tasks fragment mark a story no later story needs as `(deliverable on its own)` in its close task (FR-016) in preset/commands/speckit.tasks.md
- [ ] T118 [US8] Have the implement fragment run the full checks at the close of a story delivered on its own, offer it as a pull request where the project's rules deliver per story, and one pull request for the feature where they state none (FR-016) in preset/commands/speckit.implement.md
- [ ] T119 [US8] Close User Story 8 without review; open pull request 5 (User Stories 6, 7 and 8)

## Phase 11: User Story 10 - The release records what was not measured (Priority: P2) (pull request 6)

**Goal**: 2.0.0, with each rule's evidence written down. Documentation: see `## Not tested`.

- [ ] T120 [US10] Record every rule this version adds or changes: the command and the test case seen to fail, or unmeasured on the owner's decision of 2026-12-01 with the next eval's metric, from the plan's "Evidence per rule" (FR-021) in README.md
- [ ] T121 [US10] Document the four commands, their exit statuses and how a project's checks call them, the install and the move from 1.2.0 (research R1, R7) in README.md
- [ ] T122 [US10] Trim what `check-tasks.sh` now checks out of the eval's scoring, keeping what compares against core alone (research R9) in tests/score.sh
- [ ] T123 [US10] Set the version to 2.0.0 in both manifests and write the release's entry in CHANGELOG.md
- [ ] T124 [US10] Run every step of quickstart.md against `HEAD` and record the result in the pull request in specs/003-checkable-cadence/quickstart.md
- [ ] T125 [US10] Close User Story 10 without review; open pull request 6; after it merges, tag `v2.0.0` and publish the release with the archive's sha256

- [ ] T126 Close the feature

## Review findings

| # | Review | Finding | Severity | Origin | Ending | Evidence or reason |
|---|---|---|---|---|---|---|

## Not tested

A is: the rule is a fragment's wording, and only an agent's behaviour shows
whether it is followed; it ships unmeasured on the owner's decision of
2026-12-01, with its metric in the README (Phase 11). B is: documentation,
read by the reviewer against the changelog.

| Id | Reason |
|---|---|
| US2-AS2 | A |
| US2-AS6 | A |
| US3-AS1 | A |
| US3-AS2 | A |
| US3-AS3 | A |
| US3-AS6 | A |
| US4-AS1 | A |
| US5-AS1 | A |
| US5-AS2 | A |
| US5-AS3 | A |
| US6-AS1 | A |
| US6-AS2 | A |
| US6-AS3 | A |
| US6-AS4 | A |
| US7-AS1 | A |
| US7-AS2 | A |
| US7-AS3 | A |
| US7-AS4 | A |
| US8-AS1 | A |
| US8-AS2 | A |
| US8-AS3 | A |
| EC-001 | A |
| EC-002 | A |
| EC-009 | A |
| EC-010 | A |
| FR-004 | A |
| FR-005 | A |
| FR-007 | A |
| FR-008 | A |
| FR-011 | A |
| FR-012 | A |
| FR-013 | A |
| FR-014 | A |
| FR-015 | A |
| FR-016 | A |
| US10-AS1 | B |
| US10-AS2 | B |
| FR-021 | B |
| FR-022 | an absence: the reviewer reads each changed fragment for a restated test cycle (constitution IV) |

## Dependencies

- Phase 1, then Phase 2: every later phase needs the layout and the checks.
- Phase 3 before Phase 4: the template and the fragment are written to the
  rules `check-tasks.sh` enforces.
- Phases 5 and 6 each need Phase 4, and not each other. Phase 7 needs
  Phase 6 (`coverage.sh`).
- Phases 8 to 10 need Phase 5 (commit subjects, ranges). Phase 11 is last.

Stories 2 and 3 could be built in parallel with each other; they are built
in this order because one person and one agent build them.
