# Quickstart: validating A checkable cadence

Prerequisites: `specify` 1.4.6 on PATH (`uv tool install specify-cli --from
git+https://github.com/github/spec-kit.git@v1.4.6`), `uv`, git.

1. **The repository's checks**: `tests/check.sh`. Expect `ok` lines for
   shellcheck and shfmt, for every `tests/*-test.sh`, and `ok: composes on
   specify 1.4.6`.
2. **Installed as a project installs it**: in a scratch repository after
   `specify init --here --force --integration claude --ignore-agent-tools`,
   run the two install commands of the README against a `git archive` of
   `HEAD`. Expect `specify preset list` to show `feature-cadence` and
   `specify extension list` to show `cadence`.
3. **No countermanded text** (US9): `grep -c 'Tests are OPTIONAL'
   .claude/skills/speckit-tasks/SKILL.md` prints 0, and
   `.specify/scripts/bash/resolve-template.sh tasks-template | grep -c
   'OPTIONAL'` prints 0.
4. **The cadence command** (US1): copy `tests/fixtures/tasks/valid.md` to the
   scratch feature and run
   `.specify/extensions/cadence/scripts/bash/check-tasks.sh <file>`: exit 0.
   Mark one task of a pair story `[P]`: exit 1 and a `parallel` line with its
   line number.
5. **Coverage** (US3): `coverage.sh` on `tests/fixtures/coverage/complete`
   exits 0; delete one test task from its `tasks.md`: `uncovered: <id>` and
   exit 1.
6. **Changed tests** (US2): in the fixture repository `tests/changed-tests-test.sh`
   builds, edit a test file in a later commit: its path and that commit are
   printed.

The contracts are `contracts/tasks-layout.md` and `contracts/commands.md`.
