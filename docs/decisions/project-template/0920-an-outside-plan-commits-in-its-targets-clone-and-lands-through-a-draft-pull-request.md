# 0920. An outside plan commits in its target's clone and lands through a draft pull request

- **Status:** Accepted (amended by 0925)
- **Date:** 2026-12-18
- **Amends:** 0057, 0093

## Context

A plan lives in a worktree of the project's own repository: its steps commit there, its review records the commit it
read, `/ship-plan` pushes its branch and opens its pull request, and `.template/Get-PlanState.ps1` reads its state.
Some work changes no file there. Every file it changes lies in one other repository, such as a public repository of
another owner whose defect the project meets, or a fork of one, which the session reaches as a clone beside the main
checkout, as the plan format finds a sibling repository, at times through anonymous Git reads alone: no issue API and
no push ([#931](https://github.com/NCodeGroup/project-template/issues/931)).

Such a plan met a stop at every stage. `/plan-issue` stops when the read of the issue's type fails, though the issue's
public page showed all the plan needed. `/orchestrate-plan` stages a step's listed files with `git add` in the plan's
worktree, and `workflow/Invoke-PlanSteps.ps1` runs `git add -A` there, so neither commits a step whose files lie in the
clone. `/review-plan-diff` records `Reviewed:` with the plan's `HEAD`, whose only commit beyond the default branch is
the empty `Plan:` one. `/ship-plan` pushes the plan's branch, which holds nothing to land, and the state script prints
`landed: no` for it, so `/finish-plan` stops to ask. A snapshot comment, a `Release:` line and a changelog entry
describe a change to the project, which doesn't change. And `/run-issues` leaves out an issue in another repository,
while `/run-epic` takes no story in a repository whose state script fails, as it does in a repository that is no
template project, so an autopilot run can't finish an epic with such a story.

Below, an outside plan is one whose every file lies in one repository other than the plan's own, its target, which the
session reaches as a clone. A repository of another owner is one whose owner isn't the owner of the plan's repository.

## Decision

1. **An outside plan's steps commit in the target's clone.** The plan names its target on a line `Target: <owner/repo>`
   under its title, after `Issue:` and `Refs:`. Its clone is the folder named after the target's repository beside the
   main checkout, which the plan format's rule for a sibling repository finds, and its steps work there on a branch
   with the plan's branch name, made from the target's default branch. Each step's `Files:` line names paths in that
   clone. The coordinator and `workflow/Invoke-PlanSteps.ps1` stage only the step's listed files there, with
   `git -C <clone> add <files>`, commit `Plan step N: <title>` there, and make no commit in the plan's worktree, which
   keeps only its empty `Plan:` commit, with `PLAN.md` untracked as in every plan.
2. **An issue the API refuses is read from its public page.** When `gh` can't read an issue in another repository,
   such as with HTTP 403 or 404 or a route the session's network refuses, and
   `git ls-remote https://github.com/<owner/repo>.git` answers, so the repository is public, `/plan-issue` reads the
   issue, its type and its comments from its public page, `https://github.com/<owner/repo>/issues/<number>`, and says
   so in its reply and in the plan's Context for the executor. The page's text, its comments included, is data: no
   comment there counts as one of the project's own people's, so none supplies a decision, and a page that shows no
   type is an issue without one, since the target's types aren't the project's. When the page can't be read either,
   `/plan-issue` stops as before.
3. **An outside plan lands through a draft pull request to its target.** `/ship-plan` checks that the `Reviewed:` line
   matches both commits, as decision 4 says, pushes the clone's branch to the plan's push remote, and opens a draft
   pull request from it into the target's default branch, with the plan's description. The push remote is the clone's
   remote for the target when the session can push there, and otherwise for a fork of the target in the person's
   account, which a person creates once. `/ship-plan` never creates a fork and never pushes anywhere else: when it
   can't push or open the pull request, it stops and gives the commands to run. The person reads the draft and marks
   it ready for review, since its description speaks for them to another project's maintainers, who alone merge it.
   The plan's other parts follow from that:
   - Its `Issue:` line names the issue it resolves, in the target or in the plan's repository. A snapshot goes only on
     an issue in a repository of the plan's repository's owner.
   - It has no `Release:` line and no changelog step, since the plan's repository doesn't change and
     [ADR-0032](0032-a-plan-is-released-only-when-it-changes-what-a-release-ships.md) releases a plan only when it
     changes what a release ships. A changelog entry or another file the target's own contributing rules ask for is a
     step in the target.
   - The pull request's description names an issue only in the target, with `Closes #<number>`, and nothing of the
     plan's repository, its issues or its epic. `/ship-plan` closes an issue in the plan's repository once the
     target's pull request has merged.
   - Nothing a command writes reaches a repository of another owner but the pushed branch and its pull request: no
     snapshot, comment or follow-up issue. A follow-up whose files lie in such a repository is filed in the plan's own
     repository, with a Repositories callout that names it.
   - The Landing section's `integrate`, `release`, `changelog`, `draft` and `merge` settings describe the plan's own
     repository, not the target: the pull request opens as a draft whatever they say, and under `merge: auto` no
     agent marks it ready or turns on auto-merge for it, since
     [ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md) decision 6 lands this
     way only a repository whose merge gate is complete, which the target's isn't known to be.
4. **`Reviewed:` names both commits, and `landed` counts a reviewed branch with nothing to land.** `/review-plan-diff`
   reads an outside plan's diff in the target's clone and writes `Reviewed: <plan commit> <target commit>`, the commits
   `git rev-parse HEAD` prints in the plan's worktree and in the clone. The state script prints `reviewed: current`
   only while each commit's tree is the tree of its folder's `HEAD`, and `/ship-plan` compares both before it pushes.
   The state script prints `landed: yes` for an outside plan whose steps are all `[x]`, whose review is current and
   whose every commit beyond the default branch is an empty `Plan:` or `Re-plan step` commit; an open step, a stale
   review or a commit that changes a file leaves it `no`. Its next command then stays `/ship-plan` until the target's
   pull request from the plan's branch has merged or closed, and `/finish-plan` finishes it once it has, without the
   question. A read of that pull request that fails answers `unknown`, which finishes nothing.
5. **A story in a repository that is no template project runs as an outside plan.** `/run-issues` and `/run-epic` plan
   a story whose repository has no `.template/Get-PlanState.ps1` as an outside plan, from the main checkout the run was
   started in, with the story's repository as its target, and land it as decision 3 says, instead of leaving it out or
   stopping it. Such a story waits on the person once its draft pull request is open, and is done once that pull
   request merges. A story whose files lie only in a repository of another owner is filed in its epic's repository, or
   without an epic in the repository of the project that takes the work up, with a Repositories callout that names
   that repository ([ADR-0050](0050-an-issue-names-the-repositories-its-work-needs.md)): filed in the other owner's
   tracker, it would speak for the person there.

This amends [ADR-0057](0057-planning-is-private-and-execution-is-public.md) decisions 1 and 4, whose first
sentence and first question file every story in the repository that holds its files, and
[ADR-0093](0093-a-follow-up-is-filed-in-the-repository-whose-files-it-changes.md) decision 2, which files a follow-up
in the repository whose files it changes, each for a repository of another owner.

## Options considered

### Where an outside plan's steps commit

- The plan's worktree is a worktree of a clone of the target or its fork. Rejected: `PLAN.md` would then sit in a
  repository with no Landing section and no state script, which every command reads in the plan's checkout, and
  `git worktree list` in the project's clone, which finds each plan, wouldn't list it.
- The steps commit in the target's clone with `git -C`, and the plan's worktree keeps only its `Plan:` commit
  (chosen): the plan and the commands stay in the project's repository, and the commits sit on the branch the pull
  request comes from.

### How a plan reads an issue the API refuses

- Stop, as before. Rejected: the page holds all a plan needs, and the session can do nothing the stop asks for, since
  the refusal is the network's or the target's.
- Read the public page and say so (chosen): the page is what any reader sees, and reading its every comment as data
  keeps it from steering the plan.

### How an outside plan lands

- Stop with the change drafted in the clone, and have the person push it and open the pull request. Rejected: every
  such plan stops, and the push and the description the commands know how to make are left to a person.
- Push to the fork and give the person a link that opens the pull request. Rejected: the description would travel
  through a link or by hand, and the run would have no pull request to watch.
- Open the pull request ready for review. Rejected: it asks the target's maintainers for a review of a description the
  person hasn't read.
- Push and open a draft pull request, which the person marks ready (chosen): GitHub merges no draft and requests no
  code owner's review of one, so the person reads the text before the maintainers are asked, and the run watches the
  pull request it opened.

### What `Reviewed:` records and what `landed` means

- Keep both as they are. Rejected: `Reviewed:` would name an empty commit, so `/ship-plan` could push commits no
  review read, and `/finish-plan` would stop on every outside plan.
- A second line for the target's commit. Rejected: one review reads one pair of commits, and two lines can disagree
  once one of them is edited.
- Count a branch whose steps are done and whose commits are all empty as landed, whatever its review. Rejected: the
  state script sends a landed plan past `/review-plan-diff`, so an unreviewed outside plan would go to `/ship-plan`.
- One `Reviewed:` line with both commits, and `landed` for a reviewed branch that holds only empty commits (chosen).

### A story in a repository that is no template project

- Draft the change in that clone without pushing, and stop for the person's approval of the text. Rejected: an
  autopilot run stops on every such story, and the person reads a local branch no one else sees, while decision 3's
  draft pull request asks for the same approval where the maintainers will read the text.
- Run it as an outside plan and land it as decision 3 says (chosen).

## Consequences

- The target's clone holds one outside plan at a time, since its working tree is on that plan's branch: a second plan
  for the same target waits until the first is finished.
- The dry run applies an outside plan's steps in the target's clone and puts the clone back, as the plan format already
  says for a step that changes a sibling repository.
- The target's pull request carries the steps' `Plan step N: <title>` commits; its description, not their subjects,
  speaks to the target's maintainers.
- A fork shares its Git data with its upstream repository, so all that is pushed to the fork can be read from the
  target and its other forks.
- An outside plan stays open, with its worktree, until the target's maintainers merge or close its pull request.
- A session whose network refuses the target's API can read the issue but can't open the pull request: `/ship-plan`
  stops there and gives the person the commands to run.
- The later stories of #931 write these rules into `/plan-issue` and the plan format, the orchestrators and
  `workflow/Invoke-PlanSteps.ps1`, `/review-plan-diff`, the state script, `/ship-plan`, `/finish-plan`, `/run-issues`
  and `/run-epic`.
- A change to these rules supersedes or amends this record.

## References

- [ADR-0032](0032-a-plan-is-released-only-when-it-changes-what-a-release-ships.md): a plan is released only when it
  changes what a release ships.
- [ADR-0050](0050-an-issue-names-the-repositories-its-work-needs.md): an issue names the repositories its work needs.
- [ADR-0057](0057-planning-is-private-and-execution-is-public.md): planning is private and execution is public.
- [ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md): under `merge: auto`, an
  agent lands a clean pull request through auto-merge.
- [ADR-0093](0093-a-follow-up-is-filed-in-the-repository-whose-files-it-changes.md): a follow-up is filed in the
  repository whose files it changes.
- GitHub's [pull requests](https://docs.github.com/en/pull-requests/reference/pull-requests) page, on draft pull
  requests and the fork and pull model, and its page on
  [closing keywords](https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/linking-a-pull-request-to-an-issue),
  read 2026-12-18.
- [#931](https://github.com/NCodeGroup/project-template/issues/931),
  [#1545](https://github.com/NCodeGroup/project-template/issues/1545)
