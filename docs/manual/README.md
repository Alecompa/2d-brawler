# Fuse Cats instruction booklet

[Read the sixteen-page booklet](Fuse-Cats.pdf) · [See the cover and two sample pages](preview.png)

Open the PDF in single-page mode on a phone, or use your printer’s booklet setting for four folded sheets. Pages are in reading order. Print the back page separately for a fresh five-match scorecard.

Page 4 shows the [Claw Lab map](../previews/claw-lab.png), the firing range and three combat drills. For more exercises see the [training guide](../playtesting.md#claw-lab).

Pages 8–11 cover [Party Night](../field-guide.md#party-night). Read the fuse, choose a card, find your teammate and save the host’s setup. Pages 12–15 cover [Solo Challenges](../field-guide.md#solo-challenges), medals, restarts and personal records. Page 16 is the scorecard.

## Rebuild

[booklet.py](booklet.py) combines the comic illustrations with seven [game screenshots](../previews/) and twenty [gameplay frames](frames/) captured in Godot. The instructions, control table and scorecard remain selectable. The artwork was generated with ImageGen using the original Fuse Cats cover as the character reference. Rebuilding the booklet works offline.

The [cover](art/cover.jpg) fills the square between the two title bands. [Moves](art/moves.jpg) and [Arenas](art/arenas.jpg) each contain four illustrations. The PDF clips each sheet to one panel at a time, reading across the top row first. Keep the gutters centred if you replace a sheet. The gameplay images are separate from these illustrations so they can be updated independently.

1. Use Python 3 with `reportlab`, `Pillow`, `pypdf` and `pypdfium2`.
2. Point `FUSE_FONTS` to a directory with `BebasNeue-Bold.ttf`, `SourceSans3-SemiBold.ttf`, `SourceSans3-Black.ttf` and `SourceSans3-BlackItalic.ttf`. The default is `/Library/Fonts`. The PDF embeds subsets of [Bebas Neue](https://github.com/dharmatype/Bebas-Neue) and [Source Sans 3](https://github.com/adobe-fonts/source-sans).
3. To refresh the lab map, run `FUSE_TEST_HOME=/tmp/fuse-preview ./tests/run.sh only rendering/claw_lab --capture` and copy `claw-hybrid.png` from the temporary Fuse Cats user data folder to `docs/previews/claw-lab.png`.
4. For Party Night, run `FUSE_TEST_HOME=/tmp/fuse-preview ./tests/run.sh only rendering/hot_potato rendering/losers_pick rendering/teams rendering/presets --capture` and copy the matching `hot-ready`, `hot-pass`, `pick-opening`, `teams-pairs`, `teams-podium` and `presets-preview` PNGs into `frames/`.
5. For Challenges, run `FUSE_TEST_HOME=/tmp/fuse-preview ./tests/run.sh only rendering/pilot --capture` and copy the eight matching `pilot-*.png` files already listed in `frames/` from the temporary profile.
6. From the project root run `python3 docs/manual/booklet.py`. The script builds the PDF, checks text extraction on all sixteen pages and renders the preview. If you replace the Lucky Freight screenshot, check the arrow positions on page 6.

## Reference shelf

These digitized manuals from Nintendo’s collections informed the page layouts. The illustrations and game captures depict Fuse Cats.

| Reference | What guided the design |
| --- | --- |
| [Kirby’s Adventure, p. 17](https://www.nintendo.co.jp/clv/manuals/en/pdf/CLV-P-NAAPE.pdf#page=17) | Give a single move a big, expressive character illustration. |
| [Super Mario World, p. 16](https://www.nintendo.co.jp/clvs/manuals/common/pdf/CLV-P-SAAAE.pdf#page=16) | Put the input beside its effect so players can try it immediately. |
| [Super Metroid, p. 15](https://www.nintendo.co.jp/clvs/manuals/common/pdf/CLV-P-SAAHE.pdf#page=15) | Set a game screen against character line art. |
| [F-ZERO, p. 8](https://www.nintendo.co.jp/clvs/manuals/common/pdf/CLV-P-SAABE.pdf#page=8) | Show what players see at the start alongside step-by-step directions. |
| [Super Mario Bros. 3, p. 6](https://www.nintendo.co.jp/clv/manuals/en/pdf/CLV-P-NAACE_en.pdf#page=6) | Use coloured callouts to locate important objects on a map. |
| [Balloon Fight, p. 2](https://www.nintendo.co.jp/clv/manuals/en/pdf/CLV-P-NAARE_en.pdf#page=2) | Keep a compact control table for players passing the pad. |
| [Castlevania, p. 5](https://www.nintendo.co.jp/clv/manuals/en/pdf/CLV-P-NABQE.pdf#page=5) | Pair button names with an actual controller view. |
| [Super C, p. 4](https://www.nintendo.co.jp/clv/manuals/en/pdf/CLV-P-NABVE_en.pdf#page=4) | Frame a small, well-chosen action screenshot next to the rule. |
| [Zelda II, Japanese edition, p. 22](https://www.nintendo.co.jp/clv/manuals/ja/pdf/CLV-P-HAASJ.pdf#page=22) | Compare different combat postures in separate pictures. |
