# 0970. Each agent tool loads each instruction file once

- **Status:** Accepted
- **Date:** 2026-12-30

## Context

Copilot CLI loads `AGENTS.md`, `CLAUDE.md`, every `.github/instructions/*.instructions.md` file whose `applyTo` matches
and every `.claude/rules/*.md` file, and it follows `@` imports in `AGENTS.md` and `CLAUDE.md`. It doesn't recognize
that an imported file is one it also loads by itself. With `@AGENTS.md` in `CLAUDE.md` and an `@` entry for the
template's rules in `AGENTS.md`, it loads `AGENTS.md` twice and the rules three times.

Each copy costs tokens on every request. In a project with long instructions, the copies can fill the model's context
window, and the session stops with "Static system messages and tool definitions exceed the model's usable context
budget".

Claude Code reads `CLAUDE.md` and `.claude/rules/*.md`, follows imports in both, and doesn't load `.github/instructions/`
by itself. [Copilot CLI's reference](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-command-reference#custom-instructions-locations)
names `AGENTS.md`, `CLAUDE.md` and `.github/copilot-instructions.md` as the files whose imports it follows, and it
follows none in `.claude/rules/`.

## Decision

1. `CLAUDE.md` imports no file, and `AGENTS.md` names a file in `.github/instructions/` by its path in backticks, never
   with an `@`.
2. Claude Code's imports are in `.claude/rules/`. The template's `.claude/rules/agents.md` imports `AGENTS.md` and
   `project-template.instructions.md`. A project adds a rule file of its own for each of its instruction files.
3. Every instruction file has an `applyTo`, because Copilot CLI loads one without it in every session.

## Options considered

- Keep the imports and have each person turn the duplicates off with `/instructions`. Rejected: the choice holds for
  one session only.
- Remove `applyTo: "**"` from the template's rules and keep the imports. Rejected: a tool that loads instruction files
  by `applyTo` alone, such as a review, would miss them, and `CLAUDE.md` would still load `AGENTS.md` again.
- Ask for a model with a longer context window. Rejected as the fix: each copy still costs tokens on every request.
- Import in `.claude/rules/` (chosen). Each tool then sends each file once.

## Consequences

- A project whose own `AGENTS.md` still has `@` entries for files in `.github/instructions/` keeps one extra copy of each
  until it changes them.
- The layout relies on Copilot CLI following no import in `.claude/rules/`. If it starts to, the duplicates return, and
  its `/context` command shows them.

## References

- [Copilot CLI: custom instructions](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-command-reference#custom-instructions-locations)
