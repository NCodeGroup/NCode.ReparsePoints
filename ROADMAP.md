# Roadmap

What NCode.ReparsePoints intends to do over the next year. Open issues hold the detail and the current state; this page
is the direction. It is reviewed at least once a year and when a release changes it.

## Scope

NCode.ReparsePoints covers what [README.md](README.md) describes. A feature outside that starts as an issue, where the
maintainers say whether it fits.

## Next Twelve Months

- **Supply chain.** Keep external inputs pinned and current
  ([ADR-0008](docs/decisions/project-template/0008-external-inputs-are-pinned-and-kept-current.md)),
  and raise the OpenSSF Scorecard score where the repository controls it
  ([ADR-0020](docs/decisions/project-template/0020-github-projects-are-scored-by-openssf-scorecard.md)).
- **OpenSSF Best Practices.** Reach the silver level, which needs a second owner for continuity
  ([GOVERNANCE.md](GOVERNANCE.md#continuity), [docs/best-practices-badge.md](docs/best-practices-badge.md)).
- **Publishing.** Publish 1.1.0 to nuget.org, which needs the trusted publishing policy for `publish.yml`
  ([#9](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/9)), and require a maintainer's approval in the
  `nuget` environment ([#23](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/23)).
- **Requests from users.** Decide on a strong-named package
  ([#1](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/1)) and on reporting a hard link's other names, whose
  `Target` is `null` because a hard link has no single target
  ([#2](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/2)).
- **Repository names.** Rename the repository to `ReparsePoints`, keeping the package and the namespace
  `NCode.ReparsePoints` ([#17](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/17)), and decide whether the
  default branch becomes `main` ([#20](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/20)).
- **Template upkeep.** Drop NCode Review v1.7.0's cooldown exception once it ages
  ([#18](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/18)), and settle what the template adoption left for a
  maintainer: the auto-merge exception, the review of the structural changes and the narrow suppressions
  ([#9](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/9)).

## Not Planned

- Linux or macOS: the library wraps the Win32 APIs through P/Invoke, so it runs only on Windows, as
  [README.md](README.md) says.
- The `NCode_cReparsePoints` DSC resource in the NuGet package: it isn't part of the package, as [README.md](README.md)
  and [AGENTS.md](AGENTS.md) say.
- A new package ID or namespace: both stay `NCode.ReparsePoints` when the repository is renamed
  ([#17](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/17)).
- Pull requests nobody asked for: code is by invitation while the design settles, as [CONTRIBUTING.md](CONTRIBUTING.md)
  says.
