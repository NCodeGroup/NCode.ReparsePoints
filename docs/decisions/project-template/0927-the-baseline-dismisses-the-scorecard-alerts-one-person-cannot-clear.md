# 0927. The baseline dismisses the Scorecard alerts one person can't clear

- **Status:** Accepted
- **Date:** 2026-12-22
- **Amends:** 0035

## Context

With one writer, three of Scorecard's checks can't reach 10, and `tools/Dismiss-ScorecardAlerts.ps1` dismisses their
code scanning alerts as won't fix, each with a standard comment
([ADR-0035](0035-a-sole-maintainer-dismisses-the-scorecard-alerts-one-person-cannot-clear.md)). ADR-0035 decision 2 has
`tools/Set-RepositoryBaseline.ps1` end the run for such a repository with a notice that names the helper, and its
decision 1 has a person run it with `-WhatIf` first. The baseline prints that notice on every run, for each public
repository with one writer, also once every alert is dismissed, and each asks a person for a command whose result the
records already settle ([#1579](https://github.com/NCodeGroup/project-template/issues/1579)).

## Decision

1. **The baseline runs the helper itself.** For a public repository with one writer it ends the run with
   `tools/Dismiss-ScorecardAlerts.ps1 -Repo <owner>/<name>`, in a process of its own, and names each alert it dismissed,
   or prints `already set` when there was none. It prints no notice that asks a person to run the helper.
2. **`-WhatIf` shows it.** The baseline passes `-WhatIf` on, names each alert the helper would dismiss, and writes
   nothing.
3. **A failure there never fails the run.** Alerts the helper can't read, and a dismissal GitHub refuses, are reported
   as `not available` with the reason, as the baseline reports a security setting.
4. The helper decides what it dismisses, as ADR-0035 and
   [ADR-0086](0086-a-token-permissions-alert-for-a-write-the-scorecard-record-lists-is-dismissed.md) say, the
   Token-Permissions alerts included. It also runs alone, such as for a repository with two writers. This amends
   ADR-0035 decision 1, whose `-WhatIf` run first is the baseline's own, and replaces its decision 2.

## Options considered

- Keep the notice. Rejected: it asks for the same command in each repository, on every run.
- Print the notice only while an alert is open. Rejected: a person still runs a command that decides nothing new.
- Move the helper's code into the baseline. Rejected: the helper also serves repositories with two writers and the
  adoption checklist, so two copies of its rules would drift.
- Run the helper from the baseline (chosen).

## Consequences

- A run of the baseline dismisses the alerts, so whoever runs it needs the `security_events` scope, part of `repo`.
  Without it the run says so and goes on.
- `-All` dismisses them in every public repository with one writer; `-All -WhatIf` lists them first.
- Once a second person has write access, the dismissed Branch-Protection alert is reopened by a person, as ADR-0035
  says.

## References

- `tools/Set-RepositoryBaseline.ps1`, `tools/Dismiss-ScorecardAlerts.ps1` and `tests/Test-RepositoryBaseline.ps1` in the
  project template's repository
- [ADR-0035](0035-a-sole-maintainer-dismisses-the-scorecard-alerts-one-person-cannot-clear.md): A sole maintainer
  dismisses the Scorecard alerts one person can't clear
- [ADR-0086](0086-a-token-permissions-alert-for-a-write-the-scorecard-record-lists-is-dismissed.md): A
  Token-Permissions alert for a write the Scorecard record lists is dismissed
- [NCodeGroup/project-template#1579](https://github.com/NCodeGroup/project-template/issues/1579)
