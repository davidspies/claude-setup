#!/usr/bin/env python3
"""Copies global/CLAUDE.md into each project's scripts/cloud_session_setup.sh.

Each of those scripts holds a copy of the global instructions for cloud sessions, and the project's
test_cloud_session_setup.py fails when the copy differs. Run this after changing global/CLAUDE.md, then run
that test, commit and push in each project it names. Add a project to PROJECTS when it gets the script.
"""
import pathlib

HOME = pathlib.Path.home()
PROJECTS = [HOME / "rftg2", HOME / "projects/readhandsfree"]
SOURCE = pathlib.Path(__file__).resolve().parent / "global/CLAUDE.md"
START = "WANT=\"$(cat <<'EOF'\n"
END = "\nEOF\n"

instructions = SOURCE.read_text().rstrip("\n")
for project in PROJECTS:
    script = project / "scripts/cloud_session_setup.sh"
    text = script.read_text()
    assert text.count(START) == 1, f"{script} should hold exactly one copy"
    begin = text.index(START) + len(START)
    end = text.index(END, begin)
    updated = text[:begin] + instructions + text[end:]
    script.write_text(updated)
    print(f"{script}: {'updated' if updated != text else 'already current'}")
