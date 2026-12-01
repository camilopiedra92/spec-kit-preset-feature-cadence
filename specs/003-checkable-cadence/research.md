# Research: A checkable cadence

Decisions for the plan, each with what else was considered. Observations are
from specify 1.4.6 on 2026-12-01, in scratch projects, unless a line says
otherwise.

## R1. Where the commands ship: an extension beside the preset, one repository, one tag

**Decision**: the repository holds two Spec Kit primitives, `preset/`
(`preset.yml`, `commands/`, `templates/`) and `extension/` (`extension.yml`,
`scripts/bash/`), released together under one tag and one version. The
extension's id is `cadence`; a project runs its scripts at
`.specify/extensions/cadence/scripts/bash/<name>.sh`.

**Observed**: an extension whose manifest provides only `scripts` installs
(`specify extension add --dev <dir>`), is copied, not linked, and its script
runs from the path above. A preset installed with `specify preset add --dev
<dir>` is copied the same way and composes as from a URL. Both installed from
subdirectories of one unpacked archive.

**Alternatives**:
- *Scripts inside the preset* (`type: script`): rejected. The CLI allows a
  preset script only `replace` or `wrap`, by name, over a core script
  (`presets/_manifest.py`, `VALID_SCRIPT_STRATEGIES`): it is the primitive
  for changing core's scripts, not for adding one.
- *Both manifests at the repository root*: works (observed), but each
  primitive copies the whole tree, so a project holds the fragments twice
  and the scripts twice, one copy of each dead.
- *A second repository for the extension*: rejected. Two versions that must
  move together, and a fragment that names a script path would be released
  apart from the script.
- *A Spec Kit bundle tying the two*: rejected for now. A bundle resolves its
  components through catalogs only (`bundles/references.py`,
  `primitives.py`): it would need a published catalog and catalog
  configuration in every project, for two components. Revisit if a third
  component appears.

**Consequence**: `specify preset add --from <tag zip>` no longer finds a
manifest at the archive root. Installing is: download the tag archive, check
its sha256, unpack, `specify preset add --dev <dir>/preset`, `specify
extension add --dev <dir>/extension`. `specify extension add --from <url>`
was not an option anyway: it stops at an "Untrusted Source" confirmation
(`extensions/command_add.py`), so it cannot run unattended; a checked
download installed from disk is the stronger guarantee. The README gives the
commands, and the release notes the archive's sha256.

## R2. Language: bash driving POSIX awk

**Decision**: each command is a bash script (3.2-compatible) whose parsing is
one awk program.

**Rationale**: no dependency a project's CI lacks; core's own scripts are
bash; the repository already lints bash (shellcheck, shfmt), so no new
toolchain. Line-oriented state machines over Markdown are what awk is for.

**Alternatives**: *Python*: easier tables and tests, but it adds an
interpreter requirement to a project's checks and a second toolchain here
(ruff, mypy, pytest) for four small parsers. Revisit if a parser outgrows
awk: the ceiling is a rule that needs the Markdown tree rather than lines.

## R3. What composes how

One manifest entry per (name, type) is all the CLI accepts
(`_manifest.py`, "Duplicate template name"), so a command gets one strategy.

| Artifact | Strategy | Why |
|---|---|---|
| `speckit.tasks` | `replace-section`, selector `task-generation-rules` | Every countermanded sentence of the command is in that section: "Tests are OPTIONAL", the `[P]` examples, "If tests requested", "Tests (if requested) → Models → Services". Observed: the selector on a second-level heading replaces its body with its third-level sections, keeps the heading line, keeps the skill's description. The fragment carries no heading of its own. |
| `tasks-template` | `replace`, whole | `check-tasks.sh` checks the shape of the file written from it, so the preset owns that shape; the countermanded text sits in six sections and one entry can replace one. Core's template is fingerprinted (sha256 at the pinned release) in `tests/anchors.tsv`: an upstream change fails `compose.sh` and is read by a person. |
| `speckit.implement` | `append` | With `[P]` absent from a story laid out as pairs (checked by `check-tasks.sh`), core's "parallel tasks [P] can run together" holds as written; the fragment stops overriding it. |
| `speckit.specify`, `speckit.plan`, `speckit.converge` | `append` | They add; nothing above them is contradicted. |

Where each countermanded passage goes: "Tests are OPTIONAL", the `[P]`
examples inside a story, "If tests requested … contract test task [P]" and
"Tests (if requested) → Models → Services" leave with the replaced section
of `speckit.tasks`; "Tests for User Story n (OPTIONAL)", "Within Each User
Story" and "Parallel Example: User Story 1" leave with core's template.

Three core sentences stay and are written to, not against. In
`speckit.tasks`' Outline, which no second entry can reach: "tests (if
requested)", true because the cadence is what requests them, and "Create
parallel execution examples per user story", which the owned template
answers with which stories can be built in parallel with each other. In
`speckit.implement`: "Validate that tests pass and coverage meets
requirements", which the feature's close does. All three are `passage` rows
of `tests/anchors.tsv`, so a change to them is noticed.

**Alternative**: replacing `outline` too, by forking the command whole:
rejected by principle I, and it would stop upstream's changes to the
prerequisites and hooks blocks from arriving.

`tests/anchors.tsv` gains a first column, `kind`: `passage` (text a fragment
builds on, as today), `section` (a selector that must match exactly one core
heading), `sha256` (a core template's fingerprint). `tests/compose.sh` reads
the manifest's strategies instead of refusing all but `append`: it compares
each core section outside a replaced one with the composed skill, requires a
`section` row per `replace-section` entry and a `sha256` row per replaced
template, and installs the extension and runs one script from its installed
path.

## R4. The layout declaration

**Decision**: one line in the header of `tasks.md`, written by the owned
template: `**Layout**: feature-cadence 2`. `check-tasks.sh` checks a file
whose declaration it knows, and reports any other as not checked, exit 0.

**Alternatives**: an HTML comment (invisible to the person reading the file,
who is the one who must know which rules apply); a front-matter block (core
tools that read `tasks.md` do not expect one).

The grammar the commands read is in `contracts/tasks-layout.md`.

## R5. Ids, and where a command reads them

Per the spec's clarifications: `US<n>-AS<m>`, `EC-<nnn>`, `FR-<nnn>`. In
`spec.md` an id is defined where it opens a list item in bold
(`1. **US1-AS1**: **Given** …`, `- **EC-001**: …`, `- **FR-001**: …`), which
is how core's template already writes edge cases and requirements; the
specify fragment adds the scenario form. `coverage.sh` reads definitions from
`spec.md`, and uses from the test tasks and the `## Not tested` table of
`tasks.md`. It never reads test code.

## R6. Commits and ranges

A task's commit subject starts `T<nnn>: `, and the commit holds the task's
paths and its checkbox in `tasks.md`. A close task's refactor step and the
close itself are commits with the close task's id; a finding's fix is
`F<n>: `, the finding's number. The feature's base is `git
merge-base HEAD <default branch>`, the default branch found as the implement
fragment already finds it and keeps finding it: `origin/HEAD` when it
resolves; else the local branch `git config init.defaultBranch` names; else
`main`; with none, spec EC-002 applies. A range is `<base>..<head>`, the
base excluded. A story's base is the last commit of the previous close task, or
the feature's base. Once a story delivered on its own is squash-merged and the
branch brought up to the default branch, the merge base moves to that merge,
so the feature's range starts where the delivered story ended (spec
US8-AS3) with no rule of its own; the per-task commits are checked on the
story's pull request, before the squash.

Two commands read the history (`contracts/commands.md`). `check-commits.sh`
checks its shape: a commit per checked test and implementation task, the
test's first, the test's commit holding the test and not the code.
`changed-tests.sh` lists every change to a test path by a commit that is not
a test task's own for that path, which covers a file added before the range
and a file several test tasks grow. It reports and exits 0; the reviewer
judges.

**Alternatives**: failing when a test changed: rejected, a wrong test
changed as its own step with its reason is the project's legitimate path
(spec US2-AS4); the command's job is that it cannot happen unseen. "Changed
after the commit that introduced it", the first design: rejected at the
checklist review, it listed a test file's own later cases and had no answer
for a file older than the range. Leaving commits per task unchecked:
rejected, the history can show it, so constitution III asks for a command.

## R7. Moving from 1.2.0

`specify preset remove feature-cadence`, then the install of R1. A
`tasks.md` written before the move declares no layout and is reported as not
checked (spec SC-006). The version is 2.0.0: the install path and the layout
both change.

## R8. Delivery of this feature

Six pull requests in order, each green on its own, the tag only after the
last: (1) the two-primitive layout, the constitution at 2.0.0 and the checks
it names (`compose.sh`, `anchors.tsv`, `check.sh` discovering
`tests/*-test.sh`); (2) `check-tasks.sh`, the tasks fragment and the owned
template (US1, US4, US9); (3) commits, ranges, `check-commits.sh` and
`changed-tests.sh` (US2);
(4) ids, `coverage.sh` and the converge/review split (US3, US5); (5)
amendments, the refactor step and per-story delivery (US6, US7, US8); (6)
the README's record and the release (US10).

**Alternative**: one pull request, as the installed 1.2.0 cadence would have
it. Rejected by the finding this feature answers: a 23-requirement diff is
not reviewable in one sitting.

## R9. The eval harness

`tests/eval.sh` installs the preset by path and scores `tasks.md` shapes
with `tests/score.sh`. It follows the move to `preset/`; what `score.sh`
measures and `check-tasks.sh` checks overlap, and `score.sh` keeps only what
compares against core alone. No eval runs (owner's decision, 2026-12-01).
