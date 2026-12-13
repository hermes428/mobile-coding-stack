#!/bin/bash
# Ensures the shared claude-workspace config (CLAUDE.md, agents/, skills/,
# commands/) is symlinked into ~/.claude/ so it's active in every remote
# session, regardless of which project repo the session opened in.
#
# Copy this file (and .claude/settings.json's SessionStart entry) into any
# other project repo to get the same behavior there. See claude-workspace's
# CLAUDE.md ("Using this repo") for details.
set -euo pipefail

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

WORKSPACE_REPO="https://github.com/hermes428/claude-workspace"
WORKSPACE_DIR="$HOME/.claude-workspace-src"

if [ -d "$WORKSPACE_DIR/.git" ]; then
  git -C "$WORKSPACE_DIR" pull --ff-only
else
  rm -rf "$WORKSPACE_DIR"
  git clone --depth 1 "$WORKSPACE_REPO" "$WORKSPACE_DIR"
fi

mkdir -p "$HOME/.claude"

link_item() {
  local src="$1" dest="$2"
  [ -e "$src" ] || return 0
  if [ -L "$dest" ]; then
    local current_target
    current_target="$(readlink "$dest")"
    if [ "$current_target" != "$src" ]; then
      ln -sfn "$src" "$dest"
    fi
  elif [ -e "$dest" ]; then
    echo "session-start.sh: skipping $dest (exists, not a symlink)" >&2
  else
    ln -s "$src" "$dest"
  fi
}

link_item "$WORKSPACE_DIR/CLAUDE.md" "$HOME/.claude/CLAUDE.md"
link_item "$WORKSPACE_DIR/agents" "$HOME/.claude/agents"
link_item "$WORKSPACE_DIR/skills" "$HOME/.claude/skills"
link_item "$WORKSPACE_DIR/commands" "$HOME/.claude/commands"
