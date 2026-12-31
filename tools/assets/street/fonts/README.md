# Sign fonts

`tools/assets/street/signs.py` paints the city's signs with these typefaces, all under the SIL Open Font License 1.1 (the licence of each lies
beside this file). The game ships the painted pictures (`assets/street/signs.png`, `signs_story.png`, `labels.png`), not the fonts. To paint the
signs again, fetch the packages from the npm registry (`npm pack @fontsource/<name>@<version>`), join each one's Traditional Chinese and Latin
files, and put the result at `~/.fonts/Sign<Name>.ttf` under the names that `signs.py` uses.

| Package | Version |
|---|---|
| `@fontsource/dela-gothic-one` | 5.3.1 |
| `@fontsource/huninn` | 5.3.2 |
| `@fontsource/iansui` | 5.3.2 |
| `@fontsource/lxgw-wenkai-tc` | 5.3.2 |
| `@fontsource/noto-serif-tc` | 5.3.2 |
| `@fontsource/wdxl-lubrifont-tc` | 5.3.2 |
| `@fontsource/yuji-boku` | 5.3.2 |
