# 0948. Copilot CLI's co-author trailer stays off too

- **Status:** Accepted
- **Date:** 2026-12-26
- **Amends:** 0018

## Context

[ADR-0018](0018-agent-attribution-is-avoided-not-enforced.md) decision 1 names the settings that keep agent
attribution off: `attribution` in `.claude/settings.json` and `git.addAICoAuthor` in `.vscode/settings.json`.
[ADR-0947](0947-coordinators-stay-thin-stages-run-in-fresh-contexts-and-code-does-the-mechanics-and-the-waiting.md)
decision 8 gives every project `.github/copilot/settings.json` with `includeCoAuthoredBy` set to `false`, so Copilot
CLI adds no `Co-authored-by: Copilot` trailer, and ADR-0018's list doesn't name it.

## Decision

1. This adds to ADR-0018 decision 1: "`includeCoAuthoredBy` in `.github/copilot/settings.json` stays off too."
2. The rest of ADR-0018 holds for it: nothing enforces the setting, and a trailer that gets through stays.

## Options considered

- Leave ADR-0018's list as it is, since ADR-0947 already sets the value. Rejected: a reader of the attribution
  record would miss one of the settings that keep attribution off.
- Amend ADR-0018 (chosen).

## Consequences

- The attribution rule in `.github/instructions/project-template.instructions.md` names the same three settings as
  the records.

## References

- [ADR-0018](0018-agent-attribution-is-avoided-not-enforced.md): agent attribution is avoided, not enforced.
- [ADR-0947](0947-coordinators-stay-thin-stages-run-in-fresh-contexts-and-code-does-the-mechanics-and-the-waiting.md):
  the template ships the settings its commands rely on.
- `.github/copilot/settings.json`
- [#1835](https://github.com/NCodeGroup/project-template/issues/1835)
