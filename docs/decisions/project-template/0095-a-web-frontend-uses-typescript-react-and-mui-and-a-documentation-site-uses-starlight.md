# 0095. A web frontend uses TypeScript, React and MUI, and a documentation site uses Starlight

- **Status:** Accepted
- **Date:** 2026-12-06

## Context

A project of any stack can ship a web frontend: an application, a page a release ships, or a documentation site. Without
a standard, each plan chooses a stack for it, such as plain JavaScript and hand-written HTML for one page, and each
project's pages build, test and look different, so a person or an agent who knows one learns the next from the start.
NCodeGroup/Identity's frontend is written in TypeScript with React and MUI, built with Vite, tested with Vitest and
type-checked with `tsc --noEmit` in CI. NCodeGroup/docs holds the toolchain NCode's documentation sites are built with,
Astro Starlight. NCodeGroup/brand releases NCode's marks with a manifest of their SHA-256 hashes, which a consumer
checks the files it vendors against, as
[ADR-0048](0048-the-template-owns-ncodegroup-png-and-takes-it-from-a-brand-release.md) has the template do for its
package icon. NCode's names and marks are reserved to NCode Group.

[ADR-0021](0021-tooling-is-written-in-nodejs-then-go-then-powershell.md) sets the language of a project's tooling: its
scripts, generators, checks and helpers, which are not what the project ships.

## Decision

A project that ships a web frontend builds it on the stack this record names for its kind. The template generates no
frontend: a project adds one when it needs it.

1. **An application or a page a project ships** is written in TypeScript with React and MUI, built with Vite, tested
   with Vitest and type-checked with `tsc --noEmit` in CI, as NCodeGroup/Identity's frontend is. It loads nothing from
   another site at run time: its packages are bundled into the build, and its fonts are bundled or the system's.
2. **A project's documentation site** is built with the NCodeGroup/docs toolchain, Astro Starlight.
3. **Its look:** a project whose author is NCode Group themes the frontend from files vendored from a tagged
   NCodeGroup/brand release and checked against that release's manifest. Any other project uses MUI's own theme, or
   Starlight's own for a documentation site, and no NCode name or mark.
4. **In a project of any stack:** a project whose `stack` isn't `node`, such as a .NET project or an `other` project
   written in assembly, answers `uses_node`, installs the frontend's packages with pnpm, the template's Node.js package
   manager, as the template's decision record on Node.js packages says, which a project gets with `uses_node`, and runs
   the frontend's build and tests from the project's own build and test commands, so its gate and CI run them.
5. **Tooling is not a frontend:** this stack is for what a project ships. A project's scripts stay as ADR-0021 says,
   plain `.mjs` ES modules where Node.js fits, never TypeScript, React or a Vite build.

## Options considered

- A stack chosen per project or per plan. Rejected: each frontend builds, tests and looks different, and every plan
  argues the choice again.
- Plain JavaScript and hand-written HTML. Rejected: no type check and no component tests, and each page repeats its
  markup and styles.
- Another framework, such as Vue, Svelte or Angular, or another component library. Rejected: NCodeGroup/Identity's
  frontend runs on React and MUI, and a second stack doubles what NCode's projects keep current.
- React for documentation sites too. Rejected: Starlight gives a documentation site search, navigation and Markdown
  pages that an application would build by hand, and NCode's documentation sites are built with it.
- TypeScript, React and MUI for an application or a page, Starlight for a documentation site, and NCodeGroup/brand's
  look for NCode Group's projects alone (chosen).

## Consequences

- A plan for a page, an application or a documentation site builds on this stack instead of choosing one;
  `/plan-feature` and `/decompose-issue` name this record.
- A project of another stack that adds a frontend gets Node.js, nvs and pnpm through `uses_node`, and its build and test
  commands run the frontend's.
- A frontend makes no request to another site at run time, so it works offline and under a strict content security
  policy, and its bundle carries its fonts.
- An existing project's pages and sites keep their stack until an issue of their own moves them.
- Smells: a frontend that loads a script, a style or a font from a CDN, and a project not of NCode Group that shows an
  NCode mark.

## References

- [ADR-0021](0021-tooling-is-written-in-nodejs-then-go-then-powershell.md): Tooling is written in Node.js, then Go, then PowerShell
- [ADR-0048](0048-the-template-owns-ncodegroup-png-and-takes-it-from-a-brand-release.md): The template owns NCodeGroup.png and takes it from a brand release
- [NCodeGroup/Identity](https://github.com/NCodeGroup/Identity), [NCodeGroup/docs](https://github.com/NCodeGroup/docs)
  and [NCodeGroup/brand](https://github.com/NCodeGroup/brand)
- [Astro Starlight](https://starlight.astro.build/), [MUI](https://mui.com/), [Vite](https://vite.dev/) and
  [Vitest](https://vitest.dev/)
