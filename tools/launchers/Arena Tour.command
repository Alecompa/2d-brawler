#!/bin/zsh
set -eu
cd "${0:A:h}/../.."
exec "${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}" --path . --script tools/phase7_match.gd -- "$@"
