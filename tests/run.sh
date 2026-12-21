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
# Use a private save directory. Retain the output on failure or on request.
if [ -n "${FUSE_TEST_HOME:-}" ]; then
    mkdir -p "$FUSE_TEST_HOME"
    HOME=$(cd "$FUSE_TEST_HOME" && pwd)
else
    HOME=$(mktemp -d /tmp/fuse-tests.XXXXXXXX)
    test_home=$HOME
    trap 'if [ "$?" -eq 0 ]; then rm -rf -- "${test_home:?}"; else echo "Test output retained in $test_home"; fi' EXIT
fi
export HOME
export FUSE_TEST_HOME="$HOME"
if [ "$(uname -s)" != Darwin ]; then
    export XDG_DATA_HOME="$HOME/.local/share" XDG_CONFIG_HOME="$HOME/.config" XDG_CACHE_HOME="$HOME/.cache"
fi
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
