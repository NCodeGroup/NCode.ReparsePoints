# 0928. The baseline sets CodeQL's languages where its default setup analyzes none

- **Status:** Accepted
- **Date:** 2026-12-22
- **Amends:** 0030

## Context

GitHub can report CodeQL's default setup as configured with no language, such as where an organization's security
configuration turned it on before any setup ran. CodeQL then runs on no pull request, so
`tools/Set-RepositoryBaseline.ps1` adds no code-scanning rule, or warns that a kept one blocks every merge, and asks a
person to set the languages in the repository's settings ([ADR-0030](0030-the-code-scanning-rule-is-added-only-where-codeql-analyzes-a-language.md)).

ADR-0030 rejected naming the languages in the baseline's update, since the script would guess which of them CodeQL
supports, and deferred starting a setup run, since nothing showed that an update sets a language up. GitHub's REST
reference now gives both answers: the update takes `state` and a `languages` list of nine names, and answers 202 with
the id of the setup run it starts ("Update a code scanning default setup configuration", read 2026-12-22), and
`repos/<owner>/<name>/languages` lists the languages GitHub finds in a repository. No repository of the organization
was left in that state on 2026-12-22 to try the update on, so its effect there is not confirmed.

## Decision

1. **The baseline names the languages.** Where the default setup is configured and lists no language, and no workflow of
   the default branch runs CodeQL on pull requests, it sends `state` `configured` with those of the nine that GitHub
   finds in the repository, C and C++ as `c-cpp`, Java and Kotlin as `java-kotlin`, and JavaScript and TypeScript as
   `javascript-typescript`, and `actions` where the default branch has a workflow file.
2. **It waits for GitHub's answer.** It reads the setup up to 12 times, `-SetupPause` seconds, 15 by default, before
   each, and goes on once the setup lists a language: only GitHub's answer, never the update alone, adds the
   code-scanning rule, as ADR-0030 decides it, in the same run.
3. **What it can't set, it says.** Where the languages or the workflows can't be read, CodeQL supports none of the
   languages, GitHub refuses the update or the setup lists none after the last read, the run names the reason, adds no
   rule and goes on. A kept rule stays, with the warning that every pull request stays blocked. `-WhatIf` names the
   languages and writes nothing.
4. This amends ADR-0030 decisions 1 and 2, whose fix in the repository's settings a run now names only where it
   couldn't set the languages itself, and takes up its options "Name the languages in the baseline's update" and
   "Start a setup run".

## Options considered

- Keep asking a person. Rejected: every such repository needs the same two steps, the settings page and a second run.
- Send `state` alone, so GitHub detects the languages. Rejected: the setup already reads as configured, so nothing shows
  that the update would start a run.
- Add the rule right after the update. Rejected: a setup run that fails for every language leaves the setup with none,
  and the rule would then block every merge.
- Name the languages, then wait for GitHub to list one (chosen).

## Consequences

- A new or adopted repository gets its code-scanning rule in one run, which can take about three minutes longer there.
- A language added to the repository later isn't in the list the baseline sent; GitHub or a person adds it to the setup,
  since the baseline changes only a setup that lists none.
- If GitHub accepts the update and still lists no language, the run ends as it did before, with no rule and the reason.

## References

- `tools/Set-RepositoryBaseline.ps1` and `tests/Test-RepositoryBaseline.ps1` in the project template's repository
- [Update a code scanning default setup configuration](https://docs.github.com/en/rest/code-scanning/code-scanning#update-a-code-scanning-default-setup-configuration)
  and [List repository languages](https://docs.github.com/en/rest/repos/repos#list-repository-languages), GitHub's REST
  API, read 2026-12-22
- [ADR-0030](0030-the-code-scanning-rule-is-added-only-where-codeql-analyzes-a-language.md): The
  code-scanning rule is added only where CodeQL analyzes a language
- [NCodeGroup/project-template#1582](https://github.com/NCodeGroup/project-template/issues/1582)
