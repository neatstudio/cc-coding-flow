# cc-flow v2 改进草案（待 Review）

> 这是 v2 草案，用来让 reviewer / codex 评审；不是最终版。
> 改动 4 点：(1) Spec Review Gate、(2) Test Case Review Gate、(3) Agent Report Protocol、(4) Escalation Policy。

---

## 1. Spec Review Gate（新增）

**触发条件**：每次写完一个 Spec（不管 compact 还是 expanded），进入 Plan 之前必须强制走一次独立 review。

**Reviewer 选择**（按可用性优先级）：
1. `codex` skill（独立 diff review / challenge 模式）
2. `reviewer` agent
3. `general-purpose` agent with "you are a Spec reviewer" prompt
4. 用户本人（仅在上述都不可用时）

**Reviewer 收到 prompt 必须包含**：
- Spec 全文
- 原始 Requirement
- Review checklist（acceptance criteria 可测性 / 非目标明确性 / 约束完整性 / 风险已识别 / 测试策略可执行）
- 输出格式要求（结构化 findings）

**Reviewer 必回的 Report 格式**（结构化 JSON-like）：

```markdown
## Spec Review Report
verdict: pass | needs-changes | reject
findings:
  - id: F-001
    severity: blocker | high | medium | low | nit
    location: "<section name>"
    issue: "<one-sentence problem>"
    fix: "<concrete change>"
confidence: <0-1>
followups:
  - "<open question to resolve>"
```

**主控循环**（在主 Claude 上下文执行）：
1. 收到 Reviewer report
2. 我（主控）二次 review findings，剔除误报 / 合并重复
3. 如果 verdict = pass → 进入 Plan 阶段
4. 如果 verdict = needs-changes / reject → 改 Spec，再次送 Review
5. **最多 3 轮**，3 轮后仍有 blocker → 升级到用户

---

## 2. Test Case Review Gate（新增）

**触发条件**：每个 Task 写完测试用例后、或 Spec test strategy 落地前。

**检查项**（reviewer 用此清单）：
- [ ] 每个 acceptance criterion 至少 1 个测试用例覆盖
- [ ] 边界 / 错误路径有覆盖
- [ ] 没有 "装饰性" 用例（永远 pass、断言空、mock 自己）
- [ ] 测试命名能表达意图
- [ ] 测试独立（不依赖运行顺序 / 共享全局状态）

**Reviewer 输出同 §1 Report 格式**。

**主控二次 review** 重点：
- reviewer 给的 "decorative test" 判断是否真的成立
- 覆盖率矩阵：列出每条 AC × 哪个测试覆盖（用表格）

---

## 3. Agent Report Protocol（强化）

**核心原则**：所有被委派的 agent 都有"汇报义务"——不是被问到才说，而是按预设 milestone 主动回报。

**给 agent 的 prompt 必须包含的 Report 块**：

```markdown
## Reporting contract

你需要按以下 milestone 主动 `report`（不需要主控问）：

1. **Start report**：收到任务后 30 秒内返回——"已收到，理解为 X，约束是 Y"
2. **Mid report**：当遇到 (a) 计划外发现、(b) blocker、(c) Spec 冲突时立即报告
3. **End report**：完成任务或判定 blocked 时返回 §1 格式的完整 Report

报告写入位置：stdout（由主控解析），critical blocker 须显式说 `STATUS=BLOCKED: <reason>`。
```

**主控侧的解析规则**：
- 收到 `STATUS=BLOCKED:` → 立即分析是 agent 能力不足还是 Spec/Plan 问题
- 收到 `STATUS=NEEDS-USER-DECISION:` → 升级到用户（见 §4）
- 收到 `STATUS=DONE:` → 触发对应 Gate（§1 或 §2）

**Anti-pattern**（必须显式禁止）：
- agent 静默失败（写一半不报）
- agent 把所有事打包到 End report（失去中途纠偏机会）
- agent 自评"done"但未给出 validation 证据

---

## 4. Escalation Policy（新增）

**只在以下情况上报用户**：

| 情况 | 例子 | 升级方式 |
| --- | --- | --- |
| 4.1 信息物理上不可得 | "用户的 GitHub token 我拿不到" | AskUserQuestion |
| 4.2 多种合理实现路径且 trade-off 不可逆 | 选 A 还是 B 数据库 | AskUserQuestion（带推荐） |
| 4.3 Spec 明确冲突且影响商业决策 | "免费用户到底要不要限流" | AskUserQuestion |
| 4.4 Reviewer 3 轮后仍存在 blocker | — | AskUserQuestion + 现状摘要 |
| 4.5 涉及外部不可逆写 | `git push` / `gh pr create` | 确认提示 |

**不要上报用户的情况**（主控自行决策）：
- 工具选型偏好（sonnet vs opus）
- 文档措辞 / 命名细节
- "是不是应该用 X 库"
- Reviewer 与主控观点不一致（按主控判断，不再问）
- 子任务失败但能降级

**反模式**：把"我想确认一下"作为上报理由——主控默认应直接做。

---

## 5. v2 改造的 SKILL.md 骨架（草案）

```markdown
# cc-flow v2

## Core workflow
Requirement → Spec → **Spec Review Gate** → Plan → Task → **Test Case Review Gate** → Execute → Review → Report

## New gates

### Spec Review Gate (must-pass)
[引用 §1]

### Test Case Review Gate (must-pass)
[引用 §2]

## Agent Report Protocol
[引用 §3]

## Escalation Policy
[引用 §4]
```

---

## 6. Reviewer / Codex 请评审以下问题

1. **§1 Spec Review Gate**：3 轮上限合理吗？是否需要根据 severity 动态调整？
2. **§1 Report 格式**：用 markdown 还是 JSON 更适合 codex 解析？
3. **§2 Test Case Review Gate**：是否漏了 contract test / e2e test 的维度？
4. **§3 Report Protocol**：3 个 milestone 划分对短任务（1 个文件）会不会过重？
5. **§3 解析规则**：主控如何避免被恶意 / buggy agent 误导？
6. **§4 Escalation Policy**：是否还有应升级但漏掉的情况？是否有过度升级的风险？
7. **§5 整体结构**：当前 SKILL.md 是单文件 SKILL.md + 多个 references/v2-*.md 拆分，还是都塞 SKILL.md？
8. **可执行性**：这套流程对小修改（< 50 行）会不会反而拖慢？

请按以下格式回：

```markdown
## Reviewer Report
verdict: ...
findings:
  - id: ...
    severity: ...
    ...
```

> 不要客气，能拒绝就拒绝，能改就改。
