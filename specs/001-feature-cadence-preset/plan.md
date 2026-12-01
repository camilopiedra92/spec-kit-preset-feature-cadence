# Implementation Plan: Feature cadence as a Spec Kit preset

**Branch**: `001-feature-cadence-preset` | **Date**: 2026-12-01 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/001-feature-cadence-preset/spec.md`

## Summary

Five prose fragments appended to Spec Kit's specify, plan, tasks, implement and
converge commands carry the `/feature-cadence` skill's procedure. Each rule
goes to the command that runs in the context acting on it (research R1, R2),
so implement carries the terms, the story and feature cadence, the findings
and the reviewer's brief; converge only runs once and hands back. A compose
check proves the composition against the real CLI; an eval with both arms
isolated from the skill (R7) decides whether it ships.

## Technical Context

**Language/Version**: Markdown fragments; bash 3.2+ for scripts (macOS) and 5 (CI)

**Primary Dependencies**: specify CLI 1.4.6 (pinned), `jq`, `uv` (to install the CLI), Claude Code ≥ 2.1.333 for the eval

**Storage**: N/A (eval output on disk under a directory the caller names)

**Testing**: `tests/check.sh` — shellcheck, shfmt, `tests/score-test.sh`, `tests/compose-test.sh`, `tests/eval-test.sh`, `tests/compose.sh`; `--fast` without the two scratch-project tests

**Target Platform**: any project using Spec Kit with the Claude Code integration

**Project Type**: Spec Kit preset (prose)

**Performance Goals**: N/A

**Constraints**: append only, no frontmatter, no scripts or hooks in the preset (constitution I); eval usage of the preset arm ≤ core + 15% (SC-008)

**Scale/Scope**: five fragments; one fixture; two runs per arm

## Constitution Check

| Principle | Gate | Status |
|---|---|---|
| I. Append-only prose fragments | every template is a command, `append`, no frontmatter; `provides:` has `templates` only | Pass by design; enforced by `compose.sh` |
| II. Composes on the pinned CLI | CI pins `v1.4.6` and `requires.speckit_version: ">=1.4.6"` | Pass by design; CI job |
| III. A rule ships on eval evidence | every rule in the README's record with its run; a rule with no effect dropped | Pending the eval (US5); release gated on it |

Re-checked after design: no violation; Complexity Tracking empty.

## Project Structure

### Documentation (this feature)

```text
specs/001-feature-cadence-preset/
├── plan.md
├── research.md          # R1–R11
├── quickstart.md        # how to verify each story
├── contracts/
│   └── fragments.md     # what each fragment must say, and its core anchors
└── tasks.md             # /speckit-tasks
```

### Source Code (repository root)

```text
preset.yml                     # manifest: five appended commands
commands/
├── speckit.specify.md
├── speckit.plan.md
├── speckit.tasks.md
├── speckit.implement.md
└── speckit.converge.md
tests/
├── check.sh                   # full checks; --fast skips compose-test and eval-test
├── compose.sh                 # installs from a tag-shaped archive, checks composition and anchors
├── eval.sh                    # runs one arm headless on the fixture, keeps output
├── score.sh                   # extracts countable metrics from a run's transcripts
├── score-test.sh              # score.sh against recorded transcript fixtures
└── fixtures/                  # transcript snippets for score-test.sh
.github/
├── workflows/ci.yml           # tests/check.sh pinned on push/PR; compose latest weekly
└── dependabot.yml             # action SHAs
README.md                      # install, verified, eval record
CHANGELOG.md
```

**Structure Decision**: the shape of constitution-authoring, extended by five
fragments, the scoring script and its test. Everything except `commands/`,
`preset.yml`, `README.md`, `CHANGELOG.md` and `LICENSE` is `export-ignore`, so
a project's download holds the preset and its docs only.

User Story 6 changes dotfiles, not this repository: `bin/sdd-init.sh` gains
`PRESET_FEATURE_CADENCE_URL`, `github/repos.json` the repository and its
ruleset, dotfiles installs the preset, `claude/skills/feature-cadence/` is
deleted, the short-path bullet in `claude/CLAUDE.md` becomes R8's, and the
README's skill list drops the skill — one pull request after the first tag.

## Complexity Tracking

None.
