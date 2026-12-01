# Tasks: Canon TDD layout and a verified, bounded review

**Input**: `specs/002-review-and-tdd-cadence/` — plan.md, spec.md, research.md, data-model.md, contracts/fragments.md, quickstart.md

**Tests**: the fragments are prose; their behaviour is checked by composition
(`tests/compose.sh`) and by a fresh-context mapping of each acceptance scenario
to their text (SC-002, SC-003), not unit-tested. US4 changes `tests/eval.sh`,
logic of its own: its case is a test task followed by its implementation task.

**Checks**: full checks `tests/check.sh`; fast checks `tests/check.sh --fast`
(`CLAUDE.md`).

**Closes**: the preset is not installed in this repository, so each close task
follows `commands/speckit.implement.md` as it stands in the working tree at that
task: US1's close runs 1.0.2's finding rules, every later close the rules US2
and US3 have written by then.

## Phase 1: Setup

- [ ] T001 In `preset.yml`, set `version: "1.1.0"` and replace `preset.description` and the `speckit.tasks` and `speckit.implement` descriptions with contracts/fragments.md's "Manifest descriptions"
- [ ] T002 [P] Under `## [Unreleased]` in `CHANGELOG.md`, list the 1.1.0 changes: the test-list layout, the finding lifecycle, the combined-diff review, no eval (the owner's decision)

---

## Phase 2: User Story 1 — A story's tasks follow Canon TDD, one case at a time (P1)

**Goal**: `tasks.md` alternates a test task and its implementation task per case, and holds an empty `## Review findings` after the feature's close; implement follows that order.

**Independent test**: the composed `speckit-tasks` and `speckit-implement` read against US1's three scenarios.

- [ ] T003 [US1] In `commands/speckit.tasks.md`, replace "Tests first" with the test-list layout of research R2 (pairs, wiring-only stories none, the core "Tests are OPTIONAL" still overridden)
- [ ] T004 [US1] In `commands/speckit.tasks.md`, add the empty `## Review findings` section right after `Close the feature`, with the exact header row and separator contracts/fragments.md gives (research R7)
- [ ] T005 [US1] In `commands/speckit.implement.md`, "Inside a story": tasks run in `tasks.md`'s order; a case found while building is added as a pair at the end of its story, before its close task; the cycle inside a case is the project's own rules' (research R1, R2); the refactoring-step sentence stays. In "The feature's close", converge's gap tasks are "built as a test task and its implementation task"
- [ ] T006 [US1] Close US1 with review: per `/speckit-implement`'s story close (US2 and US3 write into the section T004 defines)

**Checkpoint**: the layout and the findings section exist; later stories fill the section.

---

## Phase 3: User Story 2 — Every finding is reproduced, then ends by its kind (P1)

**Goal**: one finding lifecycle for every review: reproduce, end by kind in order, severity recorded, a row per finding.

**Independent test**: one finding of each kind walked through the composed implement text to its row.

- [ ] T007 [US2] In `commands/speckit.implement.md`, rewrite "What happens to a finding": reproduce first (R3); the four endings in R5's order, with the run at the feature's start (worktree, test copied in, setup run; setup failure or HEAD on the default branch → origin undecided, ending decision); unfixed regression tests removed once recorded; a fix done when its test and the fast checks pass, undone after a second failed attempt (still open), also for a fix the owner picks later; severity by the implementer per R4's three definitions, gating nothing; a row per finding with data-model.md's fields and allowed values (`#` F1…, Review `story US<n>` / `foundational` / `whole diff` / `combined diff`, Severity HIGH / MEDIUM / LOW / —, Origin introduced / pre-existing / undecided / —, Ending fixed / dismissed / deferred / decision / still open, Evidence or reason per ending); the owner's list; remove the scoped check and "above LOW / LOW"
- [ ] T008 [US2] In `commands/speckit.implement.md`, "The reviewer's brief": the reviewer no longer gives a severity; it keeps giving each finding the input or state that makes it fail, and the implementer rates it (R4)
- [ ] T009 [US2] In `commands/speckit.implement.md`, "A story's close" step 3: a `with review` close's findings end as in "What happens to a finding"; no combined-diff review there
- [ ] T010 [US2] Close US2 with review: per `/speckit-implement`'s story close (US3's close runs these rules)

---

## Phase 4: User Story 3 — One review of the combined fix diff ends the close (P1)

**Goal**: the feature's close reproduces and ends every finding, records the base, fixes, and runs one combined-diff review.

**Independent test**: a close with two interacting fixes walked through the composed implement text.

- [ ] T011 [US3] In `commands/speckit.implement.md`, "The feature's close": after the whole-diff review, reproduce and end every finding; if any ends fixed, record the base with research R6's commands, then fix; if at least one fix stands, one combined-diff review whose findings end once; then the final checks, and report `## Review findings` with the owner's list. Converge and the whole-diff review each run once
- [ ] T012 [US3] In `commands/speckit.implement.md`, "The reviewer's brief": the combined-diff review gets the whole brief plus the diff from the base (taken the same way), the fixed findings, the regression tests removed under the unfixed-findings rule (not reported as deleted), and its two questions; in "Terms", "Fresh context" names the three reviews and drops the scoped check, and a "Setup" term is added (contracts/fragments.md)
- [ ] T013 [US3] Close US3 without review: per `/speckit-implement`'s story close

---

## Phase 5: User Story 4 — The release records what was not measured (P2)

**Goal**: the eval's core arm runs converge and implement after implement; the README records every rule as unmeasured, with the decision and the next eval's metric.

**Independent test**: `tests/eval-test.sh` fails without the core arm's new steps and passes with them; the README read against research R8's table.

- [ ] T014 [US4] In `tests/eval-test.sh`, expect the core arm's calls to be the four steps then `/speckit-converge` and `/speckit-implement`, resuming session 1, with their transcripts kept; the preset arm's unchanged. Run it before T015 and see it fail on the core arm's calls
- [ ] T015 [US4] In `tests/eval.sh`, add the core arm's `converge` and second `implement` steps after implement, with a comment citing research R8 and the README's comparison bias; update the comments and the failure message of `tests/eval.sh` and `tests/eval-test.sh` that name the steps (eval-test.sh's "the four steps resuming session 1"); rerun `tests/eval-test.sh` green
- [ ] T016 [US4] In `README.md`, a 1.1.0 record: one row per line of research R8's table with "not run", the owner's decision of 2026-12-01 and the next eval's metric; the "Comparison bias" bullet updated to say the harness is fixed; the sources of research.md with their dates; and the text 1.1.0 makes stale brought up to date: the summary bullets (test tasks first, two fix rounds), the eval paragraph's four steps, the "above LOW" metric, and the per-rule rows 1.1.0 replaces marked superseded by the 1.1.0 record
- [ ] T017 [US4] Close US4 without review: per `/speckit-implement`'s story close

---

## Phase 6: Release text

- [ ] T018 In `README.md`, point the install and update commands at `v1.1.0`; in `CHANGELOG.md`, turn `## [Unreleased]` into `## [1.1.0] - <merge date>` with a new empty Unreleased above it

---

## Final Phase: Polish & cross-cutting concerns

- [ ] T019 Install the tree into a scratch Spec Kit project (`specify preset add --dev`) and give a fresh context the composed `speckit-tasks` and `speckit-implement` with spec.md: every acceptance scenario of US1–US3 mapped to a sentence, none contradicted, no sentence restating the cycle inside a case (SC-002, SC-003); its findings end as in "What happens to a finding"
- [ ] T020 Close the feature

## Review findings

| # | Review | Finding | Severity | Origin | Ending | Evidence or reason |
|---|---|---|---|---|---|---|

## Dependencies

- T001–T002 first. US1 → US2 → US3 in order (one file, `commands/speckit.implement.md`, and each builds on the last). US4's T014–T015 depend only on Setup; T016 after T011, since it records the rules US2 and US3 write.
- T018 after US4; T019 after US1–US3; T020 last.
- After the merge, outside this feature: tag `v1.1.0` on `main`; dotfiles PR #179 then bumps the installed preset with the specify CLI and merges with it.
