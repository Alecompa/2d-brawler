"""Half-speed close-ups of actual 120 Hz gameplay, sampled every second tick."""
from pathlib import Path
from PIL import Image

root = Path(__file__).resolve().parents[1] / 'dist/phase4'
(root / 'media').mkdir(parents=True, exist_ok=True)
for cue in ('bank', 'bonk', 'catch'):
    frames = []
    for i in range(54):
        with Image.open(root / 'frames' / f'{cue}-{i:02}.png') as im:
            frames.append(im.convert('RGB').resize((560, 260), Image.Resampling.NEAREST))
    frames[0].save(root / 'media' / f'impact-{cue}.gif', save_all=True, loop=0,
                   append_images=frames[1:], duration=[30, 30, 40] * 18)
