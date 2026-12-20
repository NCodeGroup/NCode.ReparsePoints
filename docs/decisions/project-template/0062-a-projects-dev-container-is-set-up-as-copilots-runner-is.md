# 0062. A project's dev container is set up as Copilot's runner is

- **Status:** Accepted (amended by 0924)
- **Date:** 2026-11-29
- **Amends:** 0008

## Context

Before a project's checks run, a first-time contributor, or a maintainer on a new machine, has to install its tools:
PowerShell 7, the stack's SDK or runtime and its packages. `.github/workflows/copilot-setup-steps.yml` already installs
them for the Copilot cloud agent, step by step for each stack, but nothing gives a person the same environment
([NCodeGroup/project-template#569](https://github.com/NCodeGroup/project-template/issues/569)). A dev container does: a
GitHub Codespace or VS Code's Dev Containers builds it from `.devcontainer/devcontainer.json`, and goodfirstissue.dev
asks for setup instructions this detailed.

A second copy of the setup drifts from the first unless something checks them. Many repositories already have a dev
container of their own, at `.devcontainer/devcontainer.json`, at `.devcontainer.json` or in a folder under
`.devcontainer/`, which an update must not replace or duplicate. And a dev container takes inputs from outside the
repository, an image and Dev Container Features, which [ADR-0008](0008-external-inputs-are-pinned-and-kept-current.md)
pins.

## Decision

1. Every project gets `.devcontainer/devcontainer.json` and `.devcontainer/Dockerfile`, whatever its `workflow_tools`.
   Both are project-owned, written once and never touched by an update, like `.github/workflows/codeql.yml`: a project
   adds its own extensions, ports and services to the dev container, and one that already has
   `.devcontainer/devcontainer.json` keeps it.
2. The setup is `.template/Initialize-DevContainer.ps1`, which the template owns and renders for the stack, and which
   `devcontainer.json`'s `postCreateCommand` runs, so each update keeps it in step with `copilot-setup-steps.yml`. It runs
   each `run:` line of `copilot-setup-steps.yml` as written, under `Test-HashFiles` with the patterns of the step's
   `hashFiles()` condition, and stands in for each action: `./.github/actions/install-dotnet` is
   `./build/Install-Dotnet.ps1` into `~/.dotnet`, `actions/setup-node` is `./.template/Initialize-Nvs.ps1`, which
   installs the `.node-version` release with nvs, `oven-sh/setup-bun` is `npm install --global` of the Bun version
   `package.json`'s `packageManager` names, `actions/setup-python` is the Python image, and `actions/checkout` and
   `actions/cache` need nothing. It is written in PowerShell: it runs before Node.js is installed, and it copies
   PowerShell run blocks ([ADR-0021](0021-tooling-is-written-in-nodejs-then-go-then-powershell.md) takes the first
   language that fits).
3. The template's `tests/node/check-devcontainer.mjs`, which `tests/Test-Template.ps1` runs on every render that has
   `copilot-setup-steps.yml`, fails when a step has no counterpart in the script: an action it doesn't map, a run line the
   script lacks, or a condition the script doesn't test.
4. `.devcontainer/Dockerfile` holds one `FROM` line with the image's tag and the digest of its multi-architecture index,
   as ADR-0008 item 4 says: `mcr.microsoft.com/devcontainers/python:3` for Python, as `actions/setup-python` takes
   `3.x`, else `mcr.microsoft.com/devcontainers/base:noble`, Ubuntu 24.04 as `ubuntu-latest` is. The one Feature, the
   PowerShell Feature, is pinned to an exact version. `.github/dependabot.yml` has a `docker` entry for `/.devcontainer`,
   which ignores major updates, and a `devcontainers` entry, which moves the Feature.
5. A repository with a dev container configuration of its own, `.devcontainer.json`, `.devcontainer/devcontainer.json`
   or `.devcontainer/<folder>/devcontainer.json`, keeps it and gets neither template file it lacks:
   `.template/Update-Project.ps1` and the template's `Adopt-Project.ps1` leave them out and say so. A template file the
   project deleted stays deleted.
6. The generated `README.md`'s `## Development` section, outside every template-owned block, and `CONTRIBUTING.md`'s
   prerequisites name the dev container as the quick way to start. An update or adoption that adds it to a project
   whose `README.md` doesn't name `.devcontainer` prints the paragraph to add, since that file is the project's.

## Options considered

- Merged ownership, like `copilot-setup-steps.yml`. Rejected: a repository's own `devcontainer.json` would conflict on
  the update that brings the template's.
- Template-owned. Rejected: each update would discard the extensions, ports and services a project adds.
- One Jinja source that renders both files. Rejected: Copier renders every file under `template/`, and the Copilot
  setup is a GitHub workflow while the dev container runs a script; a test that compares them keeps them together
  without tying their formats.
- The image in `devcontainer.json`'s `image`, pinned by digest. Rejected: Dependabot's `devcontainers` ecosystem moves
  Features only, so the digest would never move.
- The Python Feature on the base image. Rejected: it builds Python from source each time the container is created.
- The setup in the project-owned `postCreateCommand`. Rejected: it would drift in each project as the Copilot setup
  changes, since no update touches it.
- A project-owned dev container that runs a template-owned setup script, checked against the Copilot setup (chosen).

## Consequences

- A Codespace or a local dev container opens ready to run the build and test commands, and the Copilot cloud agent and
  a person start from the same setup.
- A change to `copilot-setup-steps.yml.jinja` without its counterpart in the setup script fails the template's tests.
- A project's own additions to the Copilot setup, which merges, don't reach the dev container: the project adds them to
  `devcontainer.json`'s `postCreateCommand` or to a script of its own.
- An update shows the template's later changes to the two project-owned files, as for every project-owned file.
- The PowerShell version inside the container follows the Feature's `latest`, as the runner's does.
- To take the template's dev container, a repository deletes its own configuration and runs the update again.

## References

- `.devcontainer/devcontainer.json`, `.devcontainer/Dockerfile`, `.template/Initialize-DevContainer.ps1`,
  `.github/workflows/copilot-setup-steps.yml`, `.github/dependabot.yml`
- [ADR-0008](0008-external-inputs-are-pinned-and-kept-current.md): external inputs are pinned and kept current.
- [ADR-0047](0047-codeql-yml-runs-like-ci-yml-and-steps-aside-for-a-repositorys-own-codeql-workflow.md): a template file
  steps aside for the repository's own.
- [NCodeGroup/project-template#569](https://github.com/NCodeGroup/project-template/issues/569)
