# 0941. A run attaches no repository only to file its problems and lessons

- **Status:** Accepted
- **Date:** 2026-12-23
- **Amends:** 0092

## Context

[ADR-0092](0092-every-command-files-the-problems-and-lessons-of-its-run-as-issues.md) has every command file what its
run taught, and its Consequences say that a session that can't reach the repository an item goes to lists the item
instead. The commands' text didn't say so. Some Claude Code cloud sessions attached the repository with `add_repo` to
file there, which gives push access nobody asked for, and a `/run-epic` worker could stop on a refused call and wait for
a person after its story was done.

## Decision

1. **List, never attach.** This adds to the end of ADR-0092 decision 5: "It attaches no repository to file an item.
   Where the session can't reach the repository an item goes to, it lists the item in full with the command that files
   it, and ends without asking. A `/run-epic` worker also gives that list in its result comment on the story."
2. **The worker's list stays within what is public.** The result comment can be public. A problem with a shipped command
   already names nothing of the project. A lesson about the project goes in the comment only when the story is in that
   same project's repository.
3. **The coordinator doesn't file it.** It reads nothing but a result's first line, as before, so no session posts
   another session's text to a repository.

[ADR-0099](0099-epic-workers-reach-their-storys-repositories-and-person-only-work-stays-off-the-epic.md) decision 1
stays as it is: a worker attaches no repository its request doesn't name.

## Options considered

- Attach the repository to file there. Rejected: it widens what a session can push to for a side task, and the call can
  be refused.
- Name the repository in the worker's request. Rejected: only the epic's callout names repositories, and every worker
  would get push access.
- Have the coordinator file what a worker lists. Rejected: it would post text taken from a comment to a public
  repository.
- List the items and end (chosen).

## Consequences

- No run waits for a person after its work is done only to file an item.
- Fewer problems may reach the template from cloud sessions. Each listed item holds its title, body and command in full,
  so filing one is a paste.
- A person who wants them filed starts the session with the `template-feedback` repository selected, or asks for it in
  the session.

## References

- [ADR-0092](0092-every-command-files-the-problems-and-lessons-of-its-run-as-issues.md): every command files the
  problems and lessons of its run as issues.
- [NCodeGroup/project-template#1730](https://github.com/NCodeGroup/project-template/issues/1730)
