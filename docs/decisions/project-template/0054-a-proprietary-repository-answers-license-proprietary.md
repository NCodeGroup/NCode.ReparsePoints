# 0054. A proprietary repository answers license Proprietary

- **Status:** Accepted
- **Date:** 2026-11-28
- **Amends:** 0020, 0024, and 0027 where a project has it

## Context

[ADR-0024](0024-a-project-is-licensed-under-apache-2-0-unless-it-answers-otherwise.md) makes `license` an SPDX license
expression, Apache-2.0 by default, and blank for no license. A blank answer covers two cases: a project whose owner
hasn't chosen a license yet, and a repository that isn't open source on purpose, such as a private one. Under copyright
law both reserve every right, but a blank answer can't tell a deliberate choice from a forgotten one: for both,
`.template/Update-Project.ps1` and the template's `Adopt-Project.ps1` warn on every run, no license file is written,
and source files get no SPDX line. A repository that is proprietary on purpose needs a statement of it and an answer
that ends the warning ([NCodeGroup/project-template#580](https://github.com/NCodeGroup/project-template/issues/580)).

Constraints found:

- SPDX has no identifier for proprietary code. Its specification reserves the `LicenseRef-` prefix for a license it
  doesn't list, written with letters, digits, `.` and `-` only.
- nuget.org takes a package's license as an SPDX expression or as a license file in the package, `PackageLicenseFile`,
  and only the file form fits a license SPDX doesn't list.
- The OpenSSF Best Practices criteria `floss_license` (passing, MUST) and `floss_license_osi` ask for an open source
  license, so a proprietary project earns no level, and Scorecard's License check finds the file but no approved
  license.
- A license governs reuse of the code. Who may open an issue or a pull request is the `contributions` answer
  ([ADR-0052](0052-each-repository-states-its-contribution-policy-and-the-baseline-enforces-it.md)).

## Decision

1. **`Proprietary` is an answer of its own.** It means every right is reserved on purpose. Blank keeps meaning that no
   license has been chosen yet, and keeps its warning. The answer is matched exactly, as Copier writes it.
2. **`LICENSE.txt` says so.** It reads `Copyright © <author_name>. All rights reserved.` and grants no license to use,
   copy, modify, merge, publish, distribute, sublicense or sell the code without the written permission of
   `<author_name>`, who must be named. It has no year, as the MIT `LICENSE.txt` and the file headers have none, so an
   update never changes it. No `COPYRIGHT.txt` is written, which only Apache-2.0 asks for.
3. **The SPDX line names `LicenseRef-<author>-Proprietary`.** `<author>` is `author_name` with its letters, digits and
   dots kept and each run of anything else made one `-`, so NCode Group's is `LicenseRef-NCode-Group-Proprietary`.
   Copier works it out as the never-asked answer `license_id`, which the C# file header and the documents use, and
   `.template/Test-FileHeaders.ps1` works it out the same way, for its check and for `-Fix`.
4. **A .NET package carries `LICENSE.txt`.** `build/ProjectTemplate.props` sets `PackageLicenseFile` and packs the
   file in place of `PackageLicenseExpression`.
5. **No warning.** The update and the adoption print nothing about a Proprietary answer, with or without its license
   file, and the blank answer's warning names Proprietary as the way to say the rights are reserved on purpose.
6. **The documents say it plainly.** The README's License section says the project is proprietary and that every right
   is reserved; `CONTRIBUTING.md` says a contribution is accepted only on terms agreed in writing; `GOVERNANCE.md` names
   the owner without an SPDX expression; and `docs/best-practices-criteria.md` marks `floss_license` and
   `floss_license_osi` as unmet by choice, with the reason, in place of the blank answer's gap.
7. **The contribution policy stays its own answer.** `Proprietary` sets no `contributions` answer and refuses none:
   the defaults ADR-0052 gives stay, and a proprietary repository that takes outside work, such as one whose
   contributors sign an agreement, can answer `open`.

## Options considered

- **Keep blank for both cases** (rejected): a deliberate choice stays indistinguishable from a forgotten one, and its
  warning can't be silenced.
- **A yes/no `proprietary` question beside `license`** (rejected): two answers that can disagree, as ADR-0024 found
  for a yes/no license question.
- **`LicenseRef-Proprietary` without the author** (rejected): SPDX identifiers are compared across projects, and the
  author tells one owner's reserved code from another's.
- **Make `Proprietary` force `contributions` to `maintainers`** (rejected): it ties reuse to participation, which
  ADR-0052 keeps apart.
- **An explicit `Proprietary` answer with its own license file and identifier** (chosen).

## Consequences

- A proprietary repository answers `.\.template\Update-Project.ps1 -Data @{ license = 'Proprietary' }`: the update
  writes `LICENSE.txt`, stops warning, and, with `file_headers`, `.template/Test-FileHeaders.ps1 -Fix` adds the
  `LicenseRef-` line to each source file.
- Its OpenSSF Best Practices entry stays below passing, and its Scorecard License check below 10, both by choice:
  [ADR-0020](0020-github-projects-are-scored-by-openssf-scorecard.md)'s License row says so for this answer, and
  where a project has record 0027, the SPDX line it describes names the `LicenseRef-` identifier. The criteria page's
  rows follow the answer as [ADR-0025](0025-every-best-practices-criterion-is-mapped-in-a-template-owned-page.md) has
  them, which this record doesn't change.
- A repository that later opens its code changes the answer to an SPDX expression; copies already given out under
  `Proprietary` stay under it.

## References

- [ADR-0020](0020-github-projects-are-scored-by-openssf-scorecard.md): A GitHub project is scored by OpenSSF Scorecard
- [ADR-0024](0024-a-project-is-licensed-under-apache-2-0-unless-it-answers-otherwise.md): A project is licensed under Apache-2.0 unless it answers otherwise
- [ADR-0025](0025-every-best-practices-criterion-is-mapped-in-a-template-owned-page.md): Every Best Practices criterion is mapped in a template-owned page
- [ADR-0052](0052-each-repository-states-its-contribution-policy-and-the-baseline-enforces-it.md): Each repository states its contribution policy, and the baseline enforces it
- [SPDX specification, license expressions and `LicenseRef-`](https://spdx.github.io/spdx-spec/v3.0.1/annexes/spdx-license-expressions/)
- [NuGet, packing a license file](https://learn.microsoft.com/en-us/nuget/reference/msbuild-targets#packing-a-license-expression-or-a-license-file)
- [NCodeGroup/project-template#580](https://github.com/NCodeGroup/project-template/issues/580)
