#!/bin/zsh
set -eu
cd "${0:A:h}/../.."
export GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
if [[ ! -d .godot/imported ]]; then
    "$GODOT" --headless --import
fi
exec "$GODOT" --path . --script tools/phase6_cards.gd
