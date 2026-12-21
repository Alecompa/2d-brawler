#!/bin/zsh
set -eu
cd "${0:A:h}/../.."
export PATH="$PATH:/opt/homebrew/bin:/usr/local/bin"
export GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
mkdir -p dist/phase4
touch dist/phase4/.gdignore
if [[ "${1:-}" == "--rebuild" ]] || ! python3 -B -c 'import sys; sys.path.insert(0,"tools/review"); from catalog import ITEMS, SHEETS; sys.exit(not all(row[0].is_file() for row in ITEMS.values()) or not all(p.is_file() for p in SHEETS.values()))'; then
    py="${PYTHON:-python3}"
    if ! "$py" -c 'import PIL' 2>/dev/null; then
        py=python
        "$py" -c 'import PIL' || { echo "Set PYTHON to a Python 3 interpreter with Pillow."; exit 1; }
    fi
    "$GODOT" --headless --path . --script tools/export_foley.gd
    "$GODOT" --path . --audio-driver Dummy --script tools/capture_cats.gd
    "$GODOT" --path . --audio-driver Dummy --script tools/capture_contacts.gd
    "$GODOT" --path . --audio-driver Dummy --script tools/capture_reactions.gd
    "$GODOT" --path . --audio-driver Dummy --script tools/capture_podium.gd
    "$GODOT" --path . --audio-driver Dummy --script tools/capture_finale.gd
    "$py" -B tools/build_finale.py
    "$py" -B tools/build_reactions.py
    "$py" -B tools/build_cat_gifs.py
    "$py" -B tools/build_contact_gifs.py
fi
exec python3 -B tools/review/server.py
