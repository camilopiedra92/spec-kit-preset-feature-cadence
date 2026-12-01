## Feature cadence

The feature-cadence preset adds this section. It overrides anything above
that it contradicts; where the project's constitution says otherwise, the
constitution wins.

- **Tests first.** This replaces "Tests are OPTIONAL" above. A story with
  logic of its own — a branch, a computation, a parse, a state change — gets
  test tasks written from its acceptance scenarios, placed before its
  implementation tasks. A story that is only wiring gets none, and neither do
  getters, wrappers or one-line delegations.
- **A close task per story.** Each story's phase ends with a close task,
  marked `with review` when later stories build on it — the foundational
  phase, or a story that defines an interface, a schema or a contract another
  story consumes — and `without review` otherwise. For example:
  `- [ ] T020 [US2] Close US2 without review`.
- **A close task for the feature.** The last task in the file, after the
  final phase, is `Close the feature`.

What a close runs belongs to `/speckit-implement`: the tasks name the close
and do not restate its steps.
