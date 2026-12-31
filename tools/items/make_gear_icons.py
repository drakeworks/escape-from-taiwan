#!/usr/bin/env python3
"""Draws the 64x64 icons of gear (WP-016 stab vest; WP-018 bat, cleaver, steering-wheel lock; original, project-owned).
Usage: python3 tools/items/make_gear_icons.py   (from the project root)"""
import os
from PIL import Image, ImageDraw

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "game/items/icons")


def icon(name, draw):
    im = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    draw(ImageDraw.Draw(im))
    im.save(os.path.join(OUT, name + ".png"))


def stab_vest(d):
    d.polygon([(16, 8), (26, 8), (32, 16), (38, 8), (48, 8), (52, 20), (50, 58), (14, 58), (12, 20)], fill=(40, 48, 60))
    d.rectangle([18, 30, 46, 40], fill=(210, 210, 215))
    d.line([(22, 35), (42, 35)], fill=(40, 48, 60), width=3)
    for y in (46, 52):
        d.line([(16, y), (48, y)], fill=(60, 70, 85), width=2)


def baseball_bat(d):
    d.line([(14, 52), (24, 42)], fill=(30, 30, 34), width=6)
    d.line([(22, 44), (50, 14)], fill=(185, 190, 200), width=9)
    d.ellipse([10, 50, 18, 58], fill=(30, 30, 34))


def chef_cleaver(d):
    d.rectangle([10, 40, 30, 47], fill=(110, 70, 40))
    d.polygon([(28, 34), (56, 34), (56, 54), (28, 48)], fill=(200, 205, 210))
    d.line([(28, 34), (56, 34)], fill=(120, 125, 130), width=2)


def steering_wheel_lock(d):
    d.line([(8, 32), (56, 32)], fill=(230, 190, 30), width=7)
    for x in (20, 44):
        d.rectangle([x - 3, 18, x + 3, 32], fill=(190, 30, 30))
    d.rectangle([4, 28, 14, 36], fill=(40, 40, 40))



def nail_gun(d):
    d.rectangle([14, 18, 50, 32], fill=(230, 185, 30))
    d.rectangle([18, 30, 28, 54], fill=(30, 30, 34))
    d.rectangle([44, 30, 52, 40], fill=(90, 90, 95))
    d.line([(50, 25), (58, 25)], fill=(140, 140, 145), width=4)


def slingshot(d):
    d.line([(32, 58), (32, 34)], fill=(130, 85, 40), width=6)
    d.line([(32, 36), (18, 12)], fill=(130, 85, 40), width=5)
    d.line([(32, 36), (46, 12)], fill=(130, 85, 40), width=5)
    d.line([(18, 14), (32, 26), (46, 14)], fill=(170, 40, 30), width=2)


def police_pistol(d):
    d.rectangle([10, 20, 54, 30], fill=(35, 35, 40))
    d.polygon([(30, 30), (42, 30), (38, 54), (26, 54)], fill=(25, 25, 28))
    d.rectangle([30, 30, 36, 36], outline=(60, 60, 66), width=2)


def nails(d):
    for i in range(6):
        x = 14 + i * 7
        d.line([(x, 14), (x + 4, 50)], fill=(170, 170, 178), width=3)
        d.rectangle([x - 2, 11, x + 3, 15], fill=(120, 120, 126))
    d.rectangle([10, 30, 54, 36], fill=(200, 120, 40))


def steel_balls(d):
    for (x, y) in [(18, 36), (32, 30), (46, 38), (26, 48), (40, 50)]:
        d.ellipse([x - 7, y - 7, x + 7, y + 7], fill=(165, 168, 175))
        d.ellipse([x - 4, y - 5, x - 1, y - 2], fill=(235, 235, 240))

icon("stab_vest", stab_vest)
icon("baseball_bat", baseball_bat)
icon("chef_cleaver", chef_cleaver)
icon("steering_wheel_lock", steering_wheel_lock)
print("ok")

for _n, _f in [("nail_gun", nail_gun), ("slingshot", slingshot), ("police_pistol", police_pistol), ("nails", nails), ("steel_balls", steel_balls)]:
    icon(_n, _f)


# WP-110 melee arsenal.
def wok(d):
    d.line([(6, 52), (26, 36)], fill=(110, 70, 40), width=6)
    d.ellipse([24, 14, 60, 44], fill=(55, 55, 60))
    d.ellipse([30, 19, 54, 39], fill=(85, 85, 92))


def bamboo_spear(d):
    d.line([(6, 58), (50, 14)], fill=(160, 170, 80), width=6)
    d.polygon([(48, 12), (60, 4), (54, 18)], fill=(200, 190, 120))
    for t in (0.3, 0.6):
        x, y = 6 + 44 * t, 58 - 44 * t
        d.line([(x - 4, y - 4), (x + 4, y + 4)], fill=(110, 120, 50), width=3)


def mrt_hammer(d):
    d.rectangle([12, 28, 44, 38], fill=(200, 30, 25))
    d.rectangle([42, 20, 54, 46], fill=(190, 192, 198))
    d.polygon([(42, 20), (48, 10), (54, 20)], fill=(150, 150, 155))


def fire_extinguisher(d):
    d.rounded_rectangle([20, 16, 40, 60], radius=8, fill=(200, 25, 20))
    d.rectangle([26, 8, 34, 16], fill=(40, 40, 40))
    d.line([(34, 10), (50, 10), (54, 22)], fill=(30, 30, 30), width=3)
    d.rectangle([22, 30, 38, 40], fill=(235, 235, 235))


def golf_umbrella(d):
    d.pieslice([6, 6, 58, 50], 180, 360, fill=(30, 80, 150))
    for x in (19, 32, 45):
        d.line([(x, 8), (32, 28)], fill=(20, 55, 110), width=1)
    d.line([(32, 28), (32, 54)], fill=(50, 50, 55), width=3)
    d.arc([24, 48, 34, 60], 0, 180, fill=(70, 45, 25), width=3)


for _n, _f in [("wok", wok), ("bamboo_spear", bamboo_spear), ("mrt_hammer", mrt_hammer), ("fire_extinguisher", fire_extinguisher), ("golf_umbrella", golf_umbrella)]:
    icon(_n, _f)


# WP-122 improvised ranged and ammo.
def speargun(d):
    d.line([(6, 34), (58, 34)], fill=(60, 80, 70), width=5)
    d.line([(10, 30), (62, 30)], fill=(190, 195, 200), width=2)
    d.rectangle([14, 36, 22, 52], fill=(40, 40, 42))


def flare_gun(d):
    d.rectangle([14, 22, 50, 34], fill=(235, 110, 20))
    d.polygon([(16, 34), (28, 34), (24, 54), (12, 54)], fill=(225, 100, 15))
    d.ellipse([46, 21, 54, 35], fill=(60, 30, 10))


def pvc_cannon(d):
    d.line([(4, 30), (60, 30)], fill=(235, 235, 230), width=6)
    d.rectangle([6, 32, 30, 46], fill=(220, 220, 214))
    d.ellipse([16, 44, 22, 50], fill=(40, 90, 200))


def speargun_spear(d):
    d.line([(6, 58), (54, 10)], fill=(190, 195, 200), width=3)
    d.polygon([(52, 8), (60, 4), (56, 14)], fill=(150, 155, 160))


def flare_cartridge(d):
    for x in (16, 34):
        d.rectangle([x, 14, x + 14, 52], fill=(220, 40, 30))
        d.rectangle([x, 46, x + 14, 52], fill=(190, 160, 70))


def rebar(d):
    for y in (22, 32, 42):
        d.line([(6, y + 8), (58, y - 8)], fill=(120, 70, 45), width=4)


for _n, _f in [("speargun", speargun), ("flare_gun", flare_gun), ("pvc_cannon", pvc_cannon),
               ("speargun_spear", speargun_spear), ("flare_cartridge", flare_cartridge), ("rebar", rebar)]:
    icon(_n, _f)


# WP-123 rare firearms.
def police_shotgun(d):
    d.line([(4, 30), (50, 30)], fill=(35, 35, 38), width=5)
    d.rectangle([20, 32, 34, 38], fill=(110, 75, 45))
    d.polygon([(46, 28), (62, 34), (62, 44), (44, 36)], fill=(30, 30, 32))


def gang_pistol(d):
    d.rectangle([12, 22, 50, 32], fill=(165, 165, 160))
    d.polygon([(14, 32), (26, 32), (22, 54), (10, 54)], fill=(50, 55, 80))
    d.line([(12, 42), (24, 42)], fill=(90, 90, 90), width=2)


def ammo_12gauge(d):
    for x in (12, 26, 40):
        d.rectangle([x, 14, x + 11, 46], fill=(180, 30, 30))
        d.rectangle([x, 46, x + 11, 54], fill=(200, 170, 70))


for _n, _f in [("police_shotgun", police_shotgun), ("gang_pistol", gang_pistol), ("ammo_12gauge", ammo_12gauge)]:
    icon(_n, _f)


# WP-049 Taipei 101 keycards.
def keycard(col):
    def draw(d):
        d.rounded_rectangle([8, 16, 56, 48], radius=4, fill=col)
        d.rectangle([12, 22, 26, 34], fill=(220, 190, 80))
        d.line([(30, 40), (52, 40)], fill=(240, 240, 240), width=2)
        d.line([(30, 24), (50, 24)], fill=(240, 240, 240), width=3)
    return draw


for _n, _c in [("keycard_skylobby", (40, 110, 170)), ("keycard_observatory", (150, 40, 40))]:
    icon(_n, keycard(_c))
