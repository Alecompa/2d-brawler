#!/bin/zsh
set -eu
cd "${0:A:h}"
export GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
# Keep this worktree's playtest saves separate from the other phases.
export HOME="$PWD/dist/party-profile"
mkdir -p "$HOME"
touch "$HOME/.gdignore"
if [[ ! -d .godot/imported ]]; then
    "$GODOT" --headless --path . --import
fi
exec "$GODOT" --path . "$@" -- --save-a-party
