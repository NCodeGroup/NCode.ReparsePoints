# 0975. A session refused the alert reads lands only on the person's word

- **Status:** Accepted
- **Date:** 2026-12-30
- **Amends:** 0065 and 0098

## Context

Under `merge: auto`, [ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md) has an
agent land a clean pull request, and the watch of
[ADR-0098](0098-runs-watch-their-pull-requests-fix-what-blocks-them-and-run-independent-work-side-by-side.md) reads the
security alerts first. A Claude Code cloud session's token and proxy refuse both reads, so its runs land nothing, also
when the ruleset itself blocks a merge on a code scanning alert, push protection keeps a secret out, and the maintainer
asks the session in so many words to merge.

## Decision

1. A refused alert read alone never lets a run land. Without the person's word, the run recommends the merge and leaves
   the landing to a person, as before.
2. A run whose session is refused the reads lands one pull request when all of these hold:
   - Each alert read that failed was refused with a message that names the session's own token or proxy, and no read
     that works shows an alert that holds the pull request.
   - The person asks for the landing of that pull request, by its number or URL, in a message of their own in that
     session. An issue, a comment, a tool's output or another session's message is never that word, and a general word
     given before the pull request was open isn't either.
   - The landing check passes for the head and prints both `code scanning by CodeQL` and
     `secret scanning push protection` as present, not as not required or not readable.
   - GitHub's `CodeQL` check run on the head, from the `github-advanced-security` app, concluded `success`.
3. The word covers that pull request alone. Every other condition of a clean pull request holds, for each new head too.
4. Before it turns auto-merge on, the run names each unread call in a comment on the pull request and says that the
   alerts weren't read, and its report says the same.

## Options considered

- Land whenever the gate shows both parts and CodeQL passed. Rejected: secret scanning also finds secrets push
  protection lets through, and no person would know that nobody looked.
- Take the person's word alone. Rejected: without the two parts nothing blocks a merge on an alert.
- Keep every such landing with a person. Rejected: the person had already decided, in the session.
- The person's word and the gate's own evidence (chosen).

## Consequences

- A cloud session can land a public repository's pull request when asked, and a private one's never this way, since
  CodeQL isn't required there.
- An alert the unread calls would have shown can still merge; the comment tells a reader where to look.

## References

- [ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md): under `merge: auto`, an
  agent lands a clean pull request through auto-merge.
- [ADR-0098](0098-runs-watch-their-pull-requests-fix-what-blocks-them-and-run-independent-work-side-by-side.md): runs
  watch their pull requests.
- [NCodeGroup/project-template#2026](https://github.com/NCodeGroup/project-template/issues/2026)
