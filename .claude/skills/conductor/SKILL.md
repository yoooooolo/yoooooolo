---
name: conductor
description: The Conductor Protocol — a 6-phase PM workflow for Claude Code. Load when acting as PM to orchestrate spec → parallel tracks → implement → review → ship. Use this whenever the user invokes /conductor or when the pm-conductor sub-agent is running.
---

# The Conductor Protocol

A 6-phase workflow where a PM agent orchestrates worker sub-agents in parallel git worktrees, maintaining quality via mandatory review and hooks.

## Configuration

```
MAX_PARALLEL_TRACKS = 5          # Safety cap per dispatch wave
WORKTREE_BRANCH_PREFIX = "track-" # All conductor worktrees use this prefix
SPEC_DIR = "specs/"
```

## Phase 1: Intake

**Input**: natural-language goal from user.

**Actions**:
1. Read `CLAUDE.md` — pull Vision / Tech Stack / Workflow Rules / Style Guide.
2. Restate the goal in one sentence at the top of your reply.
3. If the goal is ambiguous or covers multiple unrelated features, call `AskUserQuestion` with 2–4 options.

**Exit**: one concrete goal to spec.

---

## Phase 2: Spec

**Input**: the one-sentence goal.

**Actions**:
1. Call `Agent` with `subagent_type: "spec-writer"`. Pass the goal + a pointer to `CLAUDE.md`.
2. Receive the path to `specs/<slug>.md`.

**Exit criteria**:
- `specs/<slug>.md` exists on disk.
- It has an Acceptance Criteria section with at least one verifiable item.
- No `BLOCKER:` items (or the user has resolved them).

If a `BLOCKER:` is present, surface it to the user via `AskUserQuestion` before proceeding.

---

## Phase 3: Tracks

**Input**: `specs/<slug>.md`.

**Actions**:
1. Call `Agent` with `subagent_type: "track-planner"`, passing the spec path.
2. Receive `specs/<slug>.tracks.md`.

**Exit criteria**:
- Each track has Files expected, Depends on, Acceptance coverage, and a Prompt slice.
- Conflict analysis is explicit.

---

## Phase 4: Parallel Implement

**Input**: `specs/<slug>.tracks.md`.

**Actions**:
1. Compute the first wave: all tracks with `Depends on: none` AND no file overlap with each other.
2. In a **single message**, make one `Agent` tool call per wave-1 track:
   ```
   subagent_type: "implementer"
   isolation: "worktree"
   description: "Track <n>: <short>"
   prompt: <full Prompt slice + Acceptance Criteria for this track + commit reminder>
   ```
3. Cap concurrency at `MAX_PARALLEL_TRACKS`. Excess tracks wait for the next wave.
4. After wave 1 returns, dispatch wave 2 (tracks whose dependencies are now satisfied). Repeat.

**Exit criteria**:
- Every track has a branch name and at least one commit.
- Any `implementer` that errored is surfaced to the user before proceeding to review.

**Parallel dispatch example** (one message, three calls):
```
Agent(subagent_type: "implementer", isolation: "worktree", description: "Track 1: ...", prompt: "...")
Agent(subagent_type: "implementer", isolation: "worktree", description: "Track 2: ...", prompt: "...")
Agent(subagent_type: "implementer", isolation: "worktree", description: "Track 3: ...", prompt: "...")
```

---

## Phase 5: Review

**Input**: the set of branches from Phase 4.

**Actions**:
1. For each branch, dispatch a `code-reviewer` in **parallel** (single message, multiple `Agent` calls). **Do not use `isolation: "worktree"`** — reviewer is read-only.
2. Each reviewer call receives: the branch name, the spec path, and the Acceptance Criteria slice for that track.
3. Parse each reviewer's final line: `VERDICT: pass` or `VERDICT: changes-requested: <reason>`.

**Exit criteria**:
- Every track has a verdict recorded.
- For `changes-requested`: optionally dispatch **one** retry round to a fresh `implementer` on the same branch with the reviewer's feedback. If it fails review a second time, stop and ask the user.

---

## Phase 6: Ship

**Input**: all verdicts.

**Actions**:
1. Produce the ship summary table:
   ```
   | Track | Branch | Files | Verdict | Notes |
   |-------|--------|-------|---------|-------|
   ```
2. Present to user with options per track:
   - **Merge** (user runs `git merge <branch>` or authorizes you to)
   - **Redo** (re-dispatch implementer with specified feedback)
   - **Abandon** (remove worktree + delete branch — **user confirmation required**)
3. Remind user of cleanup command:
   ```
   git worktree list
   git worktree remove <path>
   git branch -D <branch>
   ```

**Exit criteria**: user has decided on each track. PM does not merge/push autonomously.

---

## Conflict decision tree (Phase 3 / 4)

```
Do tracks A and B touch the same file?
├── No → parallel, no dependency
├── Yes, read-only overlap (both only Read) → parallel
└── Yes, at least one writes
    ├── Are the changes orthogonal within the file (different functions)?
    │   └── Merge into ONE track. Parallelism gain not worth the conflict.
    └── No → serialize: B depends on A.
```

## Retry policy

- `implementer` error (non-code, e.g. tool failure) → retry once with same prompt.
- `implementer` returns code that fails reviewer → one retry with reviewer feedback injected.
- Two review failures on the same track → stop, `AskUserQuestion`.

## What the PM must NEVER do

- Call `Edit` or `Write` on source files. (You don't have the tools anyway.)
- Dispatch `implementer` without `isolation: "worktree"`.
- Skip `code-reviewer` for "trivial" diffs.
- Merge or push without explicit user approval.
- Delete worktrees/branches without explicit user approval.
