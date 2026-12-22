"""Check the staged Steam project offline, or explicitly test a private lobby."""
import argparse
import subprocess
import tempfile
from pathlib import Path

from build import GODOT, TOOLS, prepare, run


def check(project, archive, live):
    prepare(project, steam=True, archive=archive)
    if live:
        settings = project / "project.godot"
        settings.write_text(settings.read_text().replace('config/name="Fuse Cats"',
                                                          'config/name="Fuse Cats private lobby test"'))
        subprocess.run([GODOT, "--headless", "--path", project, "--script", TOOLS / "private_host.gd",
                        "--", "--private-host-test"], timeout=100, check=True)
    else:
        run(project, GODOT, "--quit-after", "100", "--", "--build-smoke", marker="GODOTSTEAM_4.24_API_OK")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--archive", type=Path, help="Local copy of the pinned GodotSteam ZIP")
    parser.add_argument("--private-host", action="store_true",
                        help="Use the signed-in Steam client and App ID 480 to host Classic and all three Party Night modes privately")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as work:
        check(Path(work).resolve() / "project", args.archive, args.private_host)
