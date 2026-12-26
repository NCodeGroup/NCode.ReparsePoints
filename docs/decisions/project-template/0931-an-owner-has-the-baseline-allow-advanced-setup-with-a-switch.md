# 0931. An owner has the baseline allow advanced setup with a switch

- **Status:** Accepted
- **Date:** 2026-12-23
- **Amends:** 0044 and 0052

## Context

`.github/workflows/codeql.yml` uploads its results only once CodeQL's default setup is off, and an organization's code
security configuration that enables default setup without allowing advanced setup refuses that turn-off
([ADR-0044](0044-a-fork-pull-request-merges-without-a-bypass.md)). `tools/Set-RepositoryBaseline.ps1 -OrganizationPolicy`
names each such configuration, and an owner then finds the setting on the organization's settings pages.

`PATCH orgs/<org>/code-security/configurations/<id>` writes it. But the setting covers every repository the
configuration applies to, and `-OrganizationPolicy` changes no code security configuration, as its help says.

## Decision

1. **A switch asks for the write.** `-AllowAdvancedSetup`, only with `-OrganizationPolicy`, has the run allow advanced
   setup in each configuration the report names. Without it the report writes nothing, as before, and leaves the exit
   code, and its line gives the command with the switch.
2. **Only the organization's own.** GitHub refuses the write for a configuration of its own or of an enterprise, so the
   run writes one only where its `target_type` is `organization`, and names the others.
3. **Nothing else changes.** GitHub's documentation doesn't say that a field left out of the update keeps its value. The
   run sends the code scanning options as it read them, with `allow_advanced` on, reads the configuration again, and
   fails, naming the field, where its default setup or its enforcement changed.
4. **With the switch, a failure counts.** A refused read or write exits 1, HTTP 409, which GitHub answers while other
   configuration work runs, says to try again later, and `-WhatIf` says what would be set.
5. **This amends two records.** In ADR-0044's Consequences, "`-OrganizationPolicy` names each such configuration."
   becomes "`-OrganizationPolicy` names each such configuration, and with `-AllowAdvancedSetup` sets each one the
   organization owns to allow advanced setup, changing nothing else in it." ADR-0052 decision 10 gains at its end: "A
   code security configuration isn't one of these controls: a run changes one only with `-AllowAdvancedSetup`, which an
   owner passes for that purpose."

## Options considered

- Keep the report alone. Rejected: the API can make the change, and the settings page is easy to miss.
- Write on every `-OrganizationPolicy` run. Rejected: a repeat of a known command would change security settings of the
  whole organization unasked.
- Write from a repository's own run. Rejected: one repository's run would change every repository's settings.
- Write only with a switch (chosen).

## Consequences

- An owner fixes a refusing configuration with one command, and the next run of each repository turns its default setup
  off.
- ADR-0052's rejected option, changing each hardening control that has an API, stays rejected: such a change can lock
  members out or stop workflows, while allowing advanced setup turns nothing off by itself.
- The write needs an administrator or security manager of the organization and the `write:org` scope, which `admin:org`
  includes. It was not tried when this was decided, so an owner's first run confirms its effect.

## References

- `tools/Set-RepositoryBaseline.ps1` and `tests/Test-RepositoryBaseline.ps1` in the project template's repository
- [Update a code security configuration](https://docs.github.com/en/rest/code-security/configurations#update-a-code-security-configuration),
  GitHub's REST API, read 2026-12-23
- [ADR-0044](0044-a-fork-pull-request-merges-without-a-bypass.md): A fork pull request merges without a bypass
- [ADR-0052](0052-each-repository-states-its-contribution-policy-and-the-baseline-enforces-it.md): Each repository states
  its contribution policy, and the baseline enforces it
- [NCodeGroup/project-template#1583](https://github.com/NCodeGroup/project-template/issues/1583)
