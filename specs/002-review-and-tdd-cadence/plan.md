# Implementation Plan: Canon TDD cycle and a verified, bounded review

**Branch**: `002-review-and-tdd-cadence` | **Date**: 2026-12-01 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/002-review-and-tdd-cadence/spec.md`

## Summary

Two fragments change; specify, plan and converge keep 1.0.2's text. The tasks
fragment lays a story with logic out as its test list, a test task then its
implementation task per case (R2); the cycle inside a case stays the global
instructions' (R1, feature 001's R12). The implement fragment replaces "fix
above LOW, scoped check per fix" with: reproduce each finding as a red test
(R3), severity from reproduced impact (R4), an ending by kind (R5), one
combined-diff review against a base recorded with `git stash create` (R6),
and every finding as a row of `## Review findings` in `tasks.md` (R7). The
eval runs again with core corrected to run converge (R9), scores the new
behaviour, and measures the two rules 1.0 released unmeasured. Release 1.1.0.

## Technical Context

**Language/Version**: Markdown fragments; bash 3.2+ (macOS) and 5 (CI) for the test scripts

**Primary Dependencies**: specify CLI 1.4.6 (pinned), `jq`, `uv`, Claude Code for the eval

**Storage**: N/A (eval output under a directory the caller names)

**Testing**: `tests/check.sh` (full) and `--fast`; `tests/score-test.sh` against transcript fixtures; `tests/compose.sh`; `tests/eval-test.sh`

**Target Platform**: any project using Spec Kit with the Claude Code integration

**Project Type**: Spec Kit preset (prose)

**Performance Goals**: N/A

**Constraints**: constitution I (append-only prose, no scripts in the preset) and II (pinned CLI); preset arm's mean usage ≤ core + 15% with core running converge (SC-007)

**Scale/Scope**: two fragments; `score.sh` gains columns; `eval.sh` gains core's converge steps and one allowed command

## Constitution Check

| Principle | Gate | Status |
|---|---|---|
| I. Append-only prose fragments | the two changed fragments stay `command`, `append`, no frontmatter; `provides:` unchanged | Pass by design; `compose.sh` |
| II. Composes on the pinned CLI | no pin change; no new anchor (contracts/fragments.md) | Pass by design; CI |
| III. A rule ships on eval evidence | each changed rule, and the two 1.0 rules kept unmeasured, get a run in the README's record | Pending the eval, which needs the owner's go (weekly usage limit) |

Re-checked after design: no violation; Complexity Tracking empty.

## Project Structure

### Documentation (this feature)

```text
specs/002-review-and-tdd-cadence/
├── spec.md
├── plan.md
├── research.md          # R1–R10
├── data-model.md        # the ## Review findings section
├── quickstart.md
├── contracts/
│   └── fragments.md     # what changes in tasks and implement
├── checklists/
└── tasks.md             # /speckit-tasks
```

### Source Code (repository root)

```text
preset.yml                     # version 1.1.0; tasks and implement descriptions
commands/
├── speckit.tasks.md           # test list as test/implementation pairs
└── speckit.implement.md       # findings: reproduce, severity, kind, combined-diff review, record
tests/
├── score.sh                   # new columns (R9)
├── score-test.sh              # expectations for the new columns
├── fixtures/score/            # transcripts and tasks.md exercising them
├── eval.sh                    # core: converge + implement after implement; git stash create allowed
└── eval-test.sh               # the core arm's steps
README.md                      # 1.1.0 eval record, per rule; sources with dates
CHANGELOG.md                   # 1.1.0
```

**Structure Decision**: the existing layout; nothing added to the preset's
download beyond the two fragments' new text.

The dotfiles side is PR #179 (the Canon TDD global rule and
`docs/decisions/0002`), which bumps the installed preset to 1.1.0 after the tag
and merges with it.

## Complexity Tracking

None.
