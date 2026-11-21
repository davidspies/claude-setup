"""The session setup script links Claude Code's memory folder to the repo's agent-memory/.

It runs from a throwaway repo with its own HOME, never against this checkout: the script skips worktrees, where
the tests may be running, and the real HOME's link isn't the test's to touch."""

import os
import shutil
import subprocess
from pathlib import Path

REPO = Path(
    subprocess.run(
        ["git", "rev-parse", "--show-toplevel"],
        cwd=Path(__file__).parent,
        capture_output=True,
        text=True,
        check=True,
    ).stdout.strip()
)


def memory_folder(home, clone):
    """Where Claude Code keeps a clone's memory: its path, non-alphanumerics as '-'."""
    key = "".join(c if c.isascii() and c.isalnum() else "-" for c in str(clone))
    return home / ".claude/projects" / key / "memory"


def run_in_a_clone(tmp_path, cloud):
    """Runs the script from a fresh repo under tmp_path, with tmp_path/home as HOME."""
    clone = tmp_path / "clone"
    (clone / "scripts").mkdir(parents=True)
    (clone / "agent-memory").mkdir()
    shutil.copy(REPO / "scripts/cloud_session_setup.sh", clone / "scripts")
    subprocess.run(["git", "init", "-q", str(clone)], check=True)
    env = {k: v for k, v in os.environ.items() if k != "CLAUDE_CODE_REMOTE"}
    env["HOME"] = str(tmp_path / "home")
    if cloud:
        env["CLAUDE_CODE_REMOTE"] = "true"
    return subprocess.run(
        ["bash", str(clone / "scripts/cloud_session_setup.sh")], env=env, capture_output=True, text=True
    )


def test_the_script_links_the_memory_folder_to_agent_memory(tmp_path):
    run = run_in_a_clone(tmp_path, cloud=False)
    assert run.returncode == 0, run.stderr
    memory = memory_folder(tmp_path / "home", tmp_path / "clone")
    assert memory.is_symlink() and memory.resolve() == (tmp_path / "clone/agent-memory").resolve()


def test_a_cloud_session_gets_the_link_and_no_global_instructions(tmp_path):
    run = run_in_a_clone(tmp_path, cloud=True)
    assert run.returncode == 0, run.stderr
    memory = memory_folder(tmp_path / "home", tmp_path / "clone")
    assert memory.is_symlink() and memory.resolve() == (tmp_path / "clone/agent-memory").resolve()
    # The global CLAUDE.md comes from claude-setup's install.sh, never from a project.
    assert not (tmp_path / "home/.claude/CLAUDE.md").exists()


def test_a_real_memory_folder_is_refused_and_kept(tmp_path):
    memory = memory_folder(tmp_path / "home", tmp_path / "clone")
    memory.mkdir(parents=True)
    (memory / "MEMORY.md").write_text("kept\n")
    run = run_in_a_clone(tmp_path, cloud=False)
    assert run.returncode != 0 and "not a symlink" in run.stderr
    assert (memory / "MEMORY.md").read_text() == "kept\n"
