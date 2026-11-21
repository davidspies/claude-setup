# claude-setup

Strategies and scripts shared across projects worked on with Claude Code.

## Global instructions

`global/CLAUDE.md` is the user's `~/.claude/CLAUDE.md`, and each folder in `global/skills/` is one of their skills in `~/.claude/skills/`. On a new machine, clone this repo and run `./install.sh` to link them. `install.sh` also adds the Read Hands Free checkout beside this one (`~/projects/readhandsfree` on the workstation) to `permissions.additionalDirectories` in `~/.claude/settings.json`, so sessions can read it without asking; where there's no such checkout it says so and adds nothing. The rest of that file is per machine and left alone. Until 2026-11-19 there was a `voice` skill here and hooks in `global/hooks.json` for talking to a terminal session from the Read Hands Free app; that app now starts Claude Code in a project itself, so both are gone. It's safe to run again.

## Global instructions in the cloud

A cloud session has no `~/.claude/CLAUDE.md` of its own. It gets this one the way a workstation does: attach `davidspies/claude-setup` to the session along with the project, and the cloud environment's setup script (under "Installs for cloud sessions") runs `install.sh`, which links `~/.claude/CLAUDE.md` to the attached checkout. Nothing in `install.sh` depends on where the checkout is.

Until 2026-11-21 each project's `scripts/cloud_session_setup.sh` instead carried a copy of the whole file, written out in a cloud session, with a test that the copy matched and a `sync_copies.py` here to update them (in rftg2 and readhandsfree). That was two of everything to keep the same, and in a project shared with someone else the test fails for them and a cloud session of theirs gets the user's rules as their own. The user, 2026-11-21: "why not just require that I also import the ... cloud setup repo, and then it can copy it from there, and then there aren't two."

A session without claude-setup attached has no global rules at all. Nothing in a project makes up for that any more, and the environment's script doesn't stop for it (see below), so the Instructions field in the Claude settings, which reaches every cloud session, has to say so:

> In a Claude Code cloud session with no `~/.claude/CLAUDE.md`, say so before anything else: my global rules are missing, because the private repo `davidspies/claude-setup` isn't attached or the environment's setup script didn't link it. Attach it and follow its `global/CLAUDE.md`.

Until 2026-11-21 that field read "on a project with no `agent-memory/` folder, attach the private repo `davidspies/claude-setup` and follow its `global/CLAUDE.md`", which no longer covers a set-up project started without claude-setup. A session saw the old text on 2026-11-01, but auto mode blocked it attaching the repo until the user asked directly.

## Memory in the repo

Claude Code keeps auto memory on one machine. The steps for tracking it in git are in the user's global `~/.claude/CLAUDE.md`, under "Project memory lives in the repo". These templates go with them:

- `templates/cloud_session_setup.sh` goes in a project's `scripts/`. At each session start it links the memory folder to `agent-memory/`, and does nothing else.
- `templates/test_cloud_session_setup.py` goes with the project's tests. It runs the script from a throwaway repo and checks the link, and that a real memory folder is refused rather than replaced.

## Installs for cloud sessions

The cloud environment is shared by every project, so its setup script, kept in the environment's settings, only links the global instructions and runs whatever each project asks for:

```bash
if [ -f /home/user/claude-setup/install.sh ]; then bash /home/user/claude-setup/install.sh; else echo "claude-setup isn't attached: this session has no global CLAUDE.md" >&2; fi
for f in /home/user/*/scripts/cloud_environment_setup.sh; do [ ! -f "$f" ] || bash "$f"; done
```

- Without claude-setup the first line says so and carries on, rather than failing. A failure would fit "fail fast", but the environment is shared: by the cloud environments docs, as a fetch summarised them on 2026-11-21 (not read word for word), a setup script that exits non-zero means the session fails to start or starts without what the script failed to install, so stopping there would block every session started without claude-setup, and, while the question below is open, possibly every session. The Instructions text above makes the session itself say the rules are missing, where the user sees it. Chosen by Claude on 2026-11-21; the user hasn't ruled on it.
- `templates/cloud_environment_setup.sh` goes in a project's `scripts/`, with that project's installs added at the end. It's for slow installs, such as an SDK, because it runs before the session starts rather than at every session start.

Not yet checked, as of 2026-11-21 (the first part open since 2026-11-02; the user, 2026-11-21: "we'll just check it next time I have a cloud session"):

- Whether a session's repos, claude-setup among them, are cloned to `/home/user` by the time the setup script runs. If they aren't, the first line reports claude-setup missing and the second finds nothing and skips quietly.
- Whether the script runs for each session at all. By the same summary of the docs, its result is snapshotted and reused for later sessions when it finishes in about five minutes, rebuilt when the script changes and after about seven days. A reused snapshot wouldn't see what a later session attaches; a link made in it would still point at `/home/user/claude-setup/global/CLAUDE.md`, which resolves only in sessions that attach claude-setup.
- Whether `jq`, which `install.sh` uses when the Read Hands Free checkout is attached too, is there.

In the session, `ls -l ~/.claude/CLAUDE.md` answers the first two. If the link can't be made from the environment's script, the same `install.sh` could run at session start instead; that's undecided.
