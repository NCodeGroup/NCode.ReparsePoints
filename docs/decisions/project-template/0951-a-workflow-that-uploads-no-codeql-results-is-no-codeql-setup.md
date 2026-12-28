# 0951. A workflow that uploads no CodeQL results is no CodeQL setup

- **Status:** Accepted
- **Date:** 2026-12-27
- **Amends:** 0044 and 0047

## Context

[ADR-0044](0044-a-fork-pull-request-merges-without-a-bypass.md) decision 2 counts a workflow as CodeQL's setup when it
runs on `pull_request` and uses `github/codeql-action/analyze@`, because its results then meet the code-scanning rule on
every pull request. An analyze step can run without uploading its results, as a workflow that reads the SARIF file
itself does ([ADR-0077](0077-the-templates-ci-runs-codeql-on-the-workflows-it-renders.md)). Counting such a workflow
turns CodeQL's default setup off, and the rule then waits for results nothing uploads.

The action's `upload` input decides it (`analyze/action.yml` and `getUploadValue` in `src/actions-util.ts` of
github/codeql-action v4.39.7, read 2026-12-27): `always`, the default, and `true` upload the results; `failure-only` and
`false` upload only debugging information, and only when the run fails; `never` uploads nothing; and any other text
counts as `always`, with a warning.

## Decision

1. **A workflow counts only when an analyze step uploads its results.** This replaces the first sentence of ADR-0044
   decision 2: "`tools/Set-RepositoryBaseline.ps1` counts a workflow as CodeQL's setup when its top-level `on:` names
   `pull_request` and at least one step on lines that aren't comments uses `github/codeql-action/analyze@` and uploads
   its results: its `with:` sets no `upload`, or sets it to something other than `never`, `false` or `failure-only`."
2. **An expression counts as an upload.** The value of `upload: ${{ ... }}` is known only when the workflow runs, so
   such a step counts, as a step without the input does.
3. **ADR-0047 decision 3 follows.** Its rules for a repository's own workflow are the ones of decision 1: a repository
   whose own workflow uploads no results gets `codeql.yml` beside it.

`tools/Set-RepositoryBaseline.ps1`, `tools/Get-AdoptionChecklist.ps1`, `tools/adopt/Adoption.psm1` and
`.template/Update-Project.ps1` hold the same `Test-CodeQLUpload`, since each runs on its own.

## Options considered

- Count only `never` and `false` as no upload. Rejected: the action reads `false` as `failure-only`, so the two give the
  same result and the rule waits for both.
- Count every analyze step and have the baseline ask GitHub whether an analysis arrived. Rejected: ADR-0044 reads the
  workflow's text alone, because a new project's first baseline run comes before any analysis exists.
- Leave a value the text can't tell, such as an expression, out. Rejected: the repository would lose its setup, and with
  it a fork's analysis, for an input that usually uploads.
- Read the step's `upload` input (chosen).

## Consequences

- A repository that only checks CodeQL's results in CI keeps CodeQL's default setup, which meets the rule.
- The step is found by its indentation, not by a YAML parser, so a step written on one line in braces isn't read, as
  before.

## References

- [ADR-0044](0044-a-fork-pull-request-merges-without-a-bypass.md): a fork's pull request merges without a bypass.
- [ADR-0047](0047-codeql-yml-runs-like-ci-yml-and-steps-aside-for-a-repositorys-own-codeql-workflow.md): `codeql.yml`
  runs like `ci.yml` and steps aside for a repository's own CodeQL workflow.
- github/codeql-action v4.39.7:
  [`analyze/action.yml`](https://github.com/github/codeql-action/blob/536ab0cf61cdc964bbc218ac93b5274e7c297b2c/analyze/action.yml)
  and
  [`src/actions-util.ts`](https://github.com/github/codeql-action/blob/536ab0cf61cdc964bbc218ac93b5274e7c297b2c/src/actions-util.ts).
- [NCodeGroup/project-template#1870](https://github.com/NCodeGroup/project-template/issues/1870)
