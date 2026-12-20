"""After running Godot with --script tools/capture_cats.gd, use Pillow to package loops."""

from pathlib import Path
from PIL import Image


def main():
    root = Path(__file__).resolve().parents[1] / "dist" / "phase4"
    out = root / "media"
    out.mkdir(parents=True, exist_ok=True)
    for name in ("cat-panic", "cat-fall", "cat-nap", "cat-win"):
        frames = []
        for path in sorted((root / "cat-frames" / name).glob("*.png")):
            with Image.open(path) as im:
                frames.append(im.convert("RGB").resize((640, 360), Image.Resampling.NEAREST))
        if not frames:
            raise RuntimeError(f"No rendered frames for {name}, run the capture script first")
        frames[0].save(
            out / (name + ".gif"), save_all=True, append_images=frames[1:], loop=0,
            duration=50, optimize=True, disposal=1
        )
        print(name, len(frames), "frames")


if __name__ == "__main__":
    main()
