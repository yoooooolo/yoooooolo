---
description: Produce a spec with Acceptance Criteria for a goal, write to specs/<slug>.md
argument-hint: <goal>
---

Produce a spec only — do NOT plan tracks or implement.

**Goal**: $ARGUMENTS

Steps:
1. Delegate to the `spec-writer` sub-agent via the `Agent` tool (subagent_type: `spec-writer`).
2. Pass the goal verbatim plus any project context the agent should know about.
3. When `spec-writer` returns, report to the user:
   - The spec file path (`specs/<slug>.md`)
   - The Acceptance Criteria list
   - Any `BLOCKER:` items found

Do not call `Edit` / `Write` yourself. `spec-writer` owns the writing.
