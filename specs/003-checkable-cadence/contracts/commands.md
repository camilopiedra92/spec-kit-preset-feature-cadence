# Contract: the extension's commands

Installed at `.specify/extensions/cadence/scripts/bash/`. Each runs with no
model and no network, reads only its arguments' files and, where said, the
repository's history, and writes nothing. They need bash 3.2 or later, awk
and, for the two that read history, git.

**Streams**: report lines go to stdout, one per line; the closing count and
every diagnostic go to stderr. Nothing is printed to stdout when there is
nothing to report.

**Exit status**: `0` nothing to report, or not checked; `1` violations
(never from `changed-tests.sh`, which reports); `2` a usage error, an input
that is missing or unreadable, or history that cannot be read, with the
reason on stderr.

**Not checked**: every command that reads a `tasks.md` reads its layout
declaration first. With none, or one this release does not know, it prints
`<file>: not checked: <why>` to stdout and exits 0, so a feature tasked
before the move to this version never fails a project's checks.

**History**: `check-commits.sh` and `changed-tests.sh` exit 2, saying so,
outside a git repository, in a shallow clone (a CI checkout needs the full
history), or when the range does not resolve. They read
`git log --no-merges <base>..<head>`: `<base>` itself is not in the range,
and merge commits are not read. A commit's **task** is the `T<nnn>` its
subject starts with, as `T<nnn>: `; a commit whose subject starts otherwise
has none.

## `check-tasks.sh <tasks.md>`

Checks the file against `tasks-layout.md` and prints every violation. With
any, `<n> violation(s)` on stderr and exit 1. Needs no repository.

## `coverage.sh <feature-dir>`

Reads `spec.md` and `tasks.md` in the directory. An id is defined in
`spec.md` where it opens a list item in bold. Prints, and exits 1 if it
printed anything:

- `uncovered: <id>`: defined in the spec, named by no test task and by no
  `## Not tested` row;
- `unknown: <id>`: named in `tasks.md`, not defined in the spec;
- `duplicate: <id>`: defined twice in the spec;
- `no-reason: <id>`: a not-tested row with an empty reason.

The ids of a test task that is not well formed count as covered: failing
that task is `check-tasks.sh`'s. Needs no repository.

## `check-commits.sh <tasks.md> <base>..<head>`

Checks the history against the tasks, for every test task and
implementation task that is checked in `tasks.md`. Prints
`<tasks.md>:<line>: <rule>: <detail>`, and exits 1 if it printed anything:

- `no-commit`: no commit in the range has the task;
- `order`: an implementation task's first commit is not later than its test
  task's first commit;
- `test-commit`: a test task's commit does not change the path the task
  names, or changes the path its implementation task names.

An unchecked task is not looked for: the feature is still being built.

## `changed-tests.sh <tasks.md> <base>..<head>`

The test paths are the paths the test tasks name. Prints every commit in the
range that changes a test path and whose task is not a test task naming that
path: `<path>\t<short sha>\t<subject>`. A rename prints `<old> -> <new>` as
the path. So a test grown by its own test tasks prints nothing; a test
changed by an implementation task's commit, by a commit with no task, or by
a later step of its own does, whether the file was added inside the range or
before it. A test task with no path is skipped: failing it is
`check-tasks.sh`'s. Always exits 0 when it could read its inputs: the
reviewer judges the list.
