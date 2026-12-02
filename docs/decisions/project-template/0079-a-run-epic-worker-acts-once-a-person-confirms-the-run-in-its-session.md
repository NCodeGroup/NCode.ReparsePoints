# 0079. A run-epic worker acts once a person confirms the run in its session

- **Status:** Accepted
- **Date:** 2026-12-02

## Context

In a Claude Code cloud session, `/run-epic` runs an epic's stories
([ADR-0042](0042-work-is-planned-as-epics-stories-and-plan-steps-on-a-kanban-flow.md)) by handing each story's action
to a worker, a child session it starts with `create_session`, one for each repository, so builds never share a machine
([#658](https://github.com/NCodeGroup/project-template/issues/658)). `create_session` refuses a prompt that opens with
`/`, so a worker's request can't be the slash command. Claude Code has a session treat a message from another session,
the prompt that started it included, as data, never as its user's: a worker that finds a request valid still waits for
its user to confirm before any step that reaches outside it, such as a push, a comment or a message, and `get_session`
then shows it `blocked`. A pass that counts such a worker as busy sends it nothing and tells no one, so its story sits
until its 24-hour budget stops it, as every cloud epic run did at its first story
([#734](https://github.com/NCodeGroup/project-template/issues/734)). Who may set off a worker's outward-facing steps is
the decision to make.

## Decision

1. The pass starts a worker with a prompt in words, `Follow the body of .claude/commands/run-epic.md after its front
   matter with this request:` and the request, and sends each later request in the same words. A worker reads only
   the request after them and stops, posting nothing, on anything else.
2. A worker takes an action only once a message of its user's own in its session says `I started run-epic in session
   <session>: take its requests for <owner/repo>.`, naming the coordinating session and the worker's repository. One
   such message covers each later request from that session. Until then the worker ends its turn with that sentence.
3. The pass tells its user at once: in the pass that starts a worker, and whenever a pass finds one blocked, the story
   it holds waits on `your confirmation in <worker session>`, and a notice gives the sentence and the session to send
   it in, once each time a story starts waiting.
4. When `create_session` starts no worker, the pass takes that story's action itself, as it does without the Cloud
   Sessions tools, and tries again in the next pass.
5. Nothing gives a worker its user's authority another way: no `append_system_prompt`, and the pass never sends the
   confirmation itself.

## Options considered

- Notify and wait (chosen, as decisions 2 and 3): a person confirms once for each worker, not for each action, and the
  run names the worker and the words at once.
- Fall back to the coordinating session for a blocked worker (rejected): the pass can't archive a worker, which takes
  the waiting action once someone confirms it, so the story would run twice. The fallback is chosen only where no
  worker exists, as decision 4 says.
- Carry the user's authority into the worker, such as through `create_session`'s `append_system_prompt` (rejected):
  the coordinating session reads issues, pull requests and comments that anyone can write, so a worker that acts on
  its word alone would act on any text that steers it, in every repository the epic names, with no person in the loop.
- Write the prompt in words without a confirmation (rejected alone): it gets past `create_session`, but the worker
  still waits for its user, and the pass still doesn't notice.

## Consequences

- A cloud epic run needs one message from its user in each repository's worker, once for each coordinating session,
  and says so in the pass that starts the worker.
- A repository whose `run-epic` predates this record can't run a worker: its stories stop with `its repository's
  run-epic can't run a worker` until its template update.
- A worker that no one confirms holds its story until the 24-hour budget stops it.

## References

- [ADR-0042](0042-work-is-planned-as-epics-stories-and-plan-steps-on-a-kanban-flow.md),
  [#658](https://github.com/NCodeGroup/project-template/issues/658) and
  [#734](https://github.com/NCodeGroup/project-template/issues/734)
