"""Exercise the release gate without Godot, Steam, or a GitHub token."""
import json
from pathlib import Path
import shutil
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools/desktop"))
import release
from build import PRESETS, VERSION, digest
from steam_build import REVISION


class DesktopReleaseTests(unittest.TestCase):
    commit = "7" * 40

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.incoming = Path(tmp.name) / "incoming"
        self.output = Path(tmp.name) / "out"
        for platform, (_, _, cpu) in PRESETS.items():
            for edition in ("portable", "steam480"):
                name = f"{edition}-{platform}"
                folder = self.incoming / name
                folder.mkdir(parents=True)
                steam = edition == "steam480"
                data = dict(platform=platform, cpu=cpu, flavour=edition, engine=VERSION + ".stable.test",
                            commit=self.commit, protocol=28, run="42", build=f"{edition}-{self.commit[:12]}",
                            network=["ENet", "Steam P2P"] if steam else ["ENet"],
                            steam={"app": 480, "revision": REVISION} if steam else False)
                manifest = folder / "manifest.json"
                manifest.write_text(json.dumps(data))
                (folder / "Fuse Cats").mkdir()
                shutil.copyfile(manifest, folder / "Fuse Cats/manifest.json")
                fmt = "gztar" if platform == "linux" else "zip"
                archive = Path(shutil.make_archive(str(folder / name), fmt, folder, "Fuse Cats"))
                (folder / "SHA256SUMS").write_bytes(f"{digest(archive)}  {archive.name}\r\n".encode())

    def collect(self, commit=None):
        release.assemble(self.incoming, self.output, commit or self.commit, "42", 28)

    def test_six_packages(self):
        self.collect()
        sums = (self.output / "SHA256SUMS.txt").read_text().splitlines()
        self.assertEqual(len(sums), 6)
        for line in sums:
            checksum, name = line.split()
            self.assertEqual(digest(self.output / name), checksum)
        for edition in ("Steam", "Portable"):
            self.assertEqual(len(list(self.output.glob(f"Fuse-Cats-{edition}-*"))), 3)

    def test_missing_steam(self):
        shutil.rmtree(self.incoming / "steam480-macos")
        with self.assertRaisesRegex(ValueError, "Missing"):
            self.collect()
        self.assertFalse(self.output.exists())

    def test_wrong_revision(self):
        with self.assertRaisesRegex(ValueError, "metadata mismatch"):
            self.collect("8" * 40)

    def test_wrong_contents(self):
        manifest = self.incoming / "portable-linux/manifest.json"
        manifest.write_text(json.dumps(dict(json.loads(manifest.read_text()), ref="other")))
        with self.assertRaisesRegex(ValueError, "Embedded manifest"):
            self.collect()

    def test_corruption(self):
        (self.incoming / "steam480-windows/steam480-windows.zip").write_bytes(b"broken")
        with self.assertRaisesRegex(ValueError, "Checksum"):
            self.collect()
