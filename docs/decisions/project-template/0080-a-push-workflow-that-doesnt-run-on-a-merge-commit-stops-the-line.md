# 0080. A push workflow that doesn't run on a merge commit stops the line

- **Status:** Accepted
- **Date:** 2026-12-02
- **Amends:** 0067

## Context

[ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md) stops the line while an Actions run on the default
branch's newest commit has failed. A run that never starts can't fail. On 2026-12-02, the merges of
[#730](https://github.com/NCodeGroup/project-template/pull/730) and
[#735](https://github.com/NCodeGroup/project-template/pull/735) into this repository's `main` started neither
`test-template.yml`, which runs on every push to `main`, nor `release.yml`, which runs on a push that changes
`CHANGELOG.md`, so nothing tested those merge commits, and nothing tagged or published v0.161.1 and v0.161.2 until a
person did ([#737](https://github.com/NCodeGroup/project-template/issues/737)). Their run lists weren't empty: CodeQL's
default setup analyzed each commit, and GitHub lists each `issue_comment` run of `code-review.yml` on the default
branch's head, so both commits read as green. The likely cause was GitHub's [incident with Webhooks and
Actions](https://www.githubstatus.com/incidents/121bhnw0ptrb) that day: from 16:26 UTC, workflow runs were delayed or
failed to start, and GitHub reported that push events it didn't process during the incident can't be replayed. #730
merged at 16:06 UTC, at the incident's start, and #735 at 18:35 UTC, inside it. Both merged through auto-merge
([ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md)), but auto-merge isn't the
cause: [#736](https://github.com/NCodeGroup/project-template/pull/736), merged through auto-merge at 19:33 UTC, after
GitHub reported that Actions had recovered, started `release.yml`, and
[#729](https://github.com/NCodeGroup/project-template/pull/729), merged by hand at 14:35 UTC, before the incident,
started every push workflow. GitHub's report doesn't name these two pushes, so the incident is the cause the timeline
points to, not one GitHub confirmed; the decisions below hold whatever dropped them. GitHub can drop or delay those
events again.

## Decision

1. A workflow watches a commit on the default branch when its file is in `.github/workflows/` at that commit, GitHub
   lists the workflow as active, and its `push` trigger takes the commit: a push to the default branch passes its branch
   filters, and a file the push that brought it changed passes its path filters, as GitHub judges them by every commit
   the push brought: against the commit's first parent, or, after a rebase merge, against the commit before the first
   one the merge added. A workflow without a `paths` or `paths-ignore` filter watches every commit pushed to the default
   branch. A dynamic workflow, such as CodeQL's default setup or a Dependabot update job, whose runs
   [ADR-0069](0069-a-dependabot-update-job-doesnt-stop-the-line.md) leaves out of the run list, has no file there and
   watches no commit.
2. Each workflow that watches a commit has a run on it, whatever the run's event, such as a `workflow_dispatch` run a
   person started on the commit or an hourly `schedule` run. Until it has one, the commit's runs haven't completed. Two
   hours after the commit reached the default branch, at its committer date, which GitHub sets to the time it merges a
   pull request by any method, a watching workflow without a run is missing, and the branch is broken, as ADR-0067
   decision 1 says of a failed run, so an agent lands nothing more there and recommends no merge, as its decision 2
   says. A missing run never counts as passed.
3. A missing run is no fault of the merge, so no agent reverts the merge for it, and no agent starts the missing
   workflow itself: a `workflow_dispatch` run starts on the branch's newest commit, which can be a later one, and a
   workflow that tests or builds the commit runs on that commit, not on the one that lacks the run. The notice ADR-0067
   decision 5 gives names each missing workflow, and a person starts a run of it on the commit or lands a later commit,
   either of which lets the line run again.
4. A commit no workflow watches, such as one whose changes every path filter skips, and on which no run has started two
   hours after it reached the default branch, counts as passed: it can't fail a run.

## Options considered

- Count a commit with no runs as passed two hours after it reached the default branch. Rejected: a push event GitHub
  drops leaves the commit untested and unreleased, and the line runs on.
- Stop the line on any commit whose run list is still empty after a set time. Rejected: CodeQL's default setup and every
  `issue_comment` run fill the list of a commit whose push event was dropped, as they did for #730 and #735, and a
  commit that path filters skip would stop the line for nothing.
- Start a missing workflow with `workflow_dispatch`. Rejected: the run starts on the branch's newest commit, not on the
  commit that lacks it.
- Catch only the release, with a scheduled run of the release workflow that tags a release whose push never arrived.
  Rejected as the whole answer: it catches the release, not the tests and publications a dropped push skips;
  [#731](https://github.com/NCodeGroup/project-template/issues/731) added it, in v0.161.4, as a change of its own.
- Stop the line on each workflow that watches the commit, by the filters GitHub applies, and has no run on it two hours
  after the commit reached the default branch (chosen): it catches a dropped event even when other runs are listed, and
  expects nothing of a commit no workflow watches.

## Consequences

- A dropped push event stops every agent's landing in its repository until a person starts the missing run or lands a
  later commit, as a failed run does; a delay shorter than two hours only holds the merge recommendation until the run
  starts.
- The check reads each workflow file at the commit, with its branch and path filters, as GitHub reads them. A filter it
  misreads stops the line for nothing or misses a dropped event; the notice names the workflow, so a person sees which.
- After a rebase merge, the files that every commit the merge added changed are compared, as GitHub compares a push's.
  Telling a rebase merge from a squash merge takes a read of the pull request, and a read that fails leaves the branch
  counted as broken until a later check reads it.
- A workflow that is disabled, or whose file the commit doesn't have, is never expected to run.

## References

- [ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md): a failed run on a merge commit stops the line.
- [ADR-0069](0069-a-dependabot-update-job-doesnt-stop-the-line.md): a Dependabot update job doesn't stop the line.
- [ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md): under `merge: auto`, an
  agent lands a clean pull request through auto-merge.
- [#737](https://github.com/NCodeGroup/project-template/issues/737),
  [#731](https://github.com/NCodeGroup/project-template/issues/731) and GitHub's [incident with Webhooks and
  Actions](https://www.githubstatus.com/incidents/121bhnw0ptrb) of 2026-12-02
