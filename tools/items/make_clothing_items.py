#!/usr/bin/env python3
"""WP-091: the wearable tops and gloves (game/items/definitions/clothing/), their 64x64 icons and the clothing_wear
loot table (original, project-owned). Usage: python3 tools/items/make_clothing_items.py (from the project root)"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from PIL import ImageDraw
import make_money_items as mm

DEFS = os.path.join(mm.ROOT, "game/items/definitions/clothing")

TRES = mm.TRES.replace('category = &"quest"', 'category = &"clothing"').replace("rarity = {rarity}\n", "rarity = {rarity}\n").replace('model_id = &""\n', 'model_id = &""\n{extra}')

# id, name, description, value, weight, rarity, tag, colour, extra fields
ITEMS = [
    ("leather_jacket", "Leather Jacket", "A heavy biker's jacket, scuffed at the elbows. Wear it: bites and blows to the torso do 12% less damage (with a vest, the two add up).", 600, 1.8, 1, "top", (84, 51, 31), "armour = 0.12\n"),
    ("field_jacket", "Field Jacket", "An olive field jacket with deep pockets. Wear it: 2 more inventory slots and 2 kg more carried.", 450, 1.2, 1, "top", (84, 94, 56), "carry_bonus_kg = 2.0\nextra_slots = 2\n"),
    ("hoodie", "Grey Hoodie", "A plain grey hoodie. Warm, quiet, nothing more.", 120, 0.6, 0, "top", (133, 135, 140), ""),
    ("work_gloves", "Work Gloves", "Stiff leather work gloves. Wear them: melee blows land 15% harder (a surer grip).", 150, 0.2, 0, "hands", (184, 153, 97), ""),
    ("nitrile_gloves", "Nitrile Gloves", "A pair of blue examination gloves. Wear them: medical items heal 20% more (clean hands, clean dressings).", 80, 0.05, 0, "hands", (90, 140, 230), ""),
]


def top(colour):
    def draw(d: ImageDraw.ImageDraw):
        d.polygon([(20, 8), (44, 8), (58, 22), (52, 30), (46, 24), (46, 56), (18, 56), (18, 24), (12, 30), (6, 22)], fill=colour, outline=(40, 40, 40))
        d.line([(32, 10), (32, 56)], fill=(40, 40, 40), width=1)
        d.polygon([(26, 8), (38, 8), (32, 16)], fill=(30, 30, 30))
    return draw


def glove(colour):
    def draw(d: ImageDraw.ImageDraw):
        for i, x in enumerate((18, 25, 32, 39)):
            d.rounded_rectangle([x, 8 + (i % 2) * 3, x + 6, 32], radius=3, fill=colour, outline=(40, 40, 40))
        d.rounded_rectangle([16, 26, 46, 50], radius=6, fill=colour, outline=(40, 40, 40))
        d.rounded_rectangle([42, 22, 54, 36], radius=4, fill=colour, outline=(40, 40, 40))
        d.rectangle([18, 48, 44, 58], fill=tuple(max(0, c - 40) for c in colour), outline=(40, 40, 40))
    return draw


def table():
    out = ['[gd_resource type="Resource" script_class="LootTable" load_steps=%d format=3]' % (len(ITEMS) + 3), "",
           '[ext_resource type="Script" path="res://game/systems/loot/loot_table.gd" id="1_lt"]',
           '[ext_resource type="Script" path="res://game/systems/loot/loot_entry.gd" id="2_le"]', ""]
    for i, it in enumerate(ITEMS):
        out += ['[sub_resource type="Resource" id="e%d"]' % (i + 1), 'script = ExtResource("2_le")', 'item_id = &"%s"' % it[0],
                "weight = 1.0", "chance = 1.0", "min_count = 1", "max_count = 1", ""]
    out += ["[resource]", 'script = ExtResource("1_lt")', 'guaranteed = Array[ExtResource("2_le")]([])',
            'entries = Array[ExtResource("2_le")]([%s])' % ", ".join('SubResource("e%d")' % (i + 1) for i in range(len(ITEMS))),
            "rolls_min = 1", "rolls_max = 1", "empty_chance = 0.0", ""]
    with open(os.path.join(mm.TABLES, "clothing_wear.tres"), "w") as f:
        f.write("\n".join(out))


if __name__ == "__main__":
    for id, name, desc, value, weight, rarity, tag, colour, extra in ITEMS:
        with open(os.path.join(DEFS, id + ".tres"), "w") as f:
            f.write(TRES.format(id=id, name=name, desc=desc, value=value, tags='&"equipment", &"%s"' % tag, weight=weight, rarity=rarity,
                                stackable="false", stack=1, extra=extra))
        mm.icon(id, top(colour) if tag == "top" else glove(colour))
    table()
    print("ok")
