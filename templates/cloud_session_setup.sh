#!/usr/bin/env bash
# Session setup, run by the SessionStart hook in .claude/settings.json.
# It points Claude Code's auto-memory directory for this clone at the repo's
# agent-memory/, so a fresh clone sets itself up on any machine. Worktrees share
# the main checkout's memory, so they're skipped. Memories written in a cloud
# session are files in the clone: commit and push them, or they go with the VM.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ "$(git -C "$REPO" rev-parse --git-dir)" == "$(git -C "$REPO" rev-parse --git-common-dir)" ]]; then
  # Claude Code's project key: the clone's path, non-alphanumerics as '-'.
  KEY="$(printf '%s' "$REPO" | sed 's/[^A-Za-z0-9]/-/g')"
  MEM="$HOME/.claude/projects/$KEY/memory"

  [[ -d "$REPO/agent-memory" ]] || { echo "session setup: no $REPO/agent-memory" >&2; exit 1; }
  if [[ -e "$MEM" && ! -L "$MEM" ]]; then
    echo "session setup: $MEM exists and is not a symlink; refusing to replace it" >&2
    exit 1
  fi
  mkdir -p "$(dirname "$MEM")"
  ln -sfn "$REPO/agent-memory" "$MEM"
fi
