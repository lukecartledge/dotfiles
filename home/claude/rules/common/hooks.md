# Hooks and Permissions

- Never use the dangerously-skip-permissions flag. Allow specific commands with permission rules in `~/.claude/settings.json` instead.
- Hooks are configured in `~/.claude/settings.json`. `Stop` runs each time Claude finishes responding, not when the session ends.
