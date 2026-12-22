# 0925. An outside plan's target is the repository that holds the story's files

- **Status:** Accepted
- **Date:** 2026-12-20
- **Amends:** 0920

## Context

[ADR-0920](0920-an-outside-plan-commits-in-its-targets-clone-and-lands-through-a-draft-pull-request.md) decision 5
runs a story whose repository is no template project as an outside plan "with the story's repository as its target".
Its last sentence files a story whose files lie only in a repository of another owner in its epic's repository, or in
the repository of the project that takes the work up, with a Repositories callout that names the repository that
holds its files. For such a story the two sentences name two targets: the story's repository is a template project,
while every file the story changes lies in the callout's repository
([#1626](https://github.com/NCodeGroup/project-template/issues/1626)).

## Decision

1. An outside plan's target is the repository that holds the story's files: the story's own repository when that is
   no template project, or the one repository its Repositories callout puts every file in, whichever repository the
   story is filed in. ADR-0920 decision 5's "with the story's repository as its target" is read that way.
2. Such a story's pull request is in its target, from the plan's branch, pushed to the target or to a fork of it as
   ADR-0920 decision 3 says, so a command that looks for the story's pull request reads it there as well as in the
   story's repository.

## Options considered

- The story's repository, as decision 5's words say. Rejected: for a story filed in a template project with a
  callout, the plan's steps would commit in a clone that holds none of the files they change.
- The repository that holds the story's files (chosen): the clone the steps commit in is the one whose files change,
  as ADR-0920 decision 1 says of every outside plan.

## Consequences

- `/run-epic` finds an outside story's pull request in its target, and in a fork of it, from the plan's branch.
- A story filed in the other owner's repository and one filed in the project's repository with a callout run the
  same way.

## References

- [ADR-0920](0920-an-outside-plan-commits-in-its-targets-clone-and-lands-through-a-draft-pull-request.md): an
  outside plan commits in its target's clone and lands through a draft pull request.
- [ADR-0050](0050-an-issue-names-the-repositories-its-work-needs.md): an issue names the repositories its work needs.
- [#1626](https://github.com/NCodeGroup/project-template/issues/1626),
  [#1623](https://github.com/NCodeGroup/project-template/issues/1623)
