#!/usr/bin/env bats

load helpers/setup

link_agent_config() {
  export HOME_DIR="$REPO_ROOT/home"
  export CURR_HOST="On-test"
  run bash -c 'source "$REPO_ROOT/script/common.bash"; source "$HOME_DIR/$1/link.bash"' bash "$1"
  [ "$status" -eq 0 ]
}

@test "OpenCode global instructions link to the shared core" {
  link_agent_config opencode
  [ "$(readlink "$HOME/.config/opencode/AGENTS.md")" = "$REPO_ROOT/home/shared/AGENTS.md" ]
}

@test "OMP global instructions link to the shared core" {
  link_agent_config omp
  [ "$(readlink "$HOME/.omp/agent/AGENTS.md")" = "$REPO_ROOT/home/shared/AGENTS.md" ]
}

@test "OmO Native global instructions link to the shared core" {
  link_agent_config omo
  [ "$(readlink "$HOME/.omo/agent/AGENTS.md")" = "$REPO_ROOT/home/shared/AGENTS.md" ]
}

@test "OpenCode keeps its runtime guidance separate from the shared core" {
  link_agent_config opencode
  [ "$(readlink "$HOME/.config/opencode/APPEND_SYSTEM.md")" = "$REPO_ROOT/home/opencode/config/AGENTS.md" ]
}

@test "OmO unified config is seeded as a regular file" {
  link_agent_config omo
  [ -f "$HOME/.omo/omo.jsonc" ]
  [ ! -L "$HOME/.omo/omo.jsonc" ]
  cmp "$HOME/.omo/omo.jsonc" "$REPO_ROOT/home/omo/config/omo.jsonc"
}

@test "OmO linking preserves edits to an existing runtime config" {
  mkdir -p "$HOME/.omo"
  printf '%s\n' '{"[native]":{"model_profile":"custom/model"}}' > "$HOME/.omo/omo.jsonc"
  cp "$HOME/.omo/omo.jsonc" "$TEST_TMPDIR/expected.jsonc"
  link_agent_config omo
  cmp "$HOME/.omo/omo.jsonc" "$TEST_TMPDIR/expected.jsonc"
}

@test "Claude Code global instructions link to the shared file" {
  link_agent_config claude
  [ "$(readlink "$HOME/.claude/CLAUDE.md")" = "$REPO_ROOT/home/shared/AGENTS.md" ]
}

@test "Shared instructions import about-me" {
  run grep -xF '@~/notes/brain/00-system/about-me.md' "$REPO_ROOT/home/shared/AGENTS.md"
  [ "$status" -eq 0 ]
}

@test "Claude-only notes stay out of the shared file" {
  [ -f "$REPO_ROOT/home/claude/rules/common/claude-code.md" ]
  run grep -q 'github-copilot/' "$REPO_ROOT/home/shared/AGENTS.md"
  [ "$status" -ne 0 ]
}

@test "OpenCode loads the shared file, about-me and its own notes once" {
  run jq -c '.instructions' "$REPO_ROOT/home/opencode/config/opencode.json"
  [ "$output" = '["~/.config/opencode/AGENTS.md","~/notes/brain/00-system/about-me.md","~/.config/opencode/APPEND_SYSTEM.md"]' ]
}

@test "Code standards live in the shared file only" {
  grep -qx '## Code standards' "$REPO_ROOT/home/shared/AGENTS.md"
  for f in coding-style security testing; do
    [ ! -e "$REPO_ROOT/home/claude/rules/common/$f.md" ]
  done
  run grep -rE '\.\./common/(coding-style|security|testing)\.md' "$REPO_ROOT/home/claude/rules"
  [ "$status" -ne 0 ]
}

@test "Linking retires the old instruction links once" {
  mkdir -p "$HOME/.config/opencode" "$HOME/.omp/agent"
  ln -s "$REPO_ROOT/home/opencode/config/instructions" "$HOME/.config/opencode/instructions"
  ln -s "$REPO_ROOT/home/opencode/config/instructions/INSTRUCTIONS.md" "$HOME/.omp/agent/RULES.md"
  for _ in 1 2; do
    link_agent_config opencode
    link_agent_config omp
  done
  [ ! -L "$HOME/.config/opencode/instructions" ]
  [ ! -L "$HOME/.omp/agent/RULES.md" ]
  [ "$(find "$HOME" -name 'RULES.md.backup.*' | wc -l)" -eq 1 ]
  [ "$(find "$HOME" -name 'instructions.backup.*' | wc -l)" -eq 1 ]
}

@test "Linking keeps a user's own rules" {
  mkdir -p "$HOME/.config/opencode/instructions" "$HOME/.omp/agent"
  echo mine > "$HOME/.omp/agent/RULES.md"
  link_agent_config opencode
  link_agent_config omp
  [ ! -L "$HOME/.config/opencode/instructions" ]
  [ -d "$HOME/.config/opencode/instructions" ]
  [ "$(cat "$HOME/.omp/agent/RULES.md")" = mine ]
}
