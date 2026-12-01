# spec-kit-preset-feature-cadence

A Spec Kit preset that appends the feature cadence — the owner's two approvals
before code, what runs after a task, a story and the feature, the fresh-context
reviews and how their findings end — to the core `speckit-*` commands, so it
travels with each project that installs it.

## Commands

- `tests/check.sh` — the full checks; CI runs it.
- `tests/check.sh --fast` — the fast checks: the same without
  `tests/compose-test.sh` and `tests/eval-test.sh`, which build a scratch Spec
  Kit project per case.
- `tests/eval.sh <core|preset> <runs> eval-runs/<date>` — the behaviour eval,
  headless Claude Code sessions. It spends the weekly usage limit: ask the
  owner first. `tests/score.sh eval-runs/<date>` scores it.

## Decisions

`docs/decisions/` holds the decisions later features would otherwise reopen.
Read the matching one before proposing anything in its area.

## Invariants

@.specify/memory/constitution.md

---

When something here stops being true, correct it in the same commit that made
it false. Nothing here repeats the global instructions or the constitution.
Keep this file under 200 lines.
