#!/usr/bin/env bash
# Links ~/.claude/CLAUDE.md and each skill in global/skills to this checkout's copies. Safe to run again. It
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

# Each skill, as ~/.claude/skills/NAME. A real folder there of the same name is left alone, and refused.
mkdir -p "$HOME/.claude/skills"
for skill in "$REPO"/global/skills/*/; do
  name="$(basename "$skill")"
  link="$HOME/.claude/skills/$name"
  if [[ -e "$link" && ! -L "$link" ]]; then
    echo "install: $link is a real folder; merge it into $skill, then remove it and run this again" >&2
    exit 1
  fi
  ln -sfn "${skill%/}" "$link"
  echo "linked $link -> ${skill%/}"
done
