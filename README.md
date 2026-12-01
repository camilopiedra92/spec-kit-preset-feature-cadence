# spec-kit-preset-feature-cadence

A [Spec Kit](https://github.com/github/spec-kit) preset that says what runs
when while a feature is specified, built and closed. It appends to five core
commands and replaces nothing, so upstream changes to the rest of each keep
arriving:

- `/speckit-specify` and `/speckit-plan` end with a summary of ten lines or
  fewer and wait for the owner's approval before the next command.
- `/speckit-tasks` puts test tasks first for each story with logic of its
  own, ends each story with a close task that says whether it gets a review,
  and ends the feature with a close task.
- `/speckit-implement` runs only the tests a task touches inside a story, the
  fast checks at a story's close, a fresh-context review only for a story
  later stories build on, and the feature's close in a fixed order: full
  checks, `/speckit-converge` in a fresh context, one whole-diff review with a
  stated brief, and findings that end after at most two fix rounds, with what
  stays open listed for the owner.
- `/speckit-converge` runs once per feature and hands back to that close.

## When to use it

- A project where one person approves what an agent builds, and wants the
  approval where a mistake is cheapest: before the plan and before the tasks.
- A project where usage matters: the suite does not run per test case or per
  task, and the close does not loop on reviews.

## When not to use it

- A project whose constitution or team process already fixes a different
  review or test cadence: the constitution wins over this preset, so the two
  would only disagree on paper.

Verified with the Claude Code integration only. The fragments are plain
Markdown and should compose for any integration that registers command
overrides, but that is not tested.

## Install

Not released yet: no tag exists until the eval below says it ships.
