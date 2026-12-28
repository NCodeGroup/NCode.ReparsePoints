# 0953. A Claude Code command longer than one read is split as a skill is

- **Status:** Accepted
- **Date:** 2026-12-27
- **Amends:** 0906, 0907 and 0942

## Context

[ADR-0906](0906-a-shipped-skill-longer-than-one-read-is-split-into-parts-in-its-own-folder.md) splits a Copilot skill
longer than one read into an entry and parts and keeps a Claude Code command whole, since its Read tool returns a long
file in pages. The commands kept growing: `plan-issue` is 205,259 bytes, `run-issues` 187,176 and `ship-plan` 176,205
(measured 2026-12-27). Stages keep reporting a tail they never read or a context filled by one command file. The sources
already mark their parts for Copilot.

Claude Code makes a command of a Markdown file in a subfolder of `.claude/commands/` too, `frontend/component.md`
becoming `/frontend:component`, and describes `$ARGUMENTS` as replaced in the command's own text, never in another file
it names ([Claude Code documentation](https://code.claude.com/docs/en/skills), read 2026-12-27).

## Decision

1. **The installer also splits a command it writes for Claude Code.** The entry stays `.claude/commands/<name>.md`, or
   `~/.claude/commands/<name>.md` at user scope, and its parts are `command-parts/<name>/<part>.md` in the same
   `.claude` folder, outside `commands/`, so no part becomes a command. A VS Code prompt file and the text
   `New-PlanPrompt.ps1` composes stay whole. This amends ADR-0906 decision 1, which loses "and every other form of a
   command stays whole" and "A Claude Code command", and decision 2, whose references folder is a skill's.
2. **A session reads the entry, then its parts.** The last sentence of ADR-0906 decision 6 becomes: "A session that
   finds a Claude Code command reads that entry, then each part its list names whose case applies. One that finds a VS
   Code prompt file, or a Claude Code command with no list of parts, reads that one file whole."
3. **The entry's note names the parts' folder** and the checkout it is in, the one the command came from, because a
   session moves to a plan's worktree after it reads the entry.
4. **The request stays in the entry.** The installer stops when a part holds `$ARGUMENTS`, which Claude Code would leave
   there as it is.
5. **The same limit and the same proof hold.** Decisions 1 to 5 of
   [ADR-0907](0907-a-split-skills-files-keep-within-a-read-limit-and-a-split-proves-its-text-unchanged.md) hold for a
   split Claude Code command's entry and parts as they do for a split skill's files; its fixtures run in Claude Code
   before and after the split. Decision 3 there loses "Claude Code's commands" from the files held by budgets alone, so
   the size check fails any entry or part of a Claude Code command past 16,000 bytes.
6. **The fixture runs are a person's follow-up here too**, as
   [ADR-0942](0942-a-splits-fixture-runs-are-a-persons-follow-up.md) decision 1 says, in Claude Code instead of the
   Copilot CLI, and the pull request doesn't wait for them.

## Options considered

- Leave the commands whole and have a session read them with `allow_large: true`. Rejected: it puts about 200 KB in a
  session's context for each command.
- Name line ranges at the top of a long command. Rejected: a reader still loads text its case doesn't need, and the
  longest paragraphs are hard to page through.
- Turn the commands into skills, `.claude/skills/<name>/SKILL.md`. Rejected for now: it moves every command and every
  path a stage reads. The parts can move there later without another cut.
- Put the parts under `.claude/commands/<name>/`. Rejected: Claude Code would offer each part as a command.
- An entry at the command's own path with its parts beside `commands/` (chosen).

## Consequences

- A stage loads the entry and the parts its case needs, each whole in one read.
- A project's own check that reads a command's file sees only its entry: `.template/read-skill.mjs` gives the whole
  text, for a command as for a skill.
- A copy of `.claude/commands/` alone, without `.claude/command-parts/`, no longer works.

## References

- [ADR-0902](0902-the-shipped-commands-improve-through-measured-changes-to-their-text.md): the shipped commands improve
  through measured changes to their text.
- [ADR-0906](0906-a-shipped-skill-longer-than-one-read-is-split-into-parts-in-its-own-folder.md): a shipped skill longer
  than one read is split into parts in its own folder.
- [ADR-0907](0907-a-split-skills-files-keep-within-a-read-limit-and-a-split-proves-its-text-unchanged.md): a split
  skill's files keep within a read limit, and a split proves its text unchanged.
- [ADR-0942](0942-a-splits-fixture-runs-are-a-persons-follow-up.md): a split's fixture runs are a person's follow-up.
- [NCodeGroup/project-template#1058](https://github.com/NCodeGroup/project-template/issues/1058),
  [NCodeGroup/project-template#1291](https://github.com/NCodeGroup/project-template/issues/1291),
  [NCodeGroup/project-template#1770](https://github.com/NCodeGroup/project-template/issues/1770)
