# 0055. A library's README header is a template-owned block

- **Status:** Accepted (amended by 0061)
- **Date:** 2026-11-28

## Context

A .NET library's root `README.md` is the page GitHub shows first, and every NCode library should open it the same
way: the package icon, the title, the one-sentence description and one row of badges, then the same sections in the
same order. NCodeGroup/Randomness's README is the model. `README.md` is project-owned: `copier.yml` lists it under
`_skip_if_exists`, so the template writes it once and no update touches it. Each library's header was written by hand,
and the badge URLs, which name the repository, the package and the main project's file, drifted between libraries and
from the answers they come from.

## Decision

1. A project-owned file can hold a block that the template owns, between a line `<!-- template:<name> -->` and a line
   `<!-- /template:<name> -->`. Each update renders the block again from the answers and leaves every other line of the
   file as it is. A file without the markers is never edited by an update.
2. A .NET library's `README.md` (`stack: dotnet`, `nuget_package: true`) opens with the `readme-header` block: the
   package icon, the title, the description, and one centred row of badges: NuGet version and downloads, CI, the target
   framework read from the main project's file, the documentation site, the license, OpenSSF Scorecard and, once
   `best_practices_project` is answered, OpenSSF Best Practices, the badge
   [ADR-0025](0025-every-best-practices-criterion-is-mapped-in-a-template-owned-page.md) asks a project to show. The icon
   is the `package_icon` answer, by default `NCodeGroup.png`, which
   [ADR-0048](0048-the-template-owns-ncodegroup-png-and-takes-it-from-a-brand-release.md) makes template-owned. Each
   badge appears only when its answer is set. Only the main package gets a version badge. Below the block come a few paragraphs on what the library is for, then
   `## Installation`, `## Quick start` and `## Usage`, the project's own sections, and `## Project`.
3. The header reads three answers a library is asked for: `repository`, the GitHub repository as `Owner/Name`;
   `docs_url`, the documentation site, or blank; and `main_project`, the main package's project file, by default
   `src/<project_name>/<project_name>.csproj`, whose file name is the package id. `.template/Update-Project.ps1`, the
   template's `Adopt-Project.ps1` and the template's `New-Project.ps1 -CreateRemote -Owner` fill `repository` from the
   GitHub origin when the answers have none.
4. `.template/Test-Readme.ps1`, which a library's CI runs, checks that the block is there, that it matches what the
   answers render, that `repository` is answered, and that the four sections are there in that order, naming each gap.
   Its `-Fix` renders the block again, or puts it at the top of a README without one; the update runs it on a README that
   has the markers. CI runs it with `-WarnOnly` for one template release, then a gap fails CI, so every library has one
   update to adopt the layout first. The check is PowerShell, like the other checks in `.template/`, as
   [ADR-0021](0021-tooling-is-written-in-nodejs-then-go-then-powershell.md) allows where Node.js isn't sure to be
   there: a .NET project has it only with `uses_node`.
5. A library's README that doesn't follow the layout yet is brought to it by a plan, never by the update itself:
   `Update-Project.ps1` and the template's `Adopt-Project.ps1` name its gaps, and `/plan-template-update`, or the adoption's
   `/plan-migration` request, adds the step that moves its old title, description and badges into the block and adds or
   reorders the sections, keeping the project's own text.

## Options considered

- A check alone, which never edits the README. Rejected: it names a drifted badge URL but leaves every library to fix it
  by hand.
- A generated block and a check (chosen). The badge URLs stay right in every library, at the cost of this exception to
  `README.md` being project-owned, which the markers keep to the lines between them.
- One version badge for each package of a library. Rejected: Randomness has four packages and shows only the main one's,
  which keeps the row to one line.
- The `## Project` list as a second block, since every link in it points to a template file. Not yet: the list stays
  the project's text, written once.

## Consequences

- A hand edit inside the block is undone by the next update; a change to the header belongs in the answers, set with
  `.\.template\Update-Project.ps1 -Data`, or in the template.
- The package readme, `src/<package>/README.md`, which nuget.org shows, renders only part of the header's HTML and needs
  a layout of its own; this decision doesn't cover it.
- Every project gets this record; only a .NET library gets the block and the check.

## References

- [ADR-0021](0021-tooling-is-written-in-nodejs-then-go-then-powershell.md): Tooling is written in Node.js, then Go, then PowerShell
- [ADR-0025](0025-every-best-practices-criterion-is-mapped-in-a-template-owned-page.md): Every Best Practices criterion is mapped in a template-owned page
- [ADR-0048](0048-the-template-owns-ncodegroup-png-and-takes-it-from-a-brand-release.md): The template owns NCodeGroup.png and takes it from a brand release
- The template's `copier.yml`, `template/README.md.jinja`, `.template/Test-Readme.ps1` and `.template/Update-Project.ps1`
- [NCodeGroup/project-template#600](https://github.com/NCodeGroup/project-template/issues/600)
