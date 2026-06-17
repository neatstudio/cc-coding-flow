# cc-flow Workflow Patterns

## Table of contents

- Spec hierarchy templates
- Compact workflow checklist
- Expanded workflow checklist
- Task lifecycle checklist
- Review checklist
- Report templates
- GitHub workflow
- Gitea workflow
- Lightweight project bootstrap
- Agent delegation patterns
- PR/MR template
- CI diagnosis checklist
- Label conventions
- Durable docs/wiki checklist

## Spec hierarchy templates

### Requirement intake

```markdown
## Requirement

## Source

User request / issue / incident / PR feedback / other

## Desired outcome

## Constraints

## Open questions
```

### Spec template

```markdown
## Spec: <title>

### Background

### Goal

### Non-goals

### Scope

### Acceptance criteria

- [ ]

### Constraints

### Risks

### Test strategy

### Documentation impact
```

### Plan template

```markdown
## Plan: <title>

### Spec

Link to or summarize the Spec.

### Approach

### Files or components likely affected

### Dependencies

### Task breakdown

- [ ] Task 1
- [ ] Task 2

### Validation

### Rollback

### Decision points
```

### Task template

```markdown
## Task: <title>

### Plan

### Objective

### Scope

### Execute steps

### Review checklist

### Report fields
```

## Compact workflow checklist

Use compact mode for small or low-risk work. Keep the hierarchy inline.

- [ ] Capture one compact Spec
- [ ] Draft one Plan
- [ ] Create one or more bounded Tasks
- [ ] Execute each Task
- [ ] Review each Task against the Spec and Plan
- [ ] Report each Task result
- [ ] Summarize Plan and Spec status
- [ ] Commit only reviewed work
- [ ] Push or create PR/MR only if authorized

Compact example:

```markdown
Requirement: Fix login redirect loop.
Spec: Users who are already logged in should not be redirected back to login.
Plan: Inspect auth redirect guard, patch condition, run targeted auth check.
Tasks:
- Reproduce or inspect redirect path.
- Patch guard.
- Run targeted test or manual check.
- Review diff and report result.
```

## Expanded workflow checklist

Use expanded mode for broad, risky, ambiguous, cross-cutting, user-facing, migration-heavy, or security-sensitive work.

- [ ] Capture Requirement intake
- [ ] Split Requirement into Spec(s)
- [ ] Define acceptance criteria for each Spec
- [ ] Identify risks, rollback, and docs impact
- [ ] Compare alternative Plans when implementation choice matters
- [ ] Choose or approve Plan(s)
- [ ] Break each Plan into ordered Tasks
- [ ] Mark dependencies between Tasks when needed
- [ ] Execute Tasks in small increments
- [ ] Review after each Task
- [ ] Report after each Task
- [ ] Produce Plan report after Plan Tasks complete
- [ ] Produce Spec report after Spec Plans complete
- [ ] Publish PR/MR only when authorized
- [ ] Diagnose CI failures separately
- [ ] Update docs/wiki if required

Expanded example:

```markdown
Requirement: Add Gitea release workflow.
Specs:
1. Host detection
2. Release artifact packaging
3. PR/MR reporting
Plans:
- CLI-first plan
- API fallback plan
Tasks:
- Detect remote host.
- Package skill.
- Verify installed copy.
- Publish with private Gitea default.
- Report validation evidence.
```

## Task lifecycle checklist

### Execute

- [ ] Confirm the Task belongs to the current Plan
- [ ] Confirm the Plan satisfies the Spec
- [ ] Modify only relevant files
- [ ] Keep unrelated cleanup out
- [ ] Run targeted checks where practical

### Review

- [ ] Compare output against Spec acceptance criteria
- [ ] Compare output against Plan constraints
- [ ] Inspect diff for unintended files or scope creep
- [ ] Check test or validation evidence
- [ ] Check security, privacy, data handling, and docs impact

### Report

- [ ] Status: done / blocked / deferred / changed
- [ ] Files changed or artifacts produced
- [ ] Validation run and result
- [ ] Review result
- [ ] Risks, blockers, and follow-ups
- [ ] Next action

## Review checklist

Review for:

- Acceptance criteria coverage
- Plan conformance
- Task scope discipline
- Unexpected files or scope creep
- Security, privacy, or data handling regressions
- Error behavior at system boundaries
- Test coverage of changed behavior
- Backward compatibility when relevant
- Docs impact
- Commit boundaries and PR/MR readability

Severity levels:

- Blocker: must fix before marking Task done
- High: likely bug, security issue, data loss, or broken requirement
- Medium: edge case, maintainability issue, or missing test
- Low: polish, naming, or minor style
- Nit: optional cleanup

## Report templates

### Task report

```markdown
## Task Report

Status: done / blocked / deferred / changed

### Executed

### Changed files

### Validation

### Review result

### Risks / follow-ups

### Next action
```

### Plan report

```markdown
## Plan Report

### Completed tasks

### Acceptance criteria status

### Validation summary

### Remaining work

### Recommendation
```

### Spec report

```markdown
## Spec Report

### Spec

### Plans completed

### Acceptance criteria

- [ ]

### Evidence

### Risks / overrides

### Documentation impact

### Final status
```

### Override log

```markdown
## Override

### Gate bypassed

### Reason

### Risk accepted

### Approved by

### Follow-up
```

## GitHub workflow

Prefer `gh` when authenticated and available.

Useful examples:

```bash
gh issue create --title "..." --body "..."
gh issue view <number>
gh issue edit <number> --add-label "status:executing"
gh pr create --title "..." --body "..."
gh pr checks
gh run view
```

GitHub issues can store Specs or Tasks. GitHub issue comments can store Plans, Task reports, or review notes when a full doc is unnecessary.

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

New Gitea repositories and projects default to private unless the user explicitly asks for public visibility. If using API or CLI, use the private option. If using browser/manual workflow, tell the user to choose private.

Gitea issues can store Specs or Tasks. Gitea PRs are commonly pull requests; keep language PR/MR neutral. Do not assume GitHub-style `gh` commands work for Gitea.

## Lightweight project bootstrap

Default suggested project name: `cc-coding-flow`.

Use this only when the user asks to create or configure a workflow project/tracker.

### Minimal tracker shape

- Templates:
  - Requirement intake
  - Spec
  - Plan
  - Task
  - Task report
- Type labels:
  - `type:spec`
  - `type:plan`
  - `type:task`
  - `type:bug`
  - `type:feature`
  - `type:chore`
- State labels:
  - `status:triage`
  - `status:planned`
  - `status:executing`
  - `status:review`
  - `status:reported`
  - `status:blocked`
  - `status:done`
- Optional milestone: `v0-flow`
- Optional board columns if the host supports projects:
  - Triage
  - Planned
  - Executing
  - Review
  - Reported
  - Done

For solo development, prefer issues plus labels over heavyweight boards unless the user asks for a board. For Gitea, default visibility is private.

## Agent delegation patterns

Ask before delegating implementation unless the user has already opted in.

Good delegation:

- Use a Spec agent to clarify a vague Requirement and split Specs.
- Use a Plan agent to propose implementation options and tradeoffs.
- Use a Task agent for one bounded Task with clear scope.
- Use a Review agent after Task execution.
- Use a CI diagnosis agent only after CI fails.
- Use a Report/docs agent after behavior or architecture changes.

Each delegated agent should return:

```markdown
Status: done / blocked / deferred
Summary:
Files inspected:
Files changed or proposed:
Validation:
Risks:
Blockers:
Suggested next action:
```

Avoid:

- Delegating vague ownership of the whole workflow.
- Letting agents commit, push, create PRs, or edit external systems without authorization.
- Sending agents without Requirement, Spec, Plan, Task, constraints, and definition of done.
- Treating agent output as verified without local inspection.

## PR/MR template

```markdown
## Summary

## Spec

## Plan

## Tasks

- [ ]

## Review evidence

## Test plan / results

## Risks / rollback

## Linked issues

## Documentation
```

## CI diagnosis checklist

- [ ] Identify failing job/check
- [ ] Read the relevant logs
- [ ] Find the first meaningful failure
- [ ] Classify failure: real, flaky, environmental, or unrelated
- [ ] Map failure to the relevant Spec, Plan, or Task
- [ ] Reproduce locally if practical
- [ ] Apply the minimum fix
- [ ] Re-run relevant checks
- [ ] Push follow-up commit only if authorized
- [ ] Comment or update PR/MR with diagnosis

## Label conventions

Use existing repository label conventions first.

If none exist and the user wants labels, prefer a small set:

- `type:spec`
- `type:plan`
- `type:task`
- `type:bug`
- `type:feature`
- `type:chore`
- `status:triage`
- `status:planned`
- `status:executing`
- `status:review`
- `status:reported`
- `status:blocked`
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

For compact personal work, docs updates are optional unless acceptance criteria require them.
