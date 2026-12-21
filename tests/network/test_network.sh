#!/bin/sh
# Resolve the project root from this script. Override GODOT to use a different executable.
set -eu
cd "$(dirname "$0")/../.."
if [ -z "${GODOT:-}" ]; then
    GODOT=godot
    if [ -x /Applications/Godot.app/Contents/MacOS/Godot ]; then
        GODOT=/Applications/Godot.app/Contents/MacOS/Godot
    fi
fi
logs=$(mktemp -d "${FUSE_TEST_HOME:-${TMPDIR:-/tmp}}/network.XXXXXXXX")
echo "Network test logs in $logs"
run_case() {
    script=$1
    shift
    pids=""
    for role in "$@"; do
        prefix="$logs/$script-$role"
        "$GODOT" --headless --path . --log-file "$prefix.log" --script "tests/network/$script.gd" -- "$role" >"$prefix.txt" 2>&1 &
        pids="$pids $!"
        sleep 0.4
    done
    result=0
    for pid in $pids; do
        wait "$pid" || result=1
    done
    cat "$logs/$script-"*.txt
    if grep -q 'ERROR:' "$logs/$script-"*.txt; then result=1; fi
    return "$result"
}
run_case network_tests host client
run_case network_many host a b c
run_case steam_auth host client
run_case potato host2 guest2
run_case potato host4 a4 b4 c4
run_case pick host2 guest2
run_case pick host4 a4 b4 c4
run_case teams host2 guest2
run_case teams host4 a4 b4 c4
run_case presets host client
