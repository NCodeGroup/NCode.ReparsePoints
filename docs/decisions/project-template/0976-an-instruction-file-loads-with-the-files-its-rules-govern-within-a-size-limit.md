# 0976. An instruction file loads with the files its rules govern, within a size limit

- **Status:** Accepted
- **Date:** 2026-12-30

## Context

An agent's instructions take part of the context window that its work needs.
[Copilot CLI](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-command-reference#custom-instructions-locations)
and Claude Code load `AGENTS.md` and `CLAUDE.md` in every session, and a scoped file, one with an `applyTo` in
`.github/instructions/` or `paths` in `.claude/rules/`, when the agent touches a file its globs name.

[ADR-0001](0001-conventions-and-lessons-live-in-the-repository.md) has each lesson written into an instruction file, so
these files only grow. A file scoped to a whole language, such as `**/*.cs`, becomes the place for every lesson about
persistence, endpoints, passwords and logging, and each edit then loads the rules of every subject. A session can stop
with "Static system messages and tool definitions exceed the model's usable context budget", and before that it has less
room for the task.

A long file isn't read whole either: one read returns at most 25,000 tokens in Claude Code and about 20 KB in Copilot
CLI ([ADR-0906](0906-a-shipped-skill-longer-than-one-read-is-split-into-parts-in-its-own-folder.md)), so a rule late in
the file can go unread.

Nothing showed the growth: each change adds a few lines, and a review sees only those.

## Decision

1. **A rule is in the file whose scope it governs.** A rule about one kind of file is in a file whose `applyTo` names
   those files, `.github/instructions/<area>-<topic>.instructions.md`. The area's own file keeps only the rules for every
   file of the area.
2. **A file split by topic keeps an index.** The area's file names, for each topic file, the change that needs it, such
   as "adds a hosted service", because a path can't show everything a change does. An agent reads that file before such a
   change, whichever file the change is in.
3. **A split moves rules word for word**, so a review can check that none was lost, and it repoints what cites them.
4. **`.template/check-instructions.mjs` bounds the sizes**, in characters: 65,000 for one instruction file, 160,000 for
   what every session loads, and 160,000 for what touching any one file of the repository adds. It also fails on a file
   in `.github/instructions/` with no `applyTo`, on an `@` import of a file Copilot CLI loads by itself
   ([ADR-0970](0970-each-agent-tool-loads-each-instruction-file-once.md)), and, in a project with `.claude/`, on a scoped
   file that no `.claude/rules/` file names for the same paths.
5. **CI runs it in every project.** `.template/check-markdown.mjs` runs it when it is given no file, as the required
   `Markdown checks` job and `build/dod.ps1` call it, so no workflow changes.
6. **A project raises a limit only while a split waits.** `.github/instructions/budgets.json`, which
   `node .template/check-instructions.mjs --write` writes, records the present size of what is over a limit, and the
   check fails once it grows past that. The split is an issue.

A limit is a ceiling, not a target. 65,000 characters of rules are about 23,500 tokens, just under one read. The two
160,000s are about 58,000 tokens each, which leaves about a third of a 200,000-token window for the task once the tools
are loaded. A topic file is best kept under 20,000.

## Options considered

- Ask for a model with a longer context window. Rejected as the answer: each request still pays for every rule, and a
  rule among many that don't apply is followed less well.
- Shorten the rules. Rejected as the rule: it loses the reasons that make a rule usable, and the file grows back.
- State the advice without a check. Rejected: the advice to keep `AGENTS.md` under 200 lines stood while projects passed
  it.
- One limit on each file alone. Rejected: twenty small files with one scope load as much as one large file.
- Scopes, an index and a check on what a session loads (chosen).

## Consequences

- Where a rule goes is decided when it is written: the file whose scope it governs.
- A project over a limit when it takes this version splits the file, or records budgets and files the split as an issue.
- An agent that skips the index can miss a topic whose paths don't name its file. The scopes are drawn from the files
  that use what the rules name, so the index covers the rest.
- The check reads globs with `*`, `**`, `?` and braces; a scope written another way isn't matched.

## References

- [Copilot CLI: custom instructions](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-command-reference#custom-instructions-locations)
