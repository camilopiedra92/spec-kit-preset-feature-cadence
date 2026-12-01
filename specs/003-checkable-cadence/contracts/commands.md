# Contract: the extension's commands

Installed at `.specify/extensions/cadence/scripts/bash/`. Each runs with no
model and no network, reads only its arguments' files and the repository's
history, and writes nothing.

Exit status, all three: `0` nothing to report or not applicable; `1`
violations (not used by `changed-tests.sh`); `2` usage error or an input that
is missing or unreadable, with the reason on stderr.

## `check-tasks.sh <tasks.md>`

Checks the file against `tasks-layout.md`. Prints every violation, one per
line, to stdout, then `<n> violation(s)` to stderr. A file with no layout
declaration, or one this version does not know, prints `<file>: not checked:
<why>` and exits 0.

## `changed-tests.sh <tasks.md> <base>..<head>`

Prints, for every path a test task names, each commit in the range later
than the one that added the path and touching it:
`<path>\t<short sha>\t<subject>`; a rename prints `<old> -> <new>` as the
path. Nothing printed means no test changed after its introduction. A range
git cannot resolve is exit 2.

## `coverage.sh <feature-dir>`

Reads `spec.md` and `tasks.md` in the directory. Prints `uncovered: <id>` for
each id defined in the spec with neither a test task nor a `## Not tested`
row, `unknown: <id>` for each id `tasks.md` names that the spec does not
define, `no-reason: <id>` for a not-tested row with an empty reason. Exit 1
if it printed anything.
