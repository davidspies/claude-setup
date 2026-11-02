#!/usr/bin/env bash
# Environment setup for this project's cloud sessions. The cloud environment's
# setup script runs every project's copy of this file, from the same place in
# each repo, so a project adds what it needs here without that script changing.
# See the claude-setup README for the line that runs it.
#
# It runs before the session starts, unlike scripts/cloud_session_setup.sh, so
# it's the place for slow installs such as toolchains and SDKs. Keep each step
# safe to run again, and skip work that's already done.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO"

# This project's installs go here.
