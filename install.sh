#!/usr/bin/env bash
# Links ~/.claude/CLAUDE.md to this checkout's copy. Safe to run again. It
# refuses to replace a file with different content, so nothing gets lost.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="$REPO/global/CLAUDE.md"
TARGET="$HOME/.claude/CLAUDE.md"

mkdir -p "$(dirname "$TARGET")"
if [[ -e "$TARGET" || -L "$TARGET" ]] && [[ "$(readlink -f "$TARGET")" != "$(readlink -f "$SOURCE")" ]]; then
  cmp -s "$TARGET" "$SOURCE" || {
    echo "install: $TARGET differs from $SOURCE; merge them, then remove it and run this again" >&2
    exit 1
  }
fi
ln -sfn "$SOURCE" "$TARGET"
echo "linked $TARGET -> $SOURCE"
