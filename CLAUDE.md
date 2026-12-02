# spec-kit-preset-feature-cadence

A Spec Kit preset that appends the feature cadence — tasks as test-first
slices, what runs at a story's close and the feature's, the fresh-context
reviews and how their findings end — to the core `speckit-tasks`,
`speckit-implement` and `speckit-converge` commands, so it travels with each
project that installs it.

## Commands

- `tests/check.sh` — the full checks; CI runs it.
- `tests/check.sh --fast` — the fast checks: the same without
  `tests/compose-test.sh`, which builds a scratch Spec Kit project per case.

## Invariants

@.specify/memory/constitution.md

---

When something here stops being true, correct it in the same commit that made
it false. Nothing here repeats the global instructions or the constitution.
Keep this file under 200 lines.
