#!/usr/bin/env bash
# Copyright (c) 2026 Marcin Polewski
# SPDX-License-Identifier: MIT
#
# ensure-githooks.sh - have Git run .githooks in a Claude Code cloud session's clone.
#
# session-start.sh in this folder runs this file, from the SessionStart hook in .claude/settings.json. A cloud session
# clones the repository fresh and nothing in it sets core.hooksPath, so .githooks/pre-push, which refuses a push to
# the default branch under protect: hook, wouldn't run there (ADR-0056). In a cloud session (CLAUDE_CODE_REMOTE is
# "true") whose clone has .githooks/pre-push, it runs git config core.hooksPath .githooks and prints one line, when
# core.hooksPath prints nothing, the clone has no .pre-commit-config.yaml, and the folder git rev-parse --git-path
# hooks prints holds no hook of its own (a file whose name doesn't end in .sample). It leaves any other clone as it
# is, does nothing on a developer's own machine, and always exits 0 (ADR-0017).
#
# This file comes from the project template, and template updates replace it.

[ "${CLAUDE_CODE_REMOTE:-}" = "true" ] || exit 0
project="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
cd "$project" 2>/dev/null || exit 0
[ -f .githooks/pre-push ] || exit 0
git rev-parse --git-dir >/dev/null 2>&1 || exit 0
[ -z "$(git config --get core.hooksPath)" ] || exit 0
[ -e .pre-commit-config.yaml ] && exit 0
hooks="$(git rev-parse --git-path hooks)" || exit 0
for hook in "$hooks"/*; do
    [ -f "$hook" ] || continue
    case "${hook##*/}" in
        *.sample) ;;
        *) exit 0 ;;
    esac
done
if git config core.hooksPath .githooks 2>/dev/null; then
    echo "ensure-githooks: set core.hooksPath to .githooks, so .githooks/pre-push runs in this clone."
else
    echo "ensure-githooks: could not set core.hooksPath to .githooks; run git config core.hooksPath .githooks."
fi
exit 0
