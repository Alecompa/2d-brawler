"""Package the new 25 fps captures without re-encoding earlier review clips."""

from pathlib import Path
from PIL import Image


def main():
    root = Path(__file__).resolve().parents[1] / "dist" / "phase4"
    out = root / "media"
    out.mkdir(parents=True, exist_ok=True)
    for name, count in (("cat-flinch", 50), ("cat-meow", 50), ("cat-heft", 40)):
        frames = []
        for i in range(count):
            with Image.open(root / "reaction-frames" / f"{name}-{i:03}.png") as im:
                frames.append(im.convert("RGB").resize((640, 360), Image.Resampling.NEAREST))
        frames[0].save(
            out / (name + ".gif"), save_all=True, append_images=frames[1:], loop=0,
            duration=40, optimize=True, disposal=1
        )
        print(name, count, "frames")


if __name__ == "__main__":
    main()
