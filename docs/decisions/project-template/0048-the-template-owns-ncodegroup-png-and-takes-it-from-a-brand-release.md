# 0048. The template owns NCodeGroup.png and takes it from a brand release

- **Status:** Accepted
- **Date:** 2026-11-28

## Context

A .NET library whose `package_icon` answer is `NCodeGroup.png`, the default for the author NCode Group, gets the
template's package icon at its root, and NuGet shows it beside every package the library publishes. The file was
project-owned: written once when the project was created and never touched by an update. A library set up from an
older template version kept whichever icon that version wrote, so NCode's packages showed different icons on nuget.org
until someone copied the new file over each library's copy by hand.

The template's own copy came from a logo kit in the template's repository. NCodeGroup/brand now draws every NCode mark
from one source (its ADR-1007) and releases them with a `manifest.json` of SHA-256 hashes and a build provenance
attestation (its ADR-1001 and ADR-1009), and the two kits had started to drift.

## Decision

1. `NCodeGroup.png` is template-owned: every update replaces a library's copy with the template's, as it does any other
   template-owned file. A library that wants an icon of its own names a file of its own in `package_icon`, or keeps its
   own `NCodeGroup.png` by naming it in the `project_owned_files` answer.
2. The update refreshes a file that an earlier version kept from updates through `_skip_if_exists`, whether the entry
   started with `/` or not: it resets the file to the project's version before Copier runs, so Copier replaces it
   instead of carrying the project's copy over as a local edit, and lists it as refreshed when that discards a copy of
   the project's own. It compares the files by their bytes, since `NCodeGroup.png` isn't text.
3. The template's `template/NCodeGroup.png` is NCodeGroup/brand's `logo/ncode/nuget/ncode-nuget-tile-blue.png`,
   vendored from a tagged release with the `vendor-brand.mjs` that release ships, a Node.js script as ADR-0021 has
   tooling written, and pinned in the template repository's `brand.lock.json`. The template repository draws no mark,
   and its CI checks the icon and the script against the lock; NCodeGroup/brand's own tests cover the script's
   `--update`, its attestation check and its refusals.

## Options considered

- Keep the icon project-owned and tell each library to copy the new one. Rejected: nothing makes it happen, so the
  icons drift, as they did.
- Have the update download the icon from NCodeGroup/brand's newest release. Rejected: it puts a network call and a
  second source of versions in every update, while the template's own release already names the icon it ships.
- Make the file template-owned and take it from a brand release in the template's repository (chosen). An update
  brings the icon the template's version pins, as it brings every other template-owned file.

## Consequences

- The first update to a version with this decision replaces a library's `NCodeGroup.png`, an older icon or one of its
  own alike; the update lists it, and `project_owned_files` keeps a library's own.
- A new icon reaches libraries through a template release that moves `brand.lock.json` to a newer brand release.
- A project whose `package_icon` names another file is unaffected.

## References

- [ADR-0021](0021-tooling-is-written-in-nodejs-then-go-then-powershell.md): Tooling is written in Node.js, then Go, then PowerShell
- [NCodeGroup/brand ADR-1001](https://github.com/NCodeGroup/brand/blob/main/docs/decisions/1001-consumers-vendor-files-from-a-tagged-release-and-check-their-hashes.md)
  and [ADR-1007](https://github.com/NCodeGroup/brand/blob/main/docs/decisions/1007-every-ncode-marks-kit-is-drawn-here-by-one-kit-writer.md)
- The template's `copier.yml` and `.template/Update-Project.ps1`
- [NCodeGroup/brand#43](https://github.com/NCodeGroup/brand/issues/43)
