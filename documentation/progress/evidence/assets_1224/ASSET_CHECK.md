# The asset upload of 2026-12-24, checked (D-264)

`eft_open_assets.zip`, 278 MB, 282 files with its manifest. Every file matches its checksum, every pack opens, no
download failed. Nothing is imported yet: that is WP-179. Sheets beside this file; sizes on them are in the packs' own units.

## Here and useful
| What | For |
|---|---|
| Quaternius Ultimate Gun Pack: 40 firearms, 15 attachments (FBX, OBJ, Blend). No licence file inside; CC0 on its OpenGameArt page | WP-200 |
| Quaternius Survival Pack: 53 props (backpack, first aid, bandage, batteries, cans, bottles, fuel can, flare gun, knife, pan, phone, radio, torch, wheelie bin) | WP-200, WP-169 |
| Universal Animation Library 1 (46 clips, 53 bones named DEF-*) and 2 (43 clips, 65 bones with Unreal names), a female mannequin | WP-179, WP-168, WP-203 |
| ambientCG: 4 window facades with light maps, brick, stone, plaster, tiles, concrete, asphalt, sand, rust, corrugated steel, hazard stripes (27 materials) | WP-201, WP-169 |
| Poly Haven: 9 textures, 2 skies (overcast, moonless night), 36 models | WP-167, WP-169 |

Poly Haven models that fit: the three oil drums, bins, cardboard box, wooden crate, monobloc and school chairs, folding
table set, wet floor sign, tyre, utility box, power box, boombox, drill, coffee cart. Several are heavy for a street
prop and need lighter copies: power box 21,000 triangles, cardboard box 17,000, bins 14,000.

## Here but not useful
- Kenney Car Kit: already in the project since 2026-12-10 (3.1; this copy is 3.0). Only the ambulance, fire engine, trucks and loose parts are extra (WP-202).
- Kenney Survival Kit: pastel, toy-like, fantasy tools. Not used unless the style sheet says otherwise.
- Poly Haven's cannon, treasure chest, gothic cabinet, wine barrel, rocking chair, Victorian lamp (the word search was too loose), and its electricity poles (200,000 triangles).

## Not here
| Missing | Holds up | Now |
|---|---|---|
| Universal Base Characters (browser download) | WP-168 | second round |
| Kenney Impact Sounds, RPG Audio, Interface Sounds; infected voices; rain | WP-172 | second round (all but Impact Sounds are direct links) |
| Leak, stain, dirt and graffiti decals (the search asked for tiling materials; these are decals) | part of WP-169, WP-201 | second round |
| Rifle animations (neither free library has any) | nothing | the project's KayKit characters already hold two-handed aim, shoot and reload clips (CC0): retargeted in WP-203 |
| Hammer, crowbar, cleaver, bat, pipe in a fitting style | nothing | made in code, WP-200 |
| City-at-night and crowd loops (Freesound) | nothing | the project's own generated beds stay |

## The last round, after a sweep of the whole game (D-265)
What is still boxes or generated sound, and what `python3 fetch_open_assets.py --missing` brings for it:

| Gap | From | For |
|---|---|---|
| Civilians all share a few survivor models | Universal Base Characters; Ultimate Modular Men (11) and Women (10), modern clothes (browser) | WP-168 |
| Bare lanes and box furniture | Poly Haven: 40 named street, shed and shop props and a word search for hospital, office and kitchen ones | WP-204 |
| Box buses, boats, Amy's plane | Quaternius Public Transport, rgsdev vehicles, Kenney Watercraft, two .blend aircraft | WP-205 |
| Food items | Kenney Food Kit (has Asian dishes) | WP-200 |
| One impact effect, no blood | Kenney Particle Pack, splatter brushes, hurt overlay | WP-206 |
| Generated sounds and music | nine sound packs, Kenney Impact Sounds (browser), guns, sirens, storm, helicopter, two horror loops | WP-172, WP-206 |
| Grime, walls, skies | ambientCG decals, Poly Haven walls, tiles, roofs, rust, urban night, dusk and overcast skies | WP-201, WP-169 |

Left out on purpose: the Kenney Furniture Kit (already here in full), Kenney trains and cities (toy-like), the 194 MB
firearm library (a 5 MB pack covers the game's guns), Mixamo (needs an account; its files may not be shared), anything
that asks for credit or forbids sale. No free scooter with a clear CC0 licence was found: the project's own stays and is
improved in code. Taiwanese signs, stores and temples stay code-made: no free pack has them.
`sounds.zip` (the pistol, rifle and shotgun recordings) needs its licence confirmed on its page before use.

## The last round arrived and checked (2026-12-24)
Three zips, 527 MB, 541 files: every checksum right, every pack opens. Sheets: round2_*.jpg.

- **Props (Poly Haven, 67 whole):** wall air-con units, roller shutters (plain and tagged), apartment and factory facade modules, fire escape, gutters, pipes, chain-link fence, barriers, payphone, fire extinguisher, security cameras, utility box, wheelchair, shelves, gas cylinder, trash bag, rat; crowbar, baseball bat, machete, sledgehammer, hammer, axe, wrench, spade for the melee weapons (WP-200, which no longer needs to make those in code).
  Heavy ones need lighter copies: potted_plant_01 176,000 triangles, fire hydrants 86,000, barrier 61,000, rat 57,000; the facades are module sets (use the modules, not the whole).
  The wheel rims carry a shape key and show empty in Godot: re-export through Blender. The spray cans came without their .bin: dropped.
- **Vehicles:** rgsdev's bus, trucks, ambulance, fire engine and cars, 1,400 to 3,600 triangles, real size within about a third (scale down). The jet comes without its textures: paint in the engine. The light plane is a low-wing single mesh, not Amy's high-wing four-seater: hers is reworked in code.
- **Boats:** toy proportions; fishing boat, tugs, cargo ships and containers will do at a distance. The boats the player boards stay code-made.
- **Food (200):** rice ball, ramen bowl, takeaway box, lunch box, steamer, sushi, bubble-tea-like cup, cans, cartons: covers most food items.
- **Sound:** all play. Kenney RPG and interface sets, 275 doors, glass, metal and wood hits, 52 heavy impacts, 24 zombie voices and 5 more files of them, rain, siren, storm, helicopter. **gunshots_pistol_rifle_shotgun.zip is CC-BY 3.0 by its own file (Vincent Sevedge, 2009): not CC0. Use only if nothing else will do, and then credit him.** The .22 pistol, the pack's "Pistol 1" and the generated shots come first.
- **Materials:** asphalt damage, manholes, graffiti, five leak sheets, plaster, corrugated iron, rust, roof tiles, pavements; three skies (one is the Shanghai Bund at night, recognisable: for light only, never shown). Clay006, Metal009 and the two sign materials were search noise.
- **Failed downloads (3), none needed:** 100 CC0 SFX (its second volume came), Public Transport (the bus came from rgsdev), the spray cans.
- **The four browser packs did not come.** No package waits for them. People: the two adult mannequins (male, female, 13,700 and 14,600 triangles, rigged, with the libraries' 89 clips) are bodies to dress in Blender (bpy 5.3.1 from pip runs here), tried against today's characters in WP-167. Impacts: heavy_impacts and the hit packs.

## The people came after all (2026-12-24, later)
Quaternius Ultimate Modular Men (11) and Women (10), CC0 by the licence file in each. Sheets: people_men.jpg, people_women.jpg;
people_before_after.jpg sets a mock-up beside today's models.

- **Adult proportions** (1.83 to 1.90 m as made; scale to the character), 5,200 to 11,100 triangles against 28,100 for a survivor and 7,800 for an infected today: more people for the same cost, or the same for less.
- **One skeleton for all 21** (62 bones, wrists and four-part fingers); head, body, legs and feet are separate meshes. 13 of 13 swaps across characters and packs fitted in the mock-up. Skin, hair and each cloth are named materials, so recolouring is one line each.
- **24 clips on every one:** idles, walk, run and strafes, punches, kicks, roll, hits, death, wave, interact, one-handed gun aim, shoot and run. Not there: infected moves, crawling, sitting, two-handed holds. Those are retargeted from today's infected, the two animation libraries and the KayKit clips.
- **Use:** men Casual, Casual Hoodie, Beach, Suit, Worker, Swat, Farmer and Adventurer parts; women Casual, Formal, Suit, Worker, Soldier, Adventurer parts. King, Spacesuit, Medieval, SciFi and Witch only for a plain part, if any. Swat in Penglai teal is a guard.
- **Mind:** faces are simple (dark square eyes, no mouth); hair is brown, blond or red as made and the faces are Western: black hair, skin tones and a few reshaped heads and hair in Blender. Today's infected differ by silhouette (brute, crawler, spitter): the new ones must keep that readable. No old or heavy bodies: scale the bones and bend the back for them.

**Credits are fine (the owner, D-266):** the gun recordings (Vincent Sevedge, CC-BY 3.0) may be used where they beat the generated shots.
