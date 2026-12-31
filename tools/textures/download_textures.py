#!/usr/bin/env python3
"""Downloads the ambientCG textures chosen for WP-132 (visual polish: Taiwanese materials) and packs them
into a few zip files small enough to upload into the chat.

All assets are CC0 (public domain): https://ambientcg.com/ . Run it on a computer with internet access:

    python3 download_textures.py            (Windows: py download_textures.py)

It writes eft_textures/ (the maps, per asset) and eft_textures_part1.zip, part2, ... next to itself.
Only the maps the game uses are kept (colour, OpenGL normal, roughness, ambient occlusion, opacity).
"""
import os
import sys
import time
import urllib.request
import zipfile
import io

ASSETS = [
	"Plaster001", "Plaster007", "PaintedPlaster016",            # stucco and painted walls
	"Concrete034", "Concrete035",                               # concrete
	"Concrete049",                                              # exposed aggregate (washed terrazzo look)
	"Terrazzo001",                                              # polished terrazzo floors
	"Road013A", "Road012A", "Asphalt025C",                      # streets; wet asphalt for rain
	"PavingStones136", "PavingStones152",                       # pavements
	"CorrugatedSteel007A", "CorrugatedSteel005", "CorrugatedSteel002",   # rooftop sheds, awnings
	"Metal009",                                                 # brushed steel: water tanks
	"Tiles019", "Tiles139",                                     # small mosaic; arcade floor
	"Leaking019C", "Leaking012C", "Leaking017B",                # water-streak decals
]
RESOLUTION = "1K-JPG"
KEEP = ("_Color.", "_NormalGL.", "_Roughness.", "_AmbientOcclusion.", "_Opacity.")
BASE = os.environ.get("EFT_TEX_BASE", "https://ambientcg.com/get?file=")
PART_LIMIT = 25 * 1024 * 1024   # bytes per upload zip


def fetch(url: str) -> bytes:
	req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (Escape from Taiwan texture download)"})
	with urllib.request.urlopen(req, timeout=180) as r:
		return r.read()


def main() -> int:
	here = os.path.dirname(os.path.abspath(__file__))
	out = os.path.join(here, "eft_textures")
	os.makedirs(out, exist_ok=True)
	failed = []
	for i, asset in enumerate(ASSETS, 1):
		dest = os.path.join(out, asset)
		if os.path.isdir(dest) and os.listdir(dest):
			print(f"[{i}/{len(ASSETS)}] {asset}: already downloaded")
			continue
		url = f"{BASE}{asset}_{RESOLUTION}.zip"
		print(f"[{i}/{len(ASSETS)}] {asset} ...", end=" ", flush=True)
		try:
			data = fetch(url)
			with zipfile.ZipFile(io.BytesIO(data)) as z:
				os.makedirs(dest, exist_ok=True)
				kept = 0
				for name in z.namelist():
					if any(k in name for k in KEEP):
						with open(os.path.join(dest, os.path.basename(name)), "wb") as f:
							f.write(z.read(name))
						kept += 1
			print(f"ok ({kept} maps, {len(data) // 1024} KB downloaded)")
		except Exception as e:   # keep going; report at the end
			print(f"FAILED ({e})")
			failed.append(asset)
		time.sleep(0.5)   # be gentle with a free site

	# Pack everything into zips of at most PART_LIMIT bytes.
	files = []
	for root, _dirs, names in os.walk(out):
		for n in sorted(names):
			p = os.path.join(root, n)
			files.append((p, os.path.relpath(p, here)))
	part, size, z = 0, 0, None
	parts = []
	for path, arc in files:
		fsize = os.path.getsize(path)
		if z is None or size + fsize > PART_LIMIT:
			if z:
				z.close()
			part += 1
			name = os.path.join(here, f"eft_textures_part{part}.zip")
			z = zipfile.ZipFile(name, "w", zipfile.ZIP_STORED)
			parts.append(name)
			size = 0
		z.write(path, arc)
		size += fsize
	if z:
		z.close()
	print()
	for p in parts:
		print(f"Upload this: {os.path.basename(p)} ({os.path.getsize(p) // 1024} KB)")
	if failed:
		print("These could not be downloaded (try again later, or download them by hand from ambientcg.com):")
		print("  " + ", ".join(failed))
	return 1 if failed else 0


if __name__ == "__main__":
	sys.exit(main())
