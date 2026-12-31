# 0974. A lock file that pins vendored files by hash is a protected path

- **Status:** Accepted
- **Date:** 2026-12-30
- **Amends:** 0096

## Context

The protected paths of
[ADR-0096](0096-a-regenerated-copy-counts-as-its-source-and-a-filter-run-stops-on-its-own-protected-paths.md) hold every
dependency manifest and lock file, with a list of package managers' names. A project can also pin files it vendors from
another project's release in a lock file of its own, such as `brand.lock.json`, which no package manager reads. A plan,
the pull request and the state script gave three different answers on whether that file is protected.

## Decision

1. A lock file that pins vendored files by hash is a protected path, as a package manager's is: its hash decides which
   outside bytes the repository takes in.
2. Every file whose name ends in `.lock.json` or `.lock` counts, ignoring case, so a script can tell from the name. The
   protected-path rule and the state script name the same two endings.
3. ADR-0096's rule on copies and ADR-0933's on `.jinja` names hold for these files too.

## Options considered

- Count only the lock files a package manager reads. Rejected: a changed hash of a vendored file brings in outside bytes
  the same way.
- Judge a lock file by its content. Rejected: the state script sees names, and a project can write any format.
- Count the two endings (chosen).

## Consequences

- A plan that takes a new release of vendored files names its lock file under the protected paths its Decisions list.
- A file that ends in `.lock` for another reason, such as a process lock someone committed, counts too.

## References

- [ADR-0096](0096-a-regenerated-copy-counts-as-its-source-and-a-filter-run-stops-on-its-own-protected-paths.md): a
  regenerated copy counts as its source.
- [NCodeGroup/project-template#2029](https://github.com/NCodeGroup/project-template/issues/2029)
