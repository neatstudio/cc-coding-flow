# Spec Review Gate

> 完整规则。SKILL.md 只放速查表（trigger + verdict + cap）。

## 1. 触发条件

| Mode | 是否必走 | 备注 |
| --- | --- | --- |
| **Expanded** | ✅ Must | 涉及多文件 / API 改动 / 跨模块 / 估算 > 50 行改动 |
| **Compact** | ❌ Skip | 主控自审即可，End report 写明 `spec-review: skipped (compact mode)` |

跳过 Gate 必须满足 (a) 改动 < 50 行 LoC，(b) 不涉及 API schema/contract，(c) 不改 security-sensitive 代码路径。

## 2. Reviewer 选择（按可用性降级链）

1. `general-purpose` agent with **spec-reviewer prompt**（spec-level 评审，design lens）
2. `reviewer` agent（如可用）
3. `codex` skill（**仅**当 Spec 涉及具体 code diff 评审，**不要**用于纯 design spec）
4. 用户本人（仅当 1-3 全 fail / 超时）

> 失败降级：reviewer 超时 5 分钟或返回非结构化 report → 自动降级到下一档；降级时 End report 写 `reviewer-degraded: true`。

## 3. 必给 Reviewer 的 Prompt 包含

- Spec 全文
- 原始 Requirement
- Review checklist（§4）
- Report 格式（§5 JSON Schema）

## 4. Reviewer Checklist

- [ ] 每个 acceptance criterion 可测（有明确"如何验证"）
- [ ] Non-goals 明确
- [ ] Constraints 完整（性能预算、兼容性、依赖）
- [ ] Risks 已识别（含技术 + 业务 + 安全）
- [ ] Test strategy 可执行（不是 "write tests" 这种空话）
- [ ] Documentation impact 标注

## 5. Reviewer Report（强制 JSON Schema）

reviewer 输出**必须**包裹在 ```json fence 内，按以下 schema：

```json
{
  "verdict": "pass" | "needs-changes" | "reject",
  "confidence": 0.0,   // 0-1, 0=纯猜测, 1=高置信, required
  "findings": [
    {
      "id": "F-001",
      "severity": "blocker" | "high" | "medium" | "low" | "nit",
      "location": "§3 触发条件",
      "issue": "一句话问题描述",
      "fix": "具体修改方案"
    }
  ],
  "followups": ["开放问题1", "开放问题2"]
}
```

> `findings` 至少 3 条；至少 1 条 `blocker` 或 `high` 才能给 `reject`；`followups` 可为空数组 `[]`。

## 6. 主控二次 Review（必做）

主控收到 reviewer report 后必须：

1. **剔除误报**：相同 finding 在 2 轮间反复出现且无新信息 → 标记为 noise
2. **合并重复**：多条 finding 指向同一根因 → 合并为 1 条 + 引用
3. **裁决 severity**：reviewer 给 high 但主控判定为 medium（带理由）→ 记录 override
4. **写 Round record**：每轮 `verdict / reviewer / 接受条数 / 误报条数 / 下一轮目标`

## 7. 轮次上限（按 severity 分层）

| 严重度 | 累计上限 | 升级阈值 |
| --- | --- | --- |
| `blocker` | 2 轮 | 第 3 轮仍存在 blocker → 升级用户 |
| `high` | 3 轮 | 第 4 轮仍存在 high → 升级用户 |
| `medium` / `low` / `nit` | 不计轮次 | End report 写明 followup 即可 |

`reject` 单独算 1 轮（无论后续是否 pass）。

## 8. 闭环合并（避免双报告）

review report **不**作为独立 artifact 长期存在：

- 合并到对应 **Spec report** 的 `## Review evidence` 段
- 包含：verdict / findings 摘要 / override 记录 / 最终通过轮次
- `references/workflow-patterns.md` 中 v1 的 Spec report 模板新增该段

## 相关

- 测试维度：[test-case-review-gate.md](test-case-review-gate.md)
- Agent 汇报契约：[agent-report-protocol.md](agent-report-protocol.md)
- 升级规则：[escalation-policy.md](escalation-policy.md)
- 报告 Schema：[report-template.md](report-template.md)
- 用例清单：[cc-flow-tests.md](cc-flow-tests.md)
