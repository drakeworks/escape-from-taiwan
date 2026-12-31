# Visual checklist (WP-093, D-179 to D-182)

What every region looks like as built, what is checked automatically, and what the owner should look at on a real
GPU. The QA machine renders with a software renderer (Vulkan on lavapipe): pictures are right for composition,
colour and light, and say nothing about speed (KI-004).

Pictures come from the shot tools below; `tools/qa/shots/region_weather_shots.tscn` shows Keelung and Tamsui clear, in rain and in rain at night. Run them with a screen and Vulkan, for example:

```
VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json xvfb-run -a -s "-screen 0 1280x720x24" \
  godot --path . --resolution 1280x720 res://tools/qa/shots/keelung_shots.tscn -- /tmp/shots/keelung
```

## Automatic checks (every full QA)

| Check | What it finds | Test |
|---|---|---|
| Flicker | visible overlapping surfaces facing the same way closer than 5 mm | `test_eft_graphics_audit` (Taipei, Taipei 101's storeys), `test_eft_graphics_regions` (New Taipei, Tamsui, Keelung, Songshan) |
| Shimmer | textures on 3D materials without mipmaps | same |
| Pop-in | anything over 1.5 m that disappears closer than 30 m | same |
| Hits | a burst by what was struck, bullet holes, blood | `test_eft_impact_fx` |
| Time of day, weather (Taipei) | one clock, looks per hour, rain and wet streets | `test_eft_time_of_day`, `test_eft_weather` |
| Region looks | Tamsui's window cages, Songshan's apron floodlights, this checklist | `test_eft_region_looks` |
| Weather everywhere | the four other regions' weather, puddles and story clock; rain's look; the weather carried on a journey | `test_eft_region_weather` |
| Budgets | draw calls, primitives and frame time per region and cell | `test_eft_perf_budgets`, `test_eft_perf_cells`, `test_t101_streaming_perf` |

## Regions

Status per item: **done** (built and checked), **basic** (built, plain), **gap** (missing; see the follow-ups).

### Taipei (Xinyi South, Taipei 101, the Act 2 sites)
- **Pictures:** `tools/qa/shots/look_shots.tscn` (fixed views at chosen hours, quality and weather); the sites' own tools (`act2_market_shots`, `act2_hospital_shots`, `act2_lab_shots`, ...).
- **Light:** done. One story clock; humid day, golden dusk, teal night with white LED lamps, lit signs, lanterns and shop interiors; SDFGI, SSIL or sky ambient by quality (WP-130).
- **Weather:** done. Clear, overcast, rain; wet streets, puddles, rain streaks (WP-131).
- **Materials:** done. Generated Taiwanese tiles, terrazzo, plaster, concrete, corrugated metal (WP-132).
- **Street detail:** done. Window cages, rooftop sheds and tanks, lanterns, the shrine, mailboxes, mirrors, green lanes (WP-133); the "just happened" dressing (WP-134).
- **Models:** done for the car, scooters and trees (WP-135); others are kit-built.
- **Audit:** clean (WP-140).

### Taipei 101
- **Pictures:** `tools/qa/shots/look_shots.tscn` (the tower from Xinyi Rd), the tower's own tools under `taipei101/tools/`.
- **Light, materials:** done (the level's library, its weekday colours at night).
- **Audit:** clean for the playable storeys (in `test_eft_graphics_audit`).

### New Taipei (Yonghe, the Zhonghe industrial park, Zhonghe South)
- **Pictures:** `tools/qa/shots/yonghe_shots.tscn` (16 views, the plaza at night), `tools/qa/shots/commercial_shots.tscn`.
- **Light:** basic. The framework's day and night; street lamps, the temple's lanterns and porch lights at night.
- **Weather:** done since 0167 (D-182): rain, wet streets, puddles on Yonghe Road and Zhulin Road; the story clock runs here too.
- **Street detail:** done in Yonghe (cages with plants and laundry, signs, lamps, a market lane, the temple and its stage); basic in the industrial park and the south.
- **Audit:** clean since 0164 (9 flickering pairs fixed: the car park, the temple's ceiling and coping, the fence rails, the warehouse doors).

### Tamsui
- **Pictures:** `tools/qa/shots/tamsui_shots.tscn` (12 views by day; "nt" for New Taipei's gantry north).
- **Light:** basic. Street lamps (giving light since 0167; before, only their heads glowed); the open shops lit inside.
- **Weather:** done since 0167 (D-182): rain, wet streets, puddles on the main roads; the story clock runs here too.
- **Street detail:** the old street's arcades, signs and air conditioners; **iron window cages since 0166** (most upper windows, some with plants or laundry). The promenade, pier, fort and wharf are plain.
- **Audit:** clean since 0164 (10 pairs fixed, among them the grille sills and air conditioners that were built into the facades).
- **For the owner:** the pier deck and the plaza's terrazzo read very bright by day.

### Keelung
- **Pictures:** `tools/qa/shots/keelung_shots.tscn` (the freeway, the tunnel, the harbour, the Port Authority's wall, the station, the KEELUNG sign, Miaokou; the tunnel's east mouth and the wall at night), `tools/qa/shots/act4kl_shots.tscn`.
- **Light:** done for the night that matters: the Port Authority's floodlight masts, the ships' deck lights and portholes, the tunnel's strip lights, Miaokou's lanterns.
- **Weather:** done since 0167 (D-182): rain, wet streets, puddles on the main roads; the story clock runs here too.
- **Street detail:** basic (containers, barricades, the market's stalls and arch).
- **Audit:** clean since 0164 (6 pairs fixed: the quays, the plaza, the fort terrace, the kerbs).

### Songshan
- **Pictures:** `tools/qa/shots/songshan_shots.tscn` (14 views at 15:00 and at night).
- **Light:** **the apron's floodlight masts since 0166** (four; at night the apron and the airliners read black before); the terminal's and the hangar's lights.
- **Weather:** done since 0167 (D-182): rain, wet streets, puddles on the main roads; the story clock runs here too.
- **Detail:** basic (the terminal hall, the store, the fuel farm, the tower, the airliners and the plane).
- **Audit:** clean since 0164 (3 pairs fixed: the terminal's and the hangar's floors).

## Effects
- **Hits:** done (D-180). Bursts by what was struck (blood, sparks, splinters, splashes, dirt, dust), bullet holes and blood splats (pooled Decals, 48), in every region.
- **Muzzle flash, tracers:** done; fire and flares (WP-122).
- **The powers:** done (WP-218, D-291): Zhen's hands with a bone in every joint (PowerHands), the slipper, the stool, the rack, the milk tea; one particle system (PowerParticles: light and matter, two draw calls), trail, swoosh, wave, 啪! and 碰!. Pictures: `tools/qa/shots/power_shots.tscn` in the street, `power_hands_shots.tscn` for the hands alone.
- **Gap:** blood and marks from damage that is not a weapon hit (throwables, the car, the powers).

## For the owner, on a real GPU
1. Walk each region at noon and at 21:30 (the debug console's time command, or sleep): is anything too dark, too bright or flat?
2. Fire at concrete, metal, wood, water and an infected: do the bursts and marks read at a distance, and does the frame rate hold?
3. Look along Tamsui's old street and Yonghe's streets: do the cages read as Taiwanese?
4. Songshan at night: is the apron lit enough, and are the masts in the right place?
5. Use each power once at night, the beehive above all: does the frame rate hold while the rack goes off, and are the hands lit well enough?
6. Note anything that flickers or shimmers: the audits check geometry, not every material.

## Follow-ups
- Blood and marks from throwables, the car and the powers.
- More street detail in the industrial park, Zhonghe South, Keelung and Tamsui's waterfront; hero models for the regions' cars and boats.
- Street lamps that switch with the light outside Taipei (Taipei's follow sunset; the other regions' are always on).
