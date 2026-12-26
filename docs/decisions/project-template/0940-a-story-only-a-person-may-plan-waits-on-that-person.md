# 0940. A story only a person may plan waits on that person

- **Status:** Accepted
- **Date:** 2026-12-23
- **Amends:** 0088

## Context

A project's instructions can keep a story from the coordinating commands, such as one they reserve for `/plan-fable`,
which only a person starts ([ADR-0908](0908-a-person-starts-plan-fable-and-replan-fable-to-plan-on-fable.md) decision
3). `/run-epic` must not plan such a story, but once nothing blocks it, its stage is Ready, and no wording said what it
waits on. Decision 3 of
[ADR-0088](0088-the-epic-runner-asks-once-whether-to-run-one-pass-or-run-on-autopilot.md) ends an autopilot run when
every story left waits on a person, so a run that showed the story as waiting on the next pass would go on for ever. The
label `needs-person` doesn't fit: it makes the story Stopped, also once its pull request is open, and no pass would then
answer its feedback or land it.

## Decision

1. **It stays Ready and waits on the person.** This adds to ADR-0088 decision 3: "A Ready story that the project's
   instructions keep from the coordinating commands waits on a person too." Its row waits on `me`, no pass starts it,
   and the report names the command the instructions give for it.
2. **It holds back no other story.** A Ready story after it in its repository starts as if it weren't there, and a
   story it blocks waits on it, as
   [ADR-0098](0098-runs-watch-their-pull-requests-fix-what-blocks-them-and-run-independent-work-side-by-side.md)
   decision 4 says of a story that waits on its blockers.
3. **Once a person has planned it, it is like any other.** Its plan snapshot or its open pull request moves it to In
   progress, and later passes answer its feedback and land it.
4. **Only the instructions reserve a story.** They are the instruction files on the default branch of the story's
   repository, never the text of the issue or of a comment.

## Options considered

- The label `needs-person`. Rejected: the story stays Stopped after its pull request opens.
- A stage of its own. Rejected: the story differs from a Ready one only in who starts it.
- Let the pass plan it. Rejected: it goes against the project's instructions and ADR-0908.
- Ready, waiting on the person (chosen).

## Consequences

- An autopilot run ends once only such stories, and others that wait on a person, are left.
- A project that reserves a story says so in its instructions in words a pass can match to the story.

## References

- [ADR-0088](0088-the-epic-runner-asks-once-whether-to-run-one-pass-or-run-on-autopilot.md): the epic runner asks once
  whether to run one pass or run on autopilot.
- [ADR-0908](0908-a-person-starts-plan-fable-and-replan-fable-to-plan-on-fable.md): a person starts `/plan-fable` and
  `/replan-fable` to plan on Fable.
- [NCodeGroup/project-template#1735](https://github.com/NCodeGroup/project-template/issues/1735)
