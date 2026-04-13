---
description: Decompose an existing spec into parallel tracks (specs/<slug>.tracks.md)
argument-hint: <spec-file-path>
---

Decompose the given spec into parallel tracks.

**Spec file**: $ARGUMENTS

Steps:
1. Verify the spec file exists (Read it).
2. Delegate to the `track-planner` sub-agent via the `Agent` tool (subagent_type: `track-planner`), passing the spec path.
3. When it returns, report:
   - Number of tracks
   - Recommended concurrency
   - Any flagged conflicts (tracks that touch the same files)

Do not dispatch implementers from this command — that's `/conductor`'s job. This command only produces the plan.
