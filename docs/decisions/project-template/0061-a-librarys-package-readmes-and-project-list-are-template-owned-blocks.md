# 0061. A library's package readmes and Project list are template-owned blocks

- **Status:** Accepted
- **Date:** 2026-11-29
- **Amends:** 0055

## Context

A .NET library ships a readme in each package: the `README.md` beside the package's project file, which
`build/ProjectTemplate.props` packs and nuget.org shows, or the repository's `README.md` when the package has none.
nuget.org renders only part of the HTML in the repository README's header block, which
[ADR-0055](0055-a-librarys-readme-header-is-a-template-owned-block.md) gives a library, and shows images only from the
hosts it allows, such as `img.shields.io`, `github.com`'s workflow badges and `codecov.io`, and neither
`api.scorecard.dev` nor `bestpractices.dev` (learn.microsoft.com, "Package readme on NuGet.org", read on
2026-11-29); it shows no HTML comment, as NCode.Randomness 1.0.0's readme, which holds `<!-- snippet: … -->` lines,
shows. Every link in the template's `## Project` list points to a file the template writes, and a list each project
keeps by hand drifts from those files. A library may show badges of its own, such as NCodeGroup/Buffers' Codecov
badge, and a line added inside the header block is undone by the next update
([NCodeGroup/project-template#637](https://github.com/NCodeGroup/project-template/issues/637)).

This record amends ADR-0055 in two places: its consequence that the package readme needs a layout of its own, which
that decision doesn't cover, and its option that keeps the `## Project` list the project's own text. Decision 5 below
carries out ADR-0055's fourth decision, which has CI warn about a gap for one template release before a gap fails it,
and applies the same rule to the package header and Project blocks.

## Decision

1. **The package header block.** A package is a `.csproj` outside a folder whose name starts with a dot and outside
   `bin`, `obj` and `node_modules`, whose name doesn't end in `.Tests` and that doesn't set `IsPackable` to `false`;
   its id is its `PackageId`, or else the file's name. Its readme, the `README.md` beside it, opens with the
   `package-header` block: the package id as a `#` title, then one line of Markdown badges, CI, the package's own
   target framework, the documentation site and the license, each only when its answer is set and each linking to an
   absolute address, as NCodeGroup/Randomness's package readmes have them. Below it come what the package is for, how
   to install it and an example, the project's own text.
2. **The Project block.** A library's `## Project` section opens with the `readme-project` block: a link to each file
   the template writes, and to the documentation site and the issues when their answers are set. The project's own
   links go below the block. Only a library gets it; every other project keeps its plain list.
3. **A library's own badges.** They go in a centred paragraph of their own right below the header block, a second
   row under it, and in a package readme on a line of Markdown badges right below the package header block. No answer
   renders them.
4. **Rendering.** `.template/Test-Readme.ps1 -Render`, which `.template/Update-Project.ps1` runs on every update,
   renders each block again between its markers and adds none. `-Fix` also adds the header block at the top of a
   `README.md` or package readme without one, and the Project block right below a `## Project` heading without one;
   it writes no missing package readme, which needs the project's own words.
5. **CI.** A library's CI runs `.template/Test-Readme.ps1` without `-WarnOnly`: a gap in `README.md`'s header block,
   `repository` answer or sections fails it, and the check ends with a line that names the fix. A gap in a package
   readme or in the Project block is a warning for one template release, as ADR-0055's were, then it fails CI too,
   which [NCodeGroup/project-template#647](https://github.com/NCodeGroup/project-template/issues/647) tracks.

## Options considered

- Render a coverage badge from an answer (rejected): badges differ by library, and an answer per badge doesn't scale.
- The root header's HTML in the package readme (rejected): nuget.org renders only part of it.
- A package readme the template writes whole (rejected): what a package is for and its example are the project's.
- Blocks with a centred paragraph for the library's own badges, and the Project block (chosen).

## Consequences

- Every package's readme opens the same way, and its badges stay right as the answers change.
- A library whose `README.md` doesn't follow ADR-0055's layout fails CI until `-Fix` and a `/plan-template-update`
  step bring it to the layout.
- Adopting the package header and Project blocks is a plan step, never an update's: an update adds no block.

## References

- [ADR-0055](0055-a-librarys-readme-header-is-a-template-owned-block.md): A library's README header is a template-owned block
- [learn.microsoft.com, "Package readme on NuGet.org"](https://learn.microsoft.com/en-us/nuget/nuget-org/package-readme-on-nuget-org)
- The template's `template/README.md.jinja`, `.template/Test-Readme.ps1`, `.template/Update-Project.ps1` and
  `build/ProjectTemplate.props`
- [NCodeGroup/project-template#610](https://github.com/NCodeGroup/project-template/issues/610),
  [#611](https://github.com/NCodeGroup/project-template/issues/611),
  [#612](https://github.com/NCodeGroup/project-template/issues/612) and
  [#637](https://github.com/NCodeGroup/project-template/issues/637)
- [NCodeGroup/project-template#647](https://github.com/NCodeGroup/project-template/issues/647)
