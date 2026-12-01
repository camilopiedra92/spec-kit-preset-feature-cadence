# Data model: A checkable cadence

No stored data: the entities are lines of two Markdown files and commits.
Their grammar is `contracts/tasks-layout.md`; this file gives the relations.

| Entity | Lives in | Identity | Relations |
|---|---|---|---|
| Id | `spec.md`, where it opens a list item in bold | `US<n>-AS<m>`, `EC-<nnn>`, `FR-<nnn>`; unique in the spec | covered by one or more test tasks, or by one not-tested record |
| Layout declaration | header of `tasks.md` | `feature-cadence <version>` | decides whether `check-tasks.sh` checks the file |
| Test task | a phase of `tasks.md` | `T<nnn>` | names one or more ids and one test path; followed by its implementation task |
| Implementation task | directly after its test task | `T<nnn>` | names its test task and one path |
| Pair | — | its test task's id | one test task and one implementation task |
| Not-tested record | `## Not tested` of `tasks.md` | the id | names one id and a reason |
| Amendment | `## Amendments` of `spec.md`: a heading `### <YYYY-MM-DD>: <title>` | the date and the title | states what was observed and what changes, and ends in a line `**Status**: Proposed`, `Approved`, `Rejected` or `Wording only` |
| Commit | git | sha | its subject starts `T<nnn>: `, one task's id, or `F<n>: ` for a finding's fix; it holds that task's paths and the task's checkbox in `tasks.md` |
| Range | git | `<base>..<head>`, the base excluded | a story's: the last commit of the previous close task, or the feature's base, to the last commit of its close task; the feature's: `git merge-base HEAD <default branch>` to `HEAD` |

States: a task is unchecked or checked; an amendment is written as
`Proposed`, which is where the agent stops, then becomes `Approved` or
`Rejected` on the owner's word; one that changes no behaviour is written as
`Wording only`. Building of the case that met the problem resumes only from `Approved` or
`Wording only`; after `Rejected` that case goes to the owner's list
(spec EC-009) and the build goes on without it.
