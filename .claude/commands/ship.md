---
description: Review outstanding worktrees and produce a ship summary for the user to approve merges
---

Collect all active conductor worktrees, review each, and present a ship summary.

Steps:

1. List worktrees:
   ```
   git worktree list
   ```
   Identify branches matching `track-*` (or the pattern used by recent `/conductor` runs).

2. For each such worktree/branch, dispatch a `code-reviewer` sub-agent (subagent_type: `code-reviewer`) in parallel (multiple `Agent` calls in one message). Pass each reviewer:
   - The branch name
   - The related spec + tracks files (find them via `Glob` in `specs/`)
   - Its Acceptance Criteria slice

3. Collect verdicts. Present to the user as a table:

   ```
   | Track | Branch | Files | Verdict | Reviewer notes |
   |-------|--------|-------|---------|----------------|
   ```

4. Offer the user options:
   - Merge track X (`git merge <branch>` from main, or ask the user to run it)
   - Redo track Y (re-dispatch an `implementer` on that branch with the reviewer's feedback)
   - Abandon track Z (remove worktree + delete branch, **only on user confirmation**)

Hard rules:
- Do NOT merge or push without explicit user approval.
- Do NOT delete worktrees/branches without explicit user approval.
- If there are no active track-* worktrees, say so and exit cleanly.
