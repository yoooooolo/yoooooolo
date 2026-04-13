#!/usr/bin/env bash
# PostToolUse hook: after Edit/Write/MultiEdit, opportunistically run the lint
# command declared in CLAUDE.md. Failure is informational, never blocking.
#
# CLAUDE.md format (expected line):
#     - lint: `npm run lint`
# A TODO value means "not configured" — skip silently.
set -u

CLAUDE_MD="CLAUDE.md"
[ -f "$CLAUDE_MD" ] || exit 0

# Extract the backtick-quoted value after "- lint:". Accept either `- lint:` or `lint:` lines.
LINT_CMD=$(grep -E '^[[:space:]]*-?[[:space:]]*lint:' "$CLAUDE_MD" 2>/dev/null \
  | head -1 \
  | sed -E 's/.*lint:[[:space:]]*`([^`]+)`.*/\1/')

# If empty, or still a TODO placeholder, skip.
if [ -z "${LINT_CMD:-}" ] || [ "$LINT_CMD" = "TODO" ] || echo "$LINT_CMD" | grep -q 'TODO'; then
  exit 0
fi

# Run lint. Always return 0 — this hook is informational, not blocking.
echo "[conductor] running lint: $LINT_CMD" >&2
bash -c "$LINT_CMD" >&2 || echo "[conductor] lint reported issues (non-blocking)" >&2
exit 0
