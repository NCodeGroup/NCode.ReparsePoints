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
