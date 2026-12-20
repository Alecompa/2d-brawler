"""Pack Phase 5 gameplay into looped GIFs and the review player's 8-column strips."""
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1] / "dist/phase5"
MEDIA = ROOT / "media"


def pack(key):
    size = (160, 64) if key.startswith("blade") else (120, 54)
    w, h = size
    sheet = Image.new("RGB", (w * 8, h * 8))
    distinct = set()
    for i in range(64):
        with Image.open(ROOT / "frames" / f"{key}-{i:02}.png") as frame:
            if frame.size != size:
                raise ValueError(f"{key} frame {i} is off the native grid")
            distinct.add(frame.tobytes())
            sheet.paste(frame, (i % 8 * w, i // 8 * h))
    if len(distinct) < 32:
        raise ValueError(f"{key} looks frozen, only {len(distinct)} unique frames")
    sheet.save(MEDIA / f"{key}-frames.png")
    # Keep one palette throughout the loop so the scenery doesn't flicker.
    indexed = sheet.quantize(colors=256, dither=Image.Dither.NONE)
    frames = []
    for i in range(64):
        x, y = i % 8 * w, i // 8 * h
        frames.append(indexed.crop((x, y, x + w, y + h)).resize(
            (4 * w, 4 * h), Image.Resampling.NEAREST))
    path = MEDIA / f"{key}.gif"
    frames[0].save(path, save_all=True, append_images=frames[1:], loop=0,
                   duration=40, disposal=1, optimize=False)
    print(path.name)


if __name__ == "__main__":
    MEDIA.mkdir(parents=True, exist_ok=True)
    for weapon in ("blade", "lid"):
        for shot in ("action", "counter", "risk"):
            pack(f"{weapon}-{shot}")
