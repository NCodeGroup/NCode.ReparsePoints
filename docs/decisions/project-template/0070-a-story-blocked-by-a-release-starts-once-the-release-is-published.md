# 0070. A story blocked by a release starts once the release is published

- **Status:** Accepted (amended by 0072)
- **Date:** 2026-12-01
- **Amends:** 0049

## Context

[ADR-0049](0049-an-issue-that-waits-on-other-work-is-filed-blocked-by-that-works-issue.md) lets an issue blocked by
other work start once its blocker closes, or once the blocker's release is tagged when the issue names that version. In
an epic across repositories ([ADR-0057](0057-planning-is-private-and-execution-is-public.md)), a library's story often
blocks a story in another repository that uses its new version. The library's packages reach nuget.org only after
`publish.yml` runs on the release, and nuget.org lists them minutes later, so a dependent started at the close or at the
tag plans against a version its restore can't find. `/run-epic` runs such epics unattended
([#658](https://github.com/NCodeGroup/project-template/issues/658)) and needs a rule it can check.

## Decision

1. A blocker whose pull request's description has a `Release: <version>` line, as `/ship-plan` writes it, is done for
   the issues it blocks once that version is published: the tag exists, every Actions run on the tagged commit passed,
   and, where the repository publishes NuGet packages through `publish.yml`, nuget.org lists each package the release
   carries as an asset at that version. A blocker without that line is done once it is closed.
2. A publication that runs on the release, such as a project's own workflow that pushes an image, counts through its
   run: the template ships no workflow that pushes an image, and reading a registry's image tags needs a token.
3. The story the release unblocks takes that version as its plan's first step.

## Options considered

- Start the dependent at its blocker's close, or at its tag (rejected): its restore fails until the packages are
  published.
- Wait on the publication's run alone (rejected): nuget.org lists a package only once it has indexed it.
- Wait until the tag and its runs show the version, and nuget.org lists each package it carries (chosen). An image
  waits on its publishing run alone, as decision 2 says, until the template publishes images.

## Consequences

- A dependent starts minutes after its blocker's publication, never before, and a failed publication holds it until a
  re-run on the tag, or the next version, publishes.
- A session that checks the rule must reach nuget.org.

## References

- [ADR-0049](0049-an-issue-that-waits-on-other-work-is-filed-blocked-by-that-works-issue.md),
  [ADR-0057](0057-planning-is-private-and-execution-is-public.md) and
  [#658](https://github.com/NCodeGroup/project-template/issues/658)
