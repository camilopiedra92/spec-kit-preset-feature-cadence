# Implementation Plan: Canon TDD layout and a verified, bounded review

**Branch**: `002-review-and-tdd-cadence` | **Date**: 2026-12-01 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/002-review-and-tdd-cadence/spec.md`

## Summary

Two fragments change; specify, plan and converge keep 1.0.2's text. The tasks
fragment lays a story with logic out as its test list, a test task then its
implementation task per case, and places an empty `## Review findings` after
the feature's close task (R2, R7); the cycle inside a case stays the global
instructions' (R1). The implement fragment replaces "fix above LOW, scoped
check per fix" with: reproduce each finding (R3); end it by kind, first that
applies, with a run at the feature's start deciding pre-existing (R5);
severity from reproduced impact, gating nothing (R4); one combined-diff review
against a base tree written through a throwaway index (R6); a row per finding
(data-model.md). No eval runs (R8, the owner's decision): the README records
each rule unmeasured, and the harness's core arm is corrected to run converge
for the next eval. Release 1.1.0.

## Technical Context

**Language/Version**: Markdown fragments; bash 3.2+ (macOS) and 5 (CI) for the test scripts

**Primary Dependencies**: specify CLI 1.4.6 (pinned), `jq`, `uv`, Claude Code for the eval

**Storage**: N/A (eval output under a directory the caller names)

**Testing**: `tests/check.sh` (full) and `--fast`; `tests/score-test.sh` against transcript fixtures; `tests/compose.sh`; `tests/eval-test.sh`

**Target Platform**: any project using Spec Kit with the Claude Code integration

**Project Type**: Spec Kit preset (prose)

**Performance Goals**: N/A

**Constraints**: constitution I (append-only prose, no scripts in the preset), II (pinned CLI), III (an unmeasured rule only on the owner's recorded decision)

**Scale/Scope**: two fragments; `eval.sh` gains the core arm's converge and implement steps; README and CHANGELOG

## Constitution Check

| Principle | Gate | Status |
|---|---|---|
| I. Append-only prose fragments | the two changed fragments stay `command`, `append`, no frontmatter; `provides:` unchanged | Pass by design; `compose.sh` |
| II. Composes on the pinned CLI | no pin change; no new anchor (contracts/fragments.md) | Pass by design; CI |
| III. A rule ships on eval evidence | no eval runs; each changed rule and 1.0's two unmeasured rules are recorded as "not run" with the owner's decision of 2026-12-01 and the next eval's metric (R8) | Pass through the owner's decision, which the principle allows |

Re-checked after design: no violation; Complexity Tracking empty.

## Project Structure

### Documentation (this feature)

```text
specs/002-review-and-tdd-cadence/
├── spec.md
├── plan.md
├── research.md          # R1–R9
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
├── eval.sh                    # core arm: converge and implement after implement (R8)
└── eval-test.sh               # shows the core arm's steps
README.md                      # 1.1.0 record: each rule unmeasured, the decision, the next eval's metric; sources
CHANGELOG.md                   # 1.1.0
```

**Structure Decision**: the existing layout; nothing added to the preset's
download beyond the two fragments' new text.

The dotfiles side is PR #179 (the Canon TDD global rule and
`docs/decisions/0002`), which bumps the installed preset to 1.1.0 after the tag
and merges with it.

## Complexity Tracking

None.
