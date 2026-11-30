<!-- template:readme-header -->
<p align="center">
  <img src="NCodeGroup.png" alt="NCode Group" width="96" height="96">
</p>

<h1 align="center">NCode.ReparsePoints</h1>

<p align="center">
  Create and inspect Win32 file and folder reparse points such as hard links, junctions and symbolic links.
</p>

<p align="center">
  <a href="https://www.nuget.org/packages/NCode.ReparsePoints/"><img alt="NuGet version" src="https://img.shields.io/nuget/v/NCode.ReparsePoints?logo=nuget"></a>
  <a href="https://www.nuget.org/packages/NCode.ReparsePoints/"><img alt="NuGet downloads" src="https://img.shields.io/nuget/dt/NCode.ReparsePoints?logo=nuget"></a>
  <a href="https://github.com/NCodeGroup/NCode.ReparsePoints/actions/workflows/ci.yml?query=branch%3Amaster"><img alt="CI" src="https://github.com/NCodeGroup/NCode.ReparsePoints/actions/workflows/ci.yml/badge.svg?branch=master"></a>
  <a href="https://www.nuget.org/packages/NCode.ReparsePoints#supportedframeworks-body-tab"><img alt="Target framework" src="https://img.shields.io/badge/dynamic/xml?url=https%3A%2F%2Fraw.githubusercontent.com%2FNCodeGroup%2FNCode.ReparsePoints%2Fmaster%2Fsrc%2FNCode.ReparsePoints%2FNCode.ReparsePoints.csproj&query=%2F%2FTargetFramework%20%7C%20%2F%2FTargetFrameworks&label=target&logo=dotnet&color=512BD4"></a>
  <a href="LICENSE.txt"><img alt="License" src="https://img.shields.io/github/license/NCodeGroup/NCode.ReparsePoints"></a>
  <a href="https://scorecard.dev/viewer/?uri=github.com/NCodeGroup/NCode.ReparsePoints"><img alt="OpenSSF Scorecard" src="https://api.scorecard.dev/projects/github.com/NCodeGroup/NCode.ReparsePoints/badge"></a>
</p>
<!-- /template:readme-header -->

Issues and discussion are welcome, and code is by invitation while the design settles, as [CONTRIBUTING.md](CONTRIBUTING.md) says.

This library provides an API to create and inspect Win32 file and folder reparse points such as hard links, junctions (also known as soft links) and symbolic links. It wraps the Win32 APIs through P/Invoke, so it runs only on Windows, and targets .NET Framework 4.5.1. The repository also holds `NCode_cReparsePoints`, a PowerShell DSC resource built on the library, which isn't part of the package.

## Installation

Add the package to a project:

```shell
dotnet add package NCode.ReparsePoints
```

## Quick start

```csharp
using System;
using NCode.ReparsePoints;

internal static class Program
{
    private static void Main()
    {
        var provider = ReparsePointFactory.Provider;
        provider.CreateLink(@"D:\NewJunction", @"C:\SourceDir", LinkType.Junction);

        var link = provider.GetLink(@"D:\NewJunction");
        Console.WriteLine("Type: {0}", link.Type);
        Console.WriteLine("Target: {0}", link.Target);
    }
}
```

## Usage

`ReparsePointFactory.Provider` returns the default `IReparsePointProvider`, and `ReparsePointFactory.Create()` a new one:

| Member | What it does |
| --- | --- |
| `LinkType GetLinkType(string path)` | Says whether the path is a hard link, a junction, a symbolic link or none of them (`LinkType.Unknown`). |
| `ReparseLink GetLink(string path)` | Returns the link's `Attributes` (`FileAttributes`), `Type` (`LinkType`) and `Target`; the target of a hard link can't be determined, so it is `null`. |
| `void CreateLink(string path, string target, LinkType type)` | Creates a hard link, a junction or a symbolic link at `path` that points to `target`. |

`ReparsePointProvider` implements the interface, and its `CreateHardLink`, `CreateJunction` and `CreateSymbolicLink` methods are virtual.

### Hard link

Technically speaking a hard link is not a reparse point on Win32 systems: it is a type of file pointer supported since Windows XP and Windows Server 2003.

- Files only.
- Must be on the same volume and the same computer.
- No special privileges required, other than file security.

See [Hard Links and Junctions](https://learn.microsoft.com/windows/win32/fileio/hard-links-and-junctions) for more information.

### Junction

- Directories only, supported since Windows XP and Windows Server 2003.
- Resolved by the server, not the client.
- Can be on a different volume, but must be on the same computer.
- No special privileges required, other than folder security.

See [Hard Links and Junctions](https://learn.microsoft.com/windows/win32/fileio/hard-links-and-junctions) for more information.

### Symbolic link

- Files or directories, supported since Windows Vista and Windows Server 2008.
- Resolved by the client, not the server.
- Can be on a different volume or a different computer.
- Requires the `SeCreateSymbolicLinkPrivilege` right: administrator accounts have it by default, but must run elevated, and other accounts must be granted it in Local Security Policy.

See [Symbolic Links](https://learn.microsoft.com/windows/win32/fileio/symbolic-links) for more information.

## Project

<!-- template:readme-project -->
- [Issues](https://github.com/NCodeGroup/NCode.ReparsePoints/issues): report a bug or ask for a feature.
- [CONTRIBUTING.md](CONTRIBUTING.md): how to set up, build, test and propose a change.
- [SECURITY.md](SECURITY.md): how to report a vulnerability privately.
- [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md), [GOVERNANCE.md](GOVERNANCE.md) and [ROADMAP.md](ROADMAP.md): how we work together, who decides, and where the project is going.
- [docs/architecture.md](docs/architecture.md) and [docs/assurance-case.md](docs/assurance-case.md): how the project is built, and why it meets its security requirements.
- [docs/decisions/](docs/decisions/README.md): the decisions behind the design, the project's and the template's.
- [docs/replies.md](docs/replies.md): the replies the maintainers post to people outside the project.
- `CHANGELOG.md`: in the Keep a Changelog format, what the product does until its first stable release, and what changed in each release from then on. The first plan creates it.
- [LICENSE.txt](LICENSE.txt): the license.
<!-- /template:readme-project -->

- [CHANGELOG.md](CHANGELOG.md): what changed in each release, in the Keep a Changelog format.

## License

NCode.ReparsePoints is licensed under the [Apache License 2.0](LICENSE.txt).
