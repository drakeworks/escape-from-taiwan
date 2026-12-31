#!/usr/bin/env python3
"""Draws the 64x64 icons of the WP-033 convenience-store items (original, project-owned).
Usage: python3 tools/items/make_store_item_icons.py   (from the project root)"""
import os
from PIL import Image, ImageDraw

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "game/items/icons")


def icon(name, draw):
    im = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    draw(ImageDraw.Draw(im))
    im.save(os.path.join(OUT, name + ".png"))


def winch_handle(d):   # WP-076: the flood gates' crank handle
    d.line([(14, 50), (40, 24)], fill=(120, 124, 130), width=6)
    d.line([(40, 24), (52, 36)], fill=(120, 124, 130), width=6)
    d.rounded_rectangle([46, 32, 58, 52], radius=3, fill=(200, 40, 35))
    d.rectangle([8, 46, 20, 58], fill=(70, 72, 78)); d.rectangle([11, 49, 17, 55], fill=(30, 30, 34))


def crowbar(d):   # WP-010
    d.line([(14, 54), (46, 12)], fill=(190, 40, 35), width=6)
    d.line([(46, 12), (54, 16)], fill=(190, 40, 35), width=6)
    d.line([(14, 54), (8, 50)], fill=(190, 40, 35), width=5)


def wood_planks(d):   # WP-010
    for i, y in enumerate((16, 28, 40)):
        d.rectangle([8, y, 56, y + 9], fill=(150, 108, 66) if i % 2 == 0 else (170, 125, 80), outline=(100, 70, 40))
        d.ellipse([12, y + 3, 15, y + 6], fill=(80, 80, 85)); d.ellipse([49, y + 3, 52, y + 6], fill=(80, 80, 85))


def firecracker_string(d):   # WP-111
    d.line([(32, 4), (32, 60)], fill=(120, 80, 40), width=2)
    for i, y in enumerate(range(8, 58, 7)):
        x = 26 if i % 2 == 0 else 34
        d.rounded_rectangle([x, y, x + 6, y + 6], radius=1, fill=(205, 30, 30)); d.rectangle([x + 2, y, x + 4, y + 1], fill=(230, 200, 60))


def kaoliang(d):   # WP-111: liquor bottle
    d.rounded_rectangle([22, 20, 42, 58], radius=4, fill=(235, 235, 225)); d.rectangle([28, 8, 36, 20], fill=(235, 235, 225))
    d.rectangle([22, 32, 42, 46], fill=(200, 40, 40)); d.rectangle([27, 5, 37, 9], fill=(200, 40, 40))


def kaoliang_cocktail(d):   # WP-111: bottle with a burning rag
    kaoliang(d)
    d.polygon([(28, 8), (36, 8), (40, 0), (34, 4), (30, 0)], fill=(250, 150, 30)); d.line([(32, 8), (30, 14)], fill=(200, 190, 170), width=3)


def glass_bottle(d):   # WP-111
    d.rounded_rectangle([24, 22, 40, 58], radius=4, fill=(90, 150, 100)); d.rectangle([29, 8, 35, 22], fill=(90, 150, 100))


def brick(d):   # WP-111
    d.polygon([(8, 30), (44, 22), (56, 30), (20, 40)], fill=(185, 85, 60)); d.polygon([(8, 30), (20, 40), (20, 52), (8, 42)], fill=(150, 65, 45)); d.polygon([(20, 40), (56, 30), (56, 42), (20, 52)], fill=(165, 75, 50))


def mahjong_tiles(d):   # WP-111
    for i, (x, y) in enumerate(((10, 24), (26, 20), (40, 26))):
        d.rounded_rectangle([x, y, x + 14, y + 20], radius=2, fill=(240, 240, 230), outline=(60, 130, 80), width=2)
        d.ellipse([x + 4, y + 6, x + 10, y + 12], fill=(200, 40, 40) if i == 1 else (40, 90, 160))


def district_map(d):   # WP-116: folded printout with lanes
    d.polygon([(8, 12), (30, 8), (56, 12), (56, 54), (30, 50), (8, 54)], fill=(240, 238, 228), outline=(150, 150, 140))
    d.line([(30, 8), (30, 50)], fill=(190, 190, 180), width=1)
    d.line([(14, 22), (50, 26)], fill=(90, 90, 90), width=3); d.line([(34, 14), (34, 48)], fill=(90, 90, 90), width=3)
    d.ellipse([38, 32, 44, 38], fill=(210, 40, 40))


def transport_pass(d):   # WP-116: ticket with a QR code
    d.rounded_rectangle([6, 16, 58, 48], radius=4, fill=(245, 245, 240), outline=(60, 110, 170), width=2)
    for i in range(5):
        for j in range(5):
            if (i * 3 + j * 7) % 4 != 0:
                d.rectangle([12 + i * 4, 22 + j * 4, 15 + i * 4, 25 + j * 4], fill=(20, 20, 20))
    d.rectangle([36, 24, 52, 28], fill=(60, 110, 170)); d.rectangle([36, 34, 48, 37], fill=(120, 120, 120))


def staff_badge(d):   # WP-074: Jun's hospital staff badge on a lanyard
    d.line([(20, 4), (32, 20)], fill=(40, 90, 160), width=3); d.line([(44, 4), (32, 20)], fill=(40, 90, 160), width=3)
    d.rounded_rectangle([16, 20, 48, 60], radius=3, fill=(245, 245, 240), outline=(120, 120, 120), width=2)
    d.rectangle([16, 20, 48, 28], fill=(40, 120, 110))
    d.rectangle([22, 32, 34, 46], fill=(170, 150, 130)); d.ellipse([25, 33, 31, 39], fill=(90, 70, 60))
    d.line([(37, 35), (45, 35)], fill=(60, 60, 60), width=2); d.line([(37, 41), (44, 41)], fill=(120, 120, 120), width=2)
    d.rectangle([22, 50, 42, 54], fill=(40, 120, 110))


def fuel_can(d):   # WP-115: red jerry can
    d.rounded_rectangle([12, 14, 52, 58], radius=4, fill=(200, 35, 30))
    d.rectangle([20, 8, 34, 14], fill=(60, 60, 60)); d.rectangle([40, 6, 46, 14], fill=(60, 60, 60))
    d.line([(16, 20), (48, 52)], fill=(150, 25, 20), width=3); d.line([(48, 20), (16, 52)], fill=(150, 25, 20), width=3)


def hot_bento(d):   # WP-115: bento with steam
    d.rectangle([10, 28, 54, 54], fill=(40, 40, 40)); d.rectangle([13, 31, 33, 51], fill=(245, 245, 240)); d.rectangle([35, 31, 51, 51], fill=(150, 90, 50))
    for x in (20, 32, 44):
        d.arc([x - 5, 6, x + 5, 24], 90, 270, fill=(220, 220, 220), width=2)


def hot_noodles(d):   # WP-115: cup with steam
    d.polygon([(16, 26), (48, 26), (44, 58), (20, 58)], fill=(235, 215, 120)); d.rectangle([16, 22, 48, 28], fill=(200, 40, 30))
    for x in (24, 36):
        d.arc([x - 5, 4, x + 5, 20], 90, 270, fill=(220, 220, 220), width=2)


def spoiled_food(d):   # WP-115: grey-green box with flies
    d.rectangle([12, 26, 52, 54], fill=(110, 125, 80)); d.ellipse([20, 32, 30, 42], fill=(80, 95, 55)); d.ellipse([36, 38, 46, 48], fill=(80, 95, 55))
    for x, y in ((18, 14), (34, 10), (46, 18)):
        d.ellipse([x, y, x + 4, y + 3], fill=(20, 20, 20))


def canned_coffee(d):   # WP-030
    d.rounded_rectangle([20, 12, 44, 58], radius=4, fill=(120, 75, 45))
    d.rectangle([20, 12, 44, 17], fill=(190, 190, 195))
    d.rectangle([20, 28, 44, 42], fill=(235, 215, 180))
    d.ellipse([27, 30, 37, 40], fill=(120, 75, 45))


def green_tea(d):
    d.rounded_rectangle([22, 14, 42, 58], radius=6, fill=(70, 150, 90)); d.rectangle([27, 6, 37, 15], fill=(240, 240, 240))
    d.rectangle([22, 28, 42, 44], fill=(235, 240, 220)); d.ellipse([28, 31, 36, 41], fill=(70, 150, 90))


def bento(d):
    d.rounded_rectangle([6, 18, 58, 52], radius=5, fill=(30, 30, 30)); d.rectangle([10, 22, 54, 48], fill=(245, 245, 240))
    d.rectangle([10, 22, 30, 48], fill=(250, 250, 250)); d.ellipse([33, 25, 52, 37], fill=(170, 90, 40)); d.rectangle([34, 39, 52, 46], fill=(90, 160, 60))


def onigiri(d):
    d.polygon([(32, 8), (58, 54), (6, 54)], fill=(250, 250, 248)); d.rectangle([20, 38, 44, 56], fill=(25, 45, 30))
    d.rectangle([20, 38, 44, 41], fill=(220, 60, 50))


def tea_egg(d):
    d.ellipse([16, 10, 48, 56], fill=(120, 75, 40))
    for y in (20, 30, 40):
        d.arc([18, y - 6, 46, y + 8], 20, 160, fill=(70, 40, 20), width=2)


def pudding(d):
    d.polygon([(14, 54), (50, 54), (44, 20), (20, 20)], fill=(245, 205, 110)); d.polygon([(20, 20), (44, 20), (40, 12), (24, 12)], fill=(120, 60, 25))
    d.rectangle([10, 52, 54, 58], fill=(230, 230, 235))


def plasters(d):
    d.rounded_rectangle([8, 22, 56, 42], radius=10, fill=(230, 185, 150)); d.rectangle([24, 24, 40, 40], fill=(250, 240, 235))
    for x in (12, 16, 46, 50):
        d.ellipse([x, 30, x + 2, 32], fill=(190, 140, 110))


def batteries(d):
    for i, x in enumerate((14, 34)):
        d.rounded_rectangle([x, 14, x + 16, 56], radius=3, fill=(30, 30, 30)); d.rectangle([x, 14, x + 16, 26], fill=(230, 160, 30))
        d.rectangle([x + 5, 9, x + 11, 14], fill=(180, 180, 180))


def butane(d):
    d.rounded_rectangle([18, 12, 46, 58], radius=8, fill=(225, 230, 235)); d.rectangle([18, 26, 46, 44], fill=(210, 50, 40))
    d.rectangle([28, 4, 36, 13], fill=(60, 60, 60))


for n, f in [("green_tea", green_tea), ("bento", bento), ("onigiri", onigiri), ("tea_egg", tea_egg), ("pudding", pudding),
             ("plasters", plasters), ("batteries", batteries), ("butane_canister", butane)]:
    icon(n, f)
print("ok")
icon("canned_coffee", canned_coffee)
icon("crowbar", crowbar)
icon("wood_planks", wood_planks)
icon("fuel_can", fuel_can)
icon("hot_bento", hot_bento)
icon("hot_noodles", hot_noodles)
icon("spoiled_food", spoiled_food)
icon("district_map", district_map)
icon("transport_pass", transport_pass)
icon("staff_badge", staff_badge)
icon("winch_handle", winch_handle)
for n, f in [("firecracker_string", firecracker_string), ("kaoliang", kaoliang), ("kaoliang_cocktail", kaoliang_cocktail), ("glass_bottle", glass_bottle), ("brick", brick), ("mahjong_tiles", mahjong_tiles)]:
    icon(n, f)
