# Claude Code–specific

### Provider

Claude Code runs on **Anthropic claude.ai Pro** (luke@lukecartledge.com). Model aliases:
- Heavy reasoning: `opus`
- Balanced: `sonnet`
- Fast/cheap: `haiku`

Do NOT use `github-copilot/` prefixes — those are OpenCode-only.

### Filesystem paths

Claude Code config lives at `~/.dotfiles/home/claude/` and is symlinked into `~/.claude/` by the dotfiles `link.bash` script. Global instructions are `home/shared/AGENTS.md`, linked as `~/.claude/CLAUDE.md`; Claude-only notes are in `rules/common/claude-code.md`.

Skills from the Obsidian vault are surfaced to Claude Code via the `vault` aggregator plugin at `~/.claude/skills/vault/skills/{skill-name}/`.

### Skill locations

Global skills: `~/.claude/skills/`
Custom skills: `~/notes/brain/40-skills/custom/` (symlinked into Claude via vault plugin)
Gathered skills: `~/notes/brain/40-skills/gathered/` (symlinked into Claude via vault plugin)

### Security review

For security issues, and before code commits, use the **security-reviewer** agent.
