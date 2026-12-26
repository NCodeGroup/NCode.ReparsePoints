# 0160. The rule against flag parameters binds the public surface

- **Status:** Accepted
- **Date:** 2026-12-23

## Context

The C# conventions say "No behavior-selecting flag parameters" under `## Public API`, but the bullet names no
visibility. A review bot applied it to private helper methods in two rounds of one pull request, and each round cost a
finding and a reply ([NCodeGroup/project-template#1703](https://github.com/NCodeGroup/project-template/issues/1703)).

The reason for a hard rule is a signature that consumers bind to and that can't change cheaply. A private method can
change at any time. [ADR-0116](0116-visibility-starts-at-the-narrowest-that-works.md) treats the public surface as the
contract.

## Decision

The rule against behavior-selecting flag parameters binds a member other assemblies can call: a `public` or `protected`
member of a public type, or a member of a public interface. On an internal or private member, a flag is a matter of
judgment under the Clean Code rules.

## Options considered

- Say nothing. Rejected: reviews keep raising it on private members.
- Bind every member, and move the rule to `## Clean Code`. Rejected: existing private helpers would become departures in
  every .NET project at its next update, and splitting a private method in two can copy most of its body.
- The public surface only (chosen): it is what the section's heading says.

## Consequences

- Clean-code practice still warns against flags anywhere: "Small functions that do one thing" lets a reviewer raise a
  private method that does two jobs.
- An application has few public members, so the rule rarely binds there.
- A private flag method that becomes public falls under the rule from the change that widens it.
- A project that wants the wider rule states it in an instruction file of its own.

## References

- `.github/instructions/csharp.instructions.md`
- [ADR-0116](0116-visibility-starts-at-the-narrowest-that-works.md): Visibility starts at the narrowest that works
- [NCodeGroup/project-template#1703](https://github.com/NCodeGroup/project-template/issues/1703)
