# claude-setup

Strategies and scripts shared across projects worked on with Claude Code.

## Global instructions

`global/CLAUDE.md` is the user's `~/.claude/CLAUDE.md`, and each folder in `global/skills/` is one of their skills in `~/.claude/skills/`. On a new machine, clone this repo and run `./install.sh` to link them. The `voice` skill needs the Read Hands Free checkout at `~/projects/readhandsfree`. `install.sh` also adds that folder to `permissions.additionalDirectories` in `~/.claude/settings.json`, so sessions can read it without asking, and adds the hooks in `global/hooks.json` to that file's `hooks`, which let the Read Hands Free app show whether a session talking through `/voice` is working and how many subagents it has running (they do nothing in any other session). The rest of that file is per machine and left alone. It's safe to run again.

## New projects in the cloud

A cloud session gets no global `CLAUDE.md` until its project is set up. The Instructions field in the Claude settings carries this instead:

> In a Claude Code cloud session on a project with no `agent-memory/` folder, attach the private repo `davidspies/claude-setup` and follow its `global/CLAUDE.md`.

The session saw this on 2026-11-01, but auto mode blocked it attaching the repo until the user asked directly.

## Memory in the repo

Claude Code keeps auto memory on one machine. The steps for tracking it in git are in the user's global `~/.claude/CLAUDE.md`, under "Project memory lives in the repo". These templates go with them:

- `templates/cloud_session_setup.sh` goes in a project's `scripts/`. At each session start it links the memory folder to `agent-memory/`, and in a cloud session it also writes out a copy of the global `CLAUDE.md`.
- `templates/test_cloud_session_setup.py` goes with the project's tests, and fails if that copy differs from `~/.claude/CLAUDE.md`.

When copying the script, replace the copy in it with the current `~/.claude/CLAUDE.md`. The copy in this template isn't kept up to date.

After changing `global/CLAUDE.md`, run `./sync_copies.py`. It writes the new text into the copy in each project listed at its top; then run that project's test, commit and push there. Add a project to the list when it gets the script.

## Installs for cloud sessions

The cloud environment is shared by every project, so its setup script only runs whatever each project asks for:

```bash
for f in /home/user/*/scripts/cloud_environment_setup.sh; do [ ! -f "$f" ] || bash "$f"; done
```

- `templates/cloud_environment_setup.sh` goes in a project's `scripts/`, with that project's installs added at the end. It's for slow installs, such as an SDK, because it runs before the session starts rather than at every session start.

Not yet checked, as of 2026-11-02: whether a session's repos are cloned to `/home/user` by the time the setup script runs. If they aren't, the line finds nothing and skips quietly.
