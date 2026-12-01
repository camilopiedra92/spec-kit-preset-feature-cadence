# Tasks: Feature cadence as a Spec Kit preset

**Input**: `specs/001-feature-cadence-preset/` — plan.md, spec.md, research.md, contracts/fragments.md, quickstart.md

**Tests**: test tasks first for the stories with logic of their own (US1: the
compose check and its failure cases; US5: the scoring script). The fragments
are prose; their behaviour is measured by the eval (US5), not unit-tested.

**Checks**: full checks `tests/check.sh`; fast checks `tests/check.sh --fast`
(the same command without the compose failure-case test, which installs the
CLI five times). Defined in T003 and named in `CLAUDE.md`.

## Phase 1: Setup

- [X] T001 Create `preset.yml` with id `feature-cadence`, version `1.0.0`, `requires.speckit_version: ">=1.4.6"`, and an empty `provides.templates` list, per plan.md
- [X] T002 [P] Create `README.md` (what it is, when to use it, install and update commands for the future `v1.0.0` tag, Claude Code only) and `CHANGELOG.md` with an Unreleased section
- [X] T003 Create `tests/check.sh`: shellcheck and `shfmt -d -i 2 -ci` over `tests/*.sh`, then `tests/score-test.sh`, then `tests/compose-test.sh` unless `--fast`, then `tests/compose.sh`. It starts with the shellcheck and shfmt step; the task that creates each later script adds that script's step
- [X] T004 [P] Create `.github/workflows/ci.yml` (pinned `SPECKIT_PINNED: v1.4.6`, `tests/check.sh` on push and pull request; `tests/compose.sh` against latest weekly and on demand; action SHAs from constitution-authoring) and `.github/dependabot.yml` for github-actions
- [X] T005 Add a Commands section to `CLAUDE.md` naming `tests/check.sh` (full) and `tests/check.sh --fast` (fast), and `tests/eval.sh` with its cost warning

---

## Phase 2: User Story 1 — The preset installs and composes cleanly (P1, foundational)

**Goal**: every fragment the manifest names composes onto its core skill at 1.4.6, and every broken case fails by name.

**Independent test**: `tests/check.sh` passes; each case in `tests/compose-test.sh` fails `compose.sh` for its own reason.

### Tests first

- [X] T006 [US1] Write `tests/compose-test.sh`: copies the committed tree into scratch git repositories, breaks one thing in each (fragment with frontmatter; empty fragment; manifest entry with `strategy: replace`; manifest `provides` with a key besides `templates`; an anchor in `tests/anchors.tsv` the core no longer says), runs `tests/compose.sh <dir>` on each, and asserts failure with the expected reason in the output; plus one unbroken copy that must pass
- [X] T007 [US1] Run `tests/compose-test.sh` once before `compose.sh` exists; stub `tests/compose.sh` (exit 0) and rerun, so each broken case fails for "accepted a broken preset", not for a missing file

### Implementation

- [X] T008 [US1] Write `tests/compose.sh <preset-dir>` from constitution-authoring's: reads manifest and fragments from the dir's HEAD, refuses non-`command` or non-`append` templates and any `provides` key besides `templates`, refuses a fragment with frontmatter or no text, checks each anchor in `tests/anchors.tsv` against the core skill, installs from a tag-shaped archive, checks core body verbatim, fragment at the end, description unchanged
- [X] T009 [US1] Create `tests/anchors.tsv` (header plus the eight passages in research R4) and `commands/speckit.converge.md` holding only its `## Feature cadence` opening sentence, registered in `preset.yml`, so `compose.sh` has a real fragment to compose
- [X] T010 [US1] Run the tests T006 touches: `tests/compose-test.sh` green, each case still failing for its own reason
- [X] T011 [US1] Close US1 with review: per `/speckit-implement`'s story close

**Checkpoint**: composition is proven; later stories only add fragment text and anchors.

---

## Phase 3: User Story 2 — Approvals before code (P1)

**Goal**: specify and plan end with a summary of at most ten lines and wait for the owner.

- [X] T012 [P] [US2] Write `commands/speckit.specify.md` per contracts/fragments.md and register it in `preset.yml`
- [X] T013 [P] [US2] Write `commands/speckit.plan.md` per contracts/fragments.md and register it in `preset.yml`
- [X] T014 [US2] Close US2 without review: per `/speckit-implement`'s story close

---

## Phase 4: User Story 3 — Tasks and implementation follow the story cadence (P1)

**Goal**: tasks orders tests first, labels each close task with or without review and ends with the feature close; implement carries the terms, the in-story cadence and the story close.

- [X] T015 [P] [US3] Write `commands/speckit.tasks.md` per contracts/fragments.md and register it in `preset.yml`
- [X] T016 [US3] Write `commands/speckit.implement.md` with the terms, the in-story cadence and the story close per contracts/fragments.md, and register it in `preset.yml`
- [X] T017 [US3] Close US3 without review: per `/speckit-implement`'s story close

---

## Phase 5: User Story 4 — The feature closes once, with findings that end (P1)

**Goal**: implement carries the feature close, findings and the reviewer's brief; converge runs once and hands back.

- [X] T018 [US4] Add the feature close, how a finding ends and the reviewer's brief to `commands/speckit.implement.md` per contracts/fragments.md
- [X] T019 [P] [US4] Complete `commands/speckit.converge.md` per contracts/fragments.md
- [X] T020 [US4] Close US4 without review: per `/speckit-implement`'s story close

---

## Phase 6: User Story 5 — The eval decides whether it ships (P2)

**Goal**: both arms run isolated from the skill; the countable metrics are extracted by a tested script; the README records every number.

### Tests first

- [X] T021 [US5] Create transcript fixtures in `tests/fixtures/` (stream-json snippets: an init event with and without a `feature-cadence` skill; Bash tool calls running the full and fast check commands before and after `tasks.md` close marks; Agent launches; `result` events with `total_cost_usd` and usage) and `tests/score-test.sh` asserting `tests/score.sh`'s rows for them, including a refusal for a run whose init lists `feature-cadence`
- [X] T022 [US5] Run `tests/score-test.sh` before `score.sh` exists; stub `tests/score.sh` and rerun so each case fails on its expected value

### Implementation

- [X] T023 [US5] Write `tests/score.sh <out-dir>`: one TSV row per run — arm, run, isolated (yes/no), full-check runs inside stories, fast-check runs, subagent launches, cost USD, input and output tokens
- [X] T024 [US5] Write `tests/eval.sh <arm> <runs> <out-dir>` per research R7 and R9: fixture with three stories, `--setting-sources project,local`, global instructions with R8's bullet via `--append-system-prompt-file`, resumed steps, output copied after each step, sessions killed on interrupt
- [X] T025 [US5] Write the scoring definitions for the judgement metrics into `README.md` before any run
- [X] T026 [US5] Warn the owner with a usage estimate, then run `tests/eval.sh core 2 <out>` and `tests/eval.sh preset 2 <out>`, keeping results on disk as they arrive
- [X] T027 [US5] Score the runs with `tests/score.sh` and by reading; record setup, tables and the ship decision in `README.md`; drop any rule with no measured effect and record it
- [X] T028 [US5] Close US5 without review: per `/speckit-implement`'s story close

---

## Phase 7: Polish & cross-cutting concerns

- [X] T029 Update `README.md` "Verified" (compose check and anchors) and `CHANGELOG.md` for `1.0.0`

## Feature close

- [ ] T030 Close the feature: per `/speckit-implement`'s feature close; then push, create the public GitHub repository, open the pull request and merge it with `merge-on-green`; tag `v1.0.0` only if the eval meets SC-002 to SC-008

---

## Follow-up outside this feature: User Story 6 — The procedure has one owner (P3, dotfiles, after `v1.0.0`)

A change in `~/dotfiles`, as one pull request of its own, only once `v1.0.0` exists. It is listed after `Close the feature` because it is not this repository's work: this feature closes before it starts.

- [ ] T031 [US6] In dotfiles on a branch: add `PRESET_FEATURE_CADENCE_URL` to `bin/sdd-init.sh`; declare the repository and its ruleset in `github/repos.json`; install the preset in dotfiles with `specify preset add --from` the tag zip; delete `claude/skills/feature-cadence/`; in `claude/CLAUDE.md`, replace the short-path bullet and the review line with research R12's (R8's bullet was retired: it restated the preset), keeping the file under 200 lines; drop the skill from `README.md`'s skill list; run `./check.sh`
- [ ] T032 [US6] Close US6 without review: `/code-review medium` on the dotfiles diff, then the pull request merges with `gh pr merge --auto` on green CI

## Dependencies

US1 blocks every other story. US2, US3 and US4 depend only on US1 (US4 after US3: both edit `commands/speckit.implement.md`). US5 needs US2–US4. The feature close needs US5. US6 needs the `v1.0.0` tag.

## Phase 9: Convergence

- [X] T033 (owner's decision 2026-12-01: keep both, recorded; constitution 1.1.0) CRITICAL: in `README.md`'s eval record, state per rule whether round 1 showed an effect against core; for the rules that read the same in both arms (approval after specify: asked in all four runs; test tasks before implementation: present in both core runs), either drop the rule from its fragment or record the owner's decision to keep it unmeasured with the reason (the duplication R12 removed) per Constitution III and US5/AC3 (contradicts)
- [X] T034 (built on the owner's request: no new eval) Split `tests/score.sh`'s whole-suite pytest counts into runs inside a story and runs at a close, by position relative to the `tasks.md` close marks, tests first in `tests/score-test.sh` with fixtures on both sides of a close; then rescore the kept round-1 transcripts and record SC-004 per run in `README.md` per SC-004, US5/AC2 and T023 (partial)
- [X] T035 Correct `README.md`'s "A corrected core arm was built and not run": `tests/eval.sh` gives both arms the same steps and no converge step for core, so say it was designed, not built, or commit it per FR-011 (contradicts)
- [X] T036 Update research R2's map ("Nothing is dropped", the red run under implement) and `contracts/fragments.md`'s implement section ("Inside a story: the red run…") to point to R12, which moved the red run, simplest code and refactor-on-green to the global instructions per FR-002 (contradicts)
- [X] T037 Mark T005 `[X]`: `CLAUDE.md`'s Commands section already names `tests/check.sh`, `tests/check.sh --fast` and `tests/eval.sh` with its cost warning per T005 (partial)
