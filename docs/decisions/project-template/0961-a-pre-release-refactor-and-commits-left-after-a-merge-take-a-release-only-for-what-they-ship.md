# 0961. A pre-release refactor, and commits left after a merge, take a release only for what they ship

- **Status:** Accepted
- **Date:** 2026-12-28
- **Amends:** 0032

## Context

[ADR-0032](0032-a-plan-is-released-only-when-it-changes-what-a-release-ships.md) gives a plan a `Release:` line when it
changes something a release ships, the product's code first. Two cases need more than that rule:

- In a pre-release project, whose changelog is a catalog of what the product does
  ([ADR-0015](0015-a-pre-release-project-describes-the-product-as-it-is.md)), an internal refactor changes the product's
  code and no entry of the catalog. The plan format gives such a plan no `Release:` line, while the record and the
  project's instructions name the general rule alone, so a planner who checks the line against them finds it due.
- A plan's pull request can merge before the plan's last commit is pushed, such as a line-wrap fix from its review. The
  commits left land through a second pull request, and nothing says whether that one releases. The version the first
  one released is the plan's own, so it is no version another plan took.

## Decision

1. **A pre-release refactor waits.** In a pre-release project, a plan that adds, reshapes or removes no catalog entry
   and changes no behavior a caller can observe takes no `Release:` line, even when it changes the product's code: the
   next release ships its code. A change to a file a package or download carries, such as the readme nuget.org shows, is
   one its readers can observe, so such a plan takes the line.
2. **Commits left after a merge are judged on their own.** When a plan's pull request merged without the plan's last
   commits, `/ship-plan` lands them through a second pull request from the same branch. Its `Release:` line follows
   decision 1 of ADR-0032 for those commits alone: none when they change nothing a release ships, else the next free
   version, one patch above the newest.
3. **A plan's own release is none to move past.** `.template/Get-PlanState.ps1` counts the version the plan's own merged
   pull request releases as no other plan's, so `renumber` never names a version past it.

## Options considered

- Give every pre-release change to the product's code a release. Rejected: it publishes a package whose readme, catalog
  and behavior are the ones before it.
- Move the commits left to a new plan. Rejected: they are reviewed work of a plan that is there, and a second plan costs
  a review of its own for a line-wrap fix.
- Give the commits left the version after the plan's own, whatever they change. Rejected: a commit that changes a
  document would publish an identical package.
- Judge both by what a reader or a caller receives (chosen).

## Consequences

- A plan can have two merged pull requests, and the second one's description names the first.
- The next release's notes don't name a pre-release refactor it ships, as its catalog has no entry for it.

## References

- [ADR-0015](0015-a-pre-release-project-describes-the-product-as-it-is.md): a pre-release project describes the
  product as it is.
- [ADR-0032](0032-a-plan-is-released-only-when-it-changes-what-a-release-ships.md): a plan is released only when it
  changes what a release ships.
- [NCodeGroup/project-template#1937](https://github.com/NCodeGroup/project-template/issues/1937),
  [NCodeGroup/project-template#1952](https://github.com/NCodeGroup/project-template/issues/1952)
