# Test Case Review Gate

> 完整规则。

## 1. 触发条件

| Task 类型 | 是否必走 |
| --- | --- |
| 写/改 production code（logic / API / migration） | ✅ |
| 改 security-sensitive 路径（auth / payment / encryption） | ✅ |
| 改 contract / public API schema | ✅ |
| 纯 docs / 纯 config / 纯 typo 修复 / 纯 rename | ❌ skip + End report 写明 |
| 改 UI（前端）| ✅ 必走（含 a11y） |

## 2. Reviewer Checklist（7 维度）

### 2.1 覆盖率
- [ ] 每个 acceptance criterion 至少 1 个测试用例
- [ ] 边界 / 错误路径有覆盖
- [ ] 覆盖率矩阵：列出 AC × test 映射（用表格）

### 2.2 无装饰性用例
- [ ] 没有永远 pass 的断言
- [ ] 没有断言空（`expect(true).toBe(true)`）
- [ ] 没有 mock 自己（mock 的对象是被测代码本身）
- [ ] 测试命名能表达意图（"should return 404 when pet not found"）

### 2.3 独立性
- [ ] 测试不依赖运行顺序
- [ ] 不依赖共享全局状态（DB 残留、ENV）
- [ ] 失败时能定位（assertion message 清晰）

### 2.4 性能（trigger words: "perf" "scale" "bulk" "report"）
- [ ] 有 benchmark 或预算
- [ ] regression budget 写在 CI threshold

### 2.5 安全（trigger words: "auth" "permission" "payment" "token" "user input"）
- [ ] OWASP 注入类别覆盖（SQL / XSS / command / path）
- [ ] 鉴权测试（未授权 / 越权 / token 过期）
- [ ] 敏感数据不写入日志

### 2.6 回归
- [ ] 已有 test suite 仍 green（不破坏老功能）
- [ ] 改了公共 API 路径 → 旧路径有 deprecation test

### 2.7 可访问性（前端 / UI 类）
- [ ] 键盘可访问
- [ ] 颜色对比度 / 文本可读
- [ ] ARIA label / 屏幕阅读器路径

## 3. Report 格式

与 Spec Review Gate 同一 JSON Schema（`verdict / findings / confidence / followups`）。

## 4. 主控二次 Review

- 重点：reviewer 给的 "decorative test" 判断是否真的成立
- 产出：覆盖率矩阵表（AC × test name）写到 Task report

## 5. 轮次上限与升级

复用 [spec-review-gate.md §7](spec-review-gate.md) 规则。

## 相关

- Spec Review 规则：[spec-review-gate.md](spec-review-gate.md)
- Agent 汇报契约：[agent-report-protocol.md](agent-report-protocol.md)
- 升级规则：[escalation-policy.md](escalation-policy.md)
- 报告 Schema：[report-template.md](report-template.md)
- 用例清单：[cc-flow-tests.md](cc-flow-tests.md)
