# Data model: A checkable cadence

No stored data: the entities are lines of two Markdown files and commits.
Their grammar is `contracts/tasks-layout.md`; this file gives the relations.

| Entity | Lives in | Identity | Relations |
|---|---|---|---|
| Id | `spec.md`, where it opens a list item in bold | `US<n>-AS<m>`, `EC-<nnn>`, `FR-<nnn>`; unique in the spec | covered by one or more test tasks, or by one not-tested record |
| Layout declaration | header of `tasks.md` | `feature-cadence <version>` | decides whether `check-tasks.sh` checks the file |
| Test task | a story phase of `tasks.md` | `T<nnn>` | names one or more ids and one test path; followed by its implementation task |
| Implementation task | directly after its test task | `T<nnn>` | names its test task and one path |
| Pair | — | its test task's id | one test task and one implementation task |
| Not-tested record | `## Not tested` of `tasks.md` | the id | names one id and a reason |
| Amendment | `## Amendments` of `spec.md`, a dated third-level heading | the date and a title | states what was observed, what changes, `Approved` or `Rejected` by the owner, or `Wording only` |
| Commit | git | sha | its message starts with one task's id |
| Range | git | `<base>..<head>` | a story's: previous close commit to its close commit; the feature's: merge base with the default branch to `HEAD` |

States: a task is unchecked or checked; an amendment is proposed, then
approved, rejected or wording-only. Building resumes only from approved or
wording-only.
