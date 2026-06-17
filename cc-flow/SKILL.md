---
name: cc-flow
description: Lightweight spec-driven coding workflow for Claude Code. Use when planning, implementing, reviewing, or shipping code by organizing any incoming requirement into Spec(s), each Spec into Plan(s), each Plan into Task(s), and each Task through Execute, Review, and Report. Supports GitHub and Gitea tracking, branch or worktree isolation, agent delegation, local AI review, CI diagnosis, lightweight project bootstrap, and docs or wiki updates.
---

# cc-flow

Use this skill to turn incoming coding requirements into a lightweight execution hierarchy:

Requirement → Spec(s) → Plan(s) → Task(s) → Execute → Review → Report

Use the smallest artifact set that preserves clarity, reviewability, and traceability. Issues, PRs, MRs, labels, boards, docs, and wikis are optional host integrations, not mandatory workflow roots.

## Core workflow

Default flow:

1. Capture the requirement.
2. Split it into one or more Specs.
3. For each Spec, create or choose one or more Plans.
4. For each Plan, define ordered Tasks.
5. For each Task, run Execute → Review → Report.
6. Integrate completed Task reports into the Plan report.
7. Integrate completed Plan reports into the Spec report.
8. Commit, push, and create PR/MR only when authorized.
9. Diagnose CI separately if needed.
10. Update docs or wiki if the change creates durable knowledge.

Definitions:

- Requirement: the incoming ask, bug, feature, incident, or change request.
- Spec: desired outcome, scope, non-goals, constraints, and acceptance criteria.
- Plan: implementation approach for one Spec, including dependencies and validation.
- Task: bounded executable unit under a Plan.
- Execute: make the code, test, config, or doc change for one Task.
- Review: check the Task output against the Spec and Plan.
- Report: record status, evidence, risks, blockers, and next action.

## First decisions

Before changing code, determine:

- Host: GitHub, Gitea, local-only, or unknown
- Artifact level: inline, issue-backed, or durable docs/wiki
- Requirement split: single Spec or multiple Specs
- Plan shape: single Plan, alternative Plans, or staged Plans
- Task execution: direct, delegated, or mixed
- Isolation: current branch, new branch, or worktree
- External tracking: none, issue, labels, milestone, board, PR, or MR
- Documentation: whether durable docs or wiki updates are expected

Ask when the decision affects external systems, shared state, irreversible work, or user preference.

## Modes

### Compact mode

Use for small fixes, chores, and personal projects.

Still use the hierarchy, but keep it inline:

- One compact Spec
- One Plan
- One or more Tasks
- Task Review notes
- Final Report

Do not force issue creation, project boards, or durable docs for trivial work.

### Expanded mode

Use for broad, risky, cross-cutting, ambiguous, security-sensitive, migration-heavy, or user-facing behavior changes.

Use explicit artifacts for:

- Requirement intake
- Spec(s)
- Plan(s)
- Task lists
- Task reports
- Plan and Spec reports
- Review findings
- Risks and rollback
- Test strategy
- Documentation impact

For templates and detailed checklists, read `references/workflow-patterns.md`.

## Spec splitting

Split a Requirement into multiple Specs when it contains separable outcomes, independent acceptance criteria, different owners/areas, or different risk profiles.

Keep one Spec when the outcome is small, the acceptance criteria are shared, and splitting would add ceremony without reducing risk.

For each Spec, name:

- Goal
- Non-goals
- Acceptance criteria
- Constraints
- Risks
- Validation strategy
- Documentation impact

## Plan and Task decomposition

Each Spec needs at least one Plan. A Plan should name the approach, write scope, dependencies, validation, rollback, and decision points.

Create multiple Plans when:

- there are real implementation alternatives
- execution must be staged
- Tasks can run in parallel safely
- one Plan is exploratory and another is delivery-focused

Each Plan owns Tasks. A Task should be small enough to execute, review, and report independently.

## Task lifecycle

For each Task:

1. Execute only the Task scope.
2. Run relevant validation.
3. Review the diff or artifact against the Spec acceptance criteria and Plan constraints.
4. Report:
   - status: done, blocked, deferred, or changed
   - files changed or artifacts produced
   - validation run and result
   - review result
   - risks, blockers, and follow-ups

Stop and re-plan if a Task reveals that the Spec is wrong, the Plan needs material deviation, acceptance criteria cannot be met, or a new external write is required.

## Host tracking

Start from a Spec even when the input is an issue. An issue can be the source or container for the Spec, but it is not the workflow root.

If no issue exists, do not require one unless traceability, collaboration, or remote tracking needs it.

For GitHub, prefer `gh issue` and `gh pr` when authenticated and available.

For Gitea, detect whether `tea`, a repo-specific script, an API workflow, or a browser/manual workflow is available. Do not assume GitHub CLI behavior works for Gitea.

Confirm before creating or editing issues, repositories, projects, labels, milestones, PRs, MRs, or wiki pages.

## Lightweight project bootstrap

When the user asks to set up a workflow project or tracker, offer a minimal project named `cc-coding-flow` unless they provide another name.

For GitHub:

- Detect whether they mean a repository, an issue label set, or a GitHub Project board.
- Ask for public/private visibility before creating a repository or project.
- Prefer issues plus labels for solo development unless the user asks for a board.

For Gitea:

- Default new repositories and projects to private unless the user explicitly asks for public visibility.
- Detect instance capabilities before proposing project-board behavior.
- If project boards are unavailable or unclear, use issues, labels, and milestones.
- Ask for instance URL, token, or preferred CLI/API/browser workflow when needed.

## Branch or worktree

Tie branch/worktree isolation to a Plan or coherent group of Tasks.

Suggested names:

- `spec/<short-slug>`
- `plan/<short-slug>`
- `task/<short-slug>`
- `fix/<issue-number>-short-slug`
- `feat/<issue-number>-short-slug`

Use a normal branch for compact single-Plan work.

Offer a worktree for expanded mode, risky work, long-running work, multiple agents, parallel Plans, or overlapping context. If the user explicitly requests a worktree, use one.

## Agent delegation

Support agent delegation, but make implementation delegation opt-in unless the user already authorized it.

Use agents as bounded participants:

- Spec agent: clarify and split Requirement into Spec(s)
- Plan agent: propose implementation Plans and tradeoffs
- Task agent: execute one bounded Task
- Review agent: review Task output against Spec and Plan
- Report/docs agent: summarize results or update durable docs
- CI diagnosis agent: inspect CI failure as a separate phase

Give each agent the Requirement, relevant Spec, relevant Plan, exact Task, constraints, expected output, and validation criteria. Do not delegate vague ownership of the whole workflow.

Agent output must be reviewed locally before it is treated as done.

## Review gates

Task review happens before marking a Task done. Plan review happens before commit or PR/MR. Spec review happens before declaring the Requirement complete.

Review against:

- Spec acceptance criteria
- Plan constraints
- Task scope
- unintended files or scope creep
- validation evidence
- security, privacy, and data handling risks
- docs impact

If review fails, reopen the smallest failed layer:

- bad Requirement understanding → update Requirement intake
- bad Spec → update Spec
- bad Plan → update Plan
- bad Task implementation → redo Task execution
- bad validation → update checks
- CI failure → run CI diagnosis, not feature expansion

## Commit

Commit only after reviewed Task(s) or a reviewed Plan increment passes local validation, or the user approves a known exception.

Stage only relevant files. Reference issue/spec/task identifiers when possible. Use commit messages that explain why the change exists.

## Push and PR or MR

Push and create a PR or MR only when the user has authorized external writes.

The PR or MR body should include:

- Spec summary
- Plan summary
- Task checklist and status
- Review evidence
- Test plan and results
- Linked issues if any
- Risks or rollback when relevant
- Docs or wiki impact

For detailed templates, read `references/workflow-patterns.md`.

## CI diagnosis phase

If CI fails after PR or MR creation:

1. Treat diagnosis as a separate phase.
2. Inspect failing checks and logs.
3. Classify the failure as real, flaky, environmental, or unrelated.
4. Map the failure to the relevant Spec, Plan, or Task.
5. Reproduce locally when practical.
6. Apply the minimum fix.
7. Report what changed and why.

## Labels as workflow state

Use labels when the host supports them and the repo already uses labels, or when the user asks to bootstrap labels.

Suggested type labels:

- `type:spec`
- `type:plan`
- `type:task`
- `type:bug`
- `type:feature`
- `type:chore`

Suggested state labels:

- `status:triage`
- `status:planned`
- `status:executing`
- `status:review`
- `status:reported`
- `status:blocked`
- `status:done`

Do not invent labels in shared repos without checking conventions or asking.

## Durable docs or wiki updates

When the change affects user behavior, operations, architecture, APIs, onboarding, or troubleshooting, ask whether to update durable docs or wiki.

Keep docs updates optional for compact personal work unless the Spec requires them.
