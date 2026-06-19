# CI Integration

> 把 cc-flow v2 的 gates 接入 CI，让流程在 PR 阶段自动强制。
> 支持 GitHub Actions / GitLab CI / Gitea Woodpecker / Drone。

---

## 1. 核心思想

cc-flow v2 的 3 个 gate（Spec / Test / 自检）都**可机器化**：

| Gate | 机器化方式 |
| --- | --- |
| Spec Review Gate | CI 跑 dry-run.sh 检查文件结构 + 触发 codex 远程评审 |
| Test Case Review Gate | CI 跑测试 + 覆盖率门槛 |
| cc-flow self-check | 直接执行 `bash references/dry-run.sh`，exit 0 = pass |

CI 是"最弱 reviewer"——它只能验证结构 / 覆盖率 / 自检，**不替代** codex 那种语义评审。

---

## 2. GitHub Actions

```yaml
# .github/workflows/cc-flow.yml
name: cc-flow v2 gates

on:
  pull_request:
    branches: [main, develop]
  push:
    branches: [main]

env:
  CC_FLOW_VERSION: v2

jobs:
  # 阶段 1：自检（最便宜，先跑）
  self-check:
    name: cc-flow self-check
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0  # 需要 git log 给 v2 Round record

      - name: Detect cc-flow
        id: detect
        run: |
          if [[ -f ".claude/skills/cc-flow/references/dry-run.sh" ]]; then
            echo "path=embedded" >> $GITHUB_OUTPUT
          elif [[ -d "~/.claude/skills/cc-flow" ]]; then
            echo "path=global" >> $GITHUB_OUTPUT
          else
            echo "❌ cc-flow skill not found" >&2
            exit 1
          fi

      - name: Run dry-run
        if: steps.detect.outputs.path == 'embedded'
        run: bash .claude/skills/cc-flow/references/dry-run.sh

      - name: Upload self-check log
        if: always()
        uses: actions/upload-artifact@v4
        with:
          name: cc-flow-self-check
          path: cc-flow-self-check.log
          retention-days: 7

  # 阶段 2：Spec Gate（调用 codex 远程评审）
  spec-review:
    name: Spec Review Gate (codex)
    runs-on: ubuntu-latest
    needs: self-check
    if: github.event_name == 'pull_request'
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0

      - name: Detect changed specs
        id: changed
        run: |
          changed=$(git diff --name-only origin/${{ github.base_ref }}...HEAD \
            | grep -E "^(docs/.*\.md|specs?/.*\.md)$" || true)
          echo "files<<EOF" >> $GITHUB_OUTPUT
          echo "$changed" >> $GITHUB_OUTPUT
          echo "EOF" >> $GITHUB_OUTPUT

      - name: Skip if no spec changes
        if: steps.changed.outputs.files == ''
        run: echo "No spec changes detected, skipping codex review"

      - name: Codex remote review
        if: steps.changed.outputs.files != ''
        uses: openai/codex-action@main
        with:
          prompt: |
            Review the following Spec files for cc-flow v2 compliance:
            ${{ steps.changed.outputs.files }}

            For each Spec, check:
            - Acceptance criteria testable
            - Non-goals explicit
            - Constraints complete
            - Risks identified

            Return JSON: {verdict, findings[], confidence}
          api-key: ${{ secrets.OPENAI_API_KEY }}

      - name: Post review to PR
        if: always()
        uses: actions/github-script@v7
        with:
          script: |
            const verdict = '${{ steps.codex.outputs.verdict }}';
            const body = verdict === 'pass'
              ? '✅ cc-flow Spec Gate: pass'
              : '❌ cc-flow Spec Gate: ' + verdict + '\n\nSee codex output for details.';
            await github.rest.issues.createComment({
              owner: context.repo.owner,
              repo: context.repo.repo,
              issue_number: context.issue.number,
              body
            });

  # 阶段 3：Test Gate（覆盖率门槛）
  test-review:
    name: Test Case Review Gate
    runs-on: ubuntu-latest
    needs: self-check
    steps:
      - uses: actions/checkout@v4

      - name: Detect stack
        id: stack
        run: |
          if [[ -f "composer.json" ]]; then
            echo "type=php" >> $GITHUB_OUTPUT
          elif [[ -f "package.json" ]]; then
            echo "type=node" >> $GITHUB_OUTPUT
          elif [[ -f "go.mod" ]]; then
            echo "type=go" >> $GITHUB_OUTPUT
          else
            echo "type=unknown" >> $GITHUB_OUTPUT
          fi

      # PHP
      - name: PHP coverage
        if: steps.stack.outputs.type == 'php'
        run: |
          composer install --prefer-dist
          ./vendor/bin/phpunit --coverage-clover=coverage.xml
          cov=$(xmllint --xpath 'string(/coverage/project/@line_rate)' coverage.xml)
          if (( $(echo "$cov < 0.6" | bc -l) )); then
            echo "❌ Coverage $cov < 60%" >&2
            exit 1
          fi
          echo "✅ Coverage $cov"

      # Node
      - name: Node coverage
        if: steps.stack.outputs.type == 'node'
        run: |
          npm ci
          npm run test -- --coverage --coverageThreshold='{"global":{"lines":60}}'

      # Go
      - name: Go coverage
        if: steps.stack.outputs.type == 'go'
        run: |
          go test -coverprofile=coverage.out ./...
          cov=$(go tool cover -func=coverage.out | grep total | awk '{print $3}' | tr -d '%')
          if (( cov < 60 )); then
            echo "❌ Coverage $cov% < 60%" >&2
            exit 1
          fi
          echo "✅ Coverage $cov%"

  # 阶段 4：合并阻断
  gate:
    name: Final gate
    runs-on: ubuntu-latest
    needs: [self-check, spec-review, test-review]
    if: always()
    steps:
      - name: Check all gates
        run: |
          if [[ "${{ needs.self-check.result }}" != "success" \
             || "${{ needs.spec-review.result }}" != "success" \
             || "${{ needs.test-review.result }}" != "success" ]]; then
            echo "❌ cc-flow gates failed"
            exit 1
          fi
          echo "✅ All cc-flow gates passed"
```

---

## 3. GitLab CI

```yaml
# .gitlab-ci.yml
stages:
  - self-check
  - spec-review
  - test-review
  - gate

cc-flow:self-check:
  stage: self-check
  image: alpine:3.19
  before_script:
    - apk add --no-cache bash
  script:
    - bash .claude/skills/cc-flow/references/dry-run.sh
  artifacts:
    when: always
    paths:
      - cc-flow-self-check.log
    expire_in: 7 days

cc-flow:spec-review:
  stage: spec-review
  image: alpine:3.19
  needs: [cc-flow:self-check]
  script:
    - |
      changed=$(git diff --name-only HEAD~1...HEAD | grep -E "^(docs/.*\.md|specs?/.*\.md)$" || true)
      if [[ -z "$changed" ]]; then
        echo "No spec changes, skipping"
        exit 0
      fi
      # 调外部 reviewer：可接 OpenAI / 自家 LLM endpoint
      curl -X POST "$CODEX_REVIEW_URL" \
        -H "Authorization: Bearer $CODEX_API_KEY" \
        -d "{\"files\": \"$changed\", \"mode\": \"spec\"}" \
        -o codex-result.json
      cat codex-result.json
    - jq -e '.verdict == "pass" or .verdict == "needs-changes"' codex-result.json

cc-flow:test-review:
  stage: test-review
  image: <project-image>
  needs: [cc-flow:self-check]
  script:
    - <run project tests with coverage>
    - <check coverage >= 60%>

cc-flow:gate:
  stage: gate
  image: alpine:3.19
  needs:
    - job: cc-flow:self-check
    - job: cc-flow:spec-review
    - job: cc-flow:test-review
  script:
    - echo "✅ All gates passed"
```

---

## 4. Gitea Woodpecker

```yaml
# .woodpecker.yml
steps:
  cc-flow-self-check:
    image: alpine:3.19
    commands:
      - apk add --no-cache bash git
      - bash .claude/skills/cc-flow/references/dry-run.sh
    when:
      - event: [pull_request, push]

  cc-flow-spec-review:
    image: alpine:3.19
    secrets: [CODEX_API_KEY, CODEX_REVIEW_URL]
    commands:
      - apk add --no-cache bash git curl jq
      - |
        changed=$(git diff --name-only ${CI_COMMIT_BEFORE_SHA}...${CI_COMMIT_SHA} \
          | grep -E "^(docs/.*\.md|specs?/.*\.md)$" || true)
        if [[ -n "$changed" ]]; then
          curl -X POST "$CODEX_REVIEW_URL" \
            -H "Authorization: Bearer $CODEX_API_KEY" \
            -d "{\"files\": \"$changed\"}" \
            -o codex-result.json
          jq -e '.verdict != "reject"' codex-result.json
        fi
    depends_on: [cc-flow-self-check]

  cc-flow-test-review:
    image: <project-image>
    commands:
      - <run tests with coverage>
    depends_on: [cc-flow-self-check]
```

---

## 5. Codex / LLM 端点约定

CI 调用外部 reviewer 时，建议满足：

- 端点：`POST <CODEX_REVIEW_URL>` 接受 `{ files: [], mode: "spec"|"code" }`
- 返回：与 references/report-template.md §1 一致的 JSON Schema
- 超时：30 秒（CI 不能 block 太久）
- 失败降级：CI reviewer 不可用时**不阻断 PR**（区别于本地 cc-flow 必须 gate）

> 关键区别：
> - **本地 cc-flow**：reviewer 不可用就 STOP，主控必须自己来
> - **CI cc-flow**：reviewer 不可用就 warn，warn 不阻断（避免 CI 单点故障拖垮开发流）

---

## 6. 状态徽章（可选）

GitHub README 加：

```markdown
![cc-flow](https://github.com/<owner>/<repo>/workflows/cc-flow%20v2%20gates/badge.svg)
```

Gitea 同理（用对应 workflow 路径）。

---

## 7. 退出码约定

cc-flow v2 CI 任务用以下 exit code：

| Code | 含义 |
| --- | --- |
| 0 | 全部 gate pass |
| 1 | 至少 1 个 gate fail |
| 2 | 自检脚本本身不可执行（不是 fail，是环境问题） |
| 3 | reviewer 不可用（warn，不阻断） |

`dry-run.sh` 退出码固定 0/1，可被任何 CI 直接消费。
