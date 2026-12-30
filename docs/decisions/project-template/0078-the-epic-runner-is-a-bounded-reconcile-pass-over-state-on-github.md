# 0078. The epic runner is a bounded reconcile pass over state on GitHub

- **Status:** Accepted (amended by 0088, 0098, 0099 and 0960)
- **Date:** 2026-12-02

## Context

`/run-epic` takes an epic ([ADR-0042](0042-work-is-planned-as-epics-stories-and-plan-steps-on-a-kanban-flow.md)) from
open to closed: it starts each story through `/run-issues-all-in`, answers its pull request's reviews through
`/run-feedback`, lands it through `/ship-plan` and `/finish-plan`, and checks the runs on its merge commit. An epic's
stories take days and can span repositories ([ADR-0050](0050-an-issue-names-the-repositories-its-work-needs.md)), so the
work outlives any one session: a cloud session ends, a PC sleeps, a person starts another session. Its stories wait on
people, review bots, checks and releases, and an agent that acts on them unattended needs limits that a person sets and
can see.

## Decision

`/run-epic` works by four decisions.

1. **A reconcile pass.** Each run is one pass: it works out every story's stage (Waiting, Ready, In progress, Clean,
   Queued, Merged, Done or Stopped) from what it reads, a story blocked by a release waiting until the release is
   published ([ADR-0070](0070-a-story-blocked-by-a-release-starts-once-the-release-is-published.md)), advances each
   story by at most one action, writes the status comment and ends. A pass that finds nothing changed changes nothing
   and posts nothing, so any session can run it again at any time, and each pass picks up where the last one stopped.
   One action per story is the only lock: a pass that starts a story records the story's `started` time in the status
   comment before it acts, so a pass in another session sees it taken.
2. **State lives on GitHub.** The state is the epic and its stories, their sub-issue and "blocked by" links, their pull
   requests, check runs, reviews and review threads, the Actions runs on each merge commit and the releases a blocker
   published. The epic's status comment, `Autopilot: epic status`, is a view of that state plus the counts GitHub
   doesn't keep, in its JSON block: each story's `started`, `attempts`, `green` and `stopped`, and each repository's
   worker where a pass runs child sessions. A pass checks those counts before it trusts them. Nothing lives only in a
   session.
3. **One host session runs the pass.** A session in a main checkout runs it, normally in the repository that holds the
   epic; for an epic in another repository, such as the planning repository
   ([ADR-0057](0057-planning-is-private-and-execution-is-public.md)), it reads the epic through that repository's own
   paths. It attaches each repository the epic's Repositories callout names, and no other, and takes each story's action
   from that repository's clone. Where the tool has child sessions, as a Claude Code cloud session does, it hands each
   repository's actions to one worker of its own, a child session with a clone of that repository alone, and reads the
   worker's result from a comment on the story. In a tool without child sessions, such as Copilot Chat or Copilot CLI,
   the same pass takes each action itself, one story at a time.
4. **Autonomy has bounds.** A pass starts only on an epic, and a story only, whose `author_association` is `OWNER`,
   `MEMBER` or `COLLABORATOR`: one the project's own people filed. It keeps at most two stories in progress or in review
   in each repository, ADR-0042 decision 8's limit. Each story has a budget of five fix attempts, one for each
   `/run-issues-all-in` run and each `/run-feedback` pass that pushes, and of 24 hours from its start without a pull
   request; a story that spends either stops. The `autopilot: stop` label stops a story that carries it, or every story
   of an epic that carries it, and turns off the auto-merge a run turned on under `merge: auto`
   ([ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md)). A failed run on a
   repository's default branch stops every start and landing there until its runs pass
   ([ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md)). A protected path, as `/run-issues` defines it,
   changes only through the plan of a story filed that way, never through the fix for a review finding or a follow-up,
   and `/run-issues-all-in` lists each one under `Protected paths changed:` in the pull request's description. A stopped
   story waits for a person, who resumes it in the status comment.

## Options considered

### 1. A reconcile pass

- A long-running loop that holds the epic's state in memory and acts as events arrive. Rejected: the state dies with
  its session, so a lost session loses the epic's progress or repeats an action, and two sessions would need a lock to
  share one epic.
- A pass that takes a story as far as it can go. Rejected: a story's next action waits on reviews, checks and merges,
  and one action per story keeps each pass short and lets a pass in another session see what changed.
- An idempotent reconcile pass that advances each story by at most one action (chosen): it survives a lost session,
  needs no lock beyond one action per story, and any host can repeat it.

### 2. State lives on GitHub

- State in the session, or in a local file such as `PLAN.md`. Rejected: no other session or PC sees it.
- State in a tracked file in a repository. Rejected: each change is a commit and a pull request into a protected
  default branch, and the file drifts from the issues it describes.
- State on GitHub, with the status comment as its view plus the counts GitHub doesn't keep (chosen): every session
  reads the same state through the API, and a person sees it on the epic.

### 3. One host session runs the pass

- A session in each story's repository, running that repository's stories. Rejected: no session sees the order across
  repositories or the whole epic, and each would write the one status comment.
- Every action in the host session's own clones, in every tool. Rejected: builds of several repositories share one
  machine, and a long action holds up every other repository's stories.
- One host session, with one worker per repository where the tool has child sessions, and every action in the pass
  where it has none (chosen): one session holds the order and the status comment, and each worker builds in a clone of
  its own.

### 4. Autonomy has bounds

- No bounds, as `/run-issues-all-in` lifts them for issues a maintainer names
  ([ADR-0033](0033-an-all-in-run-lifts-the-autopilots-limits-on-the-maintainers-word.md)). Rejected: an epic's stories
  run unattended for days, from issues the run didn't choose, and an unbounded run can loop on a failing fix or flood a
  repository with pull requests.
- A person approves each action. Rejected: every step waits on a person, which a pass exists to avoid.
- Fixed bounds that a person sees and lifts in the status comment, and a label that stops the run (chosen).

## Consequences

- Running an epic is repeating one command, by hand, from an hourly check-in or on a pull request event; each pass
  reads every story, even when nothing changed.
- The status comment's counts are the only state a pass writes. A person can edit them, which is how a stopped story
  resumes, so a pass checks them before it trusts them.
- A story in a repository the callout doesn't name gets no action, and a story whose author isn't one of the project's
  people never starts.
- A change to `/run-epic` that breaks one of these decisions, such as keeping state in a session or lifting a bound,
  supersedes or amends this record.

## References

- [ADR-0042](0042-work-is-planned-as-epics-stories-and-plan-steps-on-a-kanban-flow.md): work is planned as epics,
  stories and plan steps, on a Kanban flow.
- [ADR-0050](0050-an-issue-names-the-repositories-its-work-needs.md): an issue names the repositories its work needs.
- [ADR-0057](0057-planning-is-private-and-execution-is-public.md): planning is private and execution is public.
- [ADR-0033](0033-an-all-in-run-lifts-the-autopilots-limits-on-the-maintainers-word.md): an all-in run lifts the
  autopilot's limits on the maintainer's word.
- [ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md): under `merge: auto`, an
  agent lands a clean pull request through auto-merge.
- [ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md): a failed run on a merge commit stops the line.
- [ADR-0070](0070-a-story-blocked-by-a-release-starts-once-the-release-is-published.md): a story blocked by a release
  starts once the release is published.
- [#657](https://github.com/NCodeGroup/project-template/issues/657),
  [#658](https://github.com/NCodeGroup/project-template/issues/658),
  [#732](https://github.com/NCodeGroup/project-template/issues/732)
