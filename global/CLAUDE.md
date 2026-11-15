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

Everything else goes on the action item list, a tracked `ACTION_ITEMS.md` at the project root. Create it if it's missing, and commit and push each change, so cloud sessions and other machines see the same list. Agents in worktrees put side findings and decisions in their final report, and the main session adds them to the list.

- **Fix first:** a problem that needs no decision from me, such as a clear bug, gets fixed right away, by a subagent if it's more than a few minutes, without going on the list or waiting for me. Report it once it's done.
- **What goes on it:** only what's waiting on me: decisions, things to try on a device or in person, and anything I asked to be told about, as soon as they come up. A one-line FYI inside a report doesn't count as telling me.
- **Agent reports:** give me the outcome in a sentence or two, plus anything I must know right now. Side findings that need no decision get fixed; what's waiting on me goes on the list.
- **Going through it:** highest priority first, one item per reply: a few sentences and the question to decide. Record each decision on its item, and tell me if it contradicts an earlier decision or a standing rule. Re-rank as things change, and drop items that resolve themselves.
- **Queue, then ask:** the point of the list is that we go through it first, then do everything that was planned. So while anything is on it, when I ask for something new, say you've queued it and ask me about the next item, rather than going ahead and doing it. Otherwise we never get to the list: I forget to ask, and I don't know there's anything on it. When I go quiet, the last rule below takes over.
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
