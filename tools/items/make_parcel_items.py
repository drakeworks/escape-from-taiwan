#!/usr/bin/env python3
"""WP-117: the four tracking slips (items, 64x64 icons) and the tracking_slips loot table (original, project-owned).
Usage: python3 tools/items/make_parcel_items.py   (from the project root)"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from PIL import Image, ImageDraw
import make_money_items as mm

SLIPS = [
    ("slip_tw4471", "Tracking Slip TW-4471", "Parcel TW-4471 for Lee Mei-hua: 'held in the parcel locker at the FamiWay on Xinyi Rd's south lanes'.", (210, 60, 50)),
    ("slip_tw5208", "Tracking Slip TW-5208", "Parcel TW-5208 for Chen Wei: 'held in the parcel locker at the 7GO on Xinyi Rd'.", (40, 140, 80)),
    ("slip_nt0912", "Tracking Slip NT-0912", "Parcel NT-0912 for 'the Temple Watch, Fu'an Temple': 'held in the parcel locker at the Watch's camp, Yonghe'.", (200, 140, 40)),
    ("slip_kl3350", "Tracking Slip KL-3350", "Parcel KL-3350 for Ah-Kuan: 'held in the parcel locker in the Harbour Crew's yard, Keelung east quay'.", (50, 100, 170)),
]


def slip(colour):
    def draw(d):
        d.rectangle([8, 14, 56, 50], fill=(250, 250, 244), outline=(160, 160, 150))
        d.rectangle([8, 14, 56, 21], fill=colour)
        for k, x in enumerate(range(12, 40, 2)):
            d.line([(x, 26), (x, 40)], fill=(20, 20, 20), width=1 + (k * 7) % 2)
        d.rectangle([42, 26, 52, 30], fill=(120, 120, 120)); d.rectangle([42, 34, 50, 37], fill=(120, 120, 120))
        d.line([(12, 45), (52, 45)], fill=(150, 150, 150), width=1)
    return draw


def table():
    out = ['[gd_resource type="Resource" script_class="LootTable" load_steps=%d format=3]' % (len(SLIPS) + 3), "",
           '[ext_resource type="Script" path="res://game/systems/loot/loot_table.gd" id="1_lt"]',
           '[ext_resource type="Script" path="res://game/systems/loot/loot_entry.gd" id="2_le"]', ""]
    for i, s in enumerate(SLIPS):
        out += ['[sub_resource type="Resource" id="e%d"]' % (i + 1), 'script = ExtResource("2_le")', 'item_id = &"%s"' % s[0],
                "weight = 1.0", "chance = 1.0", "min_count = 1", "max_count = 1", ""]
    out += ["[resource]", 'script = ExtResource("1_lt")', 'guaranteed = Array[ExtResource("2_le")]([])',
            'entries = Array[ExtResource("2_le")]([%s])' % ", ".join('SubResource("e%d")' % (i + 1) for i in range(len(SLIPS))),
            "rolls_min = 1", "rolls_max = 1", "empty_chance = 0.0", ""]
    with open(os.path.join(mm.TABLES, "tracking_slips.tres"), "w") as f:
        f.write("\n".join(out))


for id, name, desc, colour in SLIPS:
    mm.item(id, name, desc, 0, ["slip", "parcel"], 0.001, 1)
    mm.icon(id, slip(colour))
table()
print("ok")
