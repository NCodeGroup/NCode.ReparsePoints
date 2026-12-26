# 0939. A word bounds the issues an all-in filter run takes

- **Status:** Accepted
- **Date:** 2026-12-23
- **Amends:** 0033

## Context

Decision 1 of [ADR-0033](0033-an-all-in-run-lifts-the-autopilots-limits-on-the-maintainers-word.md) puts every ready
issue a filter finds into one plan and one pull request, whatever their number. Runs have shown what that costs: 58
issues became 86 steps; 35 became 40 steps with 11 reviews and four merges of the default branch; 156 took about four
hours to plan and three and a half more to post the snapshot. One fault holds back every issue of the entry. The only
way to bound such a run was to list issue numbers by hand.

## Decision

1. **The word `max-issues:<n>`.** This adds to the end of ADR-0033 decision 1: "With a filter, the request may hold
   `max-issues:<n>`. The entry then holds the first `<n>` ready issues in triage's order, and the run leaves the rest
   open, naming them and the command that takes the next batch. Without the word there is no bound."
2. **The command's words are recorded.** In ADR-0033, "It takes no switches." becomes: "The words it takes are the ones
   a record names."
3. **What counts.** Only issues the entry would hold count toward `<n>`, not those triage leaves out. Triage lists a
   blocker above the issue it blocks, so the bound never takes an issue without its open blocker.
4. **When it stops.** The run stops before any action when `<n>` isn't a whole number of 1 or more, or when the request
   names its issues by number, since those are all wanted.
5. **What it leaves.** An issue the bound leaves out isn't out of scope: it gets no comment, the plan doesn't list it,
   and the run summary and the report do.

## Options considered

- Leave the run unbounded. Rejected: a person then lists issue numbers by hand to bound it.
- A default bound. Rejected for now: it changes what a plain filter run does, which other runs rely on.
- Work the rest in further entries of the same run. Rejected: the command's watching, landing and stopping all assume
  one entry, and running the command again does the same.
- Keep triage's groups of up to three. Rejected: `/run-issues` already does that.
- An opt-in word that bounds one entry (chosen). It isn't `group:<n>`, which `/triage-issues` takes with another
  meaning.

## Consequences

- A person bounds a large run with one word, and the same filter finds the rest again under its label.
- A filter run without the word that finds more than 20 ready issues names the word once, in its run summary.
- When most filter runs use the word, a later record can propose a default.

## References

- [ADR-0033](0033-an-all-in-run-lifts-the-autopilots-limits-on-the-maintainers-word.md): an all-in run lifts the
  autopilot's limits on the maintainer's word.
- [NCodeGroup/project-template#1299](https://github.com/NCodeGroup/project-template/issues/1299)
