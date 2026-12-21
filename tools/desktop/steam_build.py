"""Stage the pinned extension only inside a temporary Steam 480 project."""
import hashlib
import shutil
import subprocess
from zipfile import ZipFile

REVISION = "363010b702c34a454178c80ead87f45127608460"
URL = f"https://codeberg.org/godotsteam/godotsteam/archive/{REVISION}.zip"
SHA256 = "d21d7b7a85afedf3cc3294d27bdaf0748c1e70c50f443de4926dc5af04679d8c"


def stage(project, archive=None):
    if not archive:
        archive = project.parent / "godotsteam.zip"
        subprocess.run(["curl", "-fsSL", "--retry", "3", "-o", archive, URL], check=True)
    if hashlib.sha256(archive.read_bytes()).hexdigest() != SHA256:
        raise SystemExit("Unexpected GodotSteam archive. Check the dependency pin.")
    addon = project / "addons/godotsteam"
    prefix = "godotsteam/addons/godotsteam/"
    with ZipFile(archive) as z:
        for name in z.namelist():
            if name.startswith(prefix) and not name.endswith("/"):
                relative = name[len(prefix):]
                if relative.startswith(("win64/", "linux64/", "osx/")) or relative in ("godotsteam.gdextension", "license.md"):
                    target = addon / relative
                    target.parent.mkdir(exist_ok=True, parents=True)
                    with z.open(name) as src, target.open("wb") as dst:
                        shutil.copyfileobj(src, dst)
    presets = project / "export_presets.cfg"
    presets.write_text(presets.read_text().replace(",addons/*", ""))
    # Avoid a Mac crash unloading the newly discovered extension on the first import.
    (project / ".godot").mkdir()
    (project / ".godot/extension_list.cfg").write_text("res://addons/godotsteam/godotsteam.gdextension\n")


def check_libraries(folder, target, verify_universal):
    libraries = [p for p in folder.rglob("*steam*") if p.suffix in {".dll", ".so", ".dylib"}]
    expected = {"macos": "libsteam_api.dylib", "linux": "libsteam_api.so", "windows": "steam_api64.dll"}
    if (len(libraries) != 2 or expected[target] not in {p.name for p in libraries}
            or not any("template_release" in p.name for p in libraries)):
        raise SystemExit(f"Missing release extension or Steam API runtime: {libraries}")
    if target == "macos":
        for path in libraries:
            verify_universal(path)
