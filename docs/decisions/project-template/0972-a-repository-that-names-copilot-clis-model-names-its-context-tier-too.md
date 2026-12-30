# 0972. A repository that names Copilot CLI's model names its context tier too

- **Status:** Accepted
- **Date:** 2026-12-30
- **Amends:** 0947

## Context

[ADR-0947](0947-coordinators-stay-thin-stages-run-in-fresh-contexts-and-code-does-the-mechanics-and-the-waiting.md)
decision 8 gives every project `.github/copilot/settings.json` with `model`, so Copilot CLI starts on Sonnet there.
Copilot CLI applies that `model` in an interactive session as a new model choice, and drops the context tier the
person's own settings name: a session whose user settings hold `contextTier: long_context` runs on the default context
window. A project whose instructions are long then fails with "Static system messages and tool definitions exceed the
model's usable context budget". Tried on 2026-12-30 with that user setting:

- `model` alone in the repository's settings: no tier, also with `--context long_context` on the command line.
- `model` with `contextTier: long_context`: `long_context`.
- No `model` in the repository's settings: `long_context`.

A `copilot -p` run keeps the tier in all three, so it doesn't show the fault.

A repository's settings can set `contextTier`, which ADR-0947's context doesn't list
([CLI configuration](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-config-dir-reference),
read 2026-12-30). They can't set `planContextTier`, the tier of a person's own `planModel`, which takes no other tier.

## Decision

1. This adds to ADR-0947 decision 8: "`.github/copilot/settings.json` sets `contextTier` to `long_context` beside
   `model`." The installer writes it over another value, as it does `model`.
2. `planContextTier` belongs to the machine's own setup, beside `planModel`.

## Options considered

- Leave `model` out of the repository's settings, so the person's own model and tier hold. Rejected: ADR-0947 wants
  a session to start on Sonnet with no setup on the machine.
- Only shorten the instructions, as [ADR-0970](0970-each-agent-tool-loads-each-instruction-file-once.md) does.
  Rejected as the only fix: it leaves less room than the person chose, and a project's own instructions can grow.
- Name the tier beside the model (chosen).

## Consequences

- A session in a template project has the long context window whatever the person's own `contextTier` is. A long
  session there can use more of the plan than one on the default window, which compacts its history sooner.
- A project gets the setting with its next template update.

## References

- [ADR-0947](0947-coordinators-stay-thin-stages-run-in-fresh-contexts-and-code-does-the-mechanics-and-the-waiting.md):
  the template ships the settings its commands rely on.
- [ADR-0970](0970-each-agent-tool-loads-each-instruction-file-once.md): each agent tool loads each instruction file
  once.
- `.github/copilot/settings.json`
