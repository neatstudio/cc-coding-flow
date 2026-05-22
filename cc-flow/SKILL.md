---
name: cc-flow
description: Issue-first coding workflow for Claude Code. Use when planning, implementing, reviewing, or shipping code through an Issue to Branch or Worktree to Dev to Local Review to Commit to Push to PR flow. Supports GitHub and Gitea issues, lightweight project bootstrap such as cc-coding-flow, simple and spec-driven modes, optional agent delegation, local AI review, CI diagnosis, workflow labels, and docs or wiki updates.
---

# cc-flow

Use this skill to run lightweight issue-first development in Claude Code while preserving enough context for future review, CI diagnosis, and follow-up work.

## Core workflow

Default flow:

1. Issue or explicit task context
2. Branch or worktree
3. Development
4. Local review
5. Commit
6. Push
7. PR or MR
8. CI diagnosis if needed
9. Optional docs or wiki update

Keep personal projects lightweight. Use the smallest process that preserves traceability.

## First decisions

Before changing code, determine:

- Host: GitHub, Gitea, or unknown
- Mode: simple, spec-driven, or auto
- Isolation: branch or worktree
- Delegation: direct implementation, user-chosen agents, or stage-by-stage choice
- Project tracking: existing issue tracker or new lightweight project such as `cc-coding-flow`
- Documentation: whether durable docs or wiki updates are expected

Ask when the decision affects external systems, shared state, irreversible work, or user preference.

## Modes

### Simple mode

Use for small fixes, chores, and personal projects.

Minimum artifacts:

- One issue, task note, or explicit problem statement
- One branch or worktree
- Relevant local validation
- Local review notes
- One PR or MR with context and test plan when publishing

### Spec-driven mode

Use for broad, risky, cross-cutting, ambiguous, security-sensitive, migration-heavy, or user-facing behavior changes.

Add:

- Problem statement
- Scope and non-goals
- Proposed design
- Acceptance criteria
- Risks and rollback
- Test plan
- Documentation impact

For templates and detailed checklists, read `references/workflow-patterns.md`.

## Issue-first rules

Start from an issue whenever practical.

If no issue exists:

- Ask whether to create one.
- If the user declines, continue only for trivial local work and summarize the implicit issue in the PR or final report.

For GitHub, prefer `gh issue` and `gh pr` when authenticated and available.

For Gitea, detect whether `tea`, a repo-specific script, an API workflow, or a browser/manual workflow is available. Do not assume GitHub CLI behavior works for Gitea.

## Lightweight project bootstrap

When the user asks to set up a workflow project or tracker, offer a minimal project named `cc-coding-flow` unless they provide another name.

For GitHub:

- Detect whether they mean a repository, an issue label set, or a GitHub Project board.
- Prefer a lightweight issue workflow for solo development.
- Confirm before creating repositories, projects, labels, milestones, issues, or PRs.

For Gitea:

- Detect instance capabilities before proposing project-board behavior.
- If project boards are unavailable or unclear, use issues, labels, and milestones.
- Ask for instance URL, token, or preferred CLI/API/browser workflow when needed.

## Branch or worktree

Create a focused branch or worktree from the correct base branch.

Suggested names:

- `fix/<issue-number>-short-slug`
- `feat/<issue-number>-short-slug`
- `chore/<issue-number>-short-slug`

If the user explicitly requests a worktree, use a worktree. Otherwise prefer a normal branch for simple personal work.

## Development

Implement only the approved issue, plan, or spec scope.

Avoid:

- Unrelated cleanup
- Broad refactors unless planned
- Formatting churn outside touched code
- Hidden behavior changes
- New dependencies without justification
- Bypassing tests, hooks, or review gates

If implementation needs to deviate from the plan or spec, stop and update the plan/spec or ask the user.

## Agent delegation

Support agent delegation, but make implementation delegation opt-in unless the user already authorized it.

Use agents as stage-specific participants:

- Planner or spec agent
- Implementation agent
- Test agent
- Review agent
- CI diagnosis agent
- Docs agent

Give each agent issue context, constraints, expected output, and validation criteria. Do not delegate vague ownership of the whole workflow.

## Local review

Before committing:

- Review the diff against the issue and acceptance criteria.
- Run relevant tests or checks.
- Perform local AI review when useful.
- Fix blocker findings before commit unless the user explicitly defers them.

Keep CI diagnosis separate from local implementation. Do not patch CI failures by guessing.

## Commit

Commit only after local review passes or the user approves a known exception.

Stage only relevant files. Reference the issue when possible. Use commit messages that explain why the change exists, not just what files changed.

## Push and PR or MR

Push and create a PR or MR only when the user has authorized external writes.

The PR or MR body should include:

- Linked issue
- Summary
- Approach
- Test plan
- Risks or rollback when relevant
- Screenshots or logs when useful
- Docs or wiki updates if applicable

For detailed templates, read `references/workflow-patterns.md`.

## CI diagnosis phase

If CI fails after PR or MR creation:

1. Treat diagnosis as a separate phase.
2. Inspect failing checks and logs.
3. Classify the failure as real, flaky, environmental, or unrelated.
4. Reproduce locally when practical.
5. Apply the minimum fix.
6. Update the PR or MR with what changed and why.

## Labels as workflow state

Use labels when the host supports them and the repo already uses labels.

Suggested state labels:

- `status:triage`
- `status:ready`
- `status:in-progress`
- `status:review`
- `status:blocked`
- `status:ci-failing`
- `status:done`

Do not invent labels in shared repos without checking conventions or asking.

## Durable docs or wiki updates

When the change affects user behavior, operations, architecture, APIs, onboarding, or troubleshooting, ask whether to update durable docs or wiki.

Keep docs updates optional for lightweight personal work unless the issue requires them.
