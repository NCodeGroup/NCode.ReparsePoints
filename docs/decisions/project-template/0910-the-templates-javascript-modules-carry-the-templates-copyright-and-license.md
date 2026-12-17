# 0910. The template's JavaScript modules carry the template's copyright and license

- **Status:** Accepted
- **Date:** 2026-12-13
- **Amends:** 0038

## Context

[ADR-0038](0038-the-templates-scripts-carry-the-templates-copyright-and-license.md) has every script the template
owns carry the template's copyright line and license line, so the code that template updates replace still meets the
OpenSSF Best Practices gold criteria `copyright_per_file` and `license_per_file`. Its first decision names the kinds
of script that carry them, all written with `#` comments: the `.ps1` and `.sh` files in `.template/`, the
`build/*.ps1` scripts, `.claude/hooks/*.sh` and `.githooks/pre-push`. The template also owns JavaScript modules in
`.template/`, such as `check-markdown.mjs` and `answer-claim.mjs`, which its CI and workflows run with Node.js. They
are the template's code under its MIT license as much as its scripts are, and JavaScript has no `#` comment
([#1233](https://github.com/NCodeGroup/project-template/issues/1233)).

## Decision

1. Each `.mjs` module the template owns, in `.template/`, `build/`, `.claude/hooks/` or `.githooks/`, carries the
   template's copyright line and license line as `//` comments: `// Copyright (c) 2026 Marcin Polewski` and
   `// SPDX-License-Identifier: MIT`. They come first in the file, or right after a `#!` line. This amends ADR-0038
   decision 1, whose list names only scripts written with `#` comments.
2. The template's tests check the `.mjs` modules in those folders as they check its other scripts, and fail one that
   lacks either line, as ADR-0038 decision 3 says.

## Options considered

- Leave the modules without the lines. Rejected: every template update replaces them, so a header a project adds is
  discarded, and the modules keep both gold criteria Unmet.
- Write the lines as `/* */` comments. Rejected: `.template/Test-FileHeaders.ps1` writes a JavaScript file's header
  as `//` lines, so the template's modules would read unlike a project's own.
- The template's two lines as `//` comments (chosen): the same text as every other script the template owns, in the
  comment `.template/Test-FileHeaders.ps1` gives JavaScript.

## Consequences

- `.template/Test-FileHeaders.ps1` leaves the modules alone, as it leaves every file in `.template/`, since they
  carry the template's lines rather than the project's.
- `docs/best-practices-criteria.md` counts the modules among the template's scripts toward both criteria.

## References

- `tests/Test-FileHeaders.ps1` in the project template's repository, whose `template-scripts` check reads the modules
- [ADR-0038](0038-the-templates-scripts-carry-the-templates-copyright-and-license.md): the template's scripts carry
  the template's copyright and license.
- NCodeGroup/project-template#1233
