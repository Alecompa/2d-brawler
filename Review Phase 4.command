#!/bin/zsh
set -eu
cd "${0:A:h}"
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
export GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
mkdir -p dist/phase4
touch dist/phase4/.gdignore
if [[ "${1:-}" == "--rebuild" ]] || ! python3 -B -c 'import sys; sys.path.insert(0,"tools/review"); from catalog import ITEMS, SHEETS; sys.exit(not all(row[0].is_file() for row in ITEMS.values()) or not all(p.is_file() for p in SHEETS.values()))'; then
    python3 -c "import PIL" || { echo "Install Pillow in your Python 3 environment to package GIFs."; exit 1; }
    "$GODOT" --headless --path . --script tools/export_foley.gd
    "$GODOT" --path . --audio-driver Dummy --script tools/capture_cats.gd
    "$GODOT" --path . --audio-driver Dummy --script tools/capture_contacts.gd
    "$GODOT" --path . --audio-driver Dummy --script tools/capture_reactions.gd
    "$GODOT" --path . --audio-driver Dummy --script tools/capture_podium.gd
    "$GODOT" --path . --audio-driver Dummy --script tools/capture_finale.gd
    python3 tools/build_finale.py
    python3 tools/build_reactions.py
    python3 tools/build_cat_gifs.py
    python3 tools/build_contact_gifs.py
fi
exec python3 -B tools/review/server.py
