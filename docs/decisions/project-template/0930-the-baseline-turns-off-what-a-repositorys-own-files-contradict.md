# 0930. The baseline turns off what a repository's own files contradict

- **Status:** Accepted
- **Date:** 2026-12-23
- **Amends:** 0028, 0052 and 0903

## Context

`tools/Set-RepositoryBaseline.ps1` found three states it left to a person, each with the exact `gh api` command, since it
loosened no setting: immutable releases on where the repository's releases need them off, its own `collaborators_only`
interaction limit where its policy welcomes issues, and CodeQL's default setup on the default query suite beside a
code-scanning rule. Until someone ran the command, a release failed on its upload, or the issues and comments the
policy welcomes were refused.

In the first two, the repository says in its own files that the setting is wrong for it: its `mutable_releases` or
`contributions` answer, or a workflow. The third contradicts nothing.

## Decision

1. **Immutable releases are turned off where they can't work:** where they are on and the repository answers
   `mutable_releases: true`, or a workflow of its default branch uploads files to a published release. That is a
   `gh release upload` to a release the workflow didn't leave a draft, or an upload action or the API in a workflow a
   `release` event starts.
2. **They stay on, with a notice, where they may work:** a workflow that only runs on a `release` event, which ADR-0028
   lets an owner keep beside them, or whose upload may go to a draft.
3. **A long interaction limit is lifted:** an `open` or `curated` repository's own `collaborators_only` limit that ends
   more than 31 days away. The baseline sets six months and GitHub's other choices end within a month, so a shorter one
   may be a maintainer's answer to a spam wave. It, and one whose answer gives no end, keep the notice.
4. **The query suite stays a notice.** The extended suite can raise new alerts that the rule then blocks on, as ADR-0068
   decision 7 says, so a person decides when.
5. **Each is reported** as set, would be set under `-WhatIf`, or not available with the reason, such as an organization
   that enforces immutable releases. An answers file, a workflow or a limit the run can't read changes nothing.
6. **This amends three records.** In ADR-0028, "the script never turns them off" becomes "the script turns them off only
   where the repository answers `mutable_releases: true` or a workflow uploads files to a published release". In
   ADR-0903 decision 4, the sentence on releases that are immutable already becomes "Where they are on already, the run
   turns them off." ADR-0052 decision 5 gains: "Where the policy is `open` or `curated`, from the repository's answer or
   property, the baseline lifts the repository's own `collaborators_only` limit when it ends more than 31 days away."

## Options considered

- Keep printing the commands. Rejected: releases keep failing and welcome issues stay blocked until a person acts.
- Run all three commands in every case found. Rejected: it can block merges that work today and undo an owner's choice.
- Add an answer that opts in to the extended query suite. Rejected for now: a new question for one command.
- Run the two that the repository's own files contradict (chosen).

## Consequences

- Turning immutable releases off means that later releases get no attestation of their own from GitHub. It happens only
  where they can't work, and `gh api -X PUT repos/<owner>/<name>/immutable-releases` turns them back on.
- A maintainer who set a six-month limit on purpose changes the `contributions` answer instead, or the next run lifts it.
- The baseline still loosens no ruleset of an owner's.

## References

- `tools/Set-RepositoryBaseline.ps1` and `tests/Test-RepositoryBaseline.ps1` in the project template's repository
- [ADR-0028](0028-github-releases-are-immutable-and-their-tags-signed.md): GitHub releases are immutable and their tags signed
- [ADR-0052](0052-each-repository-states-its-contribution-policy-and-the-baseline-enforces-it.md): Each repository states
  its contribution policy, and the baseline enforces it
- [ADR-0903](0903-a-repositorys-answers-record-every-setting-the-baseline-takes-for-it.md): A repository's answers
  record every setting the baseline takes for it
- [NCodeGroup/project-template#1581](https://github.com/NCodeGroup/project-template/issues/1581)
