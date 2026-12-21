"""Verify the optional GodotSteam binary in a disposable project, without Steam login."""
import argparse
import shutil
import subprocess
import tempfile
from pathlib import Path
from zipfile import ZipFile

from build import GODOT, HOST, PRESETS, ROOT, TOOLS, digest, run, verify_native, verify_universal

REVISION = "363010b702c34a454178c80ead87f45127608460"
URL = f"https://codeberg.org/godotsteam/godotsteam/archive/{REVISION}.zip"
SHA256 = "d21d7b7a85afedf3cc3294d27bdaf0748c1e70c50f443de4926dc5af04679d8c"
MARKER = "GODOTSTEAM_4.24_API_OK"


def check(tmp, archive):
    if not archive:
        archive = tmp / "godotsteam.zip"
        subprocess.run(["curl", "-fsSL", "--retry", "3", "-o", archive, URL], check=True)
    if digest(archive) != SHA256:
        raise SystemExit("Unexpected GodotSteam archive. Review the dependency before updating the pin.")
    with ZipFile(archive) as z:
        for name in z.namelist():
            if name.startswith("godotsteam/addons/godotsteam/"):
                z.extract(name, tmp)
    project = tmp / "godotsteam"
    presets = (ROOT / "export_presets.cfg").read_text()
    (project / "export_presets.cfg").write_text(presets.replace(",addons/*", ""))
    shutil.copyfile(TOOLS / "probe.gd", project / "probe.gd")
    (project / "project.godot").write_text('''config_version=5
[application]
config/name="FuseProbe"
run/main_scene="res://probe.tscn"
[rendering]
renderer/rendering_method="gl_compatibility"
textures/vram_compression/import_etc2_astc=true
''')
    (project / "probe.tscn").write_text('''[gd_scene load_steps=2 format=3]
[ext_resource type="Script" path="res://probe.gd" id="1"]
[node name="Probe" type="Node"]
script = ExtResource("1")
''')
    # 4.7.2 can crash when unloading a newly discovered 4.24 extension during
    # the first headless import. Register it before the editor starts instead.
    (project / ".godot").mkdir()
    (project / ".godot/extension_list.cfg").write_text("res://addons/godotsteam/godotsteam.gdextension\n")
    run(project, GODOT, "--import")
    run(project, GODOT, "--quit-after", "100", marker=MARKER)
    stage = tmp / "export"
    stage.mkdir()
    preset, filename, cpu = PRESETS[HOST]
    run(project, GODOT, "--export-release", preset, stage / filename)
    libraries = [p for p in stage.rglob("*steam*") if p.suffix in {".dll", ".so", ".dylib"}]
    if len(libraries) != 2 or not any("template_release" in p.name for p in libraries):
        raise SystemExit(f"Missing release extension or Steam API runtime: {libraries}")
    for path in libraries:
        print(path.name)
        if HOST == "macos":
            verify_universal(path)
    verify_native(stage, MARKER)
    print(f"PASS {HOST} {cpu} editor and release API, no Steam session started")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--archive", type=Path, help="Reuse a downloaded, pinned GDExtension ZIP")
    with tempfile.TemporaryDirectory() as work:
        check(Path(work).resolve(), parser.parse_args().archive)
