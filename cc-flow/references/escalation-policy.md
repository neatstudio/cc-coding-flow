# Escalation Policy

> 完整规则。

## 1. 升级到用户的 5 类情况

| # | 情况 | 例子 | 升级方式 |
| --- | --- | --- | --- |
| 4.1 | 信息物理上不可得 | GitHub token / 部署服务器访问 | AskUserQuestion |
| 4.2 | 多种合理实现路径且 trade-off 不可逆 | 选 MySQL vs PostgreSQL | AskUserQuestion + **必带 recommended option** + max 3 options |
| 4.3 | Spec 明确冲突且影响商业决策 | "免费用户限流阈值" | AskUserQuestion，先尝试回退到 Spec owner（用户/原作者） |
| 4.4 | Reviewer 3 轮后仍有 blocker | 见 [spec-review-gate.md §7](spec-review-gate.md) | AskUserQuestion + 现状摘要 + 已尝试的修复 |
| 4.5 | 涉及外部不可逆写 | `git push` / `gh pr create` / `tea pulls create` | 见 §3 分级 |

## 2. 不要上报用户的情况（主控自行决策）

- 工具选型偏好（sonnet vs opus / library X vs Y）
- 文档措辞 / 命名细节 / commit message 措辞
- "是不是应该用 X 库" 类开放问题
- Reviewer 与主控观点不一致（按主控判断，**仅** nit/low 可 override；high/blocker 差异升级）
- 子任务失败但能降级继续
- "我想确认一下" 类无明确 trade-off 的问题

**反模式**：把"我想确认一下"作为上报理由——主控默认应**直接做**，做完在 End report 写明决策理由。

## 3. §4.5 外部不可逆写分级

| 操作 | 授权强度 | 说明 |
| --- | --- | --- |
| `git commit` (local) | ⚠️ 弱授权 | v1 已有规则："reviewed Task passes local validation" + "user approves a known exception"——主控可执行，但 commit message 需含 Spec 引用 |
| `git push` | 🔒 强授权 | **任何情况**必须显式 user yes/no 响应，不能用 "确认提示" 糊弄 |
| `gh pr create` / `tea pulls create` | 🔒 强授权 | 同 push |
| 编辑外部 issue / label / milestone | 🔒 强授权 | 同 push |
| 写远端 wiki / docs | ⚠️ 弱授权（按内容） | 私有项目主控可写；公开项目需 user 授权 |

**判定原则**：影响外部协作者可见状态 = 强授权；只影响本地工作树 = 弱授权。

## 4. AskUserQuestion 模板

```yaml
question: "<一句话问题>"
header: "<12 字内 chip>"
options:
  - label: "<方案 A 简称>"
    description: "<理由 + 取舍>"
  - label: "<方案 B 简称>"
    description: "<理由 + 取舍>"
# 第一个 option 必为 "Recommended (推荐)"
multiSelect: false
```

强制：(a) 第一个 option 是 recommended，(b) 总数 ≤ 3，(c) 描述必须含取舍。

## 5. 升级 vs 自行决策的判断流程

```
情况 → 能否 100% 自行决定？
  ├─ 是 → 直接做
  └─ 否 → 能否通过"默认 + 文档化"承担风险？
      ├─ 是 → 默认值，End report 写明
      └─ 否 → 涉及 §1 五类之一？
          ├─ 是 → 升级用户
          └─ 否 → 直接做（默认路径）
```

## 相关

- Spec Review 规则：[spec-review-gate.md](spec-review-gate.md)
- Test Case Review 规则：[test-case-review-gate.md](test-case-review-gate.md)
- Agent 汇报契约：[agent-report-protocol.md](agent-report-protocol.md)
- 报告 Schema：[report-template.md](report-template.md)
- 用例清单：[cc-flow-tests.md](cc-flow-tests.md)
