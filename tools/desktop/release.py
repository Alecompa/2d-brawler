"""Assemble the six native desktop artifacts from one GitHub Actions run."""
import json
import os
import shutil
import tarfile
import zipfile
from pathlib import Path

from build import PRESETS, VERSION, digest, protocol_version
from steam_build import REVISION


def embedded_manifest(archive):
    name = "Fuse Cats/manifest.json"
    if archive.suffix == ".zip":
        with zipfile.ZipFile(archive) as package:
            return json.loads(package.read(name))
    with tarfile.open(archive, "r:gz") as package:
        return json.load(package.extractfile(name))


def assemble(incoming, output, commit, run, protocol):
    platforms = {"windows": "Windows-x86_64", "linux": "Linux-x86_64", "macos": "macOS-Universal"}
    editions = {"portable": "Portable", "steam480": "Steam"}
    missing = {(os_name, edition) for os_name in platforms for edition in editions}
    verified = {}
    for folder in sorted(incoming.iterdir()):
        info = json.loads((folder / "manifest.json").read_text())
        platform, edition = info["platform"], info["flavour"]
        if (platform, edition) not in missing:
            raise ValueError(f"Unexpected or duplicate package: {folder}")
        missing.remove((platform, edition))
        steam = info["steam"]
        if edition == "steam480":
            if steam["app"] != 480 or steam["revision"] != REVISION:
                raise ValueError(f"Unexpected Steam dependency: {folder}")
        elif steam is not False:
            raise ValueError(f"Unexpected Steam metadata: {folder}")
        expected = dict(commit=commit, run=run, protocol=protocol, cpu=PRESETS[platform][2],
                        build=f"{edition}-{commit[:12]}",
                        network=["ENet", "Steam P2P"] if steam else ["ENet"])
        if not info["engine"].startswith(VERSION + ".stable.") or any(
                info.get(key) != value for key, value in expected.items()):
            raise ValueError(f"Build metadata mismatch: {folder}")
        suffix = ".tar.gz" if platform == "linux" else ".zip"
        archive = folder / (folder.name + suffix)
        checksum = digest(archive)
        if (folder / "SHA256SUMS").read_text().split() != [checksum, archive.name]:
            raise ValueError(f"Checksum mismatch: {archive}")
        if embedded_manifest(archive) != info:
            raise ValueError(f"Embedded manifest mismatch: {archive}")
        name = f"Fuse-Cats-{editions[edition]}-{platforms[platform]}-{commit[:12]}{suffix}"
        verified[name] = archive, checksum
    if missing:
        raise ValueError(f"Missing desktop builds: {sorted(missing)}")
    output.mkdir()
    with (output / "SHA256SUMS.txt").open("w") as sums:
        for name, (archive, checksum) in sorted(verified.items()):
            shutil.copyfile(archive, output / name)
            sums.write(f"{checksum}  {name}\n")


if __name__ == "__main__":
    assemble(Path("dist/incoming"), Path("dist/release"), os.environ["GITHUB_SHA"],
             os.environ["GITHUB_RUN_ID"], protocol_version())
