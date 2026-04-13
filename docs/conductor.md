# Conductor 机制使用指南

> 让 Claude Code 的主 agent 扮演 **PM**，高效而不失水准。

## 一张图看懂

```
用户: /conductor "加一个 dark mode"
            │
            ▼
     ┌────────────┐
     │ pm-conductor│   <-- 主 PM，不写代码
     └─────┬──────┘
           │ 1. intake：澄清需求（可选 AskUserQuestion）
           │ 2. 派 spec-writer → specs/dark-mode.md
           │ 3. 派 track-planner → specs/dark-mode.tracks.md
           │ 4. 并发派 implementer × N（各自 worktree）
           │         track A ──▶ worktree/branch A
           │         track B ──▶ worktree/branch B
           │         track C ──▶ worktree/branch C
           │ 5. 对每个 worktree 派 code-reviewer
           │ 6. 汇总 → 让用户决定 ship
           ▼
         用户批准
           │
           ▼
         合并/push/清理 worktree
```

## 为什么这样设计

| 痛点 | 传统做法 | Conductor 做法 |
|---|---|---|
| 主 agent context 爆炸 | 所有事都塞进一个会话 | PM 只保留高层状态，细活派给子 agent |
| 并行受限 | 一个 PR 一个 PR 做 | 多个 worktree 同时干，互不冲突 |
| 质量没兜底 | 全靠 prompt 劝说 | hooks + 强制 `code-reviewer` 双保险 |
| PM 越权写代码 | 给全工具一把梭 | PM 工具里**剥离** Edit/Write，只能派单 |

## 目录结构

```
.
├── CLAUDE.md                      # 项目守则（自动加载）
├── docs/conductor.md              # 本文件
├── specs/                         # 产出物：spec 和 tracks
│   └── <slug>.md / <slug>.tracks.md
└── .claude/
    ├── settings.json              # hooks：质量门
    ├── agents/
    │   ├── pm-conductor.md        # PM 主 agent
    │   ├── spec-writer.md
    │   ├── track-planner.md
    │   ├── implementer.md         # 在 worktree 里跑
    │   └── code-reviewer.md       # 只读，出 verdict
    ├── commands/
    │   ├── conductor.md           # /conductor <目标>
    │   ├── spec.md                # /spec <目标>
    │   ├── tracks.md              # /tracks <spec 文件>
    │   └── ship.md                # /ship
    └── skills/
        └── conductor/SKILL.md     # PM 工作流手册
```

## 常用场景

### 场景 1：端到端跑一个功能
```
/conductor 给 README 加一个技能雷达图，SVG 直出
```
PM 会：先写 spec、拆 tracks、并行派发 worker、每个 worker 在独立 worktree 里写代码、过 review、最后汇总等你拍板。

### 场景 2：只想要一份 spec
```
/spec 给 profile 页加访客计数器
```
PM 只调用 `spec-writer`，把 spec 落到 `specs/visitor-counter.md`，含：问题定义、非目标、设计要点、**验收标准**、风险。

### 场景 3：spec 已经手写，想拆 tracks
```
/tracks specs/visitor-counter.md
```
PM 只调用 `track-planner`，输出并行 tracks 到 `specs/visitor-counter.tracks.md`，含依赖图、文件冲突分析、推荐并发度。

### 场景 4：所有 track 都写完了，准备合
```
/ship
```
PM 逐 worktree 派 `code-reviewer`，汇总所有 verdict 给你看，你决定合哪个、重做哪个。

## 质量门（中等强度）

1. **机制层（hook）**：
   - `PostToolUse`：代码被 Edit/Write 后，若 `CLAUDE.md` 里配了 lint/format 命令，自动跑一遍（不阻塞，只提示）。
   - `Stop`：主 agent 结束前，若本轮有代码改动但没调用过 `code-reviewer`，注入 reminder 拦截。

2. **流程层（prompt）**：
   - `pm-conductor` 的 skill 里硬性规定：**Ship 前必须过 `code-reviewer`**。
   - `code-reviewer` 的输出契约：必须以 `VERDICT: pass` 或 `VERDICT: changes-requested: <原因>` 结尾。

## 常见问题

**Q: PM 会不会偷偷自己写代码？**
A: 不会。`pm-conductor.md` 的 `tools` 白名单里没有 `Edit` / `Write`，从工具层就禁了。

**Q: Worker 崩了怎么办？**
A: `Agent` 工具返回 error，PM 会在汇总里显式标出哪个 track 失败，你可以让它重试或手动接手。

**Q: Worktree 没清理怎么办？**
A: `/ship` 末尾会列出所有仍活跃的 worktree 分支，你可以选择性清理。手动清理命令：
```bash
git worktree list
git worktree remove <path>
git branch -D <branch>
```

**Q: 想让 PM 直接写代码怎么办？**
A: 编辑 `.claude/agents/pm-conductor.md` 的 `tools` 字段，加上 `Edit, Write`——但不建议，这就失去了 Conductor 的核心价值。

**Q: 只想单次跑，不想每次都走完整流程？**
A: 直接 `/spec` 或 `/tracks` 单独用即可；或不用任何 slash 命令，正常对话——这时 Claude Code 按 `CLAUDE.md` 的守则行动，但不会强制走 conductor 流程。

## 扩展

- 加新的 worker 角色：在 `.claude/agents/` 下新建 `.md`，用 YAML frontmatter 声明 `name` / `tools` / `model`。
- 改并发度：在 `.claude/skills/conductor/SKILL.md` 里调 `MAX_PARALLEL_TRACKS`。
- 接入 CI 门：升级 `.claude/settings.json` 加 PreStop hook 调 `gh pr checks`（可选）。
