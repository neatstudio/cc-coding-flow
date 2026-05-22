# cc-flow Workflow Patterns

## Table of contents

- Issue templates
- GitHub workflow
- Gitea workflow
- Lightweight project bootstrap
- Simple mode checklist
- Spec-driven checklist
- Agent delegation patterns
- Local AI review checklist
- PR/MR template
- CI diagnosis checklist
- Label conventions
- Durable docs/wiki checklist

## Issue templates

### Simple issue

```markdown
## Problem

## Desired outcome

## Acceptance checks

- [ ]

## Notes
```

### Spec-driven issue

```markdown
## Background

## Problem

## Goals

## Non-goals

## Proposed approach

## Acceptance criteria

- [ ]

## Risks

## Test plan

## Documentation impact
```

## GitHub workflow

Prefer `gh` when authenticated and available.

Useful examples:

```bash
gh issue create --title "..." --body "..."
gh issue view <number>
gh issue edit <number> --add-label "status:in-progress"
gh pr create --title "..." --body "..."
gh pr checks
gh run view
```

Before creating or editing issues, labels, projects, repositories, or PRs, confirm that the user wants the external write.

## Gitea workflow

Gitea deployments vary. Detect the available path before acting:

- Check remotes for a Gitea host.
- Check whether `tea` is installed and configured.
- Check for repo-specific scripts or documented release workflow.
- If no CLI is configured, ask whether to use API, browser, or manual text.

Potential `tea` examples, subject to `tea --help` for the installed version:

```bash
tea issues create --title "..." --body "..."
tea issues list
tea pulls create --title "..." --body "..."
```

Do not assume GitHub-style `gh` commands work for Gitea. Keep issue and PR/MR body templates host-neutral.

## Lightweight project bootstrap

Default suggested project name: `cc-coding-flow`.

Use this only when the user asks to create or configure a workflow project/tracker.

### Minimal tracker shape

- Issue templates: simple and spec-driven
- Labels:
  - `type:bug`
  - `type:feature`
  - `type:chore`
  - `status:triage`
  - `status:ready`
  - `status:in-progress`
  - `status:review`
  - `status:blocked`
  - `status:ci-failing`
  - `status:done`
- Optional milestone: `v0-flow`
- Optional board columns if the host supports projects:
  - Triage
  - Ready
  - In progress
  - Review
  - Done

For solo development, prefer issues plus labels over heavyweight boards unless the user asks for a board.

## Simple mode checklist

- [ ] Confirm or create issue/task context
- [ ] Create branch/worktree
- [ ] Implement focused change
- [ ] Run relevant local checks
- [ ] Review diff against issue/task context
- [ ] Commit with issue reference when available
- [ ] Push only if authorized
- [ ] Create PR/MR with context and test plan only if authorized

## Spec-driven checklist

- [ ] Capture requirements
- [ ] Identify scope and non-goals
- [ ] Define acceptance criteria
- [ ] Identify risks and rollback
- [ ] Confirm plan with user
- [ ] Create or update issue/spec
- [ ] Create branch/worktree
- [ ] Implement in small stages
- [ ] Test each stage where practical
- [ ] Perform local AI review
- [ ] Commit scoped changes
- [ ] Push only if authorized
- [ ] Create PR/MR with issue/spec context
- [ ] Diagnose CI failures as a separate phase
- [ ] Update docs/wiki if needed

## Agent delegation patterns

Ask before delegating implementation unless the user has already opted in.

Good delegation:

- Use a planner/spec agent to turn a vague issue into acceptance criteria.
- Use an implementation agent for a bounded file/module change, then review its diff locally.
- Use a test agent to identify and run relevant checks.
- Use a review agent after tests pass.
- Use a CI diagnosis agent only after CI fails.
- Use a docs agent after behavior or architecture changes.

Avoid:

- Delegating vague ownership of the whole workflow.
- Letting agents commit, push, create PRs, or edit external systems without authorization.
- Sending agents without issue context, constraints, and definition of done.
- Treating agent output as verified without local inspection.

## Local AI review checklist

Review for:

- Acceptance criteria coverage
- Unexpected files or scope creep
- Security, privacy, or data handling regressions
- Error behavior at system boundaries
- Test coverage of changed behavior
- Backward compatibility when relevant
- Docs impact
- Commit boundaries and PR readability

Severity levels:

- Blocker: must fix before commit/PR
- High: likely bug, security issue, data loss, or broken requirement
- Medium: edge case, maintainability issue, or missing test
- Low: polish, naming, or minor style
- Nit: optional cleanup

## PR/MR template

```markdown
## Summary

-

## Linked issue

Closes #

## Context

Why this change is needed.

## Approach

Why this implementation was chosen.

## Test plan

- [ ]

## Risks / rollback

## Documentation
```

## CI diagnosis checklist

- [ ] Identify failing job/check
- [ ] Read the relevant logs
- [ ] Find the first meaningful failure
- [ ] Classify failure: real, flaky, environmental, or unrelated
- [ ] Map the failure to the recent diff when possible
- [ ] Reproduce locally if practical
- [ ] Apply the minimum fix
- [ ] Re-run relevant checks
- [ ] Push follow-up commit only if authorized
- [ ] Comment or update PR/MR with diagnosis

## Label conventions

Use existing repository label conventions first.

If none exist and the user wants labels, prefer a small set:

- `type:bug`
- `type:feature`
- `type:chore`
- `status:triage`
- `status:ready`
- `status:in-progress`
- `status:review`
- `status:blocked`
- `status:ci-failing`
- `status:done`

Use labels as workflow state, not bureaucracy. Do not create labels on shared hosts without confirmation.

## Durable docs/wiki checklist

Ask about durable docs/wiki updates when changes affect:

- User-visible behavior
- Operations or deployment
- Architecture or module boundaries
- Public APIs or integration contracts
- Onboarding or troubleshooting
- Repeated decisions currently scattered across issues

For lightweight personal work, docs updates are optional unless acceptance criteria require them.
