#!/bin/zsh
set -eu
cd "${0:A:h}"
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
export GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
out=dist/phase7
mkdir -p "$out"
touch "$out/.gdignore"
if [[ "${1:-}" == "--rebuild" || ! -s "$out/train.gif" || ! -s "$out/concert.gif" ]]; then
    "$GODOT" --path . --audio-driver Dummy --fixed-fps 20 --script tools/capture_phase7.gd
    for scene in train concert; do
        ffmpeg -loglevel error -y -framerate 20 -i "$out/$scene-%03d.png" -frames:v 100 \
            -filter_complex 'split[a][b];[a]palettegen[p];[b][p]paletteuse=dither=none' \
            -loop 0 "$out/$scene.gif"
    done
fi
exec python3 -B tools/review/server.py --phase7
