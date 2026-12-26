# 0159. Array creation is not a nested call

- **Status:** Accepted
- **Date:** 2026-12-23

## Context

The C# conventions forbid a call nested in another call's arguments, and say that covers "a call, a `new X(...)`".
`.template/Test-NestedCalls.ps1` finds those two and names no array creation, so `Write(new byte[Limits.Max + 1])`
passes it. A reviewer read `new T[n]` as one more `new` expression and raised it
([NCodeGroup/project-template#1667](https://github.com/NCodeGroup/project-template/issues/1667)). The text and the
script have to agree, and projects already run both.

## Decision

The rule on nested calls covers calls and object creation, `new X(...)` and `new(...)`. Array creation, `new T[n]` or
`new[] { ... }`, and a collection expression run no constructor of the type they name, so an argument may hold one. A
call inside it, such as in its length or its elements, still counts.

## Options considered

- Say nothing. Rejected: the text stays open to two readings, and each one costs a finding and a reply.
- Count array creation as a call. Rejected: code that passes today would be flagged on its next edit, and `Write([1, 2])`
  would stay allowed while `Write(new[] { 1, 2 })` wouldn't. An array has no constructor to step into, and C# itself
  separates object creation from array creation.
- Say that it isn't one (chosen).

## Consequences

- `.template/Test-NestedCalls.ps1` keeps its behavior; its help states the limit.
- A large or computed array in an argument can still read badly: a reviewer raises that as a matter of naming, not as a
  breach of this rule.
- A project that wants the stricter rule writes it in an instruction file of its own, which the script doesn't check.

## References

- `.github/instructions/csharp.instructions.md` and `.template/Test-NestedCalls.ps1`
- [NCodeGroup/project-template#1667](https://github.com/NCodeGroup/project-template/issues/1667)
