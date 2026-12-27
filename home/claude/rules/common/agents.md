# Agent Orchestration

## Available Agents

Located in `~/.claude/agents/`:

| Agent | Purpose | When to Use | Model |
|-------|---------|-------------|-------|
| planner | Implementation planning | Complex features, refactoring | opus |
| architect | System design | Architectural decisions | opus |
| security-reviewer | Security analysis | Before code commits | opus |
| database-reviewer | Query and schema review | Database changes | opus |
| tdd-guide | Test-driven development | New features, bug fixes | sonnet |
| code-reviewer | Code review | After writing code | sonnet |
| build-error-resolver | Fix build errors | When build fails | sonnet |
| e2e-runner | E2E testing | Critical user flows | sonnet |
| refactor-cleaner | Dead code cleanup | Code maintenance | sonnet |
| doc-updater | Documentation | Updating docs | haiku |

Models are set in each agent's frontmatter; don't override them per call. Model routing rules: performance.md.

## When to delegate

Each subagent starts cold, and its report then has to be read back, so work directly by default.

- Use a subagent for a large, independent piece of work, such as a search across many files. Run several at once only when the pieces don't depend on each other.
- Do the work yourself when it takes a handful of tool calls. That includes checking your own changes.
- The table says what each agent is for, not that it must run. The exception is **security-reviewer**, which still runs before code commits.
- Brief a subagent fully the first time, and don't redo its work when it reports back.
