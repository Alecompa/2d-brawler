#!/bin/zsh
set -eu
cd "${0:A:h}/../.."
export PATH="$PATH:/opt/homebrew/bin:/usr/local/bin"
export GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
out=dist/phase7
mkdir -p "$out"
touch "$out/.gdignore"
scenes=(train concert skyhook harbour storm flood rain snow eruption dark)
rebuild=0
# A previous review may already have all ten clips on this checkout.
for source in assets/maps/*.gd code/{gameplay,rendering}/*.gd tools/{capture_phase7,*_clip}.gd; do
    if [[ "$source" -nt "$out/train.gif" ]]; then
        rebuild=1
        break
    fi
done
for scene in $scenes; do
    [[ -s "$out/$scene.gif" ]] || rebuild=1
done
for scene in rain snow eruption dark; do
    [[ -s "$out/$scene-original.png" ]] || rebuild=1
done
if [[ "${1:-}" == "--rebuild" || $rebuild == 1 ]]; then
    "$GODOT" --path . --audio-driver Dummy --fixed-fps 20 --script tools/capture_phase7.gd
    for scene in $scenes; do
        frames=120
        if [[ "$scene" == dark ]]; then frames=180; fi
        ffmpeg -loglevel error -y -framerate 20 -i "$out/$scene-%03d.png" -frames:v "$frames" \
            -filter_complex 'split[a][b];[a]palettegen[p];[b][p]paletteuse=dither=none' \
            -loop 0 "$out/$scene.gif"
    done
fi
exec python3 -B tools/review/server.py --phase7
