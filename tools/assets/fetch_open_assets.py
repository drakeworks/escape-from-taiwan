#!/usr/bin/env python3
"""Fetch open-licence (CC0) assets for Escape from Taiwan (WP-179, D-233).

The development workspace cannot reach these sites, so the owner runs this on their own computer and uploads
the zip it makes. Python 3.8+ only (no extra packages):

    python3 fetch_open_assets.py            # downloads into ./eft_open_assets, then makes eft_open_assets.zip
    python3 fetch_open_assets.py --list     # only print what it would fetch
    python3 fetch_open_assets.py --missing  # the second and last round: what the first upload lacked and what a sweep
                                            # of the whole game asked for, into ./eft_open_assets_2, then makes
                                            # eft_open_assets_2_part1.zip (and part2, part3 if it is large)

What it fetches (every item is CC0; the licence is recorded per file in MANIFEST.json):
  1. Quaternius Universal Animation Library 1 and 2 (standard, free versions) from OpenGameArt: adult humanoid
     animations, including zombie locomotion (UAL 2).
  2. ambientCG materials (CC0) for street wear and grime: asphalt, concrete, plaster, rust, dirt, leaks, at 1K.
  3. Poly Haven textures (CC0) for the same, at 1k, and two HDRI skies.
  4. Poly Haven models (CC0, glTF at 1k) of street props: bins, barrels, crates, pallets, cones, benches, boxes,
     plastic chairs, lamps (studio review 2: the route dressing's boxes and points of interest along long roads),
     and hand tools (hammers, axes, wrenches, crowbars, shovels) for the melee weapons and tools.
  5. Added at checkpoint 0243, from the visual audit (KI-068, KI-070, KI-072):
     - Quaternius Ultimate Gun Pack (CC0, 40+ firearms) for the primitive stand-in guns;
     - Kenney Car Kit (CC0, 40+ cars, vans and trucks, with wheels) for New Taipei's wheel-less box cars;
     - Kenney Survival Kit and Quaternius LowPoly Survival Pack (CC0: tools, first aid, camping) for the stand-in tools;
     - ambientCG facades, bricks, sand and corrugated metal for the one-colour buildings and Tamsui's flat beach.
     The rifle poses (KI-072): the free libraries hold pistol clips only; the two-handed hold is made in code.
     Inventory icons need no download: they will be rendered in the engine from these models.
Some packs have no stable direct link (itch.io and kenney.nl make the link when you click). The script prints
those as MANUAL steps: download them in a browser and put the zip files in ./eft_open_assets/manual/ before the
final zip is made (run the script again after adding them; it skips what it already has).
"""
import hashlib
import json
import os
import re
import shutil
import sys
import time
import zipfile
import urllib.error
import urllib.parse
import urllib.request

OUT = os.path.abspath("eft_open_assets")
UA = {"User-Agent": "EscapeFromTaiwan-asset-fetch/1.1 (one-off download for a game project)"}

# 1. Direct downloads (OpenGameArt hosts Quaternius' standard packs under CC0).
DIRECT = [
    ("quaternius/universal_animation_library_standard.zip",
     "https://opengameart.org/sites/default/files/universal_animation_librarystandard.zip",
     "https://opengameart.org/content/universal-animation-library"),
    ("quaternius/universal_animation_library_2_standard.zip",
     "https://opengameart.org/sites/default/files/universal_animation_library_2standard.zip",
     "https://opengameart.org/content/universal-animation-library-2"),
    # Checkpoint 0243 (KI-070): firearms, cars and tools to replace the primitive stand-ins.
    ("quaternius/ultimate_gun_pack.zip",
     "https://opengameart.org/sites/default/files/ultimate_gun_pack_by_quaternius.zip",
     "https://opengameart.org/content/low-poly-guns-pack  (or https://quaternius.itch.io/50-lowpoly-guns)"),
    ("quaternius/lowpoly_survival_pack.zip",
     "https://opengameart.org/sites/default/files/survival_pack_-_sept_2020.zip",
     "https://opengameart.org/art-search?keys=quaternius+lowpoly+survival+pack"),
    ("kenney/car_kit.zip",
     "https://opengameart.org/sites/default/files/kenney_car-kit_3.0.zip",
     "https://kenney.nl/assets/car-kit  (Download)"),
    ("kenney/survival_kit.zip",
     "https://opengameart.org/sites/default/files/kenney_survival-kit.zip",
     "https://kenney.nl/assets/survival-kit  (Download)"),
]

# 2. ambientCG searches: (search words, how many).
AMBIENTCG = [("asphalt", 3), ("concrete", 3), ("plaster", 2), ("rust", 2), ("dirt", 2), ("leaking", 2),
             ("road", 2), ("tiles", 2), ("graffiti", 2),
             # Studio review 2: stains and paint for grime decals, cardboard and tarps for the dressing.
             ("stain", 2), ("paint peeling", 2), ("cardboard", 1), ("fabric", 1),
             # Checkpoint 0243 (KI-068): building faces, Tamsui's beach, roofs and shutters.
             ("facade", 4), ("bricks", 2), ("sand", 2), ("corrugated steel", 2), ("metal plates", 1)]

# 3. Poly Haven: texture categories (top by downloads) and HDRIs by id.
POLYHAVEN_TEXTURE_CATEGORIES = [("asphalt", 2), ("concrete", 2), ("plaster-concrete", 2), ("dirty", 2),
                                ("brick", 2), ("sand", 1)]   # checkpoint 0243 (KI-068)
POLYHAVEN_TEXTURE_MAPS = ["Diffuse", "nor_gl", "Rough", "AO", "arm"]
POLYHAVEN_HDRI_CATEGORIES = [("overcast", 1), ("night", 1)]

# 4. Poly Haven models: props whose id, name or tags hold one of these words (studio review 2).
POLYHAVEN_MODEL_WORDS = ["bin", "trash", "barrel", "crate", "pallet", "cone", "bench", "cardboard", "box",
                         "chair", "lamp", "bucket", "jerrycan", "fire_hydrant", "sign", "bicycle", "cart",
                         # Checkpoint 0243 (KI-070): hand tools for the melee weapons and the tool items.
                         "hammer", "axe", "wrench", "crowbar", "shovel", "machete", "knife", "saw", "tool"]
POLYHAVEN_MODEL_MAX = 36

# The second and last round. The first upload (2026-12-24) held every automatic download but none of the manual ones;
# then the whole game was gone through for what is still boxes or generated sound. (file, url, page, licence).
OGA = "https://opengameart.org/sites/default/files/"
PAGE = "https://opengameart.org/content/"
MISSING = [
    # Sounds: the interface, movement, impacts, doors, glass, guns, the infected, the weather, the city in trouble.
    ("sounds/kenney_rpg_audio.zip", OGA + "RPGsounds_Kenney.zip", PAGE + "50-rpg-sound-effects", "CC0-1.0 (Kenney)"),
    ("sounds/kenney_interface_sounds.zip", OGA + "kenney_interfaceSounds.zip", PAGE + "interface-sounds", "CC0-1.0 (Kenney)"),
    ("sounds/zombies_sound_pack.zip", OGA + "zombies.zip", PAGE + "zombies-sound-pack", "CC0-1.0 (artisticdude)"),
    ("sounds/zombie_noises_and_moans.zip", OGA + "zombienoises.zip", PAGE + "zombie-noises-and-moans", "CC0-1.0 (ianzazz)"),
    ("sounds/zombie_moans.ogg", OGA + "darsycho__zombie-moans.ogg", PAGE + "zombie-moans", "CC0-1.0 (Darsycho)"),
    ("sounds/rain_loops_ogg.zip", OGA + "Rain%20OGG.zip", PAGE + "rain-loopable", "CC0-1.0 (Ylmir)"),
    ("sounds/100_cc0_sfx.zip", OGA + "100-CC0-SFX.zip", PAGE + "100-cc0-sfx", "CC0-1.0 (rubberduck)"),
    ("sounds/100_cc0_sfx_2.zip", OGA + "sfx_100_v2.zip", PAGE + "100-cc0-sfx-2", "CC0-1.0 (rubberduck)"),
    ("sounds/100_metal_and_wood.zip", OGA + "100-CC0-wood-metal-SFX.zip", PAGE + "100-cc0-metal-and-wood-sfx", "CC0-1.0 (rubberduck)"),
    ("sounds/75_breaking_falling_hit.zip", OGA + "sfx_breaking_and_falling.zip", PAGE + "75-cc0-breaking-falling-hit-sfx", "CC0-1.0 (rubberduck)"),
    ("sounds/heavy_impacts.zip", OGA + "impacts.zip", PAGE + "impactsgunsfx", "CC0-1.0"),
    ("sounds/gunshots_pistol_rifle_shotgun.zip", OGA + "sounds.zip", PAGE + "gunshot-sounds",
     "to confirm on its page before use (Tabasco)"),
    ("sounds/gunshot_22_pistol.wav", OGA + "22%20Pistol.wav", PAGE + "gunshots", "CC0-1.0"),
    ("sounds/helicopter.mp3", OGA + "helicopter.mp3", PAGE + "helicopter-sounds", "CC0-1.0"),
    ("sounds/sirens_and_alarms.mp3", OGA + "siren.mp3", PAGE + "sirens-and-alarm-noise", "CC0-1.0 (aquinn)"),
    ("sounds/storm_and_siren_loop.ogg", OGA + "storm_3_siren.ogg", PAGE + "storm-siren", "CC0-1.0 (TinyWorlds)"),
    # Music: dread for the menu and for night.
    ("music/horror_loop.zip", OGA + "horror_music.zip", PAGE + "horror-loop", "CC0-1.0 (TinyWorlds)"),
    ("music/ambient_horror_track_01.zip", OGA + "ambient_horror_track_01.zip", PAGE + "ambient-horror-track-01", "CC0-1.0 (CleytonKauffman)"),
    # Things still made of boxes: buses, boats and ships, aircraft, the food items.
    ("models/public_transport.zip", OGA + "Public%20Transport.zip", "https://opengameart.org/node/83020", "CC0-1.0 (Quaternius)"),
    ("models/low_poly_vehicles.zip", OGA + "free_low_poly_vehicles_pack_by_rgsdev.zip", PAGE + "free-low-poly-vehicles-pack", "CC0-1.0 (rgsdev)"),
    ("models/kenney_watercraft_kit.zip", OGA + "kenney_watercraft_kit.zip", PAGE + "watercraft-kit", "CC0-1.0 (Kenney)"),
    ("models/kenney_food_kit.zip", OGA + "kenney_food-kit.zip", PAGE + "food-kit", "CC0-1.0 (Kenney)"),
    ("models/light_plane.blend", OGA + "lowpoly_plane.blend", "https://opengameart.org/node/115018", "CC0-1.0 (iPoly3D)"),
    ("models/passenger_jet.blend", OGA + "passengerjet_gear_down.blend", PAGE + "jet-airplane", "CC0-1.0 (weirdybeardyman)"),
    # Effects: muzzle flash, smoke, sparks; splatters for blood and grime; the hurt overlay.
    ("effects/kenney_particle_pack.zip", OGA + "kenney_particlePack.zip", PAGE + "particle-pack-80-sprites", "CC0-1.0 (Kenney)"),
    ("effects/grunge_and_splatters.zip", OGA + "grunge_brushes.zip", PAGE + "100-grunge-brushstrokes-and-splatters-set", "CC0-1.0 (Dino0040)"),
    ("effects/blood_overlay.png", OGA + "BloodOverlay.png", PAGE + "blood-overlay", "CC0-1.0 (1up Indie)"),
]
# ambientCG keeps leaks, stains and graffiti as decals, not materials: the first round's search missed them all.
MISSING_AMBIENTCG = [("leaking", 4), ("stain", 2), ("graffiti", 2), ("dirt", 2), ("manhole", 2), ("asphalt damage", 2),
                     ("scratches", 1), ("smear", 1)]
# Poly Haven by name: its Hidden Alley, Lighthouse and Shed collections hold what a Taiwanese lane is made of.
MISSING_MODELS = [
    "Exterior Aircon Unit", "Rollershutter Window 01", "Rollershutter Window 02", "Rollershutter Window 03",
    "Modular Urban Apartments Facade", "Modular Factory Facade", "Modular Fire Escape", "Modular Metal Gutter",
    "Modular Chainlink Fence", "Modular Street Seating", "Covered Car", "Concrete Road Barrier 02", "Fire Hydrant",
    "Security Camera 01", "Security Camera 02", "Security Light", "Utility Box 01", "Spray Paint Bottles 02",
    "Rusted Wheel Rim 01", "Rusted Wheel Rim 02", "Barrel Stove", "Street Rat", "Baseball Bat", "Crowbar 01",
    "Wooden Ladder", "Wooden Broom", "Worn Metal Rack", "Metal Jerrycan Green", "Propane Tank", "Fire Alarm",
    "Industrial Pastic Container", "Long Life Food", "Ammo Box", "Metal Stool 03", "Wooden Stool 01",
    "Binder Notebook", "Vintage Crutches 01", "Plastic Bottle Gallon", "Multi Cleaner 5 Litre", "Bench Vice 01"]
# And by whole word, for what those lack: (any of these words, how many).
MISSING_MODEL_WORDS = [
    (("hospital", "stretcher", "wheelchair"), 2), (("mattress", "bed"), 2), (("desk",), 2), (("shelf", "shelves"), 2),
    (("fridge", "refrigerator"), 1), (("television", "tv"), 1), (("computer", "laptop", "monitor"), 2),
    (("telephone", "payphone", "phone"), 1), (("extinguisher",), 1), (("hammer", "sledgehammer"), 2), (("axe",), 1),
    (("machete", "cleaver"), 1), (("wrench", "spanner"), 1), (("shovel", "spade"), 1), (("pipe", "pipes"), 2),
    (("pallet",), 1), (("scooter", "moped", "motorcycle", "bicycle"), 1), (("trolley", "cart"), 1),
    (("potted",), 3), (("palm", "fern"), 2), (("dumpster", "garbage", "trash"), 2), (("traffic",), 2),
    (("lantern", "incense"), 1), (("backpack", "suitcase"), 2)]
MODEL_MAX_MB = 25      # a single prop heavier than this at 1k is a scene, not a prop
# In the first upload already.
HAVE = set("""ArmChair_01 Barrel_01 Barrel_02 CoffeeCart_01 Drill_01 GothicCabinet_01 GreenChair_01 Lantern_01 Ottoman_01
Rockingchair_01 SchoolChair_01 Sofa_01 WetFloorSign_01 barrel_03 boombox cannon_01 cardboard_box_01 lightbulb_01
metal_trash_can mid_century_lounge_chair modern_arm_chair_01 modern_ceiling_lamp_01 modular_electricity_poles old_tyre
outdoor_table_chair_set_01 plastic_monobloc_chair_01 power_box_01 sofa_02 sofa_03 street_lamp_01 treasure_chest
utility_box_02 vintage_wooden_drawer_01 wine_barrel_01 wooden_crate_01 wooden_picnic_table aerial_asphalt_01
aerial_beach_01 asphalt_01 beige_wall_001 concrete_floor_02 concrete_floor_worn_001 red_brick red_brick_03
wood_table_worn moonless_golf overcast_soil_puresky""".split())
NOT_THESE = {"medieval", "victorian", "gothic", "pirate", "cannon", "antique", "castle", "treasure", "ornate"}
MISSING_TEXTURE_WORDS = [(("corrugated",), 2), (("rusty", "rust"), 2), (("plaster",), 3), (("roof",), 1),
                         (("pavement", "paving"), 2), (("mud", "muddy"), 1), (("leaves",), 1), (("ceiling",), 1),
                         (("linoleum", "vinyl"), 1), (("tiles", "tile"), 3)]
MISSING_HDRIS = [("urban,night", 1), ("urban,sunrise-sunset", 1), ("urban,overcast", 1)]
# Browser-only packs: (words that must be in the name, words that must not, what, page). The script takes them from
# Downloads, zipped or already unzipped (Safari unzips by itself), in one piece or several (Google Drive splits).
MISSING_MANUAL = [
    (("universal", "base", "characters"), (), "Quaternius Universal Base Characters, the free [Standard] zip (122 MB)",
     "https://quaternius.itch.io/universal-base-characters  (Download Now, then 'No thanks, just take me to the downloads')"),
    (("modular", "women"), (), "Quaternius Ultimate Modular Women: 10 people in modern clothes",
     "https://quaternius.com/packs/ultimatemodularwomen.html  (Download)"),
    (("modular",), ("women", "outfits"), "Quaternius Ultimate Modular Men: 11 people in modern clothes",
     "https://quaternius.com/packs/ultimatemodularcharacters.html  (Download)"),
    (("impact", "sounds"), (), "Kenney Impact Sounds",
     "https://kenney.nl/assets/impact-sounds  (Download, then 'Continue without donating')"),
]
PART_MB = 240          # each upload stays under the size that went through the first time (278 MB)

# Manual steps: pages whose download button makes a one-time link.
MANUAL = [
    ("Quaternius Universal Base Characters (CC0): adult base bodies, Regular proportions, 20 hairstyles",
     "https://quaternius.itch.io/universal-base-characters  (click Download Now, then 'No thanks, just take me to the downloads'; take the Standard zip)"),
    ("Kenney Impact Sounds (CC0): 130 hits, thuds and crashes",
     "https://kenney.nl/assets/impact-sounds  (Download)"),
    ("Kenney RPG Audio (CC0): footsteps, cloth, metal, doors",
     "https://kenney.nl/assets/rpg-audio  (Download)"),
    # Studio review 2: interface clicks, and ambience for the city (Freesound needs a free account to download).
    ("Kenney Interface Sounds (CC0): clicks, toggles and confirmations for the menus and inventory",
     "https://kenney.nl/assets/interface-sounds  (Download)"),
    ("Freesound, CC0 only: 2 or 3 loops each of rain on a street, a city at night, a distant crowd panicking",
     "https://freesound.org/search/?q=rain+street&f=license:%22Creative+Commons+0%22  (then the same with q=city+night "
     "and q=crowd+panic; open each sound, check it says Creative Commons 0, Download; save them as .wav or .ogg)"),
    ("Freesound, CC0 only: 5 to 10 monster or zombie growls, groans and screams for the infected",
     "https://freesound.org/search/?q=zombie+growl&f=license:%22Creative+Commons+0%22  (same steps; also q=monster+groan)"),
]


def get(url, timeout=60):
    req = urllib.request.Request(url, headers=UA)
    for attempt in range(3):
        try:
            with urllib.request.urlopen(req, timeout=timeout) as r:
                return r.read()
        except urllib.error.HTTPError as e:   # the site answered: asking again helps only when it is busy
            if e.code not in (429, 500, 502, 503, 504) or attempt == 2:
                raise
        except Exception:
            if attempt == 2:
                raise
        time.sleep(3 * (attempt + 1))


def get_json(url):
    return json.loads(get(url).decode("utf-8"))


def save(rel, url, licence, page, manifest):
    path = os.path.join(OUT, rel)
    if os.path.exists(path) and os.path.getsize(path) > 0:
        print("  have", rel)
    else:
        os.makedirs(os.path.dirname(path), exist_ok=True)
        try:
            data = get(url, timeout=300)
        except Exception as e:  # keep going: report at the end
            print("  FAILED", rel, "-", e)
            manifest["failed"].append({"file": rel, "url": url, "page": page, "error": str(e)})
            return
        with open(path, "wb") as f:
            f.write(data)
        print("  got ", rel, "(%d KB)" % (len(data) // 1024))
        time.sleep(0.5)
    with open(path, "rb") as f:
        digest = hashlib.sha256(f.read()).hexdigest()
    manifest["files"].append({"file": rel, "url": url, "page": page, "licence": licence, "sha256": digest})


def ambientcg(manifest, listing, searches=AMBIENTCG, kind="Material"):
    for words, n in searches:
        ask = {"q": words, "sort": "Popular", "limit": n, "include": "downloadData"}
        if kind:
            ask["type"] = kind
        q = urllib.parse.urlencode(ask)
        try:
            found = get_json("https://ambientcg.com/api/v2/full_json?" + q).get("foundAssets", [])
        except Exception as e:
            print("  ambientCG search failed for", words, "-", e)
            manifest["failed"].append({"search": "ambientcg:" + words, "error": str(e)})
            continue
        for a in found:
            aid = a.get("assetId")
            links = {}
            for folder in a.get("downloadFolders", {}).values():
                for cat in folder.get("downloadFiletypeCategories", {}).values():
                    for d in cat.get("downloads", []):
                        links[d.get("attribute")] = d.get("downloadLink") or d.get("rawLink")
            # Decals need their transparency: PNG first for them, JPG for tiling materials.
            size = next((k for k in (("1K-JPG",) if kind else ("1K-PNG", "1K-JPG")) if links.get(k)), "1K-JPG")
            url = links.get(size) or "https://ambientcg.com/get?file=%s_1K-JPG.zip" % aid
            if listing:
                print("  ambientCG", aid, url)
                continue
            save("ambientcg/%s_%s.zip" % (aid, size), url, "CC0-1.0 (ambientCG)", "https://ambientcg.com/view?id=" + aid, manifest)


def polyhaven(manifest, listing):
    for cat, n in POLYHAVEN_TEXTURE_CATEGORIES:
        try:
            assets = get_json("https://api.polyhaven.com/assets?t=textures&c=" + urllib.parse.quote(cat))
        except Exception as e:
            print("  Poly Haven list failed for", cat, "-", e)
            manifest["failed"].append({"search": "polyhaven:" + cat, "error": str(e)})
            continue
        top = sorted(assets.items(), key=lambda kv: -kv[1].get("download_count", 0))[:n]
        for aid, _ in top:
            try:
                files = get_json("https://api.polyhaven.com/files/" + aid)
            except Exception as e:
                manifest["failed"].append({"asset": "polyhaven:" + aid, "error": str(e)})
                continue
            for m in POLYHAVEN_TEXTURE_MAPS:
                one = files.get(m, {}).get("1k", {})
                f = one.get("jpg") or one.get("png")
                if not f:
                    continue
                ext = "jpg" if "jpg" in one else "png"
                if listing:
                    print("  Poly Haven", aid, m, f["url"])
                    continue
                save("polyhaven/textures/%s/%s_%s_1k.%s" % (aid, aid, m, ext), f["url"], "CC0-1.0 (Poly Haven)", "https://polyhaven.com/a/" + aid, manifest)
    for cat, n in POLYHAVEN_HDRI_CATEGORIES:
        try:
            assets = get_json("https://api.polyhaven.com/assets?t=hdris&c=" + urllib.parse.quote(cat))
        except Exception as e:
            manifest["failed"].append({"search": "polyhaven-hdri:" + cat, "error": str(e)})
            continue
        top = sorted(assets.items(), key=lambda kv: -kv[1].get("download_count", 0))[:n]
        for aid, _ in top:
            try:
                f = get_json("https://api.polyhaven.com/files/" + aid)["hdri"]["2k"]["hdr"]
            except Exception as e:
                manifest["failed"].append({"asset": "polyhaven-hdri:" + aid, "error": str(e)})
                continue
            if listing:
                print("  Poly Haven HDRI", aid, f["url"])
                continue
            save("polyhaven/hdris/%s_2k.hdr" % aid, f["url"], "CC0-1.0 (Poly Haven)", "https://polyhaven.com/a/" + aid, manifest)


def polyhaven_models(manifest, listing):
    try:
        assets = get_json("https://api.polyhaven.com/assets?t=models")
    except Exception as e:
        print("  Poly Haven model list failed -", e)
        manifest["failed"].append({"search": "polyhaven-models", "error": str(e)})
        return
    def wanted(aid, info):
        words = " ".join([aid, str(info.get("name", ""))] + [str(t) for t in info.get("tags", [])] +
                         [str(c) for c in info.get("categories", [])]).lower()
        return any(w in words for w in POLYHAVEN_MODEL_WORDS)
    picked = [kv for kv in assets.items() if wanted(*kv)]
    picked = sorted(picked, key=lambda kv: -kv[1].get("download_count", 0))[:POLYHAVEN_MODEL_MAX]
    for aid, _ in picked:
        try:
            g = get_json("https://api.polyhaven.com/files/" + aid)["gltf"]["1k"]["gltf"]
        except Exception as e:
            manifest["failed"].append({"asset": "polyhaven-model:" + aid, "error": str(e)})
            continue
        if listing:
            print("  Poly Haven model", aid, g["url"])
            continue
        page = "https://polyhaven.com/a/" + aid
        save("polyhaven/models/%s/%s" % (aid, g["url"].rsplit("/", 1)[-1]), g["url"], "CC0-1.0 (Poly Haven)", page, manifest)
        for rel, inc in (g.get("include") or {}).items():   # the .bin and the textures, by their relative paths
            if ".." in rel or rel.startswith("/"):
                continue
            save("polyhaven/models/%s/%s" % (aid, rel), inc["url"], "CC0-1.0 (Poly Haven)", page, manifest)


def _words(*texts):
    return set(re.findall(r"[a-z0-9]+", " ".join(str(t) for t in texts).lower().replace("_", " ")))


def _slug(name):
    return re.sub(r"[^a-z0-9]+", "", str(name).lower())


def _about(aid, info):
    return _words(aid, info.get("name", ""), " ".join(info.get("tags", [])), " ".join(info.get("categories", [])))


def pick(assets, wanted_words, taken):
    """The most downloaded assets having one of the words, whole, in their name first, then in their tags."""
    out = []
    ranked = sorted(assets.items(), key=lambda kv: -kv[1].get("download_count", 0))
    for words, n in wanted_words:
        got = 0
        for in_name in (True, False):
            for aid, info in ranked:
                if got >= n:
                    break
                have = _words(aid, info.get("name", "")) if in_name else _about(aid, info)
                if aid in taken or not have & set(words) or _about(aid, info) & NOT_THESE:
                    continue
                taken.add(aid)
                out.append(aid)
                got += 1
    return out


def poly_model(aid, manifest, listing):
    g = get_json("https://api.polyhaven.com/files/" + aid)["gltf"]["1k"]["gltf"]
    parts = {rel: inc for rel, inc in (g.get("include") or {}).items() if ".." not in rel and not rel.startswith("/")}
    mb = (g.get("size", 0) + sum(i.get("size", 0) for i in parts.values())) / 1e6
    if mb > MODEL_MAX_MB:
        print("  too heavy, left out:", aid, "(%d MB)" % mb)
        return
    if listing:
        print("  Poly Haven model", aid, "(%.1f MB)" % mb)
        return
    page = "https://polyhaven.com/a/" + aid
    save("polyhaven/models/%s/%s" % (aid, g["url"].rsplit("/", 1)[-1]), g["url"], "CC0-1.0 (Poly Haven)", page, manifest)
    for rel, inc in parts.items():
        save("polyhaven/models/%s/%s" % (aid, rel), inc["url"], "CC0-1.0 (Poly Haven)", page, manifest)


def missing_polyhaven(manifest, listing):
    def soft(what, fn):
        try:
            fn()
        except Exception as e:
            print("  FAILED", what, "-", e)
            manifest["failed"].append({"asset": what, "error": str(e), "page": "https://polyhaven.com/a/" + what})

    taken = set(HAVE)
    try:
        models = get_json("https://api.polyhaven.com/assets?t=models")
    except Exception as e:
        print("  Poly Haven model list failed -", e)
        manifest["failed"].append({"search": "polyhaven-models", "error": str(e)})
        models = {}
    by_name = {}
    for aid, info in models.items():
        by_name[_slug(aid)] = aid
        by_name.setdefault(_slug(info.get("name", aid)), aid)
    ids = []
    for name in MISSING_MODELS if models else []:
        aid = by_name.get(_slug(name))
        if aid is None:   # renamed or renumbered: the first whose name starts the same
            stem = _slug(re.sub(r"\s*\d+$", "", name))
            aid = next((by_name[k] for k in sorted(by_name) if k.startswith(stem)), None)
        if aid is None:
            print("  not on Poly Haven now:", name)
            manifest["not_found"].append(name)
        elif aid not in taken:
            taken.add(aid)
            ids.append(aid)
    ids += pick(models, MISSING_MODEL_WORDS, taken)
    for aid in ids:
        soft(aid, lambda: poly_model(aid, manifest, listing))
    try:
        textures = get_json("https://api.polyhaven.com/assets?t=textures")
    except Exception as e:
        manifest["failed"].append({"search": "polyhaven-textures", "error": str(e)})
        textures = {}

    def texture(aid):
        files = get_json("https://api.polyhaven.com/files/" + aid)
        for m in POLYHAVEN_TEXTURE_MAPS:
            one = files.get(m, {}).get("1k", {})
            f = one.get("jpg") or one.get("png")
            if f and listing:
                print("  Poly Haven", aid, m)
            elif f:
                save("polyhaven/textures/%s/%s_%s_1k.%s" % (aid, aid, m, "jpg" if "jpg" in one else "png"), f["url"],
                     "CC0-1.0 (Poly Haven)", "https://polyhaven.com/a/" + aid, manifest)
    for aid in pick(textures, MISSING_TEXTURE_WORDS, taken):
        soft(aid, lambda: texture(aid))

    def hdri(cats, n):
        found = get_json("https://api.polyhaven.com/assets?t=hdris&c=" + urllib.parse.quote(cats, safe=","))
        for aid in [a for a, _ in sorted(found.items(), key=lambda kv: -kv[1].get("download_count", 0)) if a not in taken][:n]:
            taken.add(aid)
            f = get_json("https://api.polyhaven.com/files/" + aid)["hdri"]["2k"]["hdr"]
            if listing:
                print("  Poly Haven HDRI", aid)
            else:
                save("polyhaven/hdris/%s_2k.hdr" % aid, f["url"], "CC0-1.0 (Poly Haven)", "https://polyhaven.com/a/" + aid, manifest)
    for cats, n in MISSING_HDRIS:
        soft("hdri " + cats, lambda: hdri(cats, n))


def browser_downloads(by_hand, manifest, listing):
    """Copies the browser-only packs from Downloads into by_hand, zipped or not. Returns what is still missing."""
    found = {}
    for folder in (by_hand, os.path.join(os.path.expanduser("~"), "Downloads"), os.path.join(os.path.expanduser("~"), "Desktop")):
        try:
            names = sorted(os.listdir(folder)) if os.path.isdir(folder) else []
        except OSError as e:   # macOS asks once whether the terminal may read Downloads
            print("  cannot read", folder, "(%s): put the files in %s instead" % (e.strerror, by_hand))
            continue
        for f in names:
            path = os.path.join(folder, f)
            if f.startswith(".") or f.lower().endswith((".crdownload", ".download", ".part")):
                continue
            if not (os.path.isdir(path) or f.lower().endswith(".zip")):
                continue
            w = f.lower()
            for i, (need, never, _, _) in enumerate(MISSING_MANUAL):
                if all(x in w for x in need) and not any(x in w for x in never):
                    found.setdefault(i, {}).setdefault(re.sub(r"\.zip$", "", w), path)
                    break
    waiting = []
    for i, (_, _, what, page) in enumerate(MISSING_MANUAL):
        if i not in found:
            waiting.append((what, page))
            manifest["manual"].append({"what": what, "where": page})
            continue
        for path in found[i].values():
            name = os.path.basename(path)
            target = os.path.join(by_hand, name if name.lower().endswith(".zip") else name + ".zip")
            if listing:
                print("   found", path)
                continue
            if os.path.isdir(path):   # already unzipped: zip it again
                shutil.make_archive(target[:-4], "zip", path)
                if os.path.dirname(path) == by_hand:
                    shutil.rmtree(path)
            elif os.path.abspath(path) != os.path.abspath(target):
                shutil.copy2(path, target)
            with open(target, "rb") as f:
                digest = hashlib.sha256(f.read()).hexdigest()
            url = page.split("  ")[0]
            manifest["files"].append({"file": "manual/" + os.path.basename(target), "url": url, "page": url,
                                      "licence": "CC0-1.0 (check the pack's own licence file)", "sha256": digest})
            print("  got ", os.path.basename(target))
    return waiting


def write_parts(manifest):
    """Zips OUT into parts of at most PART_MB (one file larger than that gets a part of its own)."""
    base = os.path.join(os.path.dirname(OUT), "eft_open_assets_2_part")
    for f in os.listdir(os.path.dirname(OUT)):
        if re.match(r"eft_open_assets_2(_part\d+)?\.zip$", f):
            os.remove(os.path.join(os.path.dirname(OUT), f))
    files = sorted({f["file"] for f in manifest["files"]})
    groups, size = [[]], 0
    for rel in files:
        n = os.path.getsize(os.path.join(OUT, rel))
        if groups[-1] and size + n > PART_MB * 1e6:
            groups.append([])
            size = 0
        groups[-1].append(rel)
        size += n
    out = []
    for i, group in enumerate(groups):
        path = "%s%d.zip" % (base, i + 1)
        with zipfile.ZipFile(path, "w", zipfile.ZIP_STORED) as z:   # the contents are compressed already
            z.write(os.path.join(OUT, "MANIFEST.json"), "MANIFEST.json")
            for rel in group:
                z.write(os.path.join(OUT, rel), rel)
        out.append((path, os.path.getsize(path) // 1000000))
    return out


def missing_round(listing):
    """--missing: the last round, in its own folder and its own zips."""
    global OUT
    OUT = os.path.abspath("eft_open_assets_2")
    by_hand = os.path.join(OUT, "manual")
    os.makedirs(by_hand, exist_ok=True)
    manifest = {"made": time.strftime("%Y-%m-%d %H:%M"), "round": 2, "files": [], "failed": [], "not_found": [], "manual": []}
    print("1. Browser downloads")
    waiting = browser_downloads(by_hand, manifest, listing)
    for what, page in waiting:
        print("  NEEDED:", what, "\n     ", page)
    print("2. Sounds, music, vehicles, boats, food, effects (OpenGameArt)")
    for rel, url, page, licence in MISSING:
        if listing:
            print("  ", url)
        else:
            save(rel, url, licence, page, manifest)
    print("3. ambientCG leaks, stains, graffiti, dirt and manholes")
    ambientcg(manifest, listing, MISSING_AMBIENTCG, "")
    print("4. Poly Haven street, shop and room props, materials and skies (the longest part)")
    missing_polyhaven(manifest, listing)
    if listing:
        return
    with open(os.path.join(OUT, "MANIFEST.json"), "w") as f:
        json.dump(manifest, f, indent=1)
    parts = write_parts(manifest)
    print("\n" + "=" * 70)
    print("%d files, %d failed, %d browser downloads missing." % (len(manifest["files"]), len(manifest["failed"]), len(waiting)))
    for f in manifest["failed"]:
        print("  - failed:", f.get("file") or f.get("search") or f.get("asset"), " ", f.get("page", ""))
    if waiting:
        print("NOT COMPLETE. Save these to your Downloads folder, then run the same command again (it keeps what it has):")
        for what, page in waiting:
            print("  -", what, "\n     ", page)
    else:
        print("COMPLETE%s. Upload:" % (" except the failed ones, which are not essential" if manifest["failed"] else ""))
        for path, mb in parts:
            print("  %s (%d MB)" % (path, mb))


def main():
    listing = "--list" in sys.argv
    if "--missing" in sys.argv:
        missing_round(listing)
        return
    os.makedirs(os.path.join(OUT, "manual"), exist_ok=True)
    manifest = {"made": time.strftime("%Y-%m-%d %H:%M"), "files": [], "failed": [], "manual": []}
    print("1. Quaternius animation libraries; guns, cars and tools (OpenGameArt)")
    for rel, url, page in DIRECT:
        if listing:
            print("  ", url)
        else:
            save(rel, url, "CC0-1.0 (%s)" % ("Kenney" if rel.startswith("kenney/") else "Quaternius"), page, manifest)
    print("2. ambientCG materials")
    ambientcg(manifest, listing)
    print("3. Poly Haven textures and HDRIs")
    polyhaven(manifest, listing)
    print("4. Poly Haven street-prop models")
    polyhaven_models(manifest, listing)
    print("\nMANUAL downloads (put the zips in %s):" % os.path.join(OUT, "manual"))
    for what, where in MANUAL:
        print("  -", what, "\n     ", where)
        manifest["manual"].append({"what": what, "where": where})
    for f in sorted(os.listdir(os.path.join(OUT, "manual"))):
        manifest["files"].append({"file": "manual/" + f, "licence": "CC0 (see the pack's own licence file)", "url": "manual"})
    if listing:
        return
    with open(os.path.join(OUT, "MANIFEST.json"), "w") as f:
        json.dump(manifest, f, indent=1)
    zip_path = shutil.make_archive("eft_open_assets", "zip", OUT)
    print("\nDone: %d files, %d failed. Upload this file: %s" % (len(manifest["files"]), len(manifest["failed"]), zip_path))
    if manifest["failed"]:
        print("\nThese failed; download them by hand from their pages into %s, then run the script again:" % os.path.join(OUT, "manual"))
        for f in manifest["failed"]:
            print("  -", f.get("file") or f.get("search") or f.get("asset"), " ", f.get("page", ""))


if __name__ == "__main__":
    main()
