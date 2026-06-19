#!/usr/bin/env bash
# cc-flow v2 self-check (release-check)
# 验证 SKILL.md 完整性 + references/ 4 个 gate 文件 + tests + report-template 内部一致性
# 用法：bash references/dry-run.sh
# 退出码：0 = pass，1 = 至少 1 项 fail

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REF="${SCRIPT_DIR}"
SKILL="${SCRIPT_DIR}/../SKILL.md"
FAIL=0
PASS=0

pass() { echo "  ✅ $1"; PASS=$((PASS+1)); }
fail() { echo "  ❌ $1"; FAIL=$((FAIL+1)); }
section() { echo; echo "── $1 ──"; }

# SKILL.md frontmatter 必含字段
section "SKILL.md frontmatter"
if [[ ! -f "${SKILL}" ]]; then
  fail "SKILL.md 缺失"
  echo "PASS: ${PASS}    FAIL: ${FAIL}"; exit 1
fi
for field in "name: cc-flow" "description:" "v2"; do
  if head -10 "${SKILL}" | grep -qF "${field}"; then
    pass "frontmatter 含：${field}"
  else
    fail "frontmatter 缺：${field}"
  fi
done

# 必须存在的文件
section "references 存在性检查"
for f in spec-review-gate.md test-case-review-gate.md agent-report-protocol.md escalation-policy.md cc-flow-tests.md report-template.md ci-integration.md reviewer-prompt.md; do
  if [[ -f "${REF}/${f}" ]]; then
    pass "${f} 存在"
  else
    fail "${f} 缺失"
  fi
done

# Spec Review Gate 必含关键字段
section "Spec Review Gate 规则完整性"
F="${REF}/spec-review-gate.md"
for keyword in "JSON Schema" "verdict" "blocker" "Expanded" "Compact" "reviewer-degraded" "Round record" "Review evidence"; do
  if grep -qiF "${keyword}" "${F}"; then
    pass "包含：${keyword}"
  else
    fail "缺少：${keyword}"
  fi
done

# Test Case Review Gate 7 维度
section "Test Case Review Gate 7 维度"
F="${REF}/test-case-review-gate.md"
for dim in "覆盖率" "装饰性" "独立性" "性能" "安全" "回归" "可访问性"; do
  if grep -qF "${dim}" "${F}"; then
    pass "维度：${dim}"
  else
    fail "维度缺失：${dim}"
  fi
done

# Agent Report Protocol
section "Agent Report Protocol 关键规则"
F="${REF}/agent-report-protocol.md"
for kw in "marker block" "DONE-acceptance" "expanded mode" "Compact" "trivial short-circuit" "Anti-pattern" "30 秒" "End report"; do
  if grep -qiF "${kw}" "${F}"; then
    pass "包含：${kw}"
  else
    fail "缺少：${kw}"
  fi
done

# Escalation Policy 5 类
section "Escalation Policy 5 类升级"
F="${REF}/escalation-policy.md"
for cls in "信息.*不可得" "trade-off" "商业决策" "外部不可逆写"; do
  if grep -qE "${cls}" "${F}"; then
    pass "升级类：${cls}"
  else
    fail "升级类缺失：${cls}"
  fi
done

# 外部写分级
for op in "git commit" "git push" "gh pr create"; do
  if grep -qF "${op}" "${F}"; then
    pass "外部写：${op}"
  else
    fail "外部写缺失：${op}"
  fi
done

# cc-flow-tests.md 用例数（实际是 X.Y 子行格式）
section "cc-flow-tests.md 用例数量"
F="${REF}/cc-flow-tests.md"
T_COUNT=$(grep -cE "^\| [0-9]+\.[0-9]+[a-z]? " "${F}" || true)
if [[ ${T_COUNT} -ge 40 ]]; then
  pass "T 用例数 = ${T_COUNT}（≥ 40）"
else
  fail "T 用例数 = ${T_COUNT}（< 40）"
fi

# report-template.md 4 类报告齐全
section "report-template.md 报告结构"
F="${REF}/report-template.md"
for r in "Spec Review Report" "Test Case Review Report" "Start report" "End report" "Mid report"; do
  if grep -qF "${r}" "${F}"; then
    pass "报告：${r}"
  else
    fail "报告缺失：${r}"
  fi
done

# cross-file 引用一致性（每个 gate 至少引 1 次其他文件）
section "cross-file 引用"
ALL_GATE_FILES="spec-review-gate.md test-case-review-gate.md agent-report-protocol.md escalation-policy.md"
for target in test-case-review-gate.md agent-report-protocol.md escalation-policy.md cc-flow-tests.md report-template.md; do
  count=0
  for src in ${ALL_GATE_FILES}; do
    if grep -qF "${target}" "${REF}/${src}" 2>/dev/null; then
      count=$((count+1))
    fi
  done
  if [[ ${count} -ge 1 ]]; then
    pass "${target} 被引用 ${count} 次"
  else
    fail "${target} 未被任何 gate 文件引用"
  fi
done

# SKILL.md 含 v2 速查表
section "SKILL.md v2 融合"
F="${SKILL}"
for kw in "Spec Review Gate" "Test Case Review Gate" "Agent Report Protocol" "Escalation Policy" "Recommended" "上手指南" "v2"; do
  if grep -qF "${kw}" "${F}"; then
    pass "SKILL.md 含：${kw}"
  else
    fail "SKILL.md 缺：${kw}"
  fi
done

# 总结
echo
echo "════════════════════════════════"
echo "PASS: ${PASS}    FAIL: ${FAIL}"
echo "════════════════════════════════"
[[ ${FAIL} -eq 0 ]] && exit 0 || exit 1
