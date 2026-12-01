# Quickstart: verifying 1.1.0

1. `tests/check.sh` — compose at the pinned CLI, the scorer and eval-harness
   tests, shellcheck, shfmt.
2. Install the tree into a scratch Spec Kit project
   (`specify preset add --dev <this repository>`) and give a fresh context the
   composed `speckit-tasks` and `speckit-implement` with the spec: it maps every
   acceptance scenario of User Stories 1 to 3 to a sentence, and reports any
   sentence restating the cycle inside a case (SC-002, SC-003).
3. Read the README's record against research R8's table (SC-004).
4. No eval runs (the owner's decision, 2026-12-01).
