# Quickstart: verifying 1.1.0

1. `tests/check.sh` — compose at the pinned CLI, the scorer against its
   fixtures (new columns included), the eval harness test, shellcheck, shfmt.
2. Read the composed `speckit-tasks` and `speckit-implement` of a scratch
   project (`tests/compose.sh` leaves none; install from the tree with
   `specify preset add --dev .`) against `contracts/fragments.md`.
3. With the owner's go — it spends the weekly usage limit — run the eval:
   `EVAL_GLOBAL=<dotfiles PR #179's claude/CLAUDE.md> tests/eval.sh core 2
   eval-runs/<date>`, then `preset 2`, one arm at a time, and
   `tests/score.sh eval-runs/<date>`.
4. Fill the README's record per changed rule and per SC; drop a rule that
   shows no effect, or record the owner's decision beside it.
