#!/bin/zsh
set -eu
cd "${0:A:h}/../.."
export GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
mkdir -p dist/phase6
touch dist/phase6/.gdignore
if [[ ! -d .godot/imported ]]; then
    "$GODOT" --headless --import
fi
"$GODOT" --path . --audio-driver Dummy --fixed-fps 20 --script tools/capture_phase6.gd
exec python3 -B tools/review/server.py --phase6
