# Contracts Checklist: A checkable cadence, and tighter practices inside it

**Purpose**: Requirement quality of the contract the three commands and the `tasks.md` layout expose to an installing project's checks, for the reviewer before `/speckit-tasks`
**Created**: 2026-12-01
**Feature**: [spec.md](../spec.md)

**Ownership**: `[x]` means the reviewer judged the requirement well written. It does not mean anything is built.

## Requirement Completeness

- [ ] CHK001 - Is every rule FR-002 lists given a named rule and a violation definition in the layout contract? [Completeness, Spec §FR-002, contracts/tasks-layout.md]
- [ ] CHK002 - Are the allowed values of a Review findings row's severity, origin and ending, and their allowed combinations, stated somewhere the contract can point to without restating them? [Completeness, Spec §US1-AS5]
- [ ] CHK003 - Is the form of a not-tested record specified, including what makes its reason valid? [Completeness, Spec §FR-009]
- [ ] CHK004 - Is the output format of each command specified precisely enough for a project's check to parse it? [Completeness, contracts/commands.md]
- [ ] CHK005 - Are the steps to move a project from 1.2.0 specified, including removal of the old preset? [Completeness, Spec §SC-006, research R7]
- [ ] CHK006 - Is it specified how a deliverable-on-its-own story is marked in `tasks.md`? [Completeness, Spec §FR-016]
- [ ] CHK007 - Is the form of an amendment in `spec.md` specified, with its approved, rejected and wording-only states? [Completeness, Spec §FR-014, data-model.md]

## Requirement Clarity

- [ ] CHK008 - Is "a story laid out as pairs" defined by something a command can read? [Clarity, Spec §FR-002]
- [ ] CHK009 - Is "immediately followed" defined with respect to blank lines, prose lines and sub-bullets between two tasks? [Clarity, Spec §US1-AS2]
- [ ] CHK010 - Is the path of a test task defined unambiguously when the description itself contains " in "? [Clarity, contracts/tasks-layout.md]
- [ ] CHK011 - Is "introduced" defined for a test file that exists before the range begins? [Clarity, Spec §FR-006]
- [ ] CHK012 - Is where an id is defined in `spec.md` specified so that a mention of the id elsewhere in the spec is not read as a definition? [Clarity, research R5]
- [ ] CHK013 - Is "a wiring-only story" defined so that two people classify the same story the same way? [Clarity, Spec §FR-008]
- [ ] CHK014 - Is the feature's range defined for a repository whose default branch is not `main`, or that has no remote? [Clarity, research R6]

## Requirement Consistency

- [ ] CHK015 - Do the exit statuses in the commands contract agree with FR-001 and US1-AS9 for all three commands? [Consistency, Spec §FR-001]
- [ ] CHK016 - Is EC-008 (a test task naming no file) consistent between the spec, which gives it to the cadence command, and the commands that depend on that path? [Consistency, Spec §EC-008]
- [ ] CHK017 - Does the spec's rule that the listing command reports rather than fails agree with the commands contract and research R6? [Consistency, Spec §US2-AS4]
- [ ] CHK018 - Are the id forms identical in the spec's clarifications, FR-007, the layout contract and research R5? [Consistency]
- [ ] CHK019 - Does the close rule in the layout contract agree with FR-002 on which phases need a close task, convergence phases included? [Consistency, Spec §EC-005]
- [ ] CHK020 - Is the US3-AS3 rule (a wiring story's test names its first acceptance scenario) consistent with coverage asking a test or a not-tested record for every id? [Consistency, Spec §US3-AS3, §FR-010]

## Acceptance Criteria Quality

- [ ] CHK021 - Can SC-002 ("each rule a file's shape can show") be checked against a list written down in advance? [Measurability, Spec §SC-002]
- [ ] CHK022 - Can SC-005 and FR-012 ("no sentence gives one judgement to both") be verified objectively? [Measurability, Spec §SC-005]
- [ ] CHK023 - Is SC-004's "a feature of fifty tasks" tied to a fixture and a machine so the second is measurable? [Measurability, Spec §SC-004]

## Scenario and Edge Case Coverage

- [ ] CHK024 - Are requirements defined for a `tasks.md` that declares a layout version newer than the command knows? [Coverage, Spec §FR-003]
- [ ] CHK025 - Are requirements defined for a story phase with tasks but no test task and no not-tested record? [Coverage, Gap]
- [ ] CHK026 - Are requirements defined for one test task covering several ids, and one test file named by several test tasks? [Coverage, contracts/tasks-layout.md]
- [ ] CHK027 - Are requirements defined for a duplicated id definition in `spec.md`? [Edge Case, Spec §FR-007]
- [ ] CHK028 - Are requirements defined for a commit that does not start with a task id, or a merge commit, inside a range? [Edge Case, Spec §FR-004]
- [ ] CHK029 - Are requirements defined for the commands run outside a git repository or on a shallow clone, as CI often checks out? [Edge Case, Gap]
- [ ] CHK030 - Are requirements defined for the preset installed without the extension, where a fragment names a script that is absent? [Exception Flow, Gap]
- [ ] CHK031 - Is the behaviour specified for CRLF line endings and a file with no final newline? [Edge Case, Gap]

## Dependencies and Assumptions

- [ ] CHK032 - Is the assumption that a project runs the commands from its own checks stated with what the preset does and does not do to make that happen? [Assumption, Spec §Assumptions]
- [ ] CHK033 - Are the tools each command needs on a project's CI runner stated? [Dependency, plan.md Technical Context]
- [ ] CHK034 - Is the layout version's compatibility policy stated: what changes it, and what a command does with an older known version? [Gap, Spec §FR-003]

## Notes

- `/speckit-implement` reads this file's checkbox state and does not change it.
