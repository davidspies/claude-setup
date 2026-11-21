#!/usr/bin/env bash
# Links ~/.claude/CLAUDE.md and each skill in global/skills to this checkout's copies, and adds the folders
# sessions may read to ~/.claude/settings.json. Safe to run again. It
# refuses to replace a file with different content, so nothing gets lost.
#
# The same on a workstation and in a cloud session, where the cloud environment's setup script runs it from
# this repo attached to the session (README, "Installs for cloud sessions"). Nothing here depends on where
# the checkout is.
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

# Each skill, as ~/.claude/skills/NAME. A real folder there of the same name is left alone, and refused. With no
# skills here the pattern matches nothing, and nullglob makes the loop run no times.
mkdir -p "$HOME/.claude/skills"
shopt -s nullglob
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

# Folders every session may read without asking, added to permissions.additionalDirectories in
# ~/.claude/settings.json. Only that list is touched; the rest of the file is per machine and left alone.
# The Read Hands Free checkout's docs are read from other projects' sessions. It's the checkout beside this
# one: ~/projects/readhandsfree on the workstation, and /home/user/readhandsfree in a cloud session it's
# attached to. Where there's none beside this one, as in a cloud session without it, there's nothing to make
# readable, and this says so rather than adding a path that isn't there.
SETTINGS="$HOME/.claude/settings.json"
READHANDSFREE="$(dirname "$REPO")/readhandsfree"
if [[ -d "$READHANDSFREE" ]]; then
  [[ -e "$SETTINGS" ]] || echo '{}' > "$SETTINGS"
  tmp="$(mktemp)"
  jq --arg d "$READHANDSFREE" '.permissions.additionalDirectories |= ((. // []) + [$d] | unique)' "$SETTINGS" > "$tmp"
  mv "$tmp" "$SETTINGS"
  echo "readable without asking: $READHANDSFREE"
else
  echo "no Read Hands Free checkout at $READHANDSFREE; nothing added to $SETTINGS"
fi
