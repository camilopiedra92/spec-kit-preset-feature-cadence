# spec-kit-preset-feature-cadence Constitution

A Spec Kit preset that carries the cadence of a feature — tasks as
test-first slices, what runs at a story's close and the feature's, the fresh
reviews and how their findings end — inside the core Spec Kit commands.

## Core Principles

### I. Append-Only Prose Fragments

Every template `preset.yml` provides MUST be of type `command` with strategy
`append`, and its file MUST be plain Markdown prose with no frontmatter: a
description in a fragment replaces the core skill's own, which is what the
agent reads to decide when to invoke it. The preset MUST NOT ship scripts,
hooks or model routing; `provides:` declares `templates` and nothing else.

Checked by `tests/compose.sh`, which refuses a template that is not an
appended command and fails when a composed skill's description changes or the
skill does not end with its fragment. A reviewer checks that `provides:`
declares nothing besides `templates`.

### II. Composes on the Pinned CLI

Each fragment MUST compose onto the core skill of the Spec Kit release pinned
in CI (`SPECKIT_PINNED`), keeping the core body verbatim. The pin and
`requires.speckit_version` in `preset.yml` move together.

Checked by CI's pinned `tests/compose.sh` job on every push and pull request.
A reviewer checks that a change to one of the two versions changes the other.

### III. A Rule Names Its Source

A rule added to a fragment, or one whose meaning changes, MUST cite in
`README.md`'s Sources what motivates it: a published practice or an observed
incident. A rule with no source is not added. A rewording that keeps the
meaning needs no new source.

Checked by a reviewer, who matches each added or changed rule in the diff to
its entry in the README's Sources.

### IV. One Owner per Rule

A fragment MUST NOT restate the installing project's test cycle: how a test
is seen to fail and made to pass (the red for the predicted reason, stubbing
and rerunning, refactoring on green, which tests run after a step), or which
code deserves a test. Those belong to the project's own rules — its agent
context file, its constitution, or the instructions its agent loads for every
project — and a fragment MAY name them as the project's without restating
them, and MAY give a default that applies only when the project states no
such rule, worded as that default. Everything else a fragment carries is the preset's: what happens inside
a Spec Kit feature, how a review finding is handled included.

Checked by a reviewer, who quotes each added or changed fragment sentence
that states the test cycle or which code deserves a test without making it the
project's, or a default for when the project states none.

## Governance

`main` changes only through pull requests merged on green CI. The owner
reviews each pull request against these principles before it merges; that
includes a change made outside the Spec Kit commands, which no command checks.

Amending this file follows `/speckit-constitution`. Versions follow semantic
versioning: MAJOR when a principle is removed or redefined, MINOR when one is
added or materially expanded, PATCH for wording that keeps the meaning.

**Version**: 2.0.1 | **Ratified**: 2026-12-01 | **Last Amended**: 2026-12-01
