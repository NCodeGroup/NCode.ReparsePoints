# 0905. The evals sign in to Claude through workload identity federation

- **Status:** Accepted (amended by 0915)
- **Date:** 2026-12-10
- **Amends:** 0902

## Context

[ADR-0902](0902-the-shipped-commands-improve-through-measured-changes-to-their-text.md) decision 6 runs the evals on
`workflow_dispatch`, in an environment of the template's repository, `evals`, whose required reviewers approve each run
and which holds `ANTHROPIC_API_KEY` as its secret. That key lasts until someone revokes it, and every Claude Code
session a run starts, which reads a fixture's text with its tools allowed, holds it in its environment.

Anthropic's workload identity federation trades a token that a workload's own platform issues for a short-lived
Anthropic access token, with no key stored (Claude Platform documentation and Claude Code changelog, read 2026-12-10):

- A GitHub Actions job with `id-token: write` can ask GitHub for an OIDC token, which lasts about five minutes and is
  exchanged once. For a job in an environment, its `sub` claim is `repo:<owner>/<repo>:environment:<name>`, whatever
  the branch. The job's steps get `ACTIONS_ID_TOKEN_REQUEST_URL` and `ACTIONS_ID_TOKEN_REQUEST_TOKEN`, with which any
  process in the job can ask for a token, for any audience, until the job ends.
- A federation rule, set up in the Claude Console, matches a token's claims and targets a service account in a
  workspace. The exchange mints an access token for that workspace that lasts the rule's `token_lifetime_seconds`.
- Claude Code exchanges the token itself when `ANTHROPIC_FEDERATION_RULE_ID`, `ANTHROPIC_ORGANIZATION_ID`,
  `ANTHROPIC_SERVICE_ACCOUNT_ID` and `ANTHROPIC_IDENTITY_TOKEN_FILE` are set, and reads the file again each time it
  exchanges again. `ANTHROPIC_API_KEY` and `ANTHROPIC_AUTH_TOKEN` take precedence over federation. Processes that share
  a profile, through `ANTHROPIC_CONFIG_DIR` and `ANTHROPIC_PROFILE`, share one exchanged token, which Claude Code
  2.1.268 fixed for processes that run one after another. `ANTHROPIC_WORKSPACE_ID` is needed only for a rule enabled
  for more than one workspace: for a rule bound to one, the exchange takes that one. A variable set to an empty value
  can take a credential's place, so a variable not used is unset, not left empty.

## Decision

1. **The evals sign in to Claude through workload identity federation, not an API key.** The `evals` environment holds
   no `ANTHROPIC_API_KEY`. Its variables, not secrets, name the federation rule, the organization, the service account
   and the workspace: they are identifiers and grant nothing alone. The workspace's may stay unset, since the rule is
   bound to one workspace. ADR-0902 decision 6 stands otherwise: the evals run
   on `workflow_dispatch`, in the `evals` environment, whose required reviewers approve each run, with a budget.
2. **The federation rule trusts only the `evals` environment.** It matches the subject
   `repo:NCodeGroup/project-template:environment:evals`, the claim `repository_owner` `NCodeGroup` and the audience
   `https://api.anthropic.com`, so only a job a reviewer approved signs in, on whichever branch the evals run. Its
   `token_lifetime_seconds` is 600: the access token Claude Code caches beside the profile, where a session can read
   it, lasts ten minutes, and Claude Code then exchanges the newest GitHub token in the file for another. Its service
   account works in a workspace of its own, whose spend limit caps a month's runs as the budget input caps one.
3. **`tests/evals/identity-token.mjs` runs the harness.** It asks GitHub for the job's token, writes it to a file and a
   federation profile beside it, and runs the harness with the variables that name them, writing a new token every
   four minutes until the harness exits. It gives the harness neither GitHub's token request nor an Anthropic key or
   auth token, so no session finds GitHub's token request in its own environment, and no key overrides the federation.
   The wrapper's environment and that of the workflow step's shell still hold the request, and a session runs with its
   tools allowed as the same user, so a session that reads their `/proc/<pid>/environ` can ask GitHub for a token, for
   any audience, until the job ends. The reviewers' approval of each run, which already guards the fixtures' text the
   sessions read, guards this too.
4. **A person's run is unchanged.** Run by hand, the harness uses the Claude Code sign-in of whoever runs it.

## Options considered

### How the workflow signs in to Claude

- An API key as the environment's secret, as ADR-0902 chose. Rejected: the key lasts until it is revoked, and every
  session a run starts holds it.
- Federation with an access token that outlasts the job's 180 minutes, exchanged once. Rejected: a token a session can
  read would last hours, and the documentation doesn't say how long before expiry Claude Code exchanges again.
- claude-code-action, which supports federation. Rejected: it runs one Claude Code task on a pull request or an issue,
  not a harness that starts a session for each fixture and judge.
- Federation with GitHub's token written again every four minutes, by a script that runs the harness (chosen): with
  the rule's ten-minute token lifetime, every token a session could read expires within ten minutes.

### Where the refresh runs

- In the workflow's step. Rejected: logic in a workflow's text goes untested.
- A PowerShell script beside the harness. Rejected:
  [ADR-0021](0021-tooling-is-written-in-nodejs-then-go-then-powershell.md) puts tooling in Node.js first, and a
  Node.js test stands in for GitHub's token endpoint with `node:http`.
- A Node.js script that runs the harness as its child, tested in `tests/node/` (chosen).

### How the sessions are kept from GitHub's token request

- Running the harness as another user, or in a PID namespace mounted with `hidepid`, so no session can read the
  environment of a process above it. Rejected: it needs root on the runner and a setup the wrapper's tests can't run
  on Windows, and a session would still hold the exchanged Anthropic token, which lasts up to ten minutes.
- Leaving the request out of the harness's environment alone (chosen): a session can still read it from the wrapper's
  environment or the step shell's, and the reviewers' approval of each run guards that.

## Consequences

- A person sets up the Claude Console's federation issuer, service account and rule, and the `evals` environment's
  variables, once, before the Evals workflow's first run.
- A run stops as it starts, naming the cause, when the job lacks `id-token: write`, a variable is missing or GitHub
  refuses the token. An exchange Anthropic refuses shows its reason in the Console's authentication history.
- The evals' cost lands on the service account's workspace.

## References

- [ADR-0021](0021-tooling-is-written-in-nodejs-then-go-then-powershell.md): tooling is written in Node.js, then Go,
  then PowerShell.
- [ADR-0902](0902-the-shipped-commands-improve-through-measured-changes-to-their-text.md): the shipped commands improve
  through measured changes to their text.
- Claude Platform documentation:
  [workload identity federation with GitHub Actions](https://platform.claude.com/docs/en/manage-claude/wif-providers/github-actions)
  and [its reference](https://platform.claude.com/docs/en/manage-claude/wif-reference).
- claude-code-action's `base-action/src/workload-identity.ts`, which shares one exchanged token across the Claude Code
  processes it starts the same way.
