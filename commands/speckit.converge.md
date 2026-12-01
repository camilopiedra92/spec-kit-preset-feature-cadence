## Feature cadence

The feature-cadence preset adds this section. It overrides anything above
that it contradicts; where the project's constitution says otherwise, the
constitution wins.

It runs once per feature, at the feature's close, in a fresh context started
by `/speckit-implement`. Its handoff goes back to that close, which sorts what
was appended, builds what closes a gap, and moves on to the whole-diff review.
Do not recommend a follow-up converge run: there is none.
