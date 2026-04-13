#!/usr/bin/env bash
# Stop hook: if the session made code changes but never invoked code-reviewer,
# inject a reminder so the PM doesn't ship without review.
#
# This is a soft gate — it prints to stderr, which Claude Code surfaces back
# into the conversation as a reminder for the next turn. It does NOT block exit,
# since many sessions end legitimately (spec-only runs, /tracks, etc.).
set -u

# Heuristic: was there any uncommitted or freshly-committed change in this session?
# We check if the working tree has unstaged / staged changes, OR if HEAD moved
# during this session (presence of ORIG_HEAD is a weak signal).
HAS_CHANGES=0
if ! git diff --quiet 2>/dev/null || ! git diff --cached --quiet 2>/dev/null; then
  HAS_CHANGES=1
fi

# If there are no source changes visible, nothing to warn about.
[ "$HAS_CHANGES" = "0" ] && exit 0

# If the transcript shows code-reviewer ran, we're fine. The transcript path
# is provided in $CLAUDE_TRANSCRIPT_PATH by the harness; if not available we
# fall back to just warning.
if [ -n "${CLAUDE_TRANSCRIPT_PATH:-}" ] && [ -f "$CLAUDE_TRANSCRIPT_PATH" ]; then
  if grep -q 'code-reviewer' "$CLAUDE_TRANSCRIPT_PATH" 2>/dev/null; then
    exit 0
  fi
fi

cat >&2 <<'MSG'
[conductor] Quality gate reminder:
  This session modified code but did not invoke the `code-reviewer` sub-agent.
  Before shipping, run /ship or dispatch `code-reviewer` per track.
MSG
exit 0
