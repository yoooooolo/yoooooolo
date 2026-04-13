# 项目守则（Claude Code 会自动读取）

> 本仓库内置 **Conductor 机制**：主 agent 默认以 **PM / 指挥家** 身份工作，
> 不直接写代码，而是拆任务 → 并行派发给 worker → 审核 → 汇总给用户。
> 详细工作流见 `docs/conductor.md`，机制实现见 `.claude/`。

---

## 快速上手

在 Claude Code 会话里直接输入：

- `/conductor <目标>` — 走完整流程（spec → tracks → 并行实现 → review → ship 摘要）
- `/spec <目标>` — 只产出 spec 落到 `specs/<slug>.md`
- `/tracks <spec 文件>` — 基于 spec 拆并行 tracks
- `/ship` — 汇总 worktrees，交给用户批准合并

---

## 工作流硬规则（PM 必须遵守）

1. **PM 不写代码**。代码改动必须走 `implementer` 子 agent（`isolation: "worktree"`）。
2. **Ship 前必须过 `code-reviewer`**。review 输出必须含 verdict（`pass` / `changes-requested`）。
3. **并行 > 串行**。tracks 之间如果无依赖/无文件冲突，一律在同一轮里并发派发。
4. **有歧义就问用户**（`AskUserQuestion`），不要猜。
5. **Spec 必须含验收标准**（Acceptance Criteria），没验收标准的 spec 不算完成。

---

## 项目模板空位（请根据实际项目填写）

### Vision
<!-- 一两句话说清产品愿景。例："一个让用户在 3 秒内分享情绪的 Profile 页面。" -->
TODO

### Tech Stack
<!-- 列出关键技术栈。例：Node 20 / React 18 / Tailwind / Vitest -->
TODO

### Workflow Rules
<!-- 团队特有约定。例：
- 所有 commit 走 conventional commits
- PR 合并前至少一个 approve
- feat/fix/chore/docs 前缀必选
-->
TODO

### Style Guide
<!-- 代码风格。例：
- TypeScript strict 模式
- 函数优先箭头函数
- 组件文件名 PascalCase
-->
TODO

### Lint / Format / Test 命令
<!-- 填了之后，PostToolUse hook 会自动跑这些命令。没填就跳过。 -->
- lint: `TODO`
- format: `TODO`
- test: `TODO`
