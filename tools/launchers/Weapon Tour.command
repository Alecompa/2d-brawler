#!/bin/zsh
cd "${0:A:h}/../.."
exec "${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}" --path . --script tools/phase5_match.gd -- --tour "$@"
