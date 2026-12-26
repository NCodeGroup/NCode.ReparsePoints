# 0946. A lesson about a file the template owns goes to the template's repository

- **Status:** Accepted
- **Date:** 2026-12-26
- **Amends:** 0092

## Context

[ADR-0092](0092-every-command-files-the-problems-and-lessons-of-its-run-as-issues.md) decision 3 sends every lesson
about a project to the project's own follow-ups. A lesson can ask for a change to a file the template owns, such as a
retry in a template-owned build script. No plan of the project can make that change, because the next template update
replaces the file, so the lesson has to reach the template's repository, where a change to the file lasts. Each update
writes the files the template owns to `.template/template-owned.txt`, one path per line.

## Decision

1. This adds to ADR-0092 decision 3: "A lesson whose change edits a file `.template/template-owned.txt` lists is a
   problem with a shipped file: it goes where `template-feedback` sends such a problem, under decision 2's rules, and
   names nothing of the project."
2. A repository without that file, such as the template's own or a project on an older template, keeps every lesson as
   its own. A list that is there and can't be read files nothing for the lesson, which the report then lists.

## Options considered

- File the lesson in the project and let a plan move it. Rejected: that costs a plan, and the move can be forgotten.
- Tell the two apart by the folder, such as `.template/`. Rejected: the template owns files in many folders, and a
  project can own a file the template would otherwise own.
- Read the list each update writes (chosen).

## Consequences

- Such a lesson is filed once, where the file is fixed for every project.
- With `template-feedback: none`, the report alone names it.

## References

- [ADR-0092](0092-every-command-files-the-problems-and-lessons-of-its-run-as-issues.md): every command files the
  problems and lessons of its run as issues.
- [#1813](https://github.com/NCodeGroup/project-template/issues/1813)
