# spec-kit-preset-feature-cadence Constitution

A Spec Kit preset that carries the cadence of a feature — the owner's
approvals, what runs after a task, a story and the feature, the fresh reviews
and how their findings end — inside the core Spec Kit commands.

## Core Principles

### I. Compose, Never Fork

Every entry of `preset/preset.yml` that changes a core command MUST compose
onto it with strategy `append` or `replace-section`, never by replacing the
whole command: upstream's changes to everything else keep arriving. A
fragment's file MUST be plain Markdown with no frontmatter: a description in
a fragment replaces the core skill's own, which is what the agent reads to
decide when to invoke it. A fragment MUST NOT countermand text that stays in
the composed result: it replaces the section that holds that text, or is
written so the text still holds. A template MAY be replaced whole only when a
command the extension ships checks the shape of the file written from it;
the core template it replaces is then fingerprinted. Every core passage a
fragment builds on, every section it replaces and every fingerprint MUST be
listed in `tests/anchors.tsv`. Neither the preset nor the extension ships
model routing.

Checked by `tests/compose.sh`, which refuses a whole-replaced command and a
replaced template without a fingerprint, and fails when a composed skill's
description changes, when a fragment is missing from its composed result, or
when a listed passage, section or fingerprint no longer matches core. A
reviewer quotes any added or changed fragment sentence that says it
overrides text the composed result still holds.

### II. Composes on the Pinned CLI

The preset and the extension MUST install and compose on the Spec Kit
release pinned in CI (`SPECKIT_PINNED`), keeping verbatim every core section
the manifest does not name as replaced. The pin and
`requires.speckit_version` in `preset/preset.yml` and
`extension/extension.yml` move together.

Checked by CI's pinned `tests/compose.sh` job on every push and pull request,
which compares each core section outside the replaced ones with the composed
skill. A reviewer checks that a change to one of the three versions changes
the others.

### III. A Rule Is Shown by the Cheapest Evidence That Can Show It

A rule added to a fragment, or one whose meaning changes, MUST ship with its
evidence, and `README.md` records which. A rule that the shape of a file the
cadence writes, or the git history, can show MUST have a command that checks
it, and that command MUST fail on the shape core alone writes. A rule only an
agent's behaviour can show MUST ship with an eval run that shows its effect
against core alone, or with the owner's recorded decision to release it
unmeasured: the README then names the rule, why its effect is unknown, the
decision, and the metric the next eval uses, and the next eval measures it
first. A rule whose eval run shows no effect is dropped, not kept. A
rewording that keeps the meaning MAY ship without new evidence, and the
README then says so.

Checked by a reviewer, who matches each added or changed rule in the diff to
its row in the README's record: the command that checks it, its run, or the
owner's decision.

### IV. One Owner per Rule

A fragment MUST NOT restate the installing project's test cycle: how a test
is seen to fail and made to pass (the red for the predicted reason, stubbing
and rerunning, refactoring on green, which tests run after a step), or which
code deserves a test. Those belong to the project's own rules — its agent
context file, its constitution, or the instructions its agent loads for every
project — and a fragment MAY name them as the project's without restating
them, and MAY give a default that applies only when the project states no
such rule, worded as that default. Everything else a fragment carries is the preset's: what happens inside
a Spec Kit feature, how a review finding is handled included. When this
principle removes a rule from a fragment, principle III's "dropped" clause
does not keep it: the README records the removal and the owner's decision.

Checked by a reviewer, who quotes each added or changed fragment sentence
that states the test cycle or which code deserves a test without making it the
project's, or a default for when the project states none.

### V. No Model in a Check, and Every Check Seen Red

A check — one under `tests/`, or a command the extension ships for a
project's checks — MUST NOT call a model. Anything that runs with no model
MUST ship in the extension, never inside a prose fragment, and MUST have a
`tests/*-test.sh` that drives it against fixtures. That test MUST have been
seen to fail with the behaviour broken by hand before it is trusted.

Checked by `tests/check.sh`, which runs every `tests/*-test.sh` it finds, so
a new one cannot be left out, and by a reviewer, who finds each red run named
in the pull request.

## Governance

`main` changes only through pull requests merged on green CI. The owner
reviews each pull request against these principles before it merges; that
includes a change made outside the Spec Kit commands, which no command checks.

Amending this file follows `/speckit-constitution`. Versions follow semantic
versioning: MAJOR when a principle is removed or redefined, MINOR when one is
added or materially expanded, PATCH for wording that keeps the meaning.

**Version**: 2.0.0 | **Ratified**: 2026-12-01 | **Last Amended**: 2026-12-01
