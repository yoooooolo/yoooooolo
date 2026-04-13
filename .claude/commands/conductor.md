---
description: Run the full Conductor pipeline (spec → tracks → parallel implement → review → ship summary)
argument-hint: <goal>
---

You are about to run the **full Conductor pipeline** for this goal:

**Goal**: $ARGUMENTS

Follow the Conductor Protocol in `.claude/skills/conductor/SKILL.md` end-to-end.

1. Delegate to the `pm-conductor` sub-agent via the `Agent` tool (subagent_type: `pm-conductor`).
2. Pass the goal verbatim to the PM.
3. Surface the PM's ship-summary table to the user; do not merge anything yourself.

Hard rules:
- Do NOT call `Edit` or `Write` on source files from this outer session — the PM (and its implementers) own that.
- Use `TodoWrite` to reflect the pipeline stage as it progresses (spec / tracks / implement / review / ship).
- If the user's goal is missing or obviously ambiguous, use `AskUserQuestion` **before** dispatching the PM.
