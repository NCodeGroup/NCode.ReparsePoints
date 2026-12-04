### Changed

- The repository follows project-template v0.166.0: `.template/Publish-Release.ps1 -Notes <version> -OutFile <file>` writes a version's release notes from `CHANGELOG.md` and `changelog.d/` without tagging or publishing anything, and the comments above the step that reads whether the repository is public, in `scorecard.yml`, `dependency-review.yml` and `tag-release.yml`, say where a project lists its own copies of that step. ([project-template ADR-0087](docs/decisions/project-template/0087-notes-come-from-publish-release-and-release-none-folds-every-entry-file.md))
