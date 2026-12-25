#!/bin/zsh
cd "${0:A:h}"
set -eu
exec python3 tools/desktop/play_steam.py "$@"
