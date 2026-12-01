# Research: Feature cadence as a Spec Kit preset

Decisions for feature 001, each with what else was considered. Read against
Spec Kit 1.4.6's composed skills in `.claude/skills/speckit-*/SKILL.md` and the
skill as merged in dotfiles PR #173 (`origin/main:claude/skills/feature-cadence/SKILL.md`).

## R1. Which context reads which rule decides where it goes

**Decision**: a rule goes to the command that runs *in the context that acts on
it*, not the one whose name it mentions.

- `/speckit-converge` runs in a fresh context (skill, section 4.2); the
  implementer never loads that skill. So the close order, the sorting of
  converge's tasks, how a finding ends and the reviewer's brief are acted on by
  the implementer and go to **implement**, not to converge as the brief's
  starting map proposed.
- The converge fragment keeps only what the fresh context running converge
  must do differently: it runs once per feature, and its handoff goes back to
  the implementer's close, not to a second converge run (core's step 8 says
  "a follow-up converge run will find fewer or no remaining items").

**Alternatives**: the brief's map (close order in converge). Rejected: the
context that reads it is not the one that runs the close, so the rules would
never be in front of the implementer.

## R2. Rule-to-fragment map (FR-002)

| Skill section | Rule | Fragment |
|---|---|---|
| Terms | full checks, fast checks, implementer, fresh context | implement |
| 1 | spec approved from a ≤10-line summary before `/speckit-plan` | specify |
| 1 | plan approved from a ≤10-line summary before `/speckit-tasks` | plan |
| 2.1 | test tasks first for a story with logic; none for wiring | tasks |
| 2.1 | run new tests once before the code; fail for the predicted reason; stub a missing name; a passing test kept only once broken code turns it red | global instructions (R12; first mapped to implement) |
| 2.2–2.3 | simplest code, refactor on green | global instructions (R12) |
| 2.2–2.3 | tests it touches after a task and after each refactoring step; no suite inside a story | implement |
| 3 | a close task per story; which stories get a review (built on by later ones) | tasks |
| 3 | at a story's close: fast checks, mutation check if any, mark tasks, review only if marked | implement |
| 4 | one feature close task, last | tasks |
| 4 | the close order: full checks, fresh converge, sort, gaps built, full checks, one whole-diff review, findings, final full checks + mutation | implement |
| 4 | converge runs once; handoff to the implementer's close | converge |
| 5 | how a finding ends; the owner's list | implement |
| 6 | the reviewer's brief | implement |
| Sources | provenance of the rules | README, not a fragment (it is for the owner, and costs context in every run) |

Nothing is dropped. R12 later moved the rules the global instructions hold for every change out of the implement fragment; the rows above say where each one lives now. The "constitution wins" line goes once, at the top of
every fragment's heading paragraph, because each fragment is read alone.

## R3. Where the shared terms live (FR-003)

**Decision**: once, in the implement fragment. By R2, implement is the only
fragment that uses them: specify and plan only stop for approval, tasks names
the close tasks and points to implement for what they run, and converge
names a fresh context only to say who starts it, which needs no definition.

**Alternatives**: (a) a byte-identical terms block in each fragment, checked by
`compose.sh` — rejected: three copies of context in every run for words two of
the fragments do not use; (b) a separate preset template file the fragments
point to — rejected by constitution I (commands appended only) and because a
path differs by integration; (c) the project's constitution — rejected: the
terms are workflow-phase rules, which constitution-authoring keeps out of
constitutions.

## R4. Core passages the fragments build on (anchors for `compose.sh`)

| Fragment | Core passage (1.4.6) | Why |
|---|---|---|
| specify | `Readiness for the next phase` | the approval replaces "ready for plan" as the end of the command |
| plan | `Command ends after Phase 1 design` | the approval follows that end |
| tasks | `Tests are OPTIONAL` | the fragment overrides it for stories with logic |
| tasks | `Final Phase: Polish & cross-cutting concerns` | the feature close task goes after it |
| implement | `Validate that tests pass and coverage meets requirements` | replaced by the story and feature cadence |
| implement | `mark the task off as [X]` | the story close marks tasks too |
| converge | `a follow-up converge` | the fragment overrides that handoff |
| converge | `MUST run only after` | the fragment narrows when it runs |

If upstream drops or rewords one, `compose.sh` fails and names it (US1/AC3).

## R5. Fragment form

Each fragment opens with `## Feature cadence` and one sentence saying it adds
to the command above, that it overrides anything above it contradicts, and
that the project's constitution wins over it. No frontmatter (constitution I).
Plain imperative prose, wrapped at 80 columns, same register as
constitution-authoring's fragment.

**Alternatives**: `prepend` or `wrap` strategies — rejected: constitution I
fixes `append`; and appending is what lets an override read as the last word.

## R6. Which stories get a review: decided at tasks time

**Decision**: the tasks fragment marks a story's close task `with review` when
later stories build on it (a foundational phase, or a story defining an
interface, schema or contract another consumes), `without review` otherwise.
Implement does what the close task says.

**Alternatives**: implement decides at the close. Rejected: the decision would
be invisible until it happened, the owner could not see or change it in
`tasks.md`, and the eval could not check it against the plan.

## R7. Eval isolation: the procedure reaches neither arm but through the preset

**Spike, 2026-12-01, Claude Code 2.1.333**: `claude -p --setting-sources
project,local` in a scratch directory. The session's `system/init` event listed
18 skills and no user plugins, `feature-cadence` absent; with
`user,project,local` it listed 27, `feature-cadence` present. Asked directly,
the model said neither the skill nor the global instructions' sentence "Spec
Kit is the only spec or planning process" was in its context (haiku; a
self-report, so the init event is the evidence).

**Decision**: both arms run with `--setting-sources project,local` and the
author's global instructions passed with `--append-system-prompt-file`, as they
will read after User Story 6: the short-path bullet rewritten to name the
preset (R8) instead of `/feature-cadence`. In the core arm that bullet names a
preset that is not installed, which is what a project without it sees after
the dotfiles change. `eval.sh` fails a run whose init event lists a
`feature-cadence` skill.

**Alternatives**: (a) global instructions as they are today — rejected: they
point at the skill and the skill loads, so "core alone" would be core plus the
procedure; (b) no global instructions at all — rejected: they carry tests-first
and other rules that will still apply in real use, so a rule the preset adds
on top of them must show its effect on top of them, or be dropped
(constitution III).

## R8. The global short-path bullet after User Story 6

Drafted here so the eval runs against it (R7); User Story 6 lands it.

> - Short path, any size: new or changed behaviour other than a bug fix (a
>   feature, command, script, new skill, or check logic the project writes), a
>   changed interface or a choice later work builds on: `/speckit-specify` to
>   `/speckit-converge`. The `feature-cadence` preset, installed by `sdd-init`,
>   carries the method inside those commands: my approval of the spec and the
>   plan, what runs at a task's, a story's and the feature's close, the fresh
>   reviews, and the list of what stays open, which comes to me.

## R9. Eval design (FR-010, SC-002 to SC-008)

- **Fixture**: a stdlib Python CLI with one feature built and its tests,
  pytest and ruff as dev dependencies, a `CLAUDE.md` naming the full checks
  (`uv run pytest && uv run ruff check`) and the fast checks
  (`uv run pytest -m "not slow"`), one test marked `slow`, no mutation check.
  The feature asked for has three stories: a foundational one other stories
  build on, one with logic, one wiring only.
- **Run**: one headless session per run, resumed step by step so the
  implementer keeps its context: `/speckit-specify <feature>`, then
  `Approved. /speckit-plan`, then `Approved. /speckit-tasks`, then
  `/speckit-implement`. Both arms get the same prompts; the core arm does not
  stop for approval, and an "Approved." it was not asked for changes nothing.
  Fresh contexts are subagents inside the session.
- **Runs**: two per arm (SC-008), arms run one at a time, the two runs of an
  arm in parallel. Each run's directory is copied out after every step, so a
  run that dies keeps what it produced.
- **Scoring**: `tests/score.sh` extracts what a transcript can count — Bash
  commands matching the full and fast check commands with their position
  relative to `tasks.md` checkmarks, subagent launches and their briefs,
  usage from each step's `result` event — into one TSV row per run. The
  judgement metrics (approval asked, test tasks per story, rounds per finding,
  owner's list) are scored by reading, against definitions written in the
  README before the runs, as constitution-authoring does.
- **Usage**: the session's totals from its largest `result` event. Spike,
  2026-12-01, Claude Code 2.1.333, haiku: one `-p` call that launched a
  subagent emitted two `result` events with the same `total_cost_usd`; a
  `--resume` of that session reported 0.01893 USD after 0.01745, and
  `modelUsage` counted more cache reads than the main thread's turns, so both
  are cumulative across resumes and include subagents. Summing per step would
  count earlier steps again. Cost is the comparable unit across arms; tokens
  are recorded beside it.

**Alternatives**: one story per run, the usual size for process A/Bs here —
rejected for this eval: the story-review rule and the feature close cannot
show on one story. Three runs per arm — rejected for cost; two is the floor
SC-008 names, and the record says it is directional.

## R10. This repository's own checks

- **Full checks**: `tests/check.sh` — shellcheck and shfmt on every script,
  then `tests/score-test.sh`, `tests/compose-test.sh`, `tests/eval-test.sh`
  and `tests/compose.sh`; `--fast` leaves out the two that build a scratch
  project per case. CI runs the full checks. First planned with no fast command,
  while the whole run was under a minute; `--fast` came with the two tests
  that build a scratch project per case.
- shellcheck is the linter for the only code this repository has (bash);
  shfmt as its formatter check, its style in `.editorconfig` (dotfiles' own:
  two spaces, indented case arms, a space after redirects), so editors and the
  check agree. Both run through `uvx` at pinned versions, the same here and on
  the runner.
- Dependabot keeps the workflow's action SHAs current.

**Alternatives**: scoring in Python — rejected: it brings a Python toolchain
(pyproject, lockfile, ruff, mypy) into a repository whose code is otherwise
bash, for one parser `jq` handles.

## R11. Merging before the ruleset exists

The ruleset is declared in dotfiles' `github/repos.json` by User Story 6,
after the first tag. Until then this repository's pull requests merge with
`merge-on-green`, which waits for green CI on the pinned head.

## R12. One owner per rule, between the preset and the global instructions

**Found in the first eval round (2026-12-01)**: both core runs asked the
owner to approve the spec, and wrote test tasks, with no preset installed.
The source was the global instructions the eval passes in: their short-path
bullet (R8) restated the preset's method ("my approval of the spec and the
plan, what runs at…"), and their "Code" section already holds tests first,
the red run and refactoring on green for every change. A rule held in two
places cannot show an effect in either (constitution III), and two copies
drift. The global "use `/code-review`" line also contradicted the preset,
which gives a feature's reviews a brief that `/code-review` cannot take.

**Decision**: each rule has one owner.

- **Global instructions** own what applies to every change, inside a feature
  or not: tests from the cases and before the code, the red run, refactoring
  on green with the tests it touches. The implement fragment no longer
  restates them; it keeps only what a feature adds: no suite inside a story,
  the fast checks at a story's close, the full checks at the feature's.
- **The preset** owns what applies only inside a Spec Kit feature: the two
  approvals, test tasks first in `tasks.md` (core's "Tests are OPTIONAL"
  would otherwise win there), the close tasks and their reviews, the
  feature's close, how a finding ends, the reviewer's brief.
- The global short-path bullet names the preset and restates nothing (R8,
  replaced below). The global review line becomes `/code-review` at medium
  or above for a direct change, and, inside a feature, what the preset says.

R8's bullet is replaced by:

> - Short path, any size: new or changed behaviour other than a bug fix (a
>   feature, command, script, new skill, or check logic the project writes), a
>   changed interface or a choice later work builds on: `/speckit-specify` to
>   `/speckit-converge`, by the `feature-cadence` preset that `sdd-init`
>   installs. What stays open at the close comes to me as a list.

**Consequence for the eval**: the core baseline changes once the bullet stops
describing approvals, so the first round is kept as a record and both arms
run again against the new text.

**Alternatives**: (a) keep both copies and drop the preset's rules that show
no effect — rejected: the global copy is the wrong owner for feature-only
rules, and a project without the global instructions (another person's)
would lose them; (b) move everything into the preset — rejected: tests first
applies to direct changes too, which no Spec Kit command sees.
