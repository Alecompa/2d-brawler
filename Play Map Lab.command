#!/bin/zsh
cd "${0:A:h}"
set -eu
export GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
if [[ ! -d .godot/imported ]]; then
    "$GODOT" --headless --path . --import
fi
exec "$GODOT" --path . -- --map-lab
