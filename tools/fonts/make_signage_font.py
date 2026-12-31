#!/usr/bin/env python3
"""Builds assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf (WP-037): Noto Sans TC Bold (SIL OFL 1.1)
subset to the characters of the Xinyi South signs (game/world/regions/taipei/xinyi_south/signage.json),
every other *signage.json under game/world/regions (the night market's, WP-073; the hospital's, WP-074) plus printable ASCII, so the repository carries ~100 KB instead of ~6 MB.
Usage (from the project root): python3 tools/fonts/make_signage_font.py [source font; default tools/fonts/source/NotoSansTC-Bold.otf]
Source: https://github.com/notofonts/noto-cjk (Sans/SubsetOTF/TC/NotoSansTC-Bold.otf); needs fonttools."""
import json, os, sys
from fontTools import subset

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
src = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "tools/fonts/source/NotoSansTC-Bold.otf")   # the copy in the repo (0112)
data = json.load(open(os.path.join(ROOT, "game/world/regions/taipei/xinyi_south/signage.json"), encoding="utf-8"))
chars = set(chr(c) for c in range(0x20, 0x7F))
import glob
extra = []   # every other sign file: the night market's (WP-073), the hospital's (WP-074), ...
for path in sorted(glob.glob(os.path.join(ROOT, "game/world/regions/**/*signage.json"), recursive=True)):
    if os.path.basename(os.path.dirname(path)) != "xinyi_south":
        extra += json.load(open(path, encoding="utf-8"))["signs"]
for s in data["signs"] + extra:
    chars.update(s["zh"] + s["en"])
# Texts outside signage.json: the garbage truck's side (WP-134, GarbageTruck).
chars.update("臺北市環保局清潔隊 TAIPEI")
# The Golden Harvest's name boards (WP-079, TamsuiRegion).
chars.update("金滿漁號 GOLDEN HARVEST · 基隆")
# The Keelung ships' names on their hulls (WP-080 stage 2, KeelungRegion._ship_names).
chars.update("ORIENT STAR · 東方之星 PANAMA 海巡 COAST GUARD")
# Keelung, stage 3 (D-140): the market stalls' lanterns (number and dish, keelung_region.gd DISHES).
chars.update("0123456789號 鼎邊趖天婦羅泡泡冰豆簽羹魯肉飯蚵仔煎油飯香腸炒米粉甜不辣肉圓米糕")
# The roads to and from Songshan Airport (WP-082 stage 4a: TaipeiRegion.EXITS, SongshanRegion._exit), the plane's
# registration (SongshanRegion._plane).
chars.update("往 松山機場 信義 市區 B-07216")
# The store variants' own signs (WP-152, StoreBuilder._station_front, _service_area_front) and the freeway's
# service-area sign (KeelungRegion._service_area).
chars.update("出口 EXIT → 列車時刻 TRAINS 捷運停駛 MRT SERVICE SUSPENDED 廁所 WC 服務區 SERVICE AREA")
# Signs the interface uses that its own typeface (Overpass, WP-230) has not.
chars.update("→←↑↓✓◆◇≤≥▶▲■□●○")
# Every other Chinese character in the game's scripts: the boards of the ways out, tests of a sign, whatever comes.
import re
for path in sorted(glob.glob(os.path.join(ROOT, "game/**/*.gd"), recursive=True) + glob.glob(os.path.join(ROOT, "taipei101/**/*.gd"), recursive=True)):      # (and the tower's own signs: KI-093)
    for line in open(path, encoding="utf-8"):
        for text in re.findall(r'"([^"]*)"', line): chars.update(c for c in text if 0x2E80 <= ord(c) < 0xFE00 or 0xFF00 <= ord(c) < 0xFFF0)
for path in sorted(glob.glob(os.path.join(ROOT, "game/**/*.tres"), recursive=True) + glob.glob(os.path.join(ROOT, "game/**/*.json"), recursive=True)):   # names in talks, notes and factions: shown by the interface (WP-230)
    chars.update(c for c in open(path, encoding="utf-8").read() if 0x2E80 <= ord(c) < 0xFE00)
chars.discard("\n")
out = os.path.join(ROOT, "assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf")
opts = subset.Options()
opts.layout_features = ["*"]
opts.name_IDs = ["*"]
opts.notdef_outline = True
font = subset.load_font(src, opts)
sub = subset.Subsetter(opts)
sub.populate(text="".join(sorted(chars)))
sub.subset(font)
subset.save_font(font, out, opts)
print("wrote %s: %d characters, %d bytes" % (out, len(chars), os.path.getsize(out)))
