#!/usr/bin/env bash
# Claude Code CLI Monitor - Quick launcher
# Usage: ./tools/run_monitor.sh [--demo|--live|--compact|--stats|--reset]

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR/.."

# Install dependencies if needed
if ! python3 -c "import rich" 2>/dev/null; then
    echo "Installing dependencies..."
    pip3 install -q rich textual
fi

# Run the monitor
python3 -m tools.claude_monitor "$@"
