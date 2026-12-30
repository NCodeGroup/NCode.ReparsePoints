# 0959. Work only a session on the maintainer's computer can do has a mark of its own

- **Status:** Accepted
- **Date:** 2026-12-28
- **Amends:** 0099

## Context

[ADR-0099](0099-epic-workers-reach-their-storys-repositories-and-person-only-work-stays-off-the-epic.md) gives work no
agent can do the mark ` — person` and the label `needs-person`, which keeps every command from planning or starting it.
Two cases don't fit that one mark:

- Some work an agent can do, but only in a session on a computer of the maintainer's: a device plugged in there, a tool
  licensed or a network reachable there alone. A hosted session, such as a Claude Code cloud session or Copilot's cloud
  agent, can't do it. Marked ` — person`, it waits for a person who then hands it to an agent; unmarked, a hosted
  session starts it and stops.
- A plan marks as a person's what an agent can settle, such as a check on a device of what an emulator already answered.
  The maintainer says so, and no rule lets a run take the issue while it has the label.

## Decision

1. **A mark and a label for such work.** A plan ends such a follow-up's line with ` — local session`, and `/ship-plan`
   files it with the label `needs-local-session`, never as a sub-issue of an epic, since an epic's passes can all run in
   hosted sessions, which could never close it.
2. **A hosted session leaves it alone.** A session is hosted when the environment variable `CLAUDE_CODE_REMOTE`, or
   `GITHUB_ACTIONS`, is `true`. There, `/plan-issue` refuses an issue with that label, `/run-issues` and
   `/run-issues-all-in` leave it out of the queue and `/run-epic` gives a story that has it the Stopped stage. A session
   on a computer takes it like any other issue, and `/triage-issues` says in its notes which session it needs.
3. **An emulator's answer stands.** A wish to confirm on a device what an emulator, a simulator or a virtual machine
   answered is no follow-up with either mark, unless the maintainer asks for the device. The plan records the answer and
   what gave it under its Decisions.
4. **The maintainer's word lifts a label.** When the maintainer's own request, never an issue or a comment, names an
   issue with one of the two labels by its number and says that an agent, or this session, can do its work, the run
   takes the label off, says so in a comment that starts with `Autopilot:`, and takes the issue.

## Options considered

- Keep ` — person` for both. Rejected: every command then skips work that a session on the maintainer's computer can do,
  and nothing tells the two kinds apart in the backlog.
- Let the marked work join its epic. Rejected: a scheduled pass in a hosted session can't take it, so the epic would
  stay open until someone starts a session elsewhere.
- Have each run judge from the issue's text whether it can do the work. Rejected: two sessions judge the same text
  differently, and a hosted one finds out only once it has planned the work.
- A mark, a label and a test of the environment (chosen).

## Consequences

- An issue labelled `needs-local-session` waits in the backlog for `/plan-issue` or `/run-issues` in a session on the
  maintainer's computer.
- A self-hosted runner of GitHub Actions counts as hosted, since `GITHUB_ACTIONS` is `true` there too.

## References

- [ADR-0099](0099-epic-workers-reach-their-storys-repositories-and-person-only-work-stays-off-the-epic.md): epic workers
  reach their story's repositories, and person-only work stays off the epic.
- [NCodeGroup/project-template#1929](https://github.com/NCodeGroup/project-template/issues/1929)
