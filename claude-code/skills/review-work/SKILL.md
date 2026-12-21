---
name: review-work
description: "Post-implementation review orchestrator. Delegates to specialized subagents in parallel: goal/constraint verification, code quality, security, practical QA running the application, and digging for lost context (git/GitHub/codebase). All fronts must pass for the review to pass. Use before shipping a PR or when the user explicitly asks to review completed work. Triggers: 'review my work', 'review changes', 'QA my work', 'verify implementation', 'validate changes'."
allowed-tools: Read, Grep, Glob, Bash, Task, TodoWrite, WebSearch
---
 
# Review Work — parallel review across 5 fronts
 
Delegates to specialized subagents that review the completed work from
complementary angles. All fronts must pass for the review to pass; if any
one fails, the review fails.
 
| # | Front | Who runs it | Question it answers |
|---|---|---|---|
| 1 | Goal and constraints | `pythia` | Did we build exactly what was asked, within the given rules? |
| 2 | Practical QA | `talos` | Does it actually work when run? |
| 3 | Code quality | `pythia` | Is the code well written and consistent with the project? |
| 4 | Security | `pythia` | Are there vulnerabilities in the changes? |
| 5 | Context digging | generic subagent (Task) | Is there context we should have known but didn't? |
 
This skill is the full exam before a PR — heavier and more deliberate than
the automatic `Stop` hook (which already runs on its own at the end of every
session). Run this skill when you want a real, multi-angle review before
opening the PR or shipping the work.
 
---
 
## Phase 0: gather the review context
 
Before delegating, collect:
 
- **GOAL**: the original request. Pull it from this conversation's initial message.
- **CONSTRAINTS**: rules, requirements, limitations discussed (stack, API
  contracts, backward compatibility).
- **CONTEXT**: why this work was needed.
- **CHANGED FILES** and **DIFF**: via `git diff --name-only HEAD~1` (or
  against the branch's correct starting point) and `git diff HEAD~1`.
- **FILE CONTENTS**: read the full content of each changed file — `pythia`
  doesn't run extensive exploratory commands, so include what's needed
  directly in each delegation's prompt.
- **RUN COMMAND**: how to run the application (`package.json`, `Makefile`,
  `docker-compose.yml`, or ask).
If you're reviewing a specific branch/PR, consider using a dedicated
worktree (`git worktree add <path> <branch>`) instead of checking it out in
your main tree — this keeps your working session intact.
 
If something critical is ambiguous, ask ONE focused question — not a list.
 
---
 
## Phase 1: fire the 5 fronts in parallel
 
Fire all Task delegations **in the same message** — this already makes
Claude Code run them in parallel, no special API needed.
 
**Front 1 — Goal and constraints** (`pythia`): pass the goal, constraints,
context, diff, and file contents. Ask it to: (a) break the goal down into
explicit and implicit sub-requirements, marking each as met/missed/partial;
(b) verify each constraint with code evidence — a violation is an automatic
FAIL; (c) flag over-engineering (what was added without being asked for);
(d) mentally walk through at least 5 edge cases.
 
**Front 2 — Practical QA** (`talos`): pass the goal, constraints,
changed files, and run command. It already knows how to brainstorm
scenarios, prioritize, and execute on its own.
 
**Front 3 — Code quality** (`pythia`): pass the changed files (and
neighboring files that show already-established patterns), diff, and
context. Ask it to evaluate: correctness, consistency with project
patterns, naming, error handling, type safety, performance, abstraction
level, test coverage, API design, technical debt. Categorize findings as
critical / important / minor / nitpick.
 
**Front 4 — Security** (`pythia`, restricted scope): pass the changed files
and diff. Ask it to evaluate exclusively: input validation (SQL/XSS/command
injection), authentication and authorization, hardcoded secrets, sensitive
data exposure in logs/errors, new dependencies with known CVEs, path
traversal, CORS/TLS configuration. Ignore style and architecture unless
they create a direct security risk.
 
**Front 5 — Context digging** (generic Task delegation, no fixed subagent —
this front is only used here, so it doesn't need its own file): instruct
the subagent to investigate whether there's context that should have
informed the implementation. Sources to search: `git log`/`git blame` of
the changed files, `git log --all --grep` for keywords from the goal,
related issues/PRs via the `gh` CLI if available, files that import or
reference the changed modules, documentation (README, docs/) mentioning the
changed behavior. If you have MCP connectors configured for Slack, Notion,
or GitHub, this subagent can use those too to find related discussions or specs.
 
---
 
## Phase 2: collect the verdicts
 
After firing the 5 fronts, wait for each to return. Track each verdict
independently in a table:
 
| Front | Verdict |
|---|---|
| 1. Goal and constraints | pending/PASS/FAIL/INCONCLUSIVE |
| 2. Practical QA | pending/PASS/FAIL/INCONCLUSIVE |
| 3. Code quality | pending/PASS/FAIL/INCONCLUSIVE |
| 4. Security | pending/PASS/FAIL/INCONCLUSIVE |
| 5. Context digging | pending/PASS/FAIL/INCONCLUSIVE |
 
Don't deliver the final report until all 5 fronts have a terminal state. If
a front returns nothing useful, mark it INCONCLUSIVE and consider firing
just that front again before closing the report — don't repeat this
indefinitely; after a second unsuccessful attempt, close with the front
still marked INCONCLUSIVE.
 
---
 
## Phase 3: deliver the verdict
 
**Logic**: all 5 PASS → **REVIEW APPROVED**. Any FAIL →
**REVIEW REJECTED**. No FAIL but some INCONCLUSIVE → **REVIEW
INCONCLUSIVE — not approved**.
 
```markdown
# Review Work — final report
 
## Overall verdict: APPROVED / REJECTED / INCONCLUSIVE
 
| # | Front | Verdict | Confidence |
|---|---|---|---|
| 1 | Goal and constraints | | |
| 2 | Practical QA | | |
| 3 | Code quality | | |
| 4 | Security (supplementary) | | |
| 5 | Context digging | | |
 
## Blockers
[aggregated from all fronts, deduplicated, prioritized]
 
## Key findings
[top 5-10 most important findings, grouped by theme]
 
## Recommendations
[if REJECTED: exactly what to fix, in priority order]
[if APPROVED: non-blocking suggestions, if any]
```
 
If REJECTED, be specific: file, problem, fix — never a vague "consider
improving X." If APPROVED, keep it short; don't turn a passing review into
a lecture.
