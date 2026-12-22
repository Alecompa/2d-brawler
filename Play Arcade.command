#!/bin/zsh
set -eu
cd "${0:A:h}"
# Keep local playtest settings and saves separate from the other worktrees.
export HOME="$PWD/dist/arcade-profile"
mkdir -p "$HOME"
touch "$HOME/.gdignore"
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
if [[ ! -d .godot/imported ]]; then
    "$GODOT" --headless --path . --import
fi
exec "$GODOT" --path . "$@" -- --arcade
