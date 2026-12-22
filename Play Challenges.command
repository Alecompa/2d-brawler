#!/bin/zsh
set -eu
cd "${0:A:h}"
export GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
export HOME="${FUSE_TEST_HOME:-$PWD/dist/sprint-player}"
mkdir -p "$HOME"
touch "$HOME/.gdignore"
if [[ ! -d .godot/imported ]]; then
    "$GODOT" --headless --path . --import
fi
exec "$GODOT" --path . "$@" -- --challenges
