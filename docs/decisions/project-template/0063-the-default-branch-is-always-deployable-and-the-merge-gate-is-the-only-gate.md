# 0063. The default branch is always deployable, and the merge gate is the only gate

- **Status:** Accepted (amended by 0952)
- **Date:** 2026-11-29

## Context

[ADR-0016](0016-releases-are-tagged-and-published-when-their-pull-request-merges.md) tags and publishes a release when
its pull request merges. A library's publishing waits in a protected environment for a person to approve each
publication. The real review then sits after the point where it can stop a change, and the default branch can hold work
that isn't ready to deploy while a release waits. A sole maintainer approves the same change twice, at the merge and at
the publication.

## Decision

1. Everything that lands on the default branch is validated before it lands and meets the requirements to deploy.
2. A merge is released and published by its workflows with no approval after it, for packages and infrastructure alike:
   the release workflow tags and publishes the release, and a package's or a deployment's workflow pushes it. No job,
   environment or step after the merge waits for a person. An environment that guards a publishing credential limits
   what it accepts, such as release tags only, and has no required reviewers.
3. The merge gate, which [ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md)
   defines, is the only gate. It is the one place a change can be stopped.
4. Work that isn't ready to deploy stays on its branch until it is.
5. This holds whatever the Landing section's `merge` key says
   ([ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md)). Under `merge: person`
   the person's merge is the decision to release.

## Options considered

- An approval before each publication, through an environment's required reviewers. Rejected: a gate after the merge
  lets the default branch hold undeployable work and puts the real review past the point where it can stop a change.
- Release trains, or a release branch that a person promotes. Rejected: a second gate after the first, against
  [ADR-0004](0004-trunk-based-development-on-the-default-branch.md)'s one trunk.
- No gate after the merge, with the merge gate as the only one (chosen).

## Consequences

- A .NET library's `nuget` environment takes only release tags and has no required reviewers, as the library publishing
  record says.
- Every merge that changes what a release ships is published, so the merge gate is held to that standard
  ([ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md)).
- A failed run after a merge stops the line
  ([ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md)).
- A defect that reaches the default branch reaches users, so it is fixed forward or reverted through the same gate.

## References

- [ADR-0004](0004-trunk-based-development-on-the-default-branch.md): trunk-based development on the default branch.
- [ADR-0016](0016-releases-are-tagged-and-published-when-their-pull-request-merges.md): a merged pull request is tagged
  and published by its own workflow.
- [ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md): the merge
  gate.
- [ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md): landing under
  `merge: auto`.
- [ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md): a failed run on a merge commit.
- [#654](https://github.com/NCodeGroup/project-template/issues/654)
