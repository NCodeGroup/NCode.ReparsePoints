# 0090. Claude Code's auto memory is off, and a lesson no change holds is an issue

- **Status:** Accepted (amended by 0092)
- **Date:** 2026-12-04
- **Amends:** 0001

## Context

[ADR-0001](0001-conventions-and-lessons-live-in-the-repository.md) keeps every lesson in versioned files in the
repository, written in the same change as the work that taught it. Two gaps remained.

Claude Code's auto memory is on by default in a local session. It writes a maintainer's corrections and preferences
to `~/.claude/projects/<project>/memory/`, outside the repository, and loads them only into later Claude Code
sessions in the same clone. Copilot sessions, cloud sessions and other clones never see them, so a rule kept there,
such as fixing every review finding or opening every pull request as a draft, is argued again in each of them.

A lesson can also come up where no change in hand can hold it, such as one about another repository's files, or one
learned in a session that changes no file. ADR-0001 gave it no home, so it stayed in an agent's memory or was lost.

## Decision

1. The `.claude/settings.json` of every project that uses Claude Code sets `"autoMemoryEnabled": false`, so Claude
   Code neither reads nor writes auto memory there. The template's own repository does the same. Claude Code reads
   the key from any settings file, and a project's settings outrank the user settings that the `/memory` toggle
   writes.
2. A lesson that no change in hand can hold goes into an issue, of type Task, Story or Epic, in the repository whose
   files it would change ([ADR-0007](0007-pending-work-is-tracked-as-issues.md)). The change that resolves the issue
   writes the lesson into its home, as ADR-0001 says.
3. An agent never keeps a lesson in a tool's local memory.

This amends ADR-0001, which named an instruction file or a decision record as a lesson's home and gave none to a
lesson that no change holds.

## Options considered

- Leave auto memory on and tell agents not to rely on it. Rejected: Claude Code writes to it without being asked and
  loads it into every later session in that clone, so its notes compete with the reviewed rules.
- Turn it off with the `CLAUDE_CODE_DISABLE_AUTO_MEMORY` environment variable. Rejected: it lives on each PC, not in
  the repository.
- Set `autoMemoryEnabled` to `false` in the project's `.claude/settings.json` (chosen): it travels with the
  repository, and every update keeps it, since updates merge that file.

## Consequences

- A correction given in a Claude Code session lasts only once it is written into the repository or an issue, where
  every tool, session and clone reads it.
- An update leaves a maintainer's existing memory files where they are, and Claude Code doesn't load them while the
  setting is off. A maintainer who wants one kept moves it into an instruction file, a decision record or an issue.
- A person can still turn auto memory on for their own sessions in `.claude/settings.local.json`, which outranks the
  project's settings, or for one session with `CLAUDE_CODE_DISABLE_AUTO_MEMORY=0`.

## References

- [ADR-0001](0001-conventions-and-lessons-live-in-the-repository.md): conventions and lessons live in the repository.
- [ADR-0007](0007-pending-work-is-tracked-as-issues.md): pending work is tracked as issues.
- Claude Code's [auto memory](https://code.claude.com/docs/en/memory#auto-memory) and its
  [`autoMemoryEnabled`](https://code.claude.com/docs/en/settings-reference#automemoryenabled) setting
- [#785](https://github.com/NCodeGroup/project-template/issues/785)
