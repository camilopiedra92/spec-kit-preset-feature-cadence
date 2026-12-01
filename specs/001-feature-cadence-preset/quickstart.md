# Quickstart: verifying feature 001

From the repository root.

1. **US1, composition**: `tests/check.sh` — ends with
   `ok: composes on specify 1.4.6`. Break each case once by hand (a fragment
   with frontmatter, an empty fragment, a manifest entry with `strategy:
   replace`, an anchor string changed) and watch it fail naming the cause.
2. **US2–US4, behaviour**: `tests/eval.sh <arm> <runs> <out-dir>` with arm
   `core` and then `preset` (warn the owner first: it spends the weekly
   limit). Each run leaves `transcript-<step>.jsonl`, the fixture's `specs/`
   and `tasks.md` under `<out-dir>/<arm>/<n>/`.
3. **Scoring**: `tests/score.sh <out-dir>` prints one row per run with the
   countable metrics; read the judgement metrics by the README's definitions.
4. **US5, record**: the README's "Verified" section holds the tables; the
   release decision follows SC-008.
5. **US6, one owner** (dotfiles, after the tag): `sdd-init` in a scratch repo
   installs both presets; `ls ~/dotfiles/claude/skills/feature-cadence` fails;
   `wc -l ~/dotfiles/claude/CLAUDE.md` is under 200.
