"""Create portable or experimental Steam desktop archives. Run from a Git checkout with matching export templates."""
import argparse
import hashlib
import json
import os
import platform
import re
import shutil
import subprocess
import tempfile
from pathlib import Path

import steam_build

TOOLS = Path(__file__).resolve().parent
ROOT = TOOLS.parents[1]
VERSION = "4.7.2"
HOST = {"Linux": "linux", "Darwin": "macos", "Windows": "windows"}[platform.system()]
PRESETS = {
    "linux": ("Linux", "FuseCats.x86_64", "x86_64"),
    "windows": ("Windows Desktop", "FuseCats.exe", "x86_64"),
    "macos": ("macOS", "FuseCats.app", "universal"),
}
GODOT = os.getenv("GODOT", "/Applications/Godot.app/Contents/MacOS/Godot" if HOST == "macos" else "godot")


def digest(path, algorithm="sha256"):
    value = hashlib.new(algorithm)
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            value.update(chunk)
    return value.hexdigest()


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT, text=True).strip()


def run(cwd, executable, *args, marker=None, timeout=180, env=None):
    log = cwd.parent / "engine.log"
    log.unlink(missing_ok=True)
    result = subprocess.run([executable, "--headless", "--log-file", log, *args], cwd=cwd,
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=timeout,
                            env=env, text=True, encoding="utf-8", errors="replace")
    output = result.stdout
    if log.exists():
        output += "\n" + log.read_text(encoding="utf-8", errors="replace")
    errors = re.findall(r"^.*(?:ERROR:|SCRIPT ERROR|Failed to load).*", output, re.M)
    if result.returncode or errors or (marker and marker not in output.splitlines()):
        raise SystemExit(f"{args} failed ({result.returncode})\n{output[-2500:]}\n" + "\n".join(errors[:8]))
    if marker:
        print(marker, flush=True)


def protocol_version():
    protocol = re.search(r"^const VERSION = (\d+)", (ROOT / "code/network/snapshot.gd").read_text(), re.M)
    return int(protocol[1])


def prepare(project, steam=False, archive=None):
    engine = subprocess.check_output([GODOT, "--version"], text=True).strip()
    if not engine.startswith(VERSION + ".stable.official."):
        raise SystemExit(f"Expected official Godot {VERSION} stable, got {engine}")
    sha = git("rev-parse", "HEAD")
    ref = os.getenv("GITHUB_REF_NAME") or git("branch", "--show-current") or "detached"
    dirty = bool(git("status", "--porcelain"))
    flavour = "steam480" if steam else "portable"
    build = flavour + "-" + sha[:12] + ("-dirty" if dirty else "")
    if dirty and os.getenv("GITHUB_ACTIONS"):
        raise SystemExit("CI checkout has uncommitted changes")
    # Start clean so editor caches, other exports, addons and private files cannot enter the PCK.
    files = git("ls-files", "-z", "--", "code", "assets", "scenes", "project.godot", "export_presets.cfg")
    count = 0
    for name in files.rstrip("\0").split("\0"):
        src = ROOT / name
        if src.is_symlink() or src.suffix not in {".gd", ".gdshader", ".tscn", ".mp3", ".wav", ".godot", ".cfg"}:
            raise SystemExit(f"Review runtime asset before packaging: {name}")
        dst = project / name
        dst.parent.mkdir(exist_ok=True, parents=True)
        shutil.copyfile(src, dst)
        count += src.suffix in {".gdshader", ".mp3", ".wav"}
    settings = project / "project.godot"
    settings.write_text(settings.read_text().replace("[application]", f'[application]\nconfig/version="{build}"'))
    if steam:
        steam_build.stage(project, archive)
        shutil.copyfile(TOOLS / "probe.gd", project / "steam_probe.gd")
    run(project, GODOT, "--import")
    run(project, GODOT, "--script", TOOLS / "notices.gd", "--", project.parent / "GODOT.txt")
    return dict(build=build, commit=sha, ref=ref, run=os.getenv("GITHUB_RUN_ID", "local"),
                engine=engine, protocol=protocol_version(), network=["ENet", "Steam P2P"] if steam else ["ENet"],
                flavour=flavour, steam={"app": 480, "godotsteam": "4.24", "sdk": "1.65",
                                        "revision": steam_build.REVISION} if steam else False), count


def executable(folder, target):
    binary = folder / PRESETS[target][1]
    if target == "macos":
        return next((binary / "Contents/MacOS").iterdir())
    return binary


def verify_universal(path):
    if set(subprocess.check_output(["lipo", "-archs", path], text=True).split()) != {"x86_64", "arm64"}:
        raise SystemExit(f"Expected a universal binary: {path}")


def verify_native(folder, marker):
    binary = executable(folder, HOST)
    if HOST == "macos":
        subprocess.run(["codesign", "--verify", "--deep", "--strict", folder / "FuseCats.app"], check=True)
        verify_universal(binary)
    with tempfile.TemporaryDirectory() as home:
        env = dict(os.environ, HOME=home, APPDATA=home, LOCALAPPDATA=home, XDG_DATA_HOME=home,
                   XDG_CONFIG_HOME=home, XDG_CACHE_HOME=home)
        run(folder, binary, "--verbose", "--quit-after", "240", "--", "--build-smoke",
            env=env, timeout=40, marker=marker)


def package(project, info, count, target):
    preset, filename, cpu = PRESETS[target]
    ref = re.sub(r"[^a-zA-Z0-9._-]", "-", info["ref"])[:60]
    tag = f"Fuse-Cats-{ref}-{info['commit'][:12]}-{info['flavour']}-{target}-{cpu}"
    if info["build"].endswith("-dirty"):
        tag += "-dirty"
    stage = project.parent / target
    folder = stage / "Fuse Cats"
    folder.mkdir(parents=True)
    run(project, GODOT, "--export-release", preset, folder / filename)
    binary = executable(folder, target)
    if not binary.stat().st_size or not any(p.stat().st_size for p in folder.rglob("*.pck")):
        raise SystemExit(f"Missing game data for {target}")
    if target != "windows":
        binary.chmod(0o755)
    guide = (TOOLS / "PLAY.txt").read_text()
    if info["steam"]:
        steam_build.check_libraries(folder, target, verify_universal)
        shutil.copyfile(project / "addons/godotsteam/license.md", folder / "GODOTSTEAM.txt")
        guide = guide.replace("PORTABLE PLAYTEST", "STEAM 480 FRIEND PLAYTEST").replace(
            " Steam invitations are not included.", "")
        guide += (TOOLS / "STEAM.txt").read_text()
    (folder / "PLAY.txt").write_text(guide)
    shutil.copyfile(project.parent / "GODOT.txt", folder / "GODOT.txt")
    manifest = json.dumps(dict(info, platform=target, cpu=cpu), indent=2) + "\n"
    (folder / "manifest.json").write_text(manifest)
    if target == "macos":
        archive = project.parent / (tag + ".zip")
        subprocess.run(["ditto", "-c", "-k", "--keepParent", "--norsrc", folder, archive], check=True)
    else:
        fmt = "gztar" if target == "linux" else "zip"
        archive = Path(shutil.make_archive(str(project.parent / tag), fmt, stage, folder.name))
    if target == HOST:
        check = stage / "unpacked"
        if target == "macos":
            subprocess.run(["ditto", "-x", "-k", archive, check], check=True)
        else:
            shutil.unpack_archive(archive, check)
        verify_native(check / folder.name, f"FUSE_SMOKE_OK {info['build']} {count}")
    else:
        print(f"Cross-export only, launch on {target} still required.")
    out = ROOT / "dist" / tag
    out.mkdir(parents=True, exist_ok=True)
    (out / "manifest.json").write_text(manifest)
    (out / "SHA256SUMS").write_text(f"{digest(archive)}  {archive.name}\n")
    shutil.copyfile(archive, out / archive.name)
    print(out / archive.name)
    if os.getenv("GITHUB_OUTPUT"):
        with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as outputs:
            print(f"artifact={tag}", file=outputs)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--target", choices=[*PRESETS, "all"], default=HOST)
    parser.add_argument("--steam", action="store_true", help="Experimental Spacewar 480 build")
    parser.add_argument("--archive", type=Path, help="Local copy of the pinned GodotSteam ZIP")
    args = parser.parse_args()
    targets = list(PRESETS) if args.target == "all" else [args.target]
    if "macos" in targets and HOST != "macos":
        parser.error("Use a Mac for bundle signing and packaging.")
    with tempfile.TemporaryDirectory() as tmp:
        project = Path(tmp).resolve() / "project"
        info, count = prepare(project, args.steam, args.archive)
        for target in targets:
            package(project, info, count, target)


if __name__ == "__main__":
    main()
