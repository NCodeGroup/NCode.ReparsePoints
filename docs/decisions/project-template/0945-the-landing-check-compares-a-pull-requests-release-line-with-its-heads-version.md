# 0945. The landing check compares a pull request's release line with its head's version

- **Status:** Accepted (amended by 0969)
- **Date:** 2026-12-26
- **Amends:** 0064 and 0091

## Context

The release workflow tags the commit a pull request merged as with the version the `Release:` line of its description
names ([ADR-0081](0081-changelog-entries-are-a-file-per-plan-and-the-merge-settles-the-version.md)), and
`.template/Publish-Release.ps1` tags nothing when the root `version.json` at that commit holds another version. A fix
made for a review can change the version a branch releases, such as from a minor to a patch, after the description was
written. The pull request is clean all the same, so a run lands it under `merge: auto`
([ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md)), and only the release
fails, once the merge can't be taken back.

## Decision

1. `/address-feedback`, and so each pass of `/run-feedback`, brings the description's `Release:` line in step with the
   version its fixes gave the branch, right after its push. It adds no line to a description that has none.
2. `.template/Test-MergeGate.ps1 -Landing -PullRequest <number>` has one more part, the pull request's `Release:` line.
   It is present when the line names the version `version.json` holds at the pull request's head, and missing when it
   names another, so nothing lands until the two agree. A line with a prerelease label such as `-alpha` is missing too,
   since `.template/Publish-Release.ps1` refuses it, and so is a line that starts with a version but isn't
   `major.minor.patch` alone, such as `1.2` or `1.2.3 (patch)`, since that script reads it as no line.
3. The part is not required when the description has no `Release:` line that starts with a version, the Landing section
   says `release: none`, or the line is `major.minor.patch` alone and the head has no `version.json`. A line with a
   label, or one that starts with a version but isn't `major.minor.patch` alone, is missing without that file too. A
   read that fails leaves it not readable, and the check refuses as for any other part.
4. This adds a part to ADR-0064 decision 2's check before a landing. It changes ADR-0091's last word on the reads: the
   check reads the pull request whenever `-PullRequest` is given, and its reviews only when the approver's secret can't
   be read.

## Options considered

- Only update the description after a fix. Rejected: a line a person or an older command left stale still lands.
- Only refuse the landing. Rejected: the run that changed the version can correct the line itself.
- Compare in `Get-PlanState.ps1`. Rejected: it reads the plan and the branch, and the description of a pull request
  whose plan is gone is what the release workflow reads.
- Compare with the changelog too. Rejected: a project that keeps its entries in files has no release heading there.
- Update the line after the push and refuse the landing while the two differ (chosen).

## Consequences

- A stale `Release:` line shows before the merge, as a missing part, instead of as a failed release after it.
- A project without `version.json` gets the first half, and from the check only the refusals of a line with a label and
  of one that starts with a version but isn't `major.minor.patch` alone.
- The scheduled `merge-gate.yml` check, which has no pull request, doesn't have the part.

## References

- [ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md): the merge
  gate keeps defects off the default branch, and is held to that all the time.
- [ADR-0091](0091-the-landing-check-counts-the-approvers-approval-of-the-head-where-its-secret-cant-be-read.md): the
  landing check counts the approver's approval of the head where its secret can't be read.
- [#1810](https://github.com/NCodeGroup/project-template/issues/1810)
