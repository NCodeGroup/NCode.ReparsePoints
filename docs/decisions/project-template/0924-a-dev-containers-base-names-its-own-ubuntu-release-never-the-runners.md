# 0924. A dev container's base names its own Ubuntu release, never the runner's

- **Status:** Accepted
- **Date:** 2026-12-19
- **Amends:** 0062

## Context

[ADR-0062](0062-a-projects-dev-container-is-set-up-as-copilots-runner-is.md) gives a project's dev container
`mcr.microsoft.com/devcontainers/base:noble` as its base when its stack has no image of its own, and calls it
"Ubuntu 24.04 as `ubuntu-latest` is". GitHub moves the `ubuntu-latest` label to a newer Ubuntu release from time to
time, as its runner images' readme announces, and a CI job's log names the release it ran on: a run in December 2026
found `ubuntu-latest` to be Ubuntu 26.04
([NCodeGroup/project-template#1598](https://github.com/NCodeGroup/project-template/issues/1598)). A reader who took
the record's word for which release the runners use, such as to pin a tool by the version an Ubuntu archive offers,
got the wrong one.

## Decision

1. ADR-0062's base image is Ubuntu 24.04, `noble`, as its tag says. The record says nothing of which release
   `ubuntu-latest` is: that sentence of its item 4 is read without its last clause, "as `ubuntu-latest` is".
2. The Ubuntu release a workflow's runner uses is read from the job's log, whose runner image section names it, or
   from the runner images' readme, https://github.com/actions/runner-images, never from a decision record.

## Options considered

- Keep the clause and date it. Rejected: a dated claim still reads as the current one, and the label moves on its
  own schedule.
- Move the dev container to the runners' newest release. Rejected here: the base image's release is a choice of its
  own, which no runner pins, and matching the two needs a check that compares them, which this record doesn't make.

## Consequences

- A dev container can run another Ubuntu release than CI's runners do; a project whose tools differ between them
  pins each tool's version itself.
