## Feature cadence

The feature-cadence preset adds this section. It overrides anything above
that it contradicts; where the project's constitution says otherwise, the
constitution wins.

- **The test list, one case at a time.** This replaces "Tests are OPTIONAL"
  above. A story with logic of its own — a branch, a computation, a parse, a
  state change — is laid out as its test list: each of its acceptance
  scenarios becomes a test task, whose path is the test file, immediately
  followed by the implementation task that makes it pass, whose path is the
  code. Writing every test before any passes is what Kent Beck's Canon TDD
  names a mistake: the first to pass can reshape the interface the rest
  assumed. A story that is only wiring gets no test tasks, and neither do
  getters, wrappers or one-line delegations.
- **A close task per story.** Each story's phase ends with a close task,
  marked `with review` when later stories build on it — a story that defines
  an interface, a schema or a contract another story consumes — and
  `without review` otherwise. The Foundational phase ends with one too, and
  always `with review`: every story builds on it. For example:
  `- [ ] T020 [US2] Close US2 without review`, or, with no story label,
  `- [ ] T009 Close the foundational phase with review`.
- **A close task for the feature.** After the final phase, before the
  sections that follow the phases (dependencies, strategy, notes), comes
  `- [ ] T0nn Close the feature`, with no story label. The convergence phase
  that converge appends at the end of the file during that close belongs to
  it: `/speckit-implement` sorts it there.
- **The review findings.** Right after `Close the feature` comes an empty
  section where `/speckit-implement` records every review finding as it ends:

  ```markdown
  ## Review findings

  | # | Review | Finding | Severity | Origin | Ending | Evidence or reason |
  |---|---|---|---|---|---|---|
  ```

- A close task names no file: it is the one exception to the file path the
  checklist format above asks of every task.

What a close runs belongs to `/speckit-implement`: the tasks name the close
and do not restate its steps.
