# Xinyi South – district plan (WP-032)

**Role:** the MVP neighbourhood and first playable area, in the residential lanes south of Xinyi Rd Sec. 5, across the road from Taipei 101 (D-023). Built at runtime by `xinyi_south_builder.gd`; blockout quality (procedural shells, Taipei 101 materials). Interiors come in WP-033 (FamiWay store) and WP-034 (apartment, commercial); dressing and encounters in WP-036/037.

All coordinates are region coordinates in metres (Taipei 101 at the origin, +z south, +x east). Ground level inside the block is the pavement height, y = 0.15.

## Map

```
z  95 ─────────────────── Xinyi Rd Sec. 5 (sidewalk z 95–99) ───────────────────────────
      x -110        -82  -79                    -44   -36                  -10
   99 ┌──────────────┐ C ┌─────────────────────┐  A  ┌──────────────────────┐
      │ COMMERCIAL   │ a │ STORE BUILDING       │  l  │ PARKING LOT          │
      │ 4 storeys    │ l │ 3 storeys, FamiWay   │  a  │ 4 bays, fenced,      │
      │ qilou arcade │ l │ on the ground floor, │  n  │ gate on Xinyi Rd     │
      │ on Xinyi Rd  │ e │ qilou on Xinyi Rd,   │  e  │                      │
      │              │ y │ shop front on Lane A │     │                      │
  145 └──────────────┘   └─────────────────────┘  A  └──────────────────────┘
  147 ═══════════════════ Lane B (6 m) ═══════════╬═══════════════════════════ (wrecks at both ends)
  153                                       START ╬ (-40, 150)
  155 ┌──────────────────────────────────────┐   │ ┌────────────────┐
      │ APARTMENT (5 storeys, two stairwell  │   │ │ SAFEHOUSE      │
      │ doors on Lane B)                     │   │ │ 4 storeys +    │
      │                                      │   │ │ roof (view of  │
  188 └──────────────────────────────────────┘   │ │ Taipei 101)    │
                                                  │ └────────────────┘ 176
  190 ─────────────── perimeter wall (wreck at the end of Lane A) ─────────────────────────
```

| Element | Footprint (x, z) | Notes |
|---|---|---|
| Lane A (main lane, N–S) | x -44..-36, z 95..190 | 8 m; from Xinyi Rd to the south wall |
| Lane B (E–W) | x -110..-10, z 147..153 | 6 m; ends closed by walls and wrecked cars |
| Alley C | x -82..-79, z 99..145 | 3 m back alley between commercial and store buildings |
| Commercial building | x -108..-82, z 99..145, 4 × 3.3 m | qilou arcade 3.5 m deep on the Xinyi Rd face; doors: front (arcade) and alley |
| Store building | x -79..-44, z 99..145, 3 × 3.3 m | qilou arcade on Xinyi Rd with the 7GO downtown store behind it (x -73..-62, WP-114); shop front on Lane A (FamiWay, WP-033) |
| Parking lot | x -36..-10, z 99..145 | asphalt, painted bays, 4 cars, fence with a 6 m gate on Xinyi Rd |
| Apartment building | x -108..-46, z 155..188, 5 × 3.0 m | two stairwell doors on Lane B |
| Safehouse building | x -34..-12, z 155..176, 4 × 3.0 m | door on Lane A; roof parapet and stair bulkhead; roof sightline to Taipei 101 |
| Perimeter | west x -110.5, south z 190, east x -10 | 2.6 m concrete walls; district is closed except towards Xinyi Rd |

## Routes and sightlines
- **Main route:** start (Lane A × Lane B) → north along Lane A → Xinyi Rd sidewalk → west under the arcades to the commercial building → back → Lane B west/east → safehouse door.
- **Taipei 101 is visible** from the start point (checked by `test_eft_entry`) and from the safehouse roof (checked by `test_eft_xinyi_south`).
- **Encounter areas (for WP-037):** the arcade on Xinyi Rd (cover between columns), the parking lot (open ground, cars as cover), Alley C (narrow, ambush), the far ends of Lane B.

## Encounters and loot (WP-036)

**Session target:** a 20–30 minute first run: leave the safehouse, supply up, come back. Hunger and thirst
need about one drink and one meal in that time (WP-028); the store alone always has more.

| Route | Path | Risk | Reward |
|---|---|---|---|
| Quiet | Safehouse door → Lane A north → FamiWay shop front (Lane A, z 110) | Light outside (Lane A north, 2); the store is guarded inside (2, never respawn) | Water and food: guaranteed water in two drinks fridges, an onigiri and a bento in the first fresh fridge; store tables roll 10–41 water and 5–38 food per save |
| Dangerous | Lane B west → Alley C or the Xinyi Rd arcade → clinic (commercial 1F) | Lane B west (3), Alley C (2, never respawns, narrow), arcade (2), clinic inside (2, never respawn; crawlers later) | Medicine: a guaranteed bandage, painkillers and a first aid kit; 19–54 medical items per save; the dispensary is locked (key in the district) |
| Side | Parking lot, apartment flats (keys), commercial 2F offices | Lot (3) | Mixed loot, keys, office desks |

**Spawn zones** (`xinyi_south.gd` `SPAWN_ZONES`): Lane A north 2, FamiWay store 2 (NEVER), parking lot 3,
Lane B west 3, Alley C 2 (NEVER), Xinyi Rd arcade 2, clinic 2 (NEVER). Variants (WP-026): runners on Lane B west, brutes on the arcade, crawlers in the clinic; walkers elsewhere. The caps add up to 16 over a
budget of 12 alive, so the zones near the player fill first and not everything is full at once; respawning
zones refill after 20 minutes of play. Nothing spawns in the safehouse, within 14 m of the player or in view.

**Doors:** infected path through doors only while they are open (`DoorNavLink`, KI-030 closed).

**Loot plan** (`LOOT_GUARANTEES`): the items above are added to fixed containers on top of their table
rolls, so the Supply Run (WP-040) can always be finished.

**Balance pass (50 save seeds, `test_eft_district_encounters`):**

| Area | Water (min / mean / max) | Food | Medical |
|---|---|---|---|
| FamiWay store | 10 / 22.6 / 41 | 5 / 19.4 / 38 | 0 / 2.3 / 9 |
| Clinic (commercial 1F) | 0 / 1.2 / 5 | 0 / 0.5 / 4 | 19 / 33.6 / 54 |
| Whole district | 25 / 39.8 / 61 | 24 / 39.7 / 58 | 49 / 69.5 / 92 |

The district is generous for a 20–30 minute run; tune the store tables down after human play-testing if
the run feels too easy. **Not tested:** how long the route really takes and how dangerous it feels (needs a
person playing); 33 of the 81 containers are not proven reachable on foot (KI-038).

## Story-mode boundary
- The play area in story mode is Xinyi South, Xinyi Rd and the Taipei 101 block: x -193..68, z -126..192 (`TaipeiStoryBoundary`).
- Invisible walls on its edges plus a line of concrete jersey barriers; Taipei 101 entrances are barricaded (WP-047).
- Free roam has no boundary.

## Integration
- **Generic city:** the Taipei region's `Neighbours` part reserves `Rect2(-112, 95, 104, 97)` (`reserved_rects`), so no generic building overlaps the district. Random numbers are still drawn for skipped plots, so every other generic building is identical to the showcase. The showcase reserves nothing.
- **Outbreak dressing:** keeps the frontage on Xinyi Rd (x -100..-20, z 55..95) clear (WP-047).
- **Navigation:** the district has its own `NavigationAutoBaker` whose children are the district geometry, plus a floor collider at pavement level.
- **Procedural helpers:** `MeshKit` and `T101Materials` stay in `taipei101/` for now. Move them to `game/world/procedural/` or the framework when a second region needs them, so the verified Taipei 101 code isn't touched without need (decided in WP-032).
