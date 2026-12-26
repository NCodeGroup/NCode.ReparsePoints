# 0933. A template source of a protected file is a protected path

- **Status:** Accepted
- **Date:** 2026-12-23
- **Amends:** 0096

## Context

The rules on protected paths match a file by its exact name, such as `Dockerfile` or `AGENTS.md`, or by the folder it
lies in. A template repository keeps the source of such a file under another name, such as `Dockerfile.jinja`, which no
rule matched. A plan that edited one left it out of the `Protected paths changed:` list in its pull request, so the
person who merges didn't see that a protected file's source had changed.

[ADR-0096](0096-a-regenerated-copy-counts-as-its-source-and-a-filter-run-stops-on-its-own-protected-paths.md) says when
a copy a generator writes counts as its source, and nothing about the source of a file a template renders.

## Decision

1. This is added at the end of ADR-0096 decision 1: "A template source counts as the file it renders: a file whose name
   ends in `.jinja` is a protected path when its name without that ending is one."
2. The state script judges such a name ignoring case, as it judges every other one, and lists the file under its real
   path.
3. ADR-0096's rule on copies stays: a copy the repository's generator writes from a source that isn't protected still
   counts as that source.

## Options considered

- Leave the rule as it is. Rejected: each run would have to compare the list with the branch's diff by hand.
- Say that a template source isn't protected. Rejected: the source decides what the protected file says in every project
  made from the template, so an edit there reaches further than one to the file itself.
- List each `.jinja` name one by one. Rejected: each new template file would need another entry.
- Judge the name without `.jinja` (chosen).

## Consequences

- The change only adds protection. A project made from the template sees no difference unless it keeps template sources
  of its own.
- A `/run-issues-all-in` filter run that edits such a source stops and asks, unless the maintainer authorized protected
  paths, in the request or in the session.
- One gap stays: the source of `.copier-answers.yml` has a template expression for its file name, which no rule can
  match, and the script has no special case for it.
- `.jinja` is the ending Copier uses by default. The source of another template engine isn't covered.

## References

- [ADR-0096](0096-a-regenerated-copy-counts-as-its-source-and-a-filter-run-stops-on-its-own-protected-paths.md): A
  regenerated copy counts as its source, and a filter run stops on its own protected paths
- [NCodeGroup/project-template#1642](https://github.com/NCodeGroup/project-template/issues/1642)
