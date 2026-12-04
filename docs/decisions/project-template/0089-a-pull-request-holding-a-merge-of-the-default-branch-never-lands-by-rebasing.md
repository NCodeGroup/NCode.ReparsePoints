# 0089. A pull request holding a merge of the default branch never lands by rebasing

- **Status:** Accepted
- **Date:** 2026-12-03
- **Amends:** 0065

## Context

A renumber step or a merge step merges the default branch into a plan's branch, so its pull request holds a merge
commit. A rebase replays the pull request's commits onto the default branch one by one and drops that merge, so the
commits that land are not the ones reviewed. A merge commit keeps the merge, and a squash lands exactly the reviewed
tree as one commit, which Stop the Line confirms from `<commit>^1` as it does a merge commit
([ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md)).

[ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md) decision 3 takes the first
method the repository's settings and the branch's rules allow: a merge commit, else a rebase, else a squash. A rule
that allows only a merge commit after a merge step leaves no method in a repository that requires linear history and
whose merge queue squashes, so a clean, approved pull request stays a draft for a person to merge
([NCodeGroup/identity#1023](https://github.com/NCodeGroup/identity/pull/1023)).

## Decision

1. A pull request whose branch holds a merge of the default branch, as a renumber step or a merge step makes, never
   lands by rebasing. It lands with a merge commit, else a squash.
2. This amends ADR-0065 decision 3: when a commit of the pull request is a merge, whichever command or session made it,
   the landing command rules out `rebase` alone and takes `merge`, else `squash`, among the methods the settings and
   rules allow. When neither is allowed, it lands nothing and posts its notice.
3. `/ship-plan` and `/run-issues` say such a pull request merges with a merge commit or a squash, never by rebasing.

[ADR-0013](0013-pull-requests-merge-with-a-merge-commit-or-by-rebasing.md) holds: a project that keeps it allows no
squash, so its pull request lands with a merge commit. Only a project that supersedes ADR-0013 to squash-merge, such
as through a merge queue that squashes, takes the squash.

## Options considered

- Allow only a merge commit after a merge step. Rejected: a repository that allows no merge commit lands nothing, and
  a person merges a pull request the gate has already passed.
- Rule out a rebase alone (chosen): it is the only method that drops the merge, and a squash keeps the reviewed tree.
- Rebase the branch onto the default branch instead of merging it in. Rejected: it rewrites commits already reviewed
  and pushed, which takes a force-push that ADR-0065 decision 5 forbids.

## Consequences

- A repository that requires linear history and squash-merges, through its settings or its merge queue, lands such a
  pull request without a person.
- There the plan's step commits, the merge among them, stay on the pull request, as ADR-0013 says of every squash
  merge.

## References

- [ADR-0013](0013-pull-requests-merge-with-a-merge-commit-or-by-rebasing.md): pull requests merge with a merge commit
  or by rebasing.
- [ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md): under `merge: auto`, an
  agent lands a clean pull request through auto-merge.
- [ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md): a failed run on a merge commit stops the line.
- [#778](https://github.com/NCodeGroup/project-template/issues/778),
  [NCodeGroup/identity#1023](https://github.com/NCodeGroup/identity/pull/1023)
