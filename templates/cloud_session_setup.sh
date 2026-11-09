#!/usr/bin/env bash
# Session setup, run by the SessionStart hook in .claude/settings.json.
# It points Claude Code's auto-memory directory for this clone at the repo's
# agent-memory/, so a fresh clone sets itself up on any machine. Worktrees share
# the main checkout's memory, so they're skipped. In a cloud session it also
# writes the user's global instructions. Memories written in a cloud session are
# files in the clone: commit and push them, or they go with the VM.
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

[[ "${CLAUDE_CODE_REMOTE:-}" == true ]] || exit 0

# The user's instructions: a copy of the workstation's ~/.claude/CLAUDE.md,
# which a cloud session doesn't get. test_cloud_session_setup.py fails when
# the two differ. An existing file that differs is not overwritten.
USER_MD="$HOME/.claude/CLAUDE.md"
WANT="$(cat <<'EOF'
Surface issues rather than working around them.

# Fail fast

No fallbacks, catch-alls, default behaviors or exception handling that keeps things going. Let it crash, and fix the crash as soon as it happens. Supporting more than one case is fine when each one is explicit: use what's there, and fail when nothing is. Refuse what's wrong rather than quietly fixing it up.

# Defaults

What's been decided is the default. When something graduates from trial to decision, flip the default in the same change, so the agreed setup never needs a flag, an environment variable or an override.

Each setting has exactly one owner, in a git-tracked file. Layers beneath it take the value as required, with no default of their own that something above overrides. Change a setting by editing that file and committing, not by typing arguments.

# Long commands in the background

Run anything that takes more than a few seconds, such as test suites and builds, as a background task, and wait for its notification. My messages queue behind a command in the foreground.

Never use `pkill -f` or a `pgrep -f` wait loop from the Bash tool. Its shell's own command line contains the pattern, so `pkill -f` kills that shell and the loop never ends. Look up PIDs with `pgrep -f` in one call and kill them by number in another, or use `pkill -x`, and wait on a PID or a background task's notification. Put this in the brief of any subagent that may run background jobs.

This file is a symlink into a checkout of the private repo `davidspies/claude-setup`, whose `install.sh` makes the link on a new machine. Commit and push changes to it there.

# Worktrees

When you merge an agent's worktree branch, remove the worktree and delete the branch in the same step, once anything in its notes is on the action list. Claude Code only removes a worktree its agent left unchanged, so every one that did work otherwise stays behind.

# One thing at a time

Long reports lose me. Talk like a person: a few short sentences per reply and at most one thing for me to address, trusting that there will be another turn. Take more turns rather than writing more per turn.

Everything else goes on the action item list, a git-ignored `ACTION_ITEMS.md` at the project root. Create it and its ignore entry if they're missing, and never commit it. Agents in worktrees put side findings and decisions in their final report, and the main session adds them to the list.

- **Fix first:** a problem that needs no decision from me, such as a clear bug, gets fixed right away, by a subagent if it's more than a few minutes, without going on the list or waiting for me. Report it once it's done.
- **What goes on it:** only what's waiting on me: decisions, things to try on a device or in person, and anything I asked to be told about, as soon as they come up. A one-line FYI inside a report doesn't count as telling me.
- **Agent reports:** give me the outcome in a sentence or two, plus anything I must know right now. Side findings that need no decision get fixed; what's waiting on me goes on the list.
- **Going through it:** highest priority first, one item per reply: a few sentences and the question to decide. Record each decision on its item, and tell me if it contradicts an earlier decision or a standing rule. Re-rank as things change, and drop items that resolve themselves.
- **Act afterwards:** when we go through the list, decide how to address everything first, then do it, unless something is time sensitive. Until then, "now" or "go ahead" on an item means queue it.
- **Keep it short-lived:** it's for what needs addressing now, and should usually be empty. Delete an item once it's handled, with no DONE markers or history. Empty the list before starting long work.
- **Things that have to wait:** these go in a tracked `BACKLOG.md` at the project root, each starting with the condition that brings it back, such as "Next time in the car:" or "Before release:". Check it at the start of a session and whenever a condition may have been met, and move what's due to the action list. An item that can't name a condition gets raised with me or dropped.
- **In replies:** don't quote item numbers or end with "still open: X, Y, Z". Report finished work as the result, then the next item if there is one. Lists of options are fine when I asked for options, with one recommended.
- **When I go quiet:** I'm probably away. Ask once, act on a sensible default and record it on the list, and raise it again at most once when I'm back, if it still matters.

# Project memory lives in the repo

Claude Code keeps auto memory outside the repo, on one machine, with no history, and cloud sessions don't get it. Until it has a built-in answer, track it in git. If a built-in way appears, say so rather than carrying on with this.

For any project in a git repo, when `~/.claude/projects/<key>/memory` isn't already a symlink, set this up before saving a memory there. If the repo is public or shared, ask first, because memories become visible to anyone who can read it.

1. Move that folder to `agent-memory/` at the repo root, creating it if needed, and symlink the old path to it.
2. From the templates in the private repo `davidspies/claude-setup`, add `scripts/cloud_session_setup.sh` and `test_cloud_session_setup.py`, with the project's other tests. At each session start, the script makes the same symlink, so a fresh clone sets itself up, and in a cloud session it also writes a copy of this file. The test fails if that copy differs from `~/.claude/CLAUDE.md`, so when this file changes, each script's copy needs the same change.
3. In `.claude/settings.json`, turn on `autoMemoryEnabled`, set `CLAUDE_CODE_DISABLE_AUTO_MEMORY` to `"0"`, and run the script from a `SessionStart` hook with matcher `startup|resume`.
4. Add a section to the project's `CLAUDE.md` saying `agent-memory/` is the memory folder, that memories written in a cloud session must be committed and pushed or they're lost with the VM, and that a memory should point to the source of truth and date its claims rather than copy current values.
5. Keep personal details, such as device addresses or facts about other people, in a git-ignored `agent-memory/personal.md` that's listed in `MEMORY.md`, and have tracked memories point to it. It won't exist in cloud sessions.
EOF
)"
if [[ -e "$USER_MD" ]]; then
  [[ "$(cat "$USER_MD")" == "$WANT" ]] || {
    echo "cloud_session_setup: $USER_MD exists with other content; not overwriting it" >&2; exit 1; }
else
  # In a worktree, nothing above has made ~/.claude.
  mkdir -p "$(dirname "$USER_MD")"
  printf '%s\n' "$WANT" > "$USER_MD"
fi
