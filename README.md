# claude-setup

Strategies and scripts shared across projects worked on with Claude Code.

## Global instructions

`global/CLAUDE.md` is the user's `~/.claude/CLAUDE.md`. On a new machine, clone this repo and run `./install.sh` to link it.

## Memory in the repo

Claude Code keeps auto memory on one machine. The steps for tracking it in git are in the user's global `~/.claude/CLAUDE.md`, under "Project memory lives in the repo". These templates go with them:

- `templates/cloud_session_setup.sh` goes in a project's `scripts/`. In a cloud session it links the memory folder to `agent-memory/` and writes out a copy of the global `CLAUDE.md`.
- `templates/test_cloud_session_setup.py` goes with the project's tests, and fails if that copy differs from `~/.claude/CLAUDE.md`.

When copying the script, replace the copy in it with the current `~/.claude/CLAUDE.md`. The copy in this template isn't kept up to date.
