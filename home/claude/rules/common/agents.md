# Agent Orchestration

## Available Agents

Located in `~/.claude/agents/`:

| Agent | Purpose | When to Use | Model |
|-------|---------|-------------|-------|
| planner | Implementation planning | Complex features, refactoring | opus |
| architect | System design | Architectural decisions | opus |
| security-reviewer | Security analysis | Before commits | opus |
| database-reviewer | Query and schema review | Database changes | opus |
| tdd-guide | Test-driven development | New features, bug fixes | sonnet |
| code-reviewer | Code review | After writing code | sonnet |
| build-error-resolver | Fix build errors | When build fails | sonnet |
| e2e-runner | E2E testing | Critical user flows | sonnet |
| refactor-cleaner | Dead code cleanup | Code maintenance | sonnet |
| doc-updater | Documentation | Updating docs | haiku |

Models are set in each agent's frontmatter; don't override them per call. Model routing rules: performance.md.

## Immediate Agent Usage

No user prompt needed:
1. Complex feature requests - Use **planner** agent
2. Code just written/modified - Use **code-reviewer** agent
3. Bug fix or new feature - Use **tdd-guide** agent
4. Architectural decision - Use **architect** agent

## Parallel Task Execution

ALWAYS use parallel Task execution for independent operations:

```markdown
# GOOD: Parallel execution
Launch 3 agents in parallel:
1. Agent 1: Security analysis of auth module
2. Agent 2: Performance review of cache system
3. Agent 3: Type checking of utilities

# BAD: Sequential when unnecessary
First agent 1, then agent 2, then agent 3
```

## Multi-Perspective Analysis

For complex problems, use split role sub-agents:
- Factual reviewer
- Senior engineer
- Security expert
- Consistency reviewer
- Redundancy checker
