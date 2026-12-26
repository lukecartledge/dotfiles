#!/usr/bin/env bats

load helpers/setup

@test "context-mode installs at the path opencode.json runs, even when another copy is on PATH" {
  mkdir -p "$TEST_TMPDIR/bin"
  printf '#!/bin/sh\n' > "$TEST_TMPDIR/bin/context-mode"
  printf '#!/bin/sh\necho "$@" > "%s/npm-args"\n' "$TEST_TMPDIR" > "$TEST_TMPDIR/bin/npm"
  chmod +x "$TEST_TMPDIR/bin/context-mode" "$TEST_TMPDIR/bin/npm"

  run env PATH="$TEST_TMPDIR/bin:$PATH" HOMEBREW_PREFIX="$TEST_TMPDIR/brew" bash -c '
    source "$REPO_ROOT/script/common.bash"
    source "$REPO_ROOT/home/opencode/install.bash"
  '
  [ "$status" -eq 0 ]
  [ "$(cat "$TEST_TMPDIR/npm-args")" = "install -g --prefix $TEST_TMPDIR/brew context-mode" ]
}

@test "context-mode install is skipped when the configured copy exists" {
  mkdir -p "$TEST_TMPDIR/bin" "$TEST_TMPDIR/brew/lib/node_modules/context-mode"
  touch "$TEST_TMPDIR/brew/lib/node_modules/context-mode/cli.bundle.mjs"
  printf '#!/bin/sh\necho "$@" > "%s/npm-args"\n' "$TEST_TMPDIR" > "$TEST_TMPDIR/bin/npm"
  chmod +x "$TEST_TMPDIR/bin/npm"

  run env PATH="$TEST_TMPDIR/bin:$PATH" HOMEBREW_PREFIX="$TEST_TMPDIR/brew" bash -c '
    source "$REPO_ROOT/script/common.bash"
    source "$REPO_ROOT/home/opencode/install.bash"
  '
  [ "$status" -eq 0 ]
  [ ! -f "$TEST_TMPDIR/npm-args" ]
}

@test "shared OpenCode configs contain no machine-specific home paths" {
  run grep -nE '/Users/' "$REPO_ROOT/home/opencode/config/opencode.json" \
    "$REPO_ROOT/home/opencode/config/oh-my-opencode-slim.json"
  [ "$status" -eq 1 ]
}

@test "On skills load only through the work overlay" {
  run node -e '
    const fs = require("fs");
    const read = (f) => JSON.parse(fs.readFileSync(process.env.REPO_ROOT + "/home/opencode/config/" + f, "utf8")).skills ?? [];
    const on = (s) => s.includes("on.com") || s.includes("incident-io");
    for (const f of ["opencode.json", "opencode.personal.json"]) if (read(f).some(on)) throw Error("On skills in " + f);
    if (read("opencode.work.json").filter(on).length !== 2) throw Error("On skills missing from work overlay");
  '
  [ "$status" -eq 0 ]
}
