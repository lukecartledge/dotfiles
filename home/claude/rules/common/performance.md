# Performance Optimization

## Model Selection Strategy

Use the `haiku`, `sonnet` and `opus` aliases, never pinned model IDs.

How Opus gets pulled in:
- Main session is `opusplan`: Sonnet by default, Opus while in plan mode.
- The advisor tool is Opus (`advisorModel`). Call it before committing to an approach and before declaring done.
- Custom agents set their own tier in frontmatter (see agents.md).

**Haiku** (`haiku`): mechanical and research work.
- Codebase search, file discovery, reading docs or logs, gathering context
- Doc and codemap updates, formatting, renames, bulk find-and-replace

**Sonnet** (`sonnet`): implementation.
- Writing and fixing code, tests, build errors, routine code review
- Orchestrating subagents

**Opus** (`opus`): judgement where a mistake is expensive.
- Architecture and system design, implementation planning
- Security review, database/schema review
- Debugging that hasn't converged after a couple of attempts

### Passing `model` on Agent calls

A per-call `model` overrides the agent's frontmatter, so:
- Pass `model: "haiku"` when spawning Explore, Plan, or general-purpose for research-only work.
- Pass nothing to the named custom agents; their frontmatter sets the tier.
- Pass `model: "opus"` only for a general-purpose task that is genuinely in the Opus list above.
