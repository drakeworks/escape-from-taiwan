#!/usr/bin/env python3
"""WP-119: cash, the bank card, receipts and the two collectible sets (original, project-owned).
Writes the item definitions (game/items/definitions/quest/), their 64x64 icons (game/items/icons/) and the
collectibles loot table (game/items/loot_tables/collectibles.tres).
Usage: python3 tools/items/make_money_items.py   (from the project root)"""
import os
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEFS = os.path.join(ROOT, "game/items/definitions/quest")
ICONS = os.path.join(ROOT, "game/items/icons")
TABLES = os.path.join(ROOT, "game/items/loot_tables")

TRES = """[gd_resource type="Resource" script_class="InventoryItemPD" load_steps=5 format=3]

[ext_resource type="Script" path="res://modules/inventory/CustomResources/InventoryItemPD.gd" id="1_cls"]
[ext_resource type="Texture2D" path="res://game/items/icons/{id}.png" id="2_icon"]
[ext_resource type="Script" path="res://game/items/eft_item_data.gd" id="3_eft"]

[sub_resource type="Resource" id="EFTItemData_1"]
script = ExtResource("3_eft")
id = &"{id}"
category = &"quest"
weight_kg = {weight}
value = {value}
rarity = {rarity}
tags = Array[StringName]([{tags}])
model_id = &""

[resource]
script = ExtResource("1_cls")
name = "{name}"
descpription = "{desc}"
icon = ExtResource("2_icon")
is_stackable = {stackable}
stack_size = {stack}
drop_scene = "res://game/items/pickups/generic_item_pickup.tscn"
metadata/eft = SubResource("EFTItemData_1")
"""

# Magnets: landmark fridge magnets. Stickers: night-market food stickers. Colours drive the icons.
MAGNETS = [
    ("magnet_tower", "Magnet: The Tower", "A fridge magnet of Taipei's tallest tower, glitter on the tip.", (60, 150, 120)),
    ("magnet_jiufen", "Magnet: Hillside Lanterns", "Red lanterns on a stepped old street in the hills.", (200, 50, 45)),
    ("magnet_lake", "Magnet: Lake at Dawn", "A pagoda over a misty mountain lake.", (60, 120, 190)),
    ("magnet_gorge", "Magnet: Marble Gorge", "A swallow over a white marble gorge.", (150, 150, 160)),
]
STICKERS = [
    ("sticker_bubble_tea", "Sticker: Bubble Tea", "A grinning cup of milk tea with tapioca pearls.", (190, 140, 90)),
    ("sticker_tofu", "Sticker: Stinky Tofu", "A cube of fried tofu holding its nose.", (210, 160, 60)),
    ("sticker_pineapple", "Sticker: Pineapple Cake", "A square pastry with a pineapple crown.", (230, 190, 70)),
    ("sticker_noodles", "Sticker: Beef Noodles", "A steaming bowl with chopsticks for arms.", (170, 70, 45)),
]


def item(id, name, desc, value, tags, weight=0.01, rarity=0, stack=1):
    tag_s = ", ".join('&"%s"' % t for t in tags)
    with open(os.path.join(DEFS, id + ".tres"), "w") as f:
        f.write(TRES.format(id=id, name=name, desc=desc, value=value, tags=tag_s, weight=weight, rarity=rarity,
                            stackable="true" if stack > 1 else "false", stack=stack))


def icon(id, draw):
    im = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    draw(ImageDraw.Draw(im))
    im.save(os.path.join(ICONS, id + ".png"))


def cash(d):   # a fanned bundle of red NT$100 notes
    for i, (x, y) in enumerate(((6, 22), (10, 18), (14, 14))):
        d.rounded_rectangle([x, y, x + 44, y + 26], radius=2, fill=(205, 70, 70) if i < 2 else (225, 95, 90), outline=(130, 40, 40))
    d.ellipse([28, 20, 42, 34], outline=(250, 225, 210), width=2)
    d.text((18, 30), "100", fill=(255, 240, 230))


def bank_card(d):
    d.rounded_rectangle([6, 16, 58, 48], radius=4, fill=(40, 70, 140), outline=(20, 40, 90))
    d.rectangle([12, 26, 22, 34], fill=(220, 190, 90))
    d.rectangle([12, 40, 50, 42], fill=(200, 210, 230))
    d.ellipse([44, 20, 52, 28], fill=(210, 60, 50))


def receipt(d):
    d.polygon([(18, 6), (46, 6), (46, 58), (42, 54), (38, 58), (34, 54), (30, 58), (26, 54), (22, 58), (18, 54)], fill=(248, 248, 240), outline=(170, 170, 160))
    for y in (14, 20, 26, 32):
        d.line([(22, y), (42 if y % 12 else 36, y)], fill=(120, 120, 120), width=2)
    d.line([(22, 42), (42, 42)], fill=(30, 30, 30), width=3)


def magnet(colour):
    def draw(d):
        d.rounded_rectangle([10, 10, 54, 54], radius=6, fill=(245, 240, 225), outline=(90, 90, 90), width=2)
        d.rectangle([15, 15, 49, 49], fill=colour)
        d.polygon([(32, 18), (24, 46), (40, 46)], fill=(250, 250, 250))
    return draw


def sticker(colour):
    def draw(d):
        d.ellipse([8, 8, 56, 56], fill=(255, 255, 255), outline=(200, 200, 200), width=2)
        d.ellipse([14, 14, 50, 50], fill=colour)
        d.ellipse([22, 26, 27, 31], fill=(30, 30, 30)); d.ellipse([37, 26, 42, 31], fill=(30, 30, 30))
        d.arc([24, 30, 40, 42], 20, 160, fill=(30, 30, 30), width=2)
    return draw


def loot_table():
    pieces = [m[0] for m in MAGNETS + STICKERS]
    out = ['[gd_resource type="Resource" script_class="LootTable" load_steps=%d format=3]' % (len(pieces) + 3), "",
           '[ext_resource type="Script" path="res://game/systems/loot/loot_table.gd" id="1_lt"]',
           '[ext_resource type="Script" path="res://game/systems/loot/loot_entry.gd" id="2_le"]', ""]
    for i, p in enumerate(pieces):
        out += ['[sub_resource type="Resource" id="e%d"]' % (i + 1), 'script = ExtResource("2_le")', 'item_id = &"%s"' % p,
                "weight = 1.0", "chance = 1.0", "min_count = 1", "max_count = 1", ""]
    out += ["[resource]", 'script = ExtResource("1_lt")', 'guaranteed = Array[ExtResource("2_le")]([])',
            'entries = Array[ExtResource("2_le")]([%s])' % ", ".join('SubResource("e%d")' % (i + 1) for i in range(len(pieces))),
            "rolls_min = 1", "rolls_max = 1", "empty_chance = 0.0", ""]
    with open(os.path.join(TABLES, "collectibles.tres"), "w") as f:
        f.write("\n".join(out))


if __name__ == "__main__":
    item("cash", "NT$100 Notes", "Red hundred-dollar notes. Survivor traders still take them at face value.", 100, ["trade", "cash"], 0.001, 0, 50)
    item("bank_card", "Bank Card", "Somebody's debit card with the PIN on a sticky note. A powered ATM still pays out.", 0, ["bank_card"], 0.01, 1)
    item("receipt", "Store Receipt", "A till receipt with a loyalty barcode. Scan it at a store kiosk for points.", 0, ["receipt"], 0.001, 0, 20)
    for id, name, desc, colour in MAGNETS:
        item(id, name, desc, 0, ["collectible", "magnets"], 0.02, 1)
        icon(id, magnet(colour))
    for id, name, desc, colour in STICKERS:
        item(id, name, desc, 0, ["collectible", "stickers"], 0.005, 1)
        icon(id, sticker(colour))
    icon("cash", cash)
    icon("bank_card", bank_card)
    icon("receipt", receipt)
    loot_table()
    print("ok")
