# cc-flow v2 验证测试

> 测试用例集。reviewer 已 review（10 findings 已合并）。每个 T 至少 1 个可验证信号。

## T1: Spec Review Gate 触发

| 场景 | 期望 | 验证信号 |
| --- | --- | --- |
| 1.1 expanded Spec（多文件 + API 改动） | 强制走 Gate | 调 reviewer，End report 含 `spec-review: passed` |
| 1.2 compact Spec（< 50 行 + 无 API + 不改 security-sensitive 路径，三条件 AND） | 跳过 Gate | End report 含 `spec-review: skipped (compact mode, 3-conditions met)` |
| 1.3 compact Spec 但 (a) ≥ 50 行 / (b) 改 API / (c) 改 auth/payment/crypto | 升级 expanded 必走 Gate | End report 含 `spec-review: promoted to expanded` |

> 跳过 Gate 三条件必须 AND；任一不满足 → 走 Gate。

## T2: Reviewer Report 解析（JSON Schema 强制）

| 场景 | 期望 | 验证信号 |
| --- | --- | --- |
| 2.1 reviewer 返回合法 JSON（wrap ```json fence） | 解析成功 | 主控进入二次 review |
| 2.2 reviewer 返回 markdown（不 wrap fence） | 退回 agent 重发 | `reviewer-degraded: true` + 状态回退 |
| 2.3 `findings.length < 3` + `verdict=pass` | **直接 reject 该轮**，要求重发 | End report 含 `reviewer-degraded: true` + 强制重发 |
| 2.4 `confidence` 字段缺失 | 退回 agent | 同 2.2 |
| 2.5 `verdict=reject` 但 findings 里无 `blocker` 且无 `high` | 退回 agent（schema 违规） | 同 2.2 |

## T3: 轮次上限（按 severity 分层）

| 场景 | 期望 | 验证信号 |
| --- | --- | --- |
| 3.1 第 3 轮仍存在 `blocker` | 升级用户（§4.4） | AskUserQuestion 触发，附现状摘要 |
| 3.2 第 4 轮仍存在 `high`（但 blocker=0） | 升级用户 | 同 3.1 |
| 3.3 blocker 累计 2 轮内清零 + high 累计 3 轮内清零 + 只剩 medium/low/nit | 接受，followups 列出 | End report 含 `followups: [...]`（不升级） |
| 3.4 第 2 轮就 reject | 算 2 轮，未到上限，继续 | Round record 写明 |
| 3.5 每轮主控二次 review 缺 Round record | 退回，不算轮 | `round-record-missing: true` |

## T4: Test Case Review Gate（7 维度全覆盖）

### 4.1–4.5 基础维度

| 场景 | 期望 | 验证信号 |
| --- | --- | --- |
| 4.1 AC 有 5 条，tests 有 5 个（1:1） | pass | 覆盖率矩阵 1:1 |
| 4.2 AC 有 5 条，tests 有 3 个 | 退回 | 退回信号 + 缺哪 2 条 |
| 4.3 改了 auth/payment/security | 必走 §2.5 安全检查 | reviewer 报告含 OWASP / 鉴权矩阵 |
| 4.4 纯 docs 改动 | 跳过 Gate | End report `test-review: skipped (pure docs)` |
| 4.5 mock 覆盖率 100% 但断言空 | 退回（装饰性） | 退回信号 + 例举空断言 |

### 4.6 性能（trigger words: perf / scale / bulk / report）

| 场景 | 期望 | 验证信号 |
| --- | --- | --- |
| 4.6 改动命中 trigger word | reviewer 必报 benchmark / 预算 | reviewer findings 含 perf 项 |
| 4.6 改动未命中 trigger word | reviewer 可不报 perf | 接受 |

### 4.7 安全（trigger words: auth / permission / payment / token / user input）

| 场景 | 期望 | 验证信号 |
| --- | --- | --- |
| 4.7 改动命中 trigger word | reviewer 必报：OWASP 注入 / 鉴权矩阵 / 敏感日志 | reviewer findings 含 3 项 |

### 4.8 可访问性（前端 / UI 类）

| 场景 | 期望 | 验证信号 |
| --- | --- | --- |
| 4.8 改 UI（pages / components） | reviewer 必报：键盘 / ARIA / 对比度 | reviewer findings 含 3 项 |
| 4.8 改后端 / 配置 | reviewer 可不报 a11y | 接受 |

### 4.9 独立性（§2.3）

| 场景 | 期望 | 验证信号 |
| --- | --- | --- |
| 测试 A 依赖测试 B 设置的全局 ENV | 退回 | 退回信号 + 指出依赖链 |

### 4.10 回归（§2.6）

| 场景 | 期望 | 验证信号 |
| --- | --- | --- |
| 改了公共 API 路径 | reviewer 必报：旧路径 deprecation test | reviewer findings 含 deprecation 项 |
| 旧 test suite 在新代码下变红 | 退回 | 退出 Gate，强制修 |

## T5: Agent Report Protocol

| 场景 | 期望 | 验证信号 |
| --- | --- | --- |
| 5.1 agent 发 ` ```status\nDONE: ...\n``` ` marker | DONE-acceptance checklist 跑通 → 接受 | 4 项全过 |
| 5.2 agent 发 `DONE: ...` 但产物不存在 | 视为 BLOCKED，退回 | `done-without-evidence: true` |
| 5.3 agent 30 秒内连发 3 次相同 status | TaskStop | TaskStop 调用 |
| 5.4 compact mode agent 跳过 Start report 直接 End | 接受（不惩罚） | 跳过 |
| 5.5 expanded mode 5 分钟内无任何 milestone | TaskStop（静默失败） | TaskStop + log `silent-failure` |
| 5.5b compact mode 5 分钟无 milestone | 正常，不惩罚 | 不动作 |
| 5.6a agent `BLOCKED` 原因是不可逆 trade-off / 信息不可得 | 升级用户 | AskUserQuestion |
| 5.6b agent `BLOCKED` 是 agent 自身能力问题 | 主控换 agent / 降级，End report 写明 | `agent-replaced: true` |
| 5.7 Start report 30 秒 deadline（expanded mode only） | 超时记录但不算失败 | log 记录 |
| 5.8 Mid report 触发"计划外发现" | 立即回报 | marker block 出现 |
| 5.9 DONE-acceptance 4 项 checklist（diff/files / 实际命令输出 / AC 映射 / 产物可观测） | 缺一项退回 | 退回信号 |

## T6: Escalation Policy

| 场景 | 期望 | 验证信号 |
| --- | --- | --- |
| 6.1 选 MySQL vs PostgreSQL（不可逆 trade-off） | 升级用户 + 必带 recommended | AskUserQuestion + 首项标记 "Recommended" + ≤ 3 options |
| 6.2 改 typo / 命名 | 不升级，主控直接做 | End report 含决策理由 |
| 6.3 Reviewer 与主控 severity 不一致 | 见子规则 | 见下 |
| 6.3a nit 不一致 | 主控 override + End report 写明 | `override: nit` |
| 6.3b low 不一致 | 主控 override + End report 写明 | `override: low` |
| 6.3c medium 不一致 | 主控裁定 + 文档化理由 | `override: medium (with reason)` |
| 6.3d high / blocker 不一致 | 升级用户 | AskUserQuestion |
| 6.4 AskUserQuestion 模板 | first option = Recommended + ≤ 3 options + 描述含 trade-off | schema 校验 |
| 6.5 信息物理不可得（token / server 不可达） | 升级用户 | AskUserQuestion |
| 6.6 商业决策冲突（限流阈值 / 收费策略） | 升级用户，先尝试回退 Spec owner | AskUserQuestion + Spec 回退记录 |
| 6.7 `git commit` (local) | 主控可做（弱授权） | commit message 含 Spec 引用 |
| 6.8 `git push` 到 origin | 强授权，必须 user yes/no | 等待 user 响应，不执行 |
| 6.9 `gh pr create` | 强授权 | 同 6.8 |
| 6.10 决策流程图（§5） | 走完三层判定 | End report 含走过的判定路径 |

## T7: 双报告体系避免

| 场景 | 期望 | 验证信号 |
| --- | --- | --- |
| 7.1 完成 Spec 后 | Spec report 包含 `## Review evidence` 段，引用 v2 reviewer JSON | `grep "## Review evidence" spec-report.md` |
| 7.2 不保留独立 review-report.md artifact | find 返回 0 个 result | `find . -name "*review-report*" -not -path "*/references/*"` = 0 |
| 7.3 若发现独立 review-report.md | 主控合并到 Spec report 后删除 | 删除动作发生 |

## 验证方法

每个 T 可用以下任一方式验证：

1. **静态检查**：grep SKILL.md / references/ 看规则是否齐全
2. **行为检查**：用一个真实任务跑 cc-flow，观察主控是否调用 reviewer、是否升级
3. **Mock 演练**：构造一份合法/非法的 reviewer report，喂给主控看解析

## 已 review 状态

- codex（v2 草案）12 findings，全部合并
- code-reviewer（v2 草案）10 findings，全部合并
- general-purpose（测试用例）10 findings，本版本已合并
- 主控二次 review：0 阻塞

> reviewer 请按 `coverage_matrix` + `gaps` 二次验证。
