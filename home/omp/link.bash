# Link omp (oh-my-pi) configuration to ~/.omp/agent
#
# Individual files are linked rather than the whole directory so omp can keep
# its runtime state (sessions, agent.db, extensions/) alongside them.
# Mirrors the opencode setup: shared instructions, the same commands and
# agents, vault skills (via config.yml), and a complete per-host MCP inventory.

OMP_AGENT_DIR="$HOME/.omp/agent"
mkdir -p "$OMP_AGENT_DIR"

# Global settings (models, agent model pins, vault skill directories)
link "$HOME_DIR/omp/config/config.yml" "$OMP_AGENT_DIR/config.yml"

# Shared instructions; omp keeps only one user-level context file
link "$HOME_DIR/shared/AGENTS.md" "$OMP_AGENT_DIR/AGENTS.md"

# Retire only the legacy link owned by this package; preserve other user files.
if [[ -L "$OMP_AGENT_DIR/RULES.md" ]]; then
  case "$(readlink "$OMP_AGENT_DIR/RULES.md")" in
    "$HOME_DIR/opencode/config/instructions/INSTRUCTIONS.md")
      backup "$OMP_AGENT_DIR/RULES.md"
      ;;
  esac
fi

# omp-specific notes appended to the default system prompt
link "$HOME_DIR/omp/config/APPEND_SYSTEM.md" "$OMP_AGENT_DIR/APPEND_SYSTEM.md"

# Slash commands shared with opencode
link "$HOME_DIR/opencode/config/commands" "$OMP_AGENT_DIR/commands"

# Task agents shared with Claude Code (models pinned in config.yml)
link "$HOME_DIR/claude/agents" "$OMP_AGENT_DIR/agents"

# Native mcp.json keeps disabled servers visible to /mcp list and /mcp enable.
# Discovery through .mcp.json filters disabled entries out of the inventory.
if [[ "$CURR_HOST" == On-* ]]; then
  link "$HOME_DIR/omp/config/mcp.work.json" "$OMP_AGENT_DIR/mcp.json"
else
  link "$HOME_DIR/omp/config/mcp.personal.json" "$OMP_AGENT_DIR/mcp.json"
fi

# Retire only the legacy link owned by this package; preserve other user files.
if [[ -L "$OMP_AGENT_DIR/.mcp.json" ]]; then
  case "$(readlink "$OMP_AGENT_DIR/.mcp.json")" in
    "$HOME_DIR/omp/config/mcp.work.json"|"$HOME_DIR/omp/config/mcp.personal.json")
      backup "$OMP_AGENT_DIR/.mcp.json"
      ;;
  esac
fi

if [[ ! -d "$HOME/notes/brain/40-skills" ]]; then
  # shellcheck disable=SC2088  # tilde in user-facing string is intentional
  fail "~/notes/brain not found — omp vault skills unavailable until it is cloned"
fi
