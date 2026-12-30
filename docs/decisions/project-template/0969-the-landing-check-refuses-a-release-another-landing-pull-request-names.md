# 0969. The landing check refuses a release another landing pull request names

- **Status:** Accepted
- **Date:** 2026-12-30
- **Amends:** 0945

## Context

When two pull requests that name one version on their `Release:` lines both land, the release workflow tags it for the
first merge and fails for the second. The check of
[ADR-0945](0945-the-landing-check-compares-a-pull-requests-release-line-with-its-heads-version.md) reads one pull request
alone, and GitHub reports no auto-merge on a pull request in the merge queue, so a run can miss the first one.

## Decision

1. `.template/Test-MergeGate.ps1 -Landing -PullRequest <number>` has one more part when the description's `Release:`
   line is `major.minor.patch` alone: no other landing pull request with the same release, whether or not the head has a
   `version.json`.
2. The part is missing while another open pull request into the default branch names that version and has auto-merge on
   or is in the merge queue, as the newer of its `added_to_merge_queue` and `removed_from_merge_queue` events says. A
   read that fails leaves it not readable, and the check refuses.
3. The refused pull request waits until the other one merges, and its plan's version then moves.

## Options considered

- Only correct the landing stage's text. Rejected: a run that misreads it still lands the second one.
- Refuse while any open pull request names the version. Rejected: two drafts would hold each other back.
- Refuse while another one that names it is landing (chosen).

## Consequences

- Two runs that turn auto-merge on in the same moment can still both pass.

## References

- [NCodeGroup/project-template#2016](https://github.com/NCodeGroup/project-template/issues/2016)
