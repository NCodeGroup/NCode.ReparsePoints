# 0978. Commit subjects and pull request titles follow Conventional Commits

- **Status:** Accepted
- **Date:** 2026-12-31

## Context

Commit subjects in the template and in the projects made from it have no shared shape, such as `Update NCode Review to v1.12.2` beside `Plan step 8: Record ADR-0969`. A reader of `git log` can't tell a feature from a fix or a chore, and nothing can group a release's changes by kind.

[Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/) gives the subject a type, an optional scope and a description: `type(scope): description`. Two things limit a change. The template's workflow and scripts write subjects that other scripts parse: `Plan: <title>`, `Plan step N: <title>`, `Re-plan step N: <title>`, `Record decision: <title>`, `Create project from project-template <version>`, `Update from project-template <version>`, `Adopt project-template <version>` and `Reset template-owned files`; about twenty suites pin them, and a project that updates from an older version runs older scripts that write the old ones. And pull requests merge by merge commit or by rebasing, never by squashing (ADR-0013), so a pull request's title reaches the default branch only inside GitHub's `Merge pull request` subject.

## Decision

1. The first line of every commit message is `type(scope)!: description`. The type is one of `build`, `chore`, `ci`, `docs`, `feat`, `fix`, `perf`, `refactor`, `revert`, `style` or `test`; the scope is optional and holds lowercase letters, digits, `.`, `/` and `-`; the description is not empty; the whole line has at most 100 characters. The body and the footers are free. An `!` and a `BREAKING CHANGE` footer are allowed and never required: a pre-release project has none (ADR-0015).
2. Git's own subjects pass unchecked: `Merge `, `Revert "`, `fixup! `, `squash! ` and `amend! `.
3. Until a later record moves them (tracked in [NCodeGroup/project-template#2051](https://github.com/NCodeGroup/project-template/issues/2051)), the subjects the workflow and scripts write and parse pass too: `Plan: `, `Plan step N: `, `Re-plan step N`, `Record decision: `, `Create project from project-template `, `Update from project-template `, `Adopt project-template ` and `Reset template-owned files`. The move is phased: the writers write conventional subjects while every reader accepts both, then the list shrinks.
4. `.githooks/commit-msg` runs `.template/check-commit-message.mjs` and refuses a commit whose first line doesn't pass, with the reason and the format. It is fail-open: when Node.js or the checker is missing, or the checker fails to run (an exit code other than 0 and 1), it prints a notice and lets the commit through, since it enforces style and, unlike `pre-push`, protects nothing. `git commit --no-verify` skips it. No CI check or ruleset requires it.
5. A pull request's title has the same format. The Landing key `pr-format` names the `## Pull requests` section of `AGENTS.md` that says so, and `/ship-plan` and `/run-issues` write the title as it says. A new project's `AGENTS.md` has that key and section; a project's own `AGENTS.md` is its own, so an update doesn't add them.

## Options considered

- Change the writers' subjects now, to `chore(plan): ...`. Rejected: it changes the commands, about 50 generated copies and about twenty suites at once, and breaks a project that updates from an older version, whose scripts and parsers still use the old subjects.
- A type for each plan step, such as `feat` or `fix`. Rejected: it asks a smaller model that follows a plan literally to decide a type, and `Plan step N:` already says what the commit is.
- A required CI check on every commit. Rejected: it changes every project's ruleset and `required_checks`, and a merge commit and a bot's commit would need exceptions. ADR-0018 left what a tool adds to a commit unchecked for the same reason.
- A hook that only warns. Rejected: a warning scrolls past and the habit never forms.
- A hook that fails closed without Node.js. Rejected: a commit would fail on a machine where only the style check can't run.
- Dependabot's `commit-message.prefix`. Left to a plan of its own, [NCodeGroup/project-template#2053](https://github.com/NCodeGroup/project-template/issues/2053): `code-review-auto-merge.yml` and ADR-0041 match its pull request titles.

## Consequences

- Existing commits stay as they are, and nothing rewrites history.
- The hook runs only in a clone whose `core.hooksPath` names `.githooks`, as `pre-push` does; a clone with hooks of its own, such as pre-commit's, calls it as `exec .githooks/commit-msg "$@"`.
- The allow-list is temporary: a later plan moves the writers and the readers, and a later record drops the list ([NCodeGroup/project-template#2051](https://github.com/NCodeGroup/project-template/issues/2051)).
- A pull request merged by rebasing keeps each commit's subject, so the format reaches `main` through the commits; a merge commit keeps GitHub's `Merge pull request` subject.

## References

- [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/)
