"""Play the Steam 480 edition of this checkout straight from Godot, without exporting a build.

Extra arguments go to Godot, for example: play_steam.py -- --watch latest
"""
import os
import shutil
import subprocess
import sys

import steam_build
from build import GODOT, ROOT, digest, git, prepare

CACHE = ROOT / "dist/steam-play"


def staged():
    """Return a Steam project for this commit. Only the first start of a commit has to wait."""
    build = "steam480-" + git("rev-parse", "HEAD")[:12]
    dirty = bool(git("status", "--porcelain"))
    project = CACHE / (build + "-dirty" if dirty else build)
    ready = project / ".ready"
    if ready.exists() and not dirty:
        return project
    CACHE.mkdir(parents=True, exist_ok=True)
    # Keep Godot's editor out of these copies, and only the newest of them.
    (CACHE / ".gdignore").touch()
    for old in CACHE.glob("steam480-*"):
        shutil.rmtree(old)
    print("Preparing the Steam edition...", flush=True)
    archive = CACHE / "godotsteam.zip"
    known = archive.exists() and digest(archive) == steam_build.SHA256
    prepare(project, steam=True, archive=archive if known else None)
    ready.touch()
    return project


def main():
    if not shutil.which(GODOT):
        raise SystemExit(f"Godot 4.7.2 not found at {GODOT}. Set GODOT to its path.")
    project = staged()
    print(f"Build {project.name}. Your friends need the same one.", flush=True)
    if project.name.endswith("-dirty"):
        print("This checkout has local changes. Commit or undo them to match a friend's build.", flush=True)
    command = [GODOT, "--path", str(project), *sys.argv[1:]]
    if os.name == "nt":
        raise SystemExit(subprocess.call(command))
    os.execvp(GODOT, command)


if __name__ == "__main__":
    main()
