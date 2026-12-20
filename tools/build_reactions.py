"""Package the new 25 fps captures without re-encoding earlier review clips."""

import sys
from pathlib import Path
from PIL import Image


def main():
    root = Path(__file__).resolve().parents[1] / "dist" / "phase4"
    out = root / "media"
    out.mkdir(parents=True, exist_ok=True)
    for name, count in (("cat-flinch", 50), ("cat-meow", 50), ("cat-heft", 40), ("podium", 80)):
        if "--heft-only" in sys.argv and name != "cat-heft":
            continue
        if "--podium-only" in sys.argv and name != "podium":
            continue
        if "--batch-three" in sys.argv and name not in ("cat-heft", "podium"):
            continue
        frames = []
        sheet = None
        for i in range(count):
            with Image.open(root / "reaction-frames" / f"{name}-{i:03}.png") as im:
                if name == "cat-heft":
                    # The weapon is drawn after the face. Catch barrel occlusion too.
                    eyes = [[x for x in range(34, 43) if min(im.getpixel((x, y))[:3]) > 225]
                            for y in range(21, 27)]
                    rows = [row for row in eyes if row]
                    expected = [35, 36, 39, 40] if i < 7 else [36, 37, 40, 41]
                    if rows != [expected, expected]:
                        raise ValueError(f"Eye alignment in frame {i + 1}: {rows}")
                if name in ("cat-heft", "podium"):
                    if sheet is None:
                        sheet = Image.new("RGB", (im.width * 8, im.height * (count // 8)))
                    sheet.paste(im, (i % 8 * im.width, i // 8 * im.height))
                frames.append(im.convert("RGB").resize((640, 360), Image.Resampling.NEAREST))
        if sheet is not None:
            sheet.save(out / (name + "-frames.png"))
        frames[0].save(
            out / (name + ".gif"), save_all=True, append_images=frames[1:], loop=0,
            duration=40, optimize=True, disposal=1
        )
        print(name, count, "frames")


if __name__ == "__main__":
    main()
