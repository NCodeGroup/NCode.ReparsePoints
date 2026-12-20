# 0087. A version's notes come from Publish-Release.ps1, and under release: none the fold takes in every entry file

- **Status:** Accepted
- **Date:** 2026-12-03
- **Amends:** 0081

## Context

[ADR-0081](0081-changelog-entries-are-a-file-per-plan-and-the-merge-settles-the-version.md) left one reader that turns
entry files into notes, `.template/Publish-Release.ps1`, which applies its decision 3 only when it publishes the GitHub
release itself (`release: tag+release`), and one writer of the changelog, `-Fold`, which writes a section only for a
version tag whose entries are still in files. Three projects updating from v0.162.0 to v0.165.0 found the gaps:

- NCodeGroup/brand (`release: tag`, pre-release) writes its notes in its own `publish.yml` with
  `tools/release-notes.mjs` from `CHANGELOG.md`, and had to copy decision 3, ordering the files by name where decision 3
  orders them by when they reached the default branch
  ([#773](https://github.com/NCodeGroup/project-template/issues/773)).
- NCodeGroup/identity-platform (`release: none`, tagged by hand) moved `## [Unreleased]` into a section before tagging,
  and nothing said how a hand release gets its notes once they are files
  ([#772](https://github.com/NCodeGroup/project-template/issues/772)).
- NCodeGroup/.github (`release: none`, never tagged) has no tag to move its files, so `CHANGELOG.md` stops at the update
  and `-Fold -WhatIf` always prints `Nothing to fold.`, so no template update folds
  ([#771](https://github.com/NCodeGroup/project-template/issues/771)).

## Decision

1. Notes: `.template/Publish-Release.ps1 -Notes <version> -OutFile <file>` writes the version's notes by decision 3 and
   tags and publishes nothing, under any release policy. It reads at the commit of the version's tag when the clone has
   it, else at `-Commit`; the clone's own tags count (a checkout with `fetch-depth: 0` has them); empty notes fail. A
   project's own publishing workflow, and a person who releases by hand, read a release's notes this way, never from the
   changelog alone and never with a copy of the rule.
2. The update that adds `changelog.d/README.md` names each tracked script or workflow of the project's own (`.yml`,
   `.yaml`, `.ps1`, `.psm1`, `.sh`, `.js`, `.mjs`, `.cjs`, `.ts`, `.mts`, `.py`, outside `.template/` and the template's
   files) whose text has `[Unreleased]`, and says to read the notes with `-Notes`. When the project's files can't be
   listed, it says so and names `-Notes` all the same.
3. Under `release: none` plans still write entry files, and `changelog-entries` stays `files`: plans that run at once
   conflict on `[Unreleased]` under every policy.
4. Under `release: none`, `-Fold` also takes in each entry file no release published, one HEAD has and the newest
   counted version tag's commit lacks (no tag below 1.0.0 counts in a `pre-release: untracked` project), merges it into
   `## [Unreleased]` under one heading per group, in the order the files reached the default branch, and deletes it. A
   template update's plan runs it whenever `-Fold -WhatIf` names something, and a person may run it at any time, in a
   pull request of its own. Under `tag` and `tag+release` the fold is unchanged: an untagged entry file is the next
   release's notes.
5. A hand release under `release: none` tags the default branch's commit, writes its notes with `-Notes` and publishes
   them (such as `gh release create <version> --verify-tag --notes-file <file>`), then runs `-Fold` in a pull request of
   its own, which writes the release's section from the entry files and `[Unreleased]` lines the tag took in, whichever
   an earlier fold moved.
6. Under `release: none` the update notice says 3 to 5 instead of naming a merge's release and a `Release:` line;
   `changelog.d/README.md` says them too. A project without `AGENTS.md`, or whose Landing section has no `release:`
   line, is under `release: none`: its update notice says 3 to 5, and `-Notes` and `-Fold` run as they do under
   `release: none`.

## Options considered

- `changelog-entries: changelog` under `release: none`. Rejected: plans conflict on `[Unreleased]` again, which is
  ADR-0081's reason, and a project that moves to `tag` would switch layouts.
- Record that such a project's changelog is `changelog.d/` plus `CHANGELOG.md`. Rejected: the changelog never catches
  up, and every reader of it misses each plan since the update.
- Fold untagged files into `[Unreleased]` under every release policy. Rejected: under `tag` and `tag+release` they are
  already the next release's notes, and [#771](https://github.com/NCodeGroup/project-template/issues/771) leaves those
  policies as they are.
- Each project copies decision 3 into its own tool. Rejected: copies drift, as brand's orders by name.
- `-Notes` reads the remote's tags. Rejected: a private repository's workflow would need credentials for
  `git ls-remote`, and `-Find` and `-Fold` already count the clone's.
- `-Notes` and the fold under `release: none` (chosen).

## Consequences

- A project's own publishing workflow calls `-Notes` and drops its copy of the rule.
- A `release: none` project's changelog catches up at each fold.
- A hand release's notes exist as soon as it is tagged.
- Under `release: none` the fold writes `[Unreleased]`, while a plan's pull request still only adds an entry file, so
  the two never conflict.
- An entry file that an older plan's untagged section released stays in `changelog.d/` under every policy until a person
  moves it, as ADR-0081 says.

## References

- `.template/Publish-Release.ps1`, `.template/Update-Project.ps1` and `changelog.d/README.md`
- [ADR-0081](0081-changelog-entries-are-a-file-per-plan-and-the-merge-settles-the-version.md): A plan's changelog entries are a file of its own, and its merge settles its version
- [#771](https://github.com/NCodeGroup/project-template/issues/771),
  [#772](https://github.com/NCodeGroup/project-template/issues/772) and
  [#773](https://github.com/NCodeGroup/project-template/issues/773)
