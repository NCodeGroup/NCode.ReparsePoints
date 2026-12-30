# 0963. A release a later release contains is done

- **Status:** Accepted
- **Date:** 2026-12-28
- **Amends:** 0016 and 0081

## Context

[ADR-0081](0081-changelog-entries-are-a-file-per-plan-and-the-merge-settles-the-version.md) decision 2 tags each merge
with its own version, or with the next free one. When the release run of a merge was cancelled and a later merge was
released, the later release's notes already hold the older plan's entry files, since the previous tag lacks them. The
state script still said that the older plan's tag was absent, and `Publish-Release.ps1` offered a version above the
later release for the older commit: a release newer in number, older in code, with notes that name nothing new.

## Decision

1. **A later tag that holds the merge is its release.** When no version tag names a plan's merge commit and the commit
   of a version tag on `origin` contains it, the plan's release is the lowest of those versions. This amends ADR-0081
   decision 2 and [ADR-0016](0016-releases-are-tagged-and-published-when-their-pull-request-merges.md) decision 3: no
   merge that a released commit contains gets a tag of its own.
2. **The state script says so.** `.template/Get-PlanState.ps1` prints that version as `release`, `tag: present`, and
   whether its GitHub release is there as `published`.
3. **The script tags nothing.** `.template/Publish-Release.ps1`, given such a merge with `-Commit`, or finding it with
   `-Find`, tags nothing. Under `tag+release`, with `-Commit`, it publishes the containing version's GitHub release when
   that is missing.
4. **No one re-runs its run.** Stop the Line re-runs no cancelled or failed release run of a merge whose release is done
   this way.
5. **A read that fails answers nothing.** When Git can't tell whether a tag's commit contains the merge, the state is
   `unknown` and the script stops without tagging.

## Options considered

- Tag the older merge with a patch version between the two. Rejected: ADR-0016 tags only above every version tag, and a
  number between two published ones reads as a release that was always there.
- Keep the next free version. Rejected: users who take the highest version would get older code.
- Count the later release (chosen).

## Consequences

- The version of the plan's own `Release:` line may never exist. The pull request's description still names it.
- A shallow clone fetches the history it lacks before the script tags a commit that is no longer the default branch's
  newest.

## References

- [ADR-0016](0016-releases-are-tagged-and-published-when-their-pull-request-merges.md): releases are tagged and
  published when their pull request merges.
- [ADR-0081](0081-changelog-entries-are-a-file-per-plan-and-the-merge-settles-the-version.md): a plan's changelog
  entries are a file of its own, and its merge settles its version.
- [NCodeGroup/project-template#1965](https://github.com/NCodeGroup/project-template/issues/1965)
