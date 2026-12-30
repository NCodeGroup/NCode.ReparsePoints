# 0947. Coordinators stay thin: stages run in fresh contexts on their role's model, and code does the mechanics and the waiting

- **Status:** Accepted (amended by 0968, 0972)
- **Date:** 2026-12-26
- **Amends:** 0097, 0098

## Context

A run of the workflow commands spends its model budget in four places. Over the 30 days to 2026-12-26, the per-call
usage that Copilot keeps in its local session store on one development machine splits it like this (one machine's
runs: an estimate of the pattern, not a figure for every project):

| Where | Share of credits | What drives it |
| --- | --- | --- |
| Planning subagents on Opus | 43% | About 12,000 calls at a 170,000-token average context: reading the code turn by turn, half of it cache reads |
| Coordinating sessions on Sonnet | 21% | Contexts of 220,000 to 520,000 tokens; the 4.5% of calls that follow an idle gap past the cache's five minutes cost 52% |
| Other subagents on Sonnet | 21% | A quarter of it re-writes the cache after a long test run |
| A person's own sessions | 16% | Work outside the workflow commands |

The forces behind those figures:

- **Every call re-sends its whole context.** It is billed at the cache-read rate while the prompt cache holds it and
  at the cache-write rate, 25 times as much, once the cache has expired. Copilot bills Sonnet 5.5 at 200 AI credits
  per million input tokens, 10 per million cache reads, 250 per million cache writes and 1,000 per million output
  tokens, Opus 5.5 at twice those, and Haiku 5.5 at a twentieth of Sonnet's, a tenth for cache reads
  ([models and pricing](https://docs.github.com/en/copilot/reference/copilot-billing/models-and-pricing), read
  2026-12-26). Copilot's cache lasts five minutes. Claude Code's lasts an hour for a subscription's main conversation
  and five minutes for subagents and API keys
  ([prompt caching](https://code.claude.com/docs/en/prompt-caching#which-ttl-each-request-gets), read 2026-12-26). A
  session that switches its model re-reads its whole conversation uncached
  ([switching models](https://code.claude.com/docs/en/prompt-caching#switching-models)).
- **A coordinator's context holds what it follows and what it waits on.** A coordinating command follows a command
  that starts subagents of its own in its own session
  ([ADR-0097](0097-planning-runs-on-opus-and-every-other-stage-on-sonnet.md) decision 4), and the generated Claude
  Code commands reach 204 KB for `plan-issue`, 184 KB for `run-issues` and 171 KB for `ship-plan` (read 2026-12-26).
  Each check of a watched pull request is a model turn on that context
  ([ADR-0098](0098-runs-watch-their-pull-requests-fix-what-blocks-them-and-run-independent-work-side-by-side.md)
  decision 2), and a wait past five minutes lets the cache expire.
- **Both tools nest subagents and resume a session when a background command ends.** Claude Code lets a subagent
  start subagents, three layers below the session by default from version 2.1.219
  ([subagents](https://code.claude.com/docs/en/sub-agents#let-subagents-spawn-their-own-subagents), read 2026-12-26).
  Copilot CLI nests them as deep as the user setting `subagents.maxDepth` allows, on plans with usage-based billing; a
  repository's `.github/copilot/settings.json` can't set it, but can set `model`, `effortLevel` and
  `includeCoAuthoredBy`
  ([CLI configuration](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-config-dir-reference),
  read 2026-12-26). A subagent can't ask the person a question.
- **Design needs the strongest model, and a wrong judgment costs more than a cheap one saves.** Planning and
  re-planning run on Opus ([ADR-0003](0003-agent-work-is-planned-on-a-frontier-model-and-executed-on-a-cheaper-one.md),
  ADR-0097). A step that a cheaper model gets wrong comes back for a re-plan on Opus, at twice Sonnet's rate on a large
  context. A compacted context keeps a summary, which loses detail in both tools.
- **Runs share the machine.** Side-by-side entries (ADR-0098 decision 4) each run the project's build and tests,
  beside CI jobs, virtual machines and the editor. On a 32 GiB machine, running out of memory stopped the editor's
  server on 2026-12-26. A test that an out-of-memory kill ends looks like a failing test.
- **Quality is measured from what runs leave on GitHub.** ADR-0902 checks the commands' text with evals and a scorecard
  and adds no logging to the commands.

## Decision

A coordinator keeps a small context on one model. Each stage runs in a fresh context on its role's model and returns
a short result, scripts do the deterministic work and the waiting, and everything a run needs to go on lives in files
and on GitHub.

1. **Roles name models.**

   | Role | Stages | Model |
   | --- | --- | --- |
   | Design | `plan-issue` and the other `plan-*` commands, `replan-step`, `handoff-plan`, the analyst commands | Opus |
   | Hardest design, started by a person | `plan-fable` and `replan-fable` ([ADR-0908](0908-a-person-starts-plan-fable-and-replan-fable-to-plan-on-fable.md)) | Fable |
   | Coordinate | `orchestrate-plan`, `run-issues`, `run-issues-all-in`, `run-feedback`, `address-feedback`, `run-epic` | Sonnet |
   | Execute, review, land, gather facts | `execute-step` and its executors, `review-plan-diff`, `review-code`, `ship-plan`, `finish-plan`, `continue-plan`, the fact-gathering subagents | Sonnet |

   Each role keeps the effort the installer gives it. No role runs on Haiku. A command's text names a model by its
   family, never by its version. The versions come from one place in each tool: Claude Code's aliases (`opus`,
   `sonnet`, `fable`), which its executor names too, and the installer's model parameters for Copilot
   (`workflow/Install-HybridWorkflow.ps1`). A coordinator never switches its own model: it hands a stage on another
   model to a subagent.
2. **Every stage runs in a fresh context.** A coordinator hands each stage to a subagent on the stage role's model and
   keeps only what the subagent returns: the outcome, what it changed, and what it needs next, in a few lines. The
   stage's command text, reads and tool output stay in the subagent. A stage that starts subagents of its own, such as
   `orchestrate-plan`, `address-feedback` or a story's `run-issues-all-in`, runs in a subagent too, nested as the tool
   allows. A stage that needs the person returns its question, and the coordinator asks it. Where the tool can't nest
   a stage, as in Copilot without usage-based billing, the coordinator follows that stage's text itself, in its own
   session. This replaces ADR-0097 decision 4.
3. **Reading is separate from deciding.** Every design stage hands the reading that only gathers facts to Sonnet
   subagents, which write each fact with its source, a file and line or a URL, to the untracked `PLAN-CONTEXT.md`, as
   a Fable run's legwork does (ADR-0908 decision 5). The designer reads that file, opens the sources each decision
   rests on, and decides. A design stage that runs as a subagent starts its fact-gathering subagents itself. Where it
   can't, its coordinator gathers the facts before it, as
   [ADR-0909](0909-a-session-on-any-model-starts-plan-fable-which-hands-the-planning-to-a-subagent-on-fable.md)
   decision 1 does for Fable.
4. **Code does the mechanics.** Deterministic work runs as scripts that the installer ships beside `Get-PlanState.ps1`
   and `check-default-branch.mjs`, written in the order of languages
   [ADR-0021](0021-tooling-is-written-in-nodejs-then-go-then-powershell.md) gives. That covers reading a plan's state,
   running a step's Done-when command and committing the step, setting up and removing a worktree, and reading a pull
   request's checks, reviews and mergeability. A script prints a short summary and, when something fails, the tail of
   the failing command's output. A model never reads a whole log.
5. **Waiting costs no model turns.** A run that waits on a pull request starts a watcher script as a background command.
   The script polls GitHub on ADR-0098's schedule, every minute and backing off to five while nothing moves, and exits
   with one summary line when something needs a model or when the run's wait limit passes. Something needs a model
   when a review or comment arrives, a check fails or finishes, a conflict appears, or the pull request merges or
   closes. The session resumes when the command ends. A session whose tools can't run a command in the background
   polls in model turns, sleeping at most 240 seconds between checks, so each check lands within a five-minute cache.
   This amends ADR-0098 decision 2: the schedule is the same, and a script keeps it.
6. **State lives in files and on GitHub.** Everything a run needs to go on is in `PLAN.md`, `PLAN-CONTEXT.md`, its
   pull requests and, for an epic, its status comment
   ([ADR-0078](0078-the-epic-runner-is-a-bounded-reconcile-pass-over-state-on-github.md)). A coordinator can end, be
   compacted or start a fresh context between any two stages without losing work. `run-epic` takes each story's
   action in a subagent, as decision 2 says, so its session keeps one short summary per pass.
7. **Heavy commands run one at a time, and a killed one runs again alone.** Every build and test command a run
   executes goes through the step script of decision 4, whether an executor, a Done-when or the review's gate runs
   it. That script takes one lock shared by every run on the machine, in its temporary folder. Side-by-side entries
   still plan, execute and review at once, but their builds and test suites run one at a time. When a machine sets
   the environment variable `AGENT_HEAVY_WRAPPER`, the script puts its words, split at spaces, before each such
   command, such as a command that runs it in a memory-capped scope. A wrapper that exits 75 (`EX_TEMPFAIL`) had too
   little memory to start the command: the script waits, without model turns, and tries again. A command that a
   signal ends, such as an out-of-memory kill (exit code 137 or 143 on Linux), runs once more alone before it counts
   as a failure. When a signal ends it again, the run stops and says the machine ran out of memory, rather than
   sending the step back for a re-plan.
8. **The template ships the settings its commands rely on; a machine sets the rest.** A project made from the
   template gets `.github/copilot/settings.json` with `model` set to the coordinators' Sonnet model, so Copilot CLI
   starts on Sonnet there without a `/model` step, and `includeCoAuthoredBy` set to `false`, as
   [ADR-0002](0002-commits-are-attributed-to-people-not-agents.md) asks. The project's `.claude/settings.json` holds
   Claude Code's equivalent, and its `env` sets `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH` to 4: decision 2's deepest
   stage is three levels below the session, a story's run, a stage, and its executor or fact-gatherers, and the
   fourth is a margin, not room for a runaway fan-out. VS Code's agent host takes its trailer from the person's own
   setting `chat.agentHost.copilot.includeCoAuthoredBy`, whose application scope neither a repository nor a
   machine's files reach. Settings a repository can't set belong to the machine's own setup, such as Copilot's
   `subagents.*`. So does a person's own default outside template projects: their session model, notifications,
   keeping a laptop awake and the folders they trust. This amends ADR-0097's first consequence: in a template
   project, a Copilot CLI session starts on Sonnet without a `/model` step.
9. **Cost is measured by role, beside quality.** A person-run report among this repository's tools reads the local
   session stores of Copilot (each call's usage) and Claude Code (its transcripts' usage). It gives credits by model,
   role and stage, the share spent re-writing an expired cache, and each call's context size. A change to a role's
   model or effort, or to which stages run in subagents, names the report's figures from before and after the change,
   beside the eval or scorecard evidence
   [ADR-0902](0902-the-shipped-commands-improve-through-measured-changes-to-their-text.md) asks for. The commands add
   no logging, and the report's figures stay with the person who runs it.

## Options considered

| Force | A. As is | B. Tune only | C. Thin coordinators (chosen) | D. Workflow programs |
| --- | --- | --- | --- | --- |
| Credits, estimated from the Context's figures | The baseline | About a tenth less: 240-second waits, Sonnet reading for planners | About a third less: no polling turns, cheap cache misses, Sonnet reading | The least: C's savings and no coordinator turns |
| Design quality | Opus designs | Opus designs from gathered facts | As B, each change gated by evals | As C |
| Coordinator context | Grows past 500,000 tokens | Grows past 500,000 tokens | A short summary per stage | None: code holds the state |
| One text for every tool (ADR-0003) | Yes | Yes | Yes; a tool that can't nest follows the stage itself | No: each tool's workflow runtime is its own code |
| Machine safety | None | None | One heavy command at a time; a killed one runs again alone | As C, written for each runtime |
| Maturity and lock-in | None | None | Documented features of both tools | Copilot's dynamic workflows are a public preview behind experimental mode |
| Cost to build | None | One or two plans | Five plans | A rewrite of every coordinating command for each tool |

- **A. As is.** Rejected: the coordinators' contexts keep growing until a run fills them
  ([#1058](https://github.com/NCodeGroup/project-template/issues/1058)), and a fifth of the budget goes on cache
  writes after waits.
- **B. Tune only.** Rejected as the end state: it cuts the price of each polling turn and of planners' reading, but a
  coordinator still carries every stage's text and output. Its two changes are part of C.
- **C. Thin coordinators (chosen).** It cuts the waste where it arises, keeps one text for every tool and the
  person's place in the run, and builds on features both tools document.
- **D. Workflow programs.** Claude Code's Workflows and Copilot's dynamic workflows run the orchestration as code and
  call models only for judgment ([workflows](https://code.claude.com/docs/en/workflows),
  [dynamic workflows](https://docs.github.com/en/copilot/concepts/agent-capabilities/agent-powered-workflows-and-operations/dynamic-workflows),
  read 2026-12-26). Rejected while both aren't stable: the two runtimes differ, Copilot's needs experimental mode, and
  the commands' shared text would split by tool. C's scripts are the steps such a program would call.
- **A cheaper model for coordination, such as Haiku at a twentieth of Sonnet's rate.** Rejected: a coordinator checks
  each step, decides what a run may merge and judges review findings from long texts, and a wrong call there costs an
  Opus re-plan or a bad merge. C makes coordination cheap by keeping its context small instead.

## Consequences

- A coordinator's context stays near the size of its command and one summary per stage, so a cache miss after a wait
  costs little and a long run doesn't fill its context.
- A run spends no model turns while it waits on CI or a review, and a design stage on Opus reads facts that Sonnet
  gathered, at half Opus's rate.
- More subagents run, each reading its own command, and a subagent's cache lasts five minutes in both tools. Splitting
  the long commands into parts
  ([ADR-0906](0906-a-shipped-skill-longer-than-one-read-is-split-into-parts-in-its-own-folder.md),
  [ADR-0907](0907-a-split-skills-files-keep-within-a-read-limit-and-a-split-proves-its-text-unchanged.md)) keeps
  each read to what its case needs.
- A design stage can miss a fact that its fact-gathering subagents didn't report. The designer opens the source of
  each fact a decision rests on, and the evals of decision 9 show a loss.
- Side-by-side entries wait for one another's builds and test suites, which trades their speed for the machine's
  memory.
- Copilot without usage-based billing can't nest stages, so its coordinators follow them in their own session.
  Decisions 4, 5 and 7 still apply there.
- Plans build it, each naming the evidence decision 9 asks for:
  1. the watcher script, the 240-second sleep for sessions that can't wait in the background, and
     `.github/copilot/settings.json`;
  2. the step script, with its lock and its second run of a killed command, and the executors' build and test
     commands through it;
  3. stages that start subagents run in subagents, with the fallback, and every text that says a subagent can't start
     subagents follows decision 2;
  4. fact-gathering subagents for every design stage;
  5. the usage report.
- A machine's own setup gives Copilot CLI the same `subagents.maxDepth` of 4 and a `subagents.maxConcurrency` its
  memory holds. Where it runs an out-of-memory killer, the setup keeps the agent CLIs off its list and puts builds,
  test runners and virtual machines first. It sets `AGENT_HEAVY_WRAPPER` to its memory-capping wrapper, one that
  exits 75 when the machine lacks the memory to start a command.
- It is right when the report shows credits per landed plan down by a quarter or more, cache re-writes under a tenth of
  a coordinator's credits, and no coordinator call past 150,000 tokens, and when the evals pass as before and the
  scorecard's signals are no worse. It is wrong when re-plans per plan rise, which would mean the gathered facts fall
  short, or when side-by-side runs finish no sooner than runs one at a time.
- When both tools ship their workflow runtimes as stable, D is weighed again, and a record that adopts it supersedes
  this one.

## References

- [ADR-0003](0003-agent-work-is-planned-on-a-frontier-model-and-executed-on-a-cheaper-one.md): agent work is planned
  on a frontier model and executed step by step on a cheaper one.
- [ADR-0097](0097-planning-runs-on-opus-and-every-other-stage-on-sonnet.md): planning runs on Opus and every other
  stage on Sonnet.
- [ADR-0098](0098-runs-watch-their-pull-requests-fix-what-blocks-them-and-run-independent-work-side-by-side.md):
  runs watch their pull requests, fix what blocks them and run independent work side by side.
- [ADR-0902](0902-the-shipped-commands-improve-through-measured-changes-to-their-text.md): the shipped commands
  improve through measured changes to their text.
- [ADR-0908](0908-a-person-starts-plan-fable-and-replan-fable-to-plan-on-fable.md) and
  [ADR-0909](0909-a-session-on-any-model-starts-plan-fable-which-hands-the-planning-to-a-subagent-on-fable.md): Fable
  planning, and the legwork that Sonnet does for it.
- [#1058](https://github.com/NCodeGroup/project-template/issues/1058): coordinators fill their context by following
  long commands in their own session.
- Claude Code: [subagents](https://code.claude.com/docs/en/sub-agents),
  [prompt caching](https://code.claude.com/docs/en/prompt-caching), [workflows](https://code.claude.com/docs/en/workflows).
- GitHub Copilot: [CLI configuration](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-config-dir-reference),
  [models and pricing](https://docs.github.com/en/copilot/reference/copilot-billing/models-and-pricing).
