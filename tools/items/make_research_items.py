#!/usr/bin/env python3
"""WP-109: the serum sample and the nine research notes (formulas), with 64x64 icons (original, project-owned).
Usage: python3 tools/items/make_research_items.py   (from the project root)"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from PIL import ImageDraw
import make_money_items as mm

# power id, power name, colour (as its syringe), a line from the note
FORMULAS = [
    ("beehive_blast", "Beehive Blast", (230, 170, 40), "the hive response can be primed: rocket yield up by a third"),
    ("divine_slipper", "Divine Slipper", (60, 110, 210), "kinetic transfer improves with a second stabiliser"),
    ("tapioca_vortex", "Tapioca Vortex", (120, 70, 40), "pearl density raised; the collapse bites harder"),
    ("uncle_rage", "Uncle Rage", (210, 30, 35), "adrenal cascade extended: heavier blows in the spin"),
    ("lure_scream", "Lure Scream", (120, 200, 60), "pheromone half-life extended: the haze lasts longer"),
    ("hive_sense", "Hive Sense", (150, 20, 40), "receptor gain raised: the sense reaches further"),
    ("brute_shove", "Brute Shove", (220, 190, 90), "myofibre burst lengthened: the shove reaches further"),
    ("regenerate", "Regenerate", (170, 230, 150), "mitotic rate raised: more mended for the same fee"),
    ("puppet", "Puppet", (150, 80, 220), "the hold on the host lasts longer"),
]


def note(colour):
    def draw(d: ImageDraw.ImageDraw):
        d.polygon([(12, 6), (46, 6), (54, 14), (54, 58), (12, 58)], fill=(244, 240, 226), outline=(150, 145, 130))
        d.polygon([(46, 6), (46, 14), (54, 14)], fill=(210, 205, 190))
        d.rectangle([12, 6, 18, 58], fill=colour)
        for y in range(20, 52, 6):
            d.line([(22, y), (48 if y % 12 else 42, y)], fill=(110, 110, 120), width=1)
        d.ellipse([34, 40, 48, 54], outline=colour, width=2)
    return draw


def sample(d: ImageDraw.ImageDraw):
    d.rounded_rectangle([24, 6, 40, 14], radius=2, fill=(60, 60, 70))
    d.rounded_rectangle([25, 12, 39, 56], radius=6, fill=(225, 235, 240), outline=(140, 150, 160))
    d.rounded_rectangle([27, 30, 37, 54], radius=4, fill=(90, 200, 190))
    d.line([(29, 20), (35, 20)], fill=(140, 150, 160), width=1)
    d.line([(29, 25), (35, 25)], fill=(140, 150, 160), width=1)


if __name__ == "__main__":
    mm.item("serum_sample", "Serum Sample", "A sealed vial of PB-7 base serum from a Penglai lab line. Refined at the Nangang lab's serum bench, it upgrades a power.", 0, ["sample", "research"], 0.02, 1, 10)
    mm.icon("serum_sample", sample)
    for pid, pname, colour, line in FORMULAS:
        mm.item("formula_" + pid, "Research Note: " + pname, "Lab notes on the %s line: %s. File it at a serum bench to upgrade %s." % (pname, line, pname), 0, ["formula", "research"], 0.01, 1)
        mm.icon("formula_" + pid, note(colour))
    print("ok")
