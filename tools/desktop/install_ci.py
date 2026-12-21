"""Install the pinned native editor and release templates on a clean CI runner."""
import os
import shutil
import subprocess
from pathlib import Path
from zipfile import ZipFile

from build import HOST, TOOLS, VERSION, digest

SUFFIX = {"linux": "linux.x86_64.zip", "macos": "macos.universal.zip", "windows": "win64.exe.zip"}
TEMPLATES = {
    "linux": ["linux_release.x86_64"],
    "windows": ["windows_release_x86_64.exe", "windows_release_x86_64_console.exe"],
    "macos": ["macos.zip"],
}


def download(suffix):
    tag = VERSION + "-stable"
    name = f"Godot_v{tag}_{suffix}"
    path = Path.home() / "godot-downloads" / name
    path.parent.mkdir(exist_ok=True)
    sums = {n: h for h, n in (line.split() for line in (TOOLS / "SHA512SUMS").read_text().splitlines())}
    if not path.exists():
        url = f"https://github.com/godotengine/godot-builds/releases/download/{tag}/{name}"
        subprocess.run(["curl", "-fsSL", "--retry", "4", "-o", str(path), url], check=True)
    if digest(path, "sha512") != sums[name]:
        raise SystemExit(f"Checksum mismatch: {path}")
    return path


def main():
    directory = Path(os.environ["RUNNER_TEMP"]) / "editor"
    directory.mkdir(exist_ok=True)
    archive = download(SUFFIX[HOST])
    if HOST == "macos":
        subprocess.run(["ditto", "-x", "-k", archive, directory], check=True)
        editor = directory / "Godot.app/Contents/MacOS/Godot"
        data = Path.home() / "Library/Application Support/Godot"
    else:
        with ZipFile(archive) as z:
            z.extractall(directory)
        editor = directory / archive.stem
        editor.chmod(0o755)
        data = (Path(os.environ["APPDATA"]) / "Godot" if HOST == "windows"
                else Path.home() / ".local/share/godot")
    with open(os.environ["GITHUB_ENV"], "a", encoding="utf-8") as env:
        print(f"GODOT={editor}", file=env)
    if os.environ.get("GITHUB_EVENT_NAME") == "pull_request":
        return
    target = data / "export_templates" / (VERSION + ".stable")
    target.mkdir(parents=True, exist_ok=True)
    with ZipFile(download("export_templates.tpz")) as z:
        for name in TEMPLATES[HOST] + ["version.txt"]:
            with z.open("templates/" + name) as src, (target / name).open("wb") as dst:
                shutil.copyfileobj(src, dst)


if __name__ == "__main__":
    main()
