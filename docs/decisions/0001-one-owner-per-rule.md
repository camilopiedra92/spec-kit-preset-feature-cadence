# 0001 — One owner per rule: the cycle inside a case is the project's

- Status: accepted
- Date: 2026-12-01
- Decided by: the owner (feature 001), extended in feature 002

## Context

The preset's fragments are appended to Spec Kit's commands, and the projects
that install them carry their own rules (the author's global instructions,
or a project's constitution). Feature 001's first eval found the core arm
asking for approval and writing test tasks with no preset installed: the
global instructions restated the preset's method. A rule held in two places
shows an effect in neither (constitution III), and two copies drift
(specs/001-feature-cadence-preset/research.md, R12).

Feature 002 moved the test layout to Kent Beck's Canon TDD, one case at a time,
and asked again where the cycle inside a case belongs
(specs/002-review-and-tdd-cadence/research.md, R1).

## Options

1. **Each rule has one owner.** What applies to every change, inside a feature
   or not — tests from the cases before the code, the red for the predicted
   reason, stub and rerun, refactoring on green — is the project's own rules'.
   What applies only inside a Spec Kit feature — the approvals, the layout of
   `tasks.md`, the order implement follows, the closes, the reviews, how a
   finding ends — is the preset's.
2. **The preset restates the cycle too**, for projects without such rules.
3. **Everything in the preset.**

## Outcome

Option 1. Option 2 makes two copies that drift and that no eval can tell
apart. Option 3 loses the cycle for direct changes, which no Spec Kit command
sees.

## Consequences

- The implement fragment says tasks run in `tasks.md`'s order and that the
  cycle within a case is the project's own rules'; it restates none of it.
- A project without such rules gets the layout and the order, not the cycle;
  its constitution or agent context file is where it states one.
- Reopen when an eval shows the layout alone, without the project's cycle,
  fails to produce a test seen red before each case's code.
