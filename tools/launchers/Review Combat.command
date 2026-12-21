#!/bin/zsh
set -eu
cd "${0:A:h}/../.."
export PATH="$PATH:/opt/homebrew/bin:/usr/local/bin"
export GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
mkdir -p dist/phase5
touch dist/phase5/.gdignore
# Regenerate missing batches and keep reviewed media from earlier builds intact.
flags=$(python3 -B - "${1:-}" <<'PYTHON'
import sys
sys.path.insert(0, "tools/review")
from phase5_catalog import BATCHES, ITEMS, SHEETS
for n, keys in BATCHES.items():
    missing = any(not ITEMS[k][0].is_file() or (k in SHEETS and not SHEETS[k].is_file()) for k in keys)
    if missing or (sys.argv[1] == "--rebuild" and n == max(BATCHES)):
        print(f"--batch{n}")
PYTHON
)
if [[ -n "$flags" ]]; then
    py="${PYTHON:-python3}"
    if ! "$py" -c 'import PIL' 2>/dev/null; then
        py=python
        "$py" -c 'import PIL' || { echo "Set PYTHON to a Python 3 interpreter with Pillow."; exit 1; }
    fi
    "$GODOT" --path . --audio-driver Dummy --fixed-fps 25 --script tools/capture_phase5.gd -- ${(f)flags}
    "$py" -B tools/build_phase5.py ${(f)flags}
fi
exec python3 -B tools/review/server.py --phase5
