# Changelog Entries

Each plan writes its changelog entries to a file of its own in this folder instead of editing the changelog, so plans that run at the same time don't conflict on it (the template's ADR-0081 and ADR-0087, in `docs/decisions/project-template/`).

- A plan's file is `changelog.d/<date>-<name>.md`: `<date>` is the day the plan writes it, in UTC, as `yyyyMMdd`, and `<name>` is its branch's name without a leading `worktree-`, with each `/` written as `-`, such as `20261202-issue-42.md`. The date sorts this folder; the branch name keeps the file apart from another plan's.
- It holds the plan's entries under the Keep a Changelog headings `### Added`, `### Changed`, `### Deprecated`, `### Removed`, `### Fixed` and `### Security`, in that order and each once, each entry a `- ` line written as it would be in the changelog, its links relative to the repository's root. In a pre-release project, whose Landing section says `pre-release: untracked`, the file uses only `### Added` and `### Security`, as the changelog's `## [Unreleased]` does there, since it describes the product as it is.
- It has no `##` heading, no version and no link reference definitions.
- Under `release: tag` or `tag+release` in `AGENTS.md`'s Landing section, when the plan's pull request merges, `.template/Publish-Release.ps1` publishes the release with the entries the merge added as its notes, under the version the pull request's `Release:` line names, or the next free one.
- A project without a changelog yet releases from these files all the same: `.template/Publish-Release.ps1` reads a missing changelog as an empty one.
- In a pre-release project, whose Landing section says `pre-release: untracked`, `-Fold` folds no release below 1.0.0: the entry files stay here, each release's notes hold the changelog's `## [Unreleased]` and every entry file, and the plan whose `Release:` line names the first stable version moves every entry into that version's section and deletes the files.
- A release lists its entries in the order their files reached the default branch, whatever the files' names.
- `.template/Publish-Release.ps1 -Fold`, run in a pull request of its own, writes the entries of each published release into the changelog as that release's section and deletes their files. A template update's plan runs it.
- `.template/Publish-Release.ps1 -Notes <version> -OutFile <file>` writes a version's notes by the same rule, from this folder and the changelog, and tags and publishes nothing. A workflow or script of the project's own that publishes a release reads its notes this way, never from the changelog alone, which lacks the entries still in this folder.
- Under `release: none`, no merge makes a release, so `-Fold` also writes each entry file no release published into the changelog's `## [Unreleased]` and deletes it. To release by hand, tag the default branch's commit first, write the release's notes with `-Notes` and publish them, such as with `gh release create <version> --verify-tag --notes-file <file>`, then run `-Fold` in a pull request of its own, which writes the release's section.

This file is template-owned: a template update replaces it.
