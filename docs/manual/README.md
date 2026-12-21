# Fuse Cats instruction booklet

[Read the eight-page booklet](Fuse-Cats.pdf) · [See the cover and two sample pages](preview.png)

Open the PDF in single-page mode on a phone, or use your printer’s booklet setting for two folded sheets. Pages are in reading order. Print the back page separately for a fresh five-match scorecard.

## Rebuild

[booklet.py](booklet.py) draws the visor cats, title, skyline, bomb, boomerang and prize boxes as vector artwork. The instructional text stays selectable. It uses [game screenshots](../previews/) and six native Godot frames in [frames](frames/). The number in each filename is the zero-based frame in the corresponding eight-column gameplay sheet from [the combat capture tool](../../tools/capture_phase5.gd). Building the PDF does not need the review dashboard or a copy of `dist`.

1. Use Python 3 with `reportlab`, `Pillow`, `pypdf` and `pypdfium2`.
2. Point `FUSE_FONTS` to a directory with `BebasNeue-Bold.ttf`, `SourceSans3-SemiBold.ttf`, `SourceSans3-Black.ttf` and `SourceSans3-BlackItalic.ttf`. The default is `/Library/Fonts`. The PDF embeds subsets of [Bebas Neue](https://github.com/dharmatype/Bebas-Neue) and [Source Sans 3](https://github.com/adobe-fonts/source-sans).
3. From the project root run `python3 docs/manual/booklet.py`. The script builds the PDF, checks text extraction on all eight pages and renders the preview. If you replace the Lucky Freight screenshot, check the arrow positions on page 6.

## Reference shelf

The design draws on these digitized manual pages in Nintendo’s collections. All art and game captures in this booklet are from Fuse Cats. No pages, character art or instructions were reproduced from the references.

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
