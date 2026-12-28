### Feature

Plan this feature for a smaller model to implement:

the issue above

Research first, then design:

1. Read the code paths the feature touches, end to end. Find the closest existing feature and use it as the template.
2. List the inputs, outputs, error cases and edge cases. Check how similar code handles validation, errors, logging and configuration.
3. Choose the design. Where real alternatives exist, pick one and record why under Decisions. A web frontend, such as an application, a page a release ships or a documentation site, is built on the stack ADR-0095 in `docs/decisions/project-template/` names for its kind, never one chosen for this plan.
4. Identify what could break: callers of changed functions, stored or serialized formats, public APIs, migrations, performance.
5. Decide how each part is verified — unit tests first, then an integration or end-to-end check if the project has them. Tooling the later steps use is a part too: plan it as an early step of its own, with tests of its own, before the first step that uses it.
6. If a requirement is ambiguous in a way that changes the design, ask me before writing the plan.
7. Sweep once for what the change makes stale, and plan the edit of each place found: For each file or behavior the change removes or alters, search the accepted decision records, and every table, row and paragraph of the repository's documents that describes it, such as with `git grep` for its name and for the words the documents use for it. A change that contradicts an accepted record amends it: a new record with its `Amends:` line and the sentence of its decision that says what changes, `amended by` on the old record's status line, and the index row of both. A change that vendors a third-party file brings the license statement and each list of what is vendored up to date.
