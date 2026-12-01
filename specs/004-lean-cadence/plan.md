# Implementation Plan: A lean cadence for spec-driven development with agents

**Branch**: `004-lean-cadence` | **Date**: 2026-12-01 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/004-lean-cadence/spec.md`

## Summary

Release 2.0.0 of the preset: three appended fragments (`speckit.tasks`,
`speckit.implement`, `speckit.converge`) of at most 120 lines in total replace
1.2.0's five fragments of 330 lines. Tasks become test-first slices; a story
closes with one review of its own diff and a capped re-check of the fixes; the
feature closes with converge once, one whole-branch review and the owner's
list. The repository keeps its composition check unchanged except for the
anchors, and drops the eval and scoring harness. Decisions and their
alternatives are in [research.md](research.md); what each fragment carries, in
[contracts/fragments.md](contracts/fragments.md).

## Technical Context

**Language/Version**: Markdown fragments; Bash for the checks (shellcheck and
shfmt clean, as today)

**Primary Dependencies**: the `specify` CLI, pinned at 1.4.6 in CI
(`SPECKIT_PINNED`) and `requires.speckit_version` in `preset.yml`; uv for
the CLI and the linters

**Storage**: N/A

**Testing**: `tests/check.sh` (lint, `tests/compose-test.sh`,
`tests/compose.sh`); `--fast` leaves out `compose-test.sh`

**Target Platform**: any project using Spec Kit with the Claude Code
integration (the only one verified, as today)

**Project Type**: Spec Kit preset (prose fragments plus a manifest)

**Performance Goals**: N/A

**Constraints**: append only, no frontmatter, no scripts or hooks shipped
(constitution I); compose on the pinned CLI (II); a source per rule (III);
the project's test cycle stays the project's (IV); fragments ≤ 120 lines in
total (SC-001)

**Scale/Scope**: 3 fragments, 1 manifest, 1 anchors file, README, CHANGELOG,
CLAUDE.md, CI; 6 files deleted

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Before research | After design |
|---|---|---|
| I. Append-Only Prose Fragments | Pass: three `append` command templates, plain Markdown; `provides:` holds only `templates` | Pass: the contract adds no script, hook or frontmatter |
| II. Composes on the Pinned CLI | Pass: pin stays 1.4.6 on both sides | Pass: `compose.sh` keeps checking the core body verbatim and the fragment at the end |
| III. A Rule Names Its Source | Pass if every rule in the contract has a source | Pass: each rule in [contracts/fragments.md](contracts/fragments.md) names one, carried to the README's Sources |
| IV. One Owner per Rule | Pass if the test cycle and which code deserves a test are the project's, with defaults worded as defaults | Pass: the contract gives both as defaults "when the project states none" |

No violations; Complexity Tracking stays empty.

## Project Structure

### Documentation (this feature)

```text
specs/004-lean-cadence/
├── plan.md
├── research.md
├── quickstart.md
├── contracts/
│   └── fragments.md
├── checklists/
│   └── requirements.md
└── tasks.md             # /speckit-tasks
```

No `data-model.md`: the feature stores no data; the one file layout it
defines, `tasks.md`'s slices and close tasks, is part of the fragments'
contract.

### Source Code (repository root)

```text
preset.yml                      # 2.0.0; three templates; new descriptions
commands/
├── speckit.tasks.md            # rewritten
├── speckit.implement.md        # rewritten
├── speckit.converge.md         # rewritten
├── speckit.specify.md          # deleted
└── speckit.plan.md             # deleted
tests/
├── check.sh                    # runs lint, compose-test.sh, compose.sh
├── compose.sh                  # unchanged
├── compose-test.sh             # unchanged unless a case names a deleted fragment
├── anchors.tsv                 # only the passages the new fragments refer to
├── eval.sh, eval-test.sh       # deleted
├── score.sh, score-test.sh     # deleted
└── fixtures/                   # deleted
README.md                       # rewritten: what it does, install, verified, Sources
CHANGELOG.md                    # 2.0.0, with the move from 1.2.0
CLAUDE.md                       # Commands section without the eval
.gitignore                      # the eval-runs/ entry removed with the harness
```

**Structure Decision**: the layout on `main` stays (fragments under
`commands/`); 003's move under `preset/` and its extension are archived with
003 (research R7).

## Complexity Tracking

None.
