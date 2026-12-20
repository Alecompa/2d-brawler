"""Pack the native Godot finish and automatic replay captures for the review queue."""
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1] / "dist/phase4"
MEDIA = ROOT / "media"


def main():
    MEDIA.mkdir(parents=True, exist_ok=True)
    for name in ("finish", "replay"):
        sheet = Image.new("RGB", (320 * 8, 180 * 6))
        frames = []
        for i in range(48):
            with Image.open(ROOT / "finale" / f"{name}-{i:02}.png") as im:
                if im.size != (320, 180):
                    raise ValueError(f"{name} frame {i} is off the native grid")
                sheet.paste(im, (320 * (i % 8), 180 * (i // 8)))
                frames.append(im.convert("RGB").resize((640, 360), Image.Resampling.NEAREST))
        sheet.save(MEDIA / f"{name}-frames.png")
        frames[0].save(MEDIA / f"{name}.gif", save_all=True, append_images=frames[1:],
                       duration=40, loop=0, disposal=1)
        print(name, len(frames), "frames")


if __name__ == "__main__":
    main()
