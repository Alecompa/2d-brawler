#!/bin/sh
# Usage: tests/run.sh [headless|graphics|network|all]
set -eu
cd "$(dirname "$0")/.."
if [ -z "${GODOT:-}" ]; then
    GODOT=godot
    if [ -x /Applications/Godot.app/Contents/MacOS/Godot ]; then
        GODOT=/Applications/Godot.app/Contents/MacOS/Godot
    fi
fi
export GODOT
mode=${1:-headless}
case "$mode" in
    headless|graphics|network|all) ;;
    *) echo "Use headless, graphics, network or all" >&2; exit 2 ;;
esac
if [ "$mode" = headless ] || [ "$mode" = all ]; then
    for test in tests/*_tests.gd; do
        "$GODOT" --headless --path . --script "$test"
    done
fi
if [ "$mode" = graphics ] || [ "$mode" = all ]; then
    for test in tests/rendering/*_tests.gd; do
        "$GODOT" --path . --audio-driver Dummy --script "$test"
    done
fi
if [ "$mode" = network ] || [ "$mode" = all ]; then
    ./tests/network/test_network.sh
fi
