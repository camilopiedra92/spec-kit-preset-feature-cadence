# Quickstart: validating 2.0.0

## The repository's checks (US4, SC-005)

```bash
tests/check.sh
```

Expect `ok: composes on specify 1.4.6` and every `compose-test.sh` case `ok`.
Then, one at a time on a scratch commit, see each fail naming its cause:
delete a fragment's last line from its composed skill's source, add
frontmatter to a fragment, change a passage in `tests/anchors.tsv` to text
core does not hold.

## The size (SC-001)

```bash
wc -l commands/*.md   # total ≤ 120
```

## Reading the composed skills (US1–US3)

Install the release into a scratch project (`specify init --here
--integration claude`, then `specify preset add --from <archive>`) and read
the end of `.claude/skills/speckit-tasks/SKILL.md`,
`speckit-implement/SKILL.md` and `speckit-converge/SKILL.md` against
[contracts/fragments.md](contracts/fragments.md): each row's rule is there,
and nothing from 1.2.0's dropped procedures (FR-013).

## One real feature (US1–US3, SC-002, SC-003)

In a project that installs 2.0.0, run one feature with at least two stories
with logic. Check:

- `tasks.md`: one task per slice with case ids, no `[P]` inside a story,
  close tasks; fewer than half the tasks 1.2.0 would lay out (two per case).
- Each story's close: one review of its diff, at most two re-checks of
  fixes' diffs.
- The feature's close: one converge, one whole-branch review, a final report
  with the owner's list.

What this run shows is recorded in the README's Verified section, with its
date, as observed.
