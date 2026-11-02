"""The cloud setup script writes out a copy of the user's global CLAUDE.md."""

import os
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


def test_the_script_writes_the_same_global_claude_md(tmp_path):
    subprocess.run(
        ["bash", str(REPO / "scripts/cloud_session_setup.sh")],
        env={**os.environ, "HOME": str(tmp_path), "CLAUDE_CODE_REMOTE": "true"},
        check=True,
    )
    written = (tmp_path / ".claude/CLAUDE.md").read_text()
    assert written == (Path.home() / ".claude/CLAUDE.md").read_text(), (
        "~/.claude/CLAUDE.md and the copy in scripts/cloud_session_setup.sh differ; "
        "make them the same"
    )
