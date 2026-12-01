# Implementation Plan: A checkable cadence, and tighter practices inside it

**Branch**: `003-checkable-cadence` | **Date**: 2026-12-01 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/003-checkable-cadence/spec.md`

## Summary

The repository becomes two Spec Kit primitives released under one tag
(research R1): `preset/`, the prose, and `extension/` (id `cadence`), three
bash-and-awk commands a project's checks call (R2): `check-tasks.sh` checks a
`tasks.md` against a declared layout, `changed-tests.sh` lists tests changed
after the commit that introduced them, `coverage.sh` lists spec ids with no
test. The tasks command's rules section is replaced rather than
countermanded, the tasks template is owned and core's is fingerprinted, and
the other fragments append without overriding (R3). The fragments gain
commits per task, ids, the converge/review split, spec amendments, a
refactor step and per-story delivery. The constitution moves to 2.0.0 in the
first pull request, with the checks its text names. Six pull requests (R8),
then the tag `v2.0.0`.

## Technical Context

**Language/Version**: bash, 3.2-compatible (macOS `/bin/bash`), with POSIX
awk for parsing; Markdown for fragments and the template

**Primary Dependencies**: the `specify` CLI at the pinned v1.4.6 for
composing and installing; git; `uvx` for shellcheck 0.11.0.1 and shfmt 4.2.0
(as `tests/check.sh` already pins). Nothing new

**Storage**: none; the commands read `spec.md`, `tasks.md` and the git
history, and write nothing

**Testing**: `tests/check.sh`, which will run every `tests/*-test.sh`; one
test script per command, driving it against `tests/fixtures/`;
`tests/compose.sh` against the real CLI, pinned and latest in CI

**Target Platform**: wherever Spec Kit's bash scripts run: macOS and Linux

**Project Type**: a Spec Kit preset and extension (prose and shell tooling)

**Performance Goals**: each command under one second on a feature of fifty
tasks (spec SC-004)

**Constraints**: no model and no network in any command or check
(constitution V); a command's exit status separates violations (1) from
unreadable input (2); a `tasks.md` with no known layout declaration is never
failed (SC-006)

**Scale/Scope**: three scripts, five fragments rewritten, one template, the
checks reworked, the constitution amended, README and CHANGELOG

## Constitution Check

*GATE: before Phase 0, re-checked after Phase 1.* Against 2.0.0, which this
branch carries and the first pull request merges.

- **I. Compose, never fork**: `speckit.tasks` by `replace-section`, the
  others by `append`; `tasks-template` replaced whole, allowed because
  `check-tasks.sh` checks the file written from it, and fingerprinted. No
  fragment keeps an "overrides anything above" sentence. `tests/compose.sh`
  is changed in the same pull request to check exactly this. Pass.
- **II. Composes on the pinned CLI**: `compose.sh` installs both primitives
  on v1.4.6 and compares every core section outside the replaced one;
  `extension.yml` joins the versions that move with the pin. Pass.
- **III. Cheapest evidence**: every rule a file's shape or the history can
  show gets a command (pairs, `[P]`, closes, findings rows, owner's list,
  ids, coverage, commits per task, changed tests); each command's test
  includes a core-written fixture it must fail on. The rest (amendments, the
  refactor step, the converge/review split, per-story delivery) ships on the
  owner's recorded decision of 2026-12-01, each with its metric, in the
  README (US10). Pass.
- **IV. One owner per rule**: no fragment states the test cycle or which
  code deserves a test, beyond the one default (US9, FR-018, FR-022). Pass.
- **V. No model in a check, seen red**: the commands ship in the extension;
  each has a `tests/*-test.sh`; each test case is seen red with the
  behaviour broken by hand and the run named in its pull request.
  `tests/check.sh` discovers the tests. `tests/eval.sh` calls a model but is
  not a check: `check.sh` never runs it. Pass.

Post-design re-check: unchanged. Pass.

## Project Structure

### Documentation (this feature)

```text
specs/003-checkable-cadence/
├── spec.md
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   ├── tasks-layout.md
│   └── commands.md
├── checklists/requirements.md
└── tasks.md
```

### Source Code (repository root)

```text
preset/
├── preset.yml                  # moved from the root; tasks by replace-section, tasks-template owned
├── commands/speckit.{specify,plan,tasks,implement,converge}.md   # moved; rewritten
└── templates/tasks-template.md # new: the layout, with its declaration
extension/
├── extension.yml               # new: id cadence, provides scripts
└── scripts/bash/{check-tasks,changed-tests,coverage}.sh          # new
tests/
├── check.sh                    # runs every tests/*-test.sh; lints extension scripts too
├── compose.sh, compose-test.sh # strategies from the manifest, sections, fingerprint, extension install
├── anchors.tsv                 # + kind column: passage | section | sha256
├── check-tasks-test.sh, changed-tests-test.sh, coverage-test.sh  # new
├── fixtures/                   # new: tasks files, feature directories
└── eval.sh, score.sh           # follow the move to preset/
.specify/memory/constitution.md # 2.0.0
README.md, CHANGELOG.md, CLAUDE.md
```

**Structure Decision**: two primitive directories instead of a manifest at
the root, so each installs only its own files (R1).

## Complexity Tracking

None: no principle is violated. The one cost taken knowingly is the install
path (R1): two commands from a checked download instead of one `--from` URL.

## Outside this repository

Not this feature's tasks; they follow its release, in dotfiles: `sdd-init`
installing both primitives from a sha256-checked archive, and the global
instructions' wording for the short path, per-story delivery and the
property-based and mutation testing defaults.
