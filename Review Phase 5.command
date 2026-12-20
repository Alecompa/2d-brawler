#!/bin/zsh
set -eu
cd "${0:A:h}"
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
export GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
mkdir -p dist/phase5
touch dist/phase5/.gdignore
if [[ "${1:-}" == "--rebuild" ]] || ! python3 -B -c 'import sys; sys.path.insert(0,"tools/review"); from phase5_catalog import ITEMS, SHEETS; sys.exit(not all(row[0].is_file() for row in ITEMS.values()) or not all(p.is_file() for p in SHEETS.values()))'; then
    python3 -c "import PIL" || { echo "Install Pillow in your Python 3 environment to package GIFs."; exit 1; }
    "$GODOT" --path . --audio-driver Dummy --fixed-fps 25 --script tools/capture_phase5.gd
    python3 -B tools/build_phase5.py
fi
exec python3 -B tools/review/server.py --phase5
