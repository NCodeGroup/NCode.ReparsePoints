# 0084. A merge queue's CodeQL run analyzes nothing

- **Status:** Accepted
- **Date:** 2026-12-02
- **Amends:** 0044, 0047

## Context

[ADR-0044](0044-a-fork-pull-request-merges-without-a-bypass.md) runs `codeql.yml` in a merge queue too, and its
`Analyze` jobs upload their results to code scanning. A merge queue waits only for the checks the ruleset requires, and
`tools/Set-RepositoryBaseline.ps1` requires none of CodeQL's, since the code-scanning rule covers them. That rule
doesn't apply to a merge group (GitHub Docs, "Code scanning merge protection", read 2026-12-02), so the queue can merge
before its CodeQL run ends. The queue then deletes its `gh-readonly-queue/<default>/pr-<n>-<base>` ref, and the run's
upload fails with `ref 'refs/heads/gh-readonly-queue/main/pr-156-117f667…' not found in this repository`, though the
analysis passed ([NCodeGroup/Buffers#156](https://github.com/NCodeGroup/Buffers/pull/156), run 47013601332, attempts 1
and 2, read 2026-12-02).

The queue's merge commit is the commit the default branch gets, so the failed run is listed on that commit.
[ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md) counts it as a failed run on the default branch's
newest commit, and its one re-run fails the same way, since the ref is gone for good: the line stays stopped until
another commit lands, and `run-feedback` would revert a merge whose content is fine
([#764](https://github.com/NCodeGroup/project-template/issues/764)).

## Decision

1. `codeql.yml` keeps its `merge_group` trigger and skips its `CodeQL languages` job on it, with
   `if: github.event_name != 'merge_group'`, so the `Analyze` jobs, which need that job, are skipped too. A skipped job
   passes, so a ruleset of the owner's that requires one of CodeQL's checks in a merge queue still gets it.
2. The `push` run on the merge commit analyzes that commit and uploads its results for the default branch, as before.
3. [ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md) is unchanged: every failed run on the default
   branch's newest commit still stops the line.

## Options considered

- Skip only the upload on `merge_group`, with the analyze action's `upload: never`. Rejected: it analyzes the merge
  commit twice, and nothing reads the queue's results.
- Drop the `merge_group` trigger. Rejected: a ruleset of the owner's that requires a CodeQL check would hold every merge
  group until the queue's check timeout fails it.
- Have Stop the Line leave out a completed `merge_group` run on a commit whose `push` run of the same workflow passed.
  Rejected: it adds a rule to every command that reads the line, and a failed `merge_group` run of another workflow is
  a real failure.
- Skip the jobs on `merge_group` (chosen).

## Consequences

- A merge through the queue leaves no failed CodeQL run on its merge commit: the queue's run skips its jobs and passes.
- Each merge commit is analyzed once, by its `push` run.
- `codeql.yml` is the project's: an update lists the template's change to it, and the project takes it by hand.

## References

- [ADR-0044](0044-a-fork-pull-request-merges-without-a-bypass.md),
  [ADR-0047](0047-codeql-yml-runs-like-ci-yml-and-steps-aside-for-a-repositorys-own-codeql-workflow.md) and
  [ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md)
- [Code scanning merge protection](https://docs.github.com/en/code-security/concepts/code-scanning/merge-protection),
  read 2026-12-02
- [#764](https://github.com/NCodeGroup/project-template/issues/764)
