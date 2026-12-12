# 0902. The shipped commands improve through measured changes to their text

- **Status:** Accepted (amended by 0905 and 0907)
- **Date:** 2026-12-09

## Context

The commands, prompts, skills and agents the template ships learn from their runs one issue at a time: each run files
the problems it met as `feedback` issues
([ADR-0092](0092-every-command-files-the-problems-and-lessons-of-its-run-as-issues.md)), and a plan changes the text
that caused one. The template's suites check that text: it renders, cites only records the project has and keeps its
line widths. They never check what a model does with it. The end-to-end tests in the template's `tests/e2e/` run
`/run-issues`, `/address-feedback` and `/run-feedback` headless, in Claude Code or the Copilot CLI, on a fixture project
with a stand-in for `gh`, and pass or fail. A person runs them by hand, on their own sign-in and at the cost of the
model usage they spend; CI only sets their fixtures up. So nothing shows whether a change to a command makes its runs
better or worse, in the template's repository or in the repositories made from it.

Each run leaves evidence on GitHub: NCode Review's findings and the rounds of `Autopilot:` replies that
`/address-feedback` posts on a pull request, the `Autopilot:` comment a run posts where it stops, and the `feedback`
issues titled after the command at fault. A step's `[?]` escalation and its re-plan leave less: the escalation is a
mark in the plan's local `PLAN.md`, `/ship-plan` drops the empty `Re-plan step N` commits when a plan's branch lands,
and a re-plan made while the pull request is open is a line in that `PLAN.md`. Each repository made from the template
names its template version in `.copier-answers.yml`. NCodeGroup plans in a private repository and executes in public
ones, and [ADR-0057](0057-planning-is-private-and-execution-is-public.md) keeps a private repository's text out of a
public one.

The rendered commands are long and differ widely in size: in the template's own `.claude/commands/`, `run-issues` is
151,177 characters, `execute-step` 5,945, and the 31 commands 1,826,885 together (measured 2026-12-09). A longer prompt
tends to be followed less well, and each fix adds text.

The options below meet these constraints:

- `GITHUB_TOKEN`'s permissions are limited to the repository that holds the workflow. On GitHub Free, environments,
  environment secrets and an environment's required reviewers are available only in public repositories (GitHub Docs,
  read 2026-12-09).
- `claude -p` runs one prompt headless and takes `--model`, `--max-budget-usd`, `--json-schema` and
  `--output-format json`, whose result reports the run's cost. In CI it signs in with `ANTHROPIC_API_KEY`. Claude Code
  keeps each session's transcript in `~/.claude/projects/<project>/<session>.jsonl`, in a format its documentation
  calls internal, for 30 days unless `cleanupPeriodDays` says otherwise (Claude Code documentation, read 2026-12-09).
- `copilot -p` runs one prompt headless, signed in with a fine-grained personal access token that a personal account
  owns and that has the Copilot Requests permission (GitHub Docs, read 2026-12-09).

## Decision

1. **Improving a command means changing its text, with evidence.** A command, prompt, skill or agent the template ships
   improves through a plan that changes its text and names the evidence that the change helped: an eval that fails on
   the text before the change and passes after it, or a scorecard signal that moves in the template versions that ship
   it. No model is trained or fine-tuned. A plan that changes what a command does without either says why under its
   Decisions.
2. **An eval is a fixture, a run and its graders.** Fixtures live in the template's repository, in
   `tests/evals/<command>/<case>/`. A fixture holds a small repository as plain files, which the harness builds into a
   Git repository with a local `origin` at run time, as the end-to-end tests build theirs; the issues, pull requests and
   comments the `gh` stand-in serves, seeded; and `eval.json`, which names the command and its arguments, the graders
   and the rubric. A fixture holds no real project's text.
3. **The harness is PowerShell 7 on the end-to-end tests' runner.** It starts each run through `tests/e2e/Agent.ps1`,
   which runs Claude Code and the Copilot CLI headless, caps each run's cost and time and reads what it spent, and
   serves the fixture's GitHub through `tests/e2e/gh.ps1`. A grader that parses or compares data beyond what a command
   prints, such as one that totals a rubric's scores across runs, is a Node.js module in `tests/node/`.
4. **A run takes its stage's model, in Claude Code.** Each run passes `--model` with the model
   [ADR-0097](0097-planning-runs-on-opus-and-every-other-stage-on-sonnet.md) gives the command's stage, never the
   session's own. Evals run in Claude Code. The harness passes the runner's Copilot option through, so a person can run
   a fixture in the Copilot CLI by hand, but no workflow and no release runs Copilot's evals.
5. **The graders run cheapest first.** The deterministic graders run first, and a run that fails one gets no judge: the
   plan parses, as `Get-PlanState.ps1` reads its steps; each step's Done-when command passes; the diff stays within the
   steps' Files lines; and each check the fixture names passes, such as a comment the run must post. An LLM judge then
   scores the run against the fixture's written rubric, criterion by criterion, in a headless `claude -p` run on Opus
   that answers through `--json-schema`. A run's result is a pass or a fail for each grader and the judge's score for
   each criterion.
6. **Evals run on demand, and before a change to a command merges.** A workflow of the template's own repository runs
   them on `workflow_dispatch`, for a branch and the fixtures it names. A plan that changes a shipped command's text
   runs that command's evals on its branch before its pull request merges, the merge that releases it
   ([ADR-0016](0016-releases-are-tagged-and-published-when-their-pull-request-merges.md)). No pull request runs them on
   its own. The job runs in an environment of its own, `evals`, whose required reviewers approve each run and which
   holds `ANTHROPIC_API_KEY` as its secret. Each run has a budget in US dollars, a workflow input whose default the
   workflow keeps: the harness gives each call the budget left as its `--max-budget-usd`, and starts no call once the
   run's cost reaches it.
7. **A fix to a `feedback` `Bug` adds the fixture that reproduces it.** The plan that fixes a `Bug` filed as ADR-0092
   says adds a fixture whose graders fail on the text before the fix and pass after it, where a fixture can reproduce
   the bug. Where none can, such as for a bug that needs a host's state the `gh` stand-in can't serve, or a model's
   behaviour one run doesn't show, the plan says why under its Decisions. A `Bug` that a run files says whether a
   fixture could reproduce it, described in the shipped text's own terms.
8. **The scorecard reads only what runs leave on GitHub.** Its signals are NCode Review's findings and the rounds of
   `/address-feedback` replies on each pull request, the `Autopilot:` comments where a run stops, the `feedback` issues
   filed against each command, and the steps each plan re-planned. `/ship-plan`'s pull request description names those
   steps, from the plan's `Re-plan step N` commits and its `- Re-plan step N:` Decisions lines, since the commits don't
   land: a line in a text the run already writes, not new logging. Each signal counts against the command it names and
   the template version that `.copier-answers.yml`'s `_commit` names at the commit it belongs to. A step's `[?]`
   escalation is no signal of its own: it is a mark in the plan's local `PLAN.md` and leaves nothing on GitHub, as
   Context says, so the scorecard counts the re-plan that answers it.
9. **A person runs the scorecard.** It reads NCodeGroup's repositories with the `gh` sign-in of the person who runs it,
   so it stores no credential and reads only what that person can read.
10. **The scorecard's figures go to the planning repository.** It writes every repository's figures to the private
    planning repository that ADR-0057 decision 1 describes. A figure that reaches a public repository, such as the
    evidence a plan names under decision 1, comes from public repositories alone, as ADR-0057's filing rules say of a
    public story.
11. **Transcripts stay on the person's machine.** The transcript review is a script a person runs on their own machine,
    on their own transcripts, when they choose to. It reads them where Claude Code keeps them, never uploads, copies or
    quotes one, and files each correction it finds as ADR-0092 says, as a summary in its own words that names nothing
    of the project.
12. **Each rendered command has a size budget in characters.** A command's size is the character count of each file
    the installer renders for it. The budget for each file is kept in one file in the template's `tests/`, and a suite
    fails on a file past its budget, so a plan that needs more raises the budget in the same pull request and says why
    under its Decisions. Each file's first budget is its size when the check lands.

## Options considered

### What improving means

- Train or fine-tune a model on the runs. Rejected: the template ships text, not a model, and each project chooses its
  models.
- Change the text on judgement, one `feedback` issue at a time. Rejected: nothing shows whether a change made the runs
  better, or made other runs worse.
- A change to the text, with an eval or a signal as its evidence (chosen).

### Where fixtures live

- In the repositories made from the template. Rejected: the commands are fixed in the template, and a project's text
  may be private.
- In `tests/e2e/`, as more scenarios. Rejected: each end-to-end scenario is a script of its own around one loop
  command, while an eval is data that one harness reads, many cases for each command.
- `tests/evals/<command>/<case>/`, as data (chosen).

### The harness's language

- Node.js for the whole harness, the first language
  [ADR-0021](0021-tooling-is-written-in-nodejs-then-go-then-powershell.md) lists. Rejected: it would repeat
  `tests/e2e/Agent.ps1`'s handling of both tools, their budgets, time limits and Copilot's token, which
  `tests/Test-AgentRunner.ps1` tests, and call `pwsh` for each deterministic grader, which runs PowerShell scripts.
- Go. Rejected: the harness needs neither a single binary nor Go's speed.
- PowerShell 7 on the end-to-end tests' runner, and Node.js for the graders' data work (chosen): ADR-0021 puts glue
  around other commands in PowerShell, and a run is that.

### The run's model and tool

- The session's own model. Rejected: it depends on who starts the run, as ADR-0097's rejected option says.
- Claude Code and the Copilot CLI in every run. Rejected: a Copilot run needs a token that a personal account owns, so
  a workflow would hold one person's token, and each run's cost doubles.
- Claude Code in every run, and Copilot in a person's run (chosen).

### The graders

- An LLM judge alone. Rejected: it pays a model for what a parser or a command answers for nothing, and its score
  varies from run to run.
- Deterministic checks alone. Rejected: they can't tell a plan that passes its checks from one a reviewer would
  reject, such as a plan whose step leaves a decision to its executor.
- The checks first, then a judge on Opus with a written rubric (chosen).

### When evals run and who pays

- On every pull request. Rejected: each run costs model usage, most pull requests change no command, and a fork's
  pull request can't reach the key.
- On a schedule. Rejected: it pays for text that didn't change, and finds a regression after it is released.
- In a person's run alone, on their own sign-in. Rejected: a reviewer can't see the result, and it depends on that
  person's machine.
- On `workflow_dispatch`, in an environment whose reviewers approve each run, with a budget, and before a change to a
  command merges (chosen): the template's repository is public, so GitHub Free gives it the environment's reviewers and
  secret.

### A fixture for a `feedback` `Bug`

- Leave the fixtures to whoever builds the harness. Rejected: the bugs that runs met are the cases most worth keeping
  fixed.
- A fixture for every `Bug`. Rejected: some bugs need a host's state or a model's chance behaviour that no fixture
  reproduces.
- A fixture where one can reproduce the bug, and the reason under Decisions where none can (chosen).

### The scorecard's signals

- New logging in the commands. Rejected: it adds text to every command and a place to send the data, and a project's
  runs would report to the template.
- `Re-plan step N` commits as they are. Rejected: `/ship-plan` drops them when the branch lands, so the default branch
  never holds them.
- What runs leave on GitHub, with the re-planned steps named in the pull request description (chosen).

### Reading other repositories

- `GITHUB_TOKEN`. Rejected: its permissions are limited to the workflow's own repository.
- A GitHub App's installation token, in a scheduled workflow. Rejected: it needs an App that reads every repository
  and its private key as a secret, and in the private planning repository on GitHub Free that secret is a repository
  secret, without an environment's reviewers
  ([ADR-0056](0056-ncodegroup-is-on-github-free-and-a-private-repository-is-protected-by-the-hook.md)).
- A person's fine-grained token, stored as a secret. Rejected: it carries one person's access, expires, and outlives
  their role.
- A person's run on their own `gh` sign-in (chosen): no credential is stored, and the scorecard is read seldom enough
  to need no schedule.

### Where the scorecard's figures go

- Every repository's figures in the template's public repository. Rejected: a private repository's figures would land
  in a public one, which ADR-0057 rules out.
- Only the public repositories' figures, in the template's repository. Rejected: the private repositories' runs would
  never be counted.
- Every repository's figures in the planning repository, and public repositories' figures alone in a public one
  (chosen).

### Transcripts

- Upload the transcripts and review them in one place. Rejected: a transcript holds the project's code, its data and
  whatever a person typed, some of it private or secret.
- Quote a correction in the issue the review files. Rejected: the quote carries the project's text into a public
  repository.
- A local script, run by choice, that files summaries in its own words (chosen).

### The size budget

- Tokens, counted through a model provider's token-counting API. Rejected: every pull request's checks would need an
  API key, and the count depends on the model's tokenizer, while characters track a file's growth as well.
- A warning past the budget. Rejected: a warning in a passing check goes unread, and the growth it reports is the
  problem.
- One budget for every command. Rejected: the commands' sizes differ more than twentyfold, so one budget binds only the
  largest.
- A budget in characters for each rendered file, kept in `tests/`, that fails past it (chosen).

## Consequences

- Plans of their own build the evals' harness and fixtures, the scorecard, the transcript review and the size check.
  Until the harness exists, a plan that changes a command's text, or fixes a `feedback` `Bug`, says under its Decisions
  that it has no eval to run or add.
- A change to a command costs an eval run on its branch, paid from the `evals` environment's key, and a reviewer
  approves each run.
- A regression that shows only in Copilot shows in a person's run or in the scorecard, never in a workflow's eval.
- The judge's score varies between runs, so a plan names a deterministic grader as its evidence where one covers the
  change.
- The transcript review reads a format Claude Code calls internal, so it stops and says so at an entry it can't read,
  rather than guess.
- A command grows only in a reviewed change that says why.
- A project made from the template runs none of this: it files `feedback` issues as ADR-0092 says, and the scorecard
  counts its runs from GitHub.

## References

- [ADR-0016](0016-releases-are-tagged-and-published-when-their-pull-request-merges.md): releases are tagged and
  published when their pull request merges.
- [ADR-0021](0021-tooling-is-written-in-nodejs-then-go-then-powershell.md): tooling is written in Node.js, then Go,
  then PowerShell.
- [ADR-0056](0056-ncodegroup-is-on-github-free-and-a-private-repository-is-protected-by-the-hook.md): NCodeGroup is on
  GitHub Free, and a private repository is protected by the hook.
- [ADR-0057](0057-planning-is-private-and-execution-is-public.md): planning is private, and execution is public.
- [ADR-0092](0092-every-command-files-the-problems-and-lessons-of-its-run-as-issues.md): every command files the
  problems and lessons of its run as issues.
- [ADR-0097](0097-planning-runs-on-opus-and-every-other-stage-on-sonnet.md): planning runs on Opus, and every other
  stage on Sonnet.
- `tests/e2e/`, `tests/Test-AgentRunner.ps1` and `workflow/templates/_template-feedback.md` in the project template's
  repository.
- GitHub Docs: [managing environments for deployment](https://docs.github.com/en/actions/managing-workflow-runs-and-deployments/managing-deployments/managing-environments-for-deployment),
  [deployments and environments](https://docs.github.com/en/actions/reference/workflows-and-actions/deployments-and-environments),
  [the `GITHUB_TOKEN`](https://docs.github.com/en/actions/concepts/security/github_token) and
  [authenticating the Copilot CLI](https://docs.github.com/en/copilot/how-tos/copilot-cli/set-up-copilot-cli/authenticate-copilot-cli).
- Claude Code documentation: [headless mode](https://code.claude.com/docs/en/headless),
  [the CLI reference](https://code.claude.com/docs/en/cli-reference) and
  [sessions](https://code.claude.com/docs/en/sessions).
