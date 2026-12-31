# 0098. Runs watch their pull requests, fix what blocks them and run independent work side by side

- **Status:** Accepted (amended by 0947 and 0975)
- **Date:** 2026-12-06
- **Amends:** 0033, 0042, 0078, 0088

## Context

`/run-issues`, `/run-issues-all-in`, `/run-feedback`, `/ship-plan` and `/run-epic` open pull requests and wait on them.
Check runs, reviews and review bots answer a push within a minute or two, while a person's review can take days. A pull
request that no session watches waits until a person notices it. What holds a pull request back is often work an agent
can do: a conflict with the default branch, a branch the default branch's rules require to be up to date, a failed
check run, a review finding or a code scanning alert on its changes. A secret committed to a branch stays in its
history, and only a person can revoke it. Most issues of a queue and most stories of an epic don't depend on each
other, and each runs in a worktree of its own, but a run that takes them one at a time spends each wait idle. Each
check of a pull request costs a model turn, which a Copilot plan bills, and ADR-0042 decision 8 caps the stories in
progress and in review, so a person reviews what the runs open.

## Decision

1. **Watch until it merges or closes.** Every run that opens a pull request or waits on one watches it until it merges
   or closes, or until the run's wait limit passes with nothing to answer, and its run summary says so. `/run-issues`
   and `/run-feedback` watch each pull request they wait on. `/run-issues-all-in` goes on watching after its merge
   recommendation, unless `/run-epic` started it, whose later passes watch the story's pull request. `/ship-plan`
   follows `/run-feedback` once it has opened or pushed to a pull request, unless a run that watches the pull request
   itself follows `/ship-plan`. A session that has pull request events, as a Claude Code cloud session has through
   `subscribe_pr_activity`, subscribes to them, and an event starts the next check at once.
2. **One wait, stated once.** The wait between two checks starts at a minute and stays there while a check run on the
   head or a review the run asked for is pending, or a check found something new; otherwise it doubles, up to five
   minutes. The commands' Watch the Pull Request section states it, and each command sleeps that long in its tool's
   way. `/run-epic` on autopilot waits between passes the same way, until the first of its stories' open pull requests
   is due for a check, or five minutes while none is open.
3. **Fix what blocks it, in order.** Each check takes, in this order: a conflict with the default branch, or a branch
   the default branch's rules require to be up to date, by merging the default branch in, never by a rebase or a
   force-push; a failed check run on the head; review feedback, answered as
   [ADR-0014](0014-every-pull-request-discussion-is-remediated-and-replied-to-before-it-merges.md) says; and security
   alerts on the pull request's changes. A code scanning alert on a file the pull request changes is judged against
   the code and fixed like a review bot's finding. A secret scanning alert on one of its commits holds the merge
   recommendation back for a person. Dependabot alerts describe the default branch and aren't read: a vulnerable
   dependency a pull request adds fails a dependency review check, which the run fixes as a failed check run. Every
   rule on protected paths and replies holds, and what a run can't fix is listed for the maintainer.
4. **Independent work runs side by side.** A `parallel:<n>` word, from 1 to 5, sets how many entries `/run-issues`
   runs at once and how many stories `/run-epic` keeps in progress or in review in each repository; without it, two,
   ADR-0042 decision 8's limit. Each entry or story works in a worktree of its own, their subagent stages run at the
   same time, and one blocked by another starts only once that one has landed. Without a push branch, each
   `/run-issues` entry opens its draft pull request once its plan is reviewed, so several wait for review at once, and
   they land in the order they merge; through a push branch, which carries one pull request at a time, they open one
   at a time, in queue order. A `/run-epic` story that waits on its blockers holds back no story it doesn't block, and
   a pass without child sessions takes its stories' actions side by side. A Claude Code cloud session's `/run-epic`
   gives each story a worker of its own, a child session that takes each of that story's actions, and records it in
   the epic's status comment under the story's key; a pass still reads a status comment that records one worker per
   repository, taking each worker that holds a story as that story's worker.

This amends ADR-0033, whose all-in run ended at the merge recommendation; ADR-0042 decision 8, whose limit
`/run-issues` kept by landing one pull request while it prepared the next, and which becomes the default a request can
raise; ADR-0078 decision 3, whose host session handed each repository's actions to one worker of its own where the tool
has child sessions, and its decision 4, whose limit of two stories in progress in a repository becomes that default,
and the order in which its pass started stories, where a waiting story held back every story after it; and ADR-0088
decision 3, whose autopilot slept five minutes between passes.

## Options considered

### Watching

- End once the pull request opens, and leave it to a person or a later run. Rejected: checks, reviews and bot findings
  arrive within minutes, and nothing answers them until someone notices.
- Watch it until it merges or closes, within the run's wait limit (chosen).

### The wait

- A fixed five minutes. Rejected: most check runs and reviews arrive within a minute or two, so the run sits idle for
  most of each wait.
- A fixed minute. Rejected: a pull request that waits days on a person would cost a check every minute.
- A minute while something is pending, backing off to five minutes while nothing moves, with events where the session
  has them (chosen).

### Security alerts

- Leave every alert to a person. Rejected: a code scanning alert on the pull request's own changes is a claim about its
  code, like a review finding, and fixing it is the same work.
- Fix a secret scanning alert with a commit that removes the secret. Rejected: the secret stays in the branch's
  history, and only a person can revoke it.
- Read Dependabot alerts. Rejected: they describe the default branch's dependencies, not the pull request's.

### Independent work

- One entry at a time, with the next running ahead. Rejected: a queue of independent issues waits on each review in
  turn.
- Every independent entry at once. Rejected: it floods a repository with pull requests a person must review, which
  ADR-0042 decision 8's limit exists to prevent.
- A limit the request sets, two by default (chosen).
- One cloud worker per repository. Rejected: a repository's stories wait on one another's actions whatever
  the limit, so a cloud session runs them one at a time.
- One cloud worker per story (chosen): the status comment records each worker under its story's key, and a pass still
  reads one that records them by repository.

## Consequences

- A run keeps its session busy until each pull request it watches merges or closes, or its wait limit passes.
- A watched pull request is checked every minute while something on it is pending, backing off to every five minutes
  while nothing moves, and each check costs a model turn, which a Copilot plan bills.
- Several draft pull requests from one run can wait for review at once; one whose version another lands first moves to
  the next free version, as
  [ADR-0081](0081-changelog-entries-are-a-file-per-plan-and-the-merge-settles-the-version.md) allows.
- `/ship-plan` run on its own keeps its session until the pull request merges or closes, or 24 hours pass with nothing
  to answer.
- In a Claude Code cloud session, each story's worker waits for its own confirmation, the message
  [ADR-0079](0079-a-run-epic-worker-acts-once-a-person-confirms-the-run-in-its-session.md) decision 2 gives, so an
  epic run asks for one for each story it starts, not for each repository.
- A change to these rules supersedes or amends this record.

## References

- [ADR-0033](0033-an-all-in-run-lifts-the-autopilots-limits-on-the-maintainers-word.md): an all-in run lifts the
  autopilot's limits on the maintainer's word.
- [ADR-0042](0042-work-is-planned-as-epics-stories-and-plan-steps-on-a-kanban-flow.md): work is planned as epics,
  stories and plan steps, on a Kanban flow.
- [ADR-0078](0078-the-epic-runner-is-a-bounded-reconcile-pass-over-state-on-github.md): the epic runner is a bounded
  reconcile pass over state on GitHub.
- [ADR-0088](0088-the-epic-runner-asks-once-whether-to-run-one-pass-or-run-on-autopilot.md): the epic runner asks once
  whether to run one pass or run on autopilot.
- [ADR-0079](0079-a-run-epic-worker-acts-once-a-person-confirms-the-run-in-its-session.md): a run-epic worker acts
  once a person confirms the run in its session.
- [ADR-0014](0014-every-pull-request-discussion-is-remediated-and-replied-to-before-it-merges.md): every pull request
  discussion is remediated and replied to before it merges.
- [ADR-0081](0081-changelog-entries-are-a-file-per-plan-and-the-merge-settles-the-version.md): changelog entries are a
  file per plan, and the merge settles the version.
- [#926](https://github.com/NCodeGroup/project-template/issues/926)
