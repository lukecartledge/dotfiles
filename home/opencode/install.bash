#!/usr/bin/env bash
#
# opencode/install.bash - Install the context-mode CLI
#
# opencode.json loads the context-mode plugin from /opt/homebrew/lib/node_modules
# and OMP invokes /opt/homebrew/bin/context-mode. Without that copy, opencode
# cannot load it and the context-mode routing rules point at tools that
# don't exist. npm here is mise's, whose global prefix is elsewhere, so
# the prefix is explicit. Depends on mise having provisioned node first
# (mise is processed before opencode in the host PACKAGES order).
#
# Idempotent: skips if that copy is already present. A context-mode
# elsewhere on PATH (e.g. a mise shim) does not count.

CONTEXT_MODE_PREFIX="${HOMEBREW_PREFIX:-/opt/homebrew}"

if [[ -f "$CONTEXT_MODE_PREFIX/lib/node_modules/context-mode/cli.mjs" ]]; then
  success "context-mode already installed"
  return 0 2>/dev/null || exit 0
fi

if ! command -v npm &>/dev/null; then
  info "npm not on PATH yet — skipping context-mode. Re-run script/run after mise provisions node."
  return 0 2>/dev/null || exit 0
fi

info "Installing context-mode globally via npm..."
if npm install -g --prefix "$CONTEXT_MODE_PREFIX" context-mode &>/dev/null; then
  success "context-mode installed"
else
  fail "context-mode install failed — run 'npm install -g --prefix $CONTEXT_MODE_PREFIX context-mode' manually"
fi
