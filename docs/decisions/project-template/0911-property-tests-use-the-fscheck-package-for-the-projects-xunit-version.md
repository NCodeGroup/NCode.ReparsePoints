# 0911. Property tests use the FsCheck package for the project's xUnit version

- **Status:** Accepted
- **Date:** 2026-12-13
- **Amends:** 0020

## Context

[ADR-0020](0020-github-projects-are-scored-by-openssf-scorecard.md)'s table says, for each OpenSSF Scorecard check,
what the template does and what needs a person. Its Fuzzing row has a .NET project write property tests with
`FsCheck.Xunit` and `[Property(Replay = Seed)]`, which a test project made from the template can't follow as written
([#1236](https://github.com/NCodeGroup/project-template/issues/1236)):

- `FsCheck.Xunit` builds on xUnit v2. A test project on xUnit v3, which references `xunit.v3.mtp-off` as the
  template's C# test rules say, takes `FsCheck.Xunit.v3`, whose `[Property]` runs under VSTest.
- FsCheck 3's `Replay` takes two numbers, `"<seed>,<gamma>"`, and refuses an even gamma with `Gamma must be odd`, so
  a property with one number fails before it runs.
- `build/ProjectTemplate.globalconfig` fails the build on an unused `using` directive (IDE0005). `[Property]` is in
  the `FsCheck.Xunit` namespace, so the `using FsCheck;` that Scorecard detects stays only in a file that also uses an
  `FsCheck` type, such as `Gen`.

`/best-practices` gives the person the action for each Scorecard check under 10
([ADR-0037](0037-best-practices-reports-scorecard-and-answers-for-the-default-branch.md)), and for Fuzzing it names
`FsCheck.Xunit.v3` with a two-number `Replay`, so the record and the command give the same action.

## Decision

1. For Scorecard's Fuzzing check, a .NET project writes property tests with FsCheck's package for the xUnit version
   its test projects run on: `FsCheck.Xunit.v3` on xUnit v3, `FsCheck.Xunit` on xUnit v2. This amends ADR-0020's
   Fuzzing row, which names only `FsCheck.Xunit`.
2. A property that replays a fixed run gives both numbers, `[Property(Replay = "<seed>,<odd gamma>")]`, such as
   `Replay = "1594,1597"`, in place of the row's `[Property(Replay = Seed)]`.
3. The property tests are in files that also use an `FsCheck` type, such as `Gen`, so the `using FsCheck;` directive
   Scorecard detects survives IDE0005.
4. The template adds no property tests or package, as the row's template column says.

## Options considered

- Keep the row as it is. Rejected: a project on xUnit v3 that follows it fails to build, and a one-number `Replay`
  fails every property.
- Name only `FsCheck.Xunit.v3`. Rejected: the template's C# test rules let a test project run on xUnit v2 too.
- Name the package for each xUnit version, with a two-number `Replay` (chosen).

## Consequences

- `/best-practices` and this record give the same Fuzzing action for a project on xUnit v3.
- ADR-0020's text stays as it is; its status line and index row name this record, which a reader of its Fuzzing row
  follows.

## References

- [ADR-0020](0020-github-projects-are-scored-by-openssf-scorecard.md): a GitHub project is scored by OpenSSF
  Scorecard.
- [ADR-0037](0037-best-practices-reports-scorecard-and-answers-for-the-default-branch.md): `/best-practices` reports
  Scorecard and answers for the default branch.
- NCodeGroup/project-template#1236
