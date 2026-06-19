# Report Templates（v2）

> 速查。本文件聚合 4 类报告的 JSON Schema，主控和 agent 直接复制。
>
> 完整规则见 [spec-review-gate.md](spec-review-gate.md) / [test-case-review-gate.md](test-case-review-gate.md) / [agent-report-protocol.md](agent-report-protocol.md)。

## 1. Spec Review Report

reviewer 收到 Spec 全文后**必须**按此 schema 输出，包在 ```json fence 内。

```json
{
  "verdict": "pass | needs-changes | reject",
  "confidence": 0.0,
  "findings": [
    {
      "id": "F-001",
      "severity": "blocker | high | medium | low | nit",
      "location": "§3 触发条件 / Acceptance criteria #2 / ...",
      "issue": "一句话问题描述",
      "fix": "具体修改方案"
    }
  ],
  "followups": ["开放问题 1", "开放问题 2"]
}
```

约束：
- `confidence`: 0-1，required（0=纯猜测，1=高置信）
- `findings.length >= 3` 才能给 `verdict=pass`
- `verdict=reject` 必须含至少 1 条 `blocker` 或 `high`
- `followups` 可为 `[]`

## 2. Test Case Review Report

与 Spec Review Report 同 schema（共享 review JSON）。

外加**必填**的覆盖率矩阵，写在主控的 Task report 里（不是 reviewer 输出）：

```markdown
## 覆盖率矩阵

| Acceptance Criterion | Test Case | 覆盖维度 |
| --- | --- | --- |
| AC-1: 登录返回 token | test_login_returns_token | §2.1 |
| AC-2: 错误密码返回 401 | test_wrong_password_401 | §2.1, §2.5 |
| AC-3: 性能 < 200ms | test_login_perf | §2.4 |
```

7 维度来源：[test-case-review-gate.md §2](test-case-review-gate.md)。

## 3. Agent Start / Mid / End Report

### 3.1 Start report（expanded mode only）

收到任务后 30 秒内发：

```
START: <一句话理解的任务>
CONSTRAINTS: <理解到的约束列表>
PLAN: <3 步以内的子计划>
```

### 3.2 Mid report

任意时刻触发（计划外发现 / blocker / 内部冲突）：

```
MID: <触发原因>
OBSERVATION: <具体观察>
SUGGESTION: <可选，主控可能采纳的修复方向>
```

### 3.3 End report

完整 JSON Schema（与 Spec Review 同），包在 ```json fence 内：

```json
{
  "verdict": "pass | needs-changes | reject",
  "confidence": 0.0,
  "findings": [
    {
      "id": "A-001",
      "severity": "blocker | high | medium | low | nit",
      "location": "<文件:行号 或 Task 子步骤>",
      "issue": "<一句话>",
      "fix": "<具体>"
    }
  ],
  "followups": []
}
```

外加产物清单（必填，主控 DONE-acceptance 验证）：

```markdown
## Artifacts

- files_changed:
  - path/to/file1.ts
  - path/to/file2.ts
- commands_run:
  - `pnpm test` → exit 0
  - `pnpm lint` → exit 0
- ac_mapping:
  - AC-1 → covered by test_login_returns_token
  - AC-2 → covered by test_wrong_password_401
```

## 4. STATUS Marker Block

任何 blocker / decision / done 用 marker block（不用裸 `STATUS=` 字符串）：

````
```status
BLOCKED: <reason>
```
````

````
```status
NEEDS-DECISION: <reason>
```
````

````
```status
DONE: <one-line summary>
```
````

非关键问题（建议 / followup）写在普通 Mid report，**不带** `status` block。

## 5. 主控 DONE-acceptance Checklist

收到 `DONE` 后 4 项必查：

- [ ] 收到 `files_changed` 列表
- [ ] 收到 `commands_run` **实际输出**（不是"应该 pass"）
- [ ] 收到 `ac_mapping`（每条 AC 对应哪个 test）
- [ ] 至少 1 个产物独立可观测（`ls path/to/file` 存在 / test 真跑过 / build artifact 落地）

缺一项 → 退回 agent 重发，**不算** done。

## 6. Round Record（主控二次 review 必写）

每轮 reviewer 报告收到后，主控写：

```markdown
## Round <N>

- reviewer: <agent 名>
- verdict_received: pass | needs-changes | reject
- findings_received: <num>
- false_positives_removed: <num>
- merged_duplicates: <num>
- severity_overrides: [ { finding_id, from, to, reason } ]
- blocker_remaining: <num>
- high_remaining: <num>
- next_action: <pass → Plan | needs-changes → 重发 | reject → 重发 | cap reached → 升级用户>
```

## 7. Review evidence 段（写进 Spec report）

[v1 Spec report 模板](workflow-patterns.md#spec-report) 新增段：

```markdown
## Review evidence

- spec_review: <pass | needs-changes | reject>
  - rounds: <num>
  - final_verdict: <verdict>
  - findings_accepted: <num>
  - findings_overridden: <num>
  - reviewer: <agent 名>
- test_review: <同结构>
- artifacts: <产物文件列表>
```
