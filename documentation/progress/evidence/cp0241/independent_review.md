# Independent visual review: Escape from Taiwan (shot grid, turntables, clips, UI sizes, look sweep)

Every per-region sheet (19), the 9 flagged sheets, the sample sheet, every turntable sheet (3 combined, plus per-subject sheets for player, crawler, brute and penglai guard), the 5 clip sheets, the clip events and frames, all 24 UI sheets (plus full-size pause, HUD and inventory shots) and the look sweep were viewed.
Coordinates are world (x, y, z) taken from /tmp/shot_grid/manifest.json, or from clips/<clip>/poses.json for clips.
Helper crops are in /tmp/visual_review/*.jpg.

## Ranked findings

### HIGH

**H1. Tree shadows with no trees across outer Taipei.** Dark tree-shaped shadows lie on the brick sidewalks, but no tree is drawn above them. This happens at noon, in rain and at night.
- Images:
  - /tmp/shot_grid/taipei__noon__g00_00_n.jpg, _e, _s at (-500, 1.8, -500)
  - taipei__noon__g00_01_*, g00_02_*, g00_03_e/s, g00_04_*
  - taipei__noon__g01_00_*, g03_00_*, g03_01_n, g03_03_n/e
  - taipei__rain__g00_00_n
  - the drive clip /tmp/visual_stage3/clips/taipei_drive_keelung_rd/f_0040.jpg (Keelung Rd, eye x≈-510, z -300 to -400), right sidewalk
  - /tmp/visual_review/t_g00.jpg (crop)
- In Xinyi (taipei g02_02, around (62, 0, 62)) and the 101 plaza, the trees do render.
- In g00_00_e the window reflections even show tree crowns, so the trees exist and only their visible mesh is missing.
- Likely cause: the tree's visual mesh is culled or never loaded (visibility_range or HLOD, or streaming keyed to the player rather than the camera), while a separate or shadow-only caster (a MultiMesh shadow proxy, or a node set to cast shadows only) still draws. Check whether this also happens with the player standing on Keelung Rd.
- Not flagged by any detector.

**H2. Car body renders see-through.** A parked car just north of the eye shows the crosswalk paint, sidewalk and curb through its body. The wheels and fenders are opaque.
- Images:
  - /tmp/shot_grid/taipei__noon__g02_02_n.jpg (eye (61.87, 1.65, 61.87); car about 5 m north, around (62, 0, 57))
  - the same in taipei__rain__ and taipei__night__g02_02_n (/tmp/visual_review/ghostcar.jpg)
- Likely cause: the body material has transparency or proximity/distance fade enabled, or a glass material was applied to the whole shell. It could also be a "hide body near camera" rule for the drivable car's interior view firing on a parked car.
- Caught only by accident, as "sparkle".

**H3. Pause menu is overdrawn by the HUD and subtitles at every resolution, not just at GUI scale 1.5.**
- Image: /tmp/visual_stage3/ui_sizes/shots/pause__1920x1080.jpg (also the 1280x720 and 2560x1080 shots), and sheets/pause.jpg.
- The vitals panel (health, stamina and the other bars, with their numbers) sits on top of the Quit button.
- The subtitle box hides the Options and "Back to Main Menu" buttons. At 1280x720, Options is completely covered.
- World prompts ("F Rest (save game)", "E Sleep") show through beside the save box.
- "Last save: 1970-01-01 00:00:00" is shown, which is an unset (epoch) timestamp.
- The same pattern (HUD bars and the subtitle drawn over a modal panel) appears on these sheets: trade, crafting, journal_notes, journal_standing, journal_routes, household, serum_bench, sleep, dialogue and death_screen. On dialogue.jpg at 1280x720, the subtitle covers choices 3 and 4.
- Likely cause: the HUD and subtitle CanvasLayers sit above the menu layer, and the HUD is not hidden when a modal opens.
- The detector only listed the overlap with the HUD numbers ("80" overlapping Quit). It did not flag the subtitle overlap or the prompts showing through.

**H4. HUD top-left text stacks on top of itself at every size.** The "Supply Run complete…" toast, the "TAIPEI 101" location label, the "Hint: …" toast and the "F interact (lift buttons)" prompt are drawn at the same position. The result is unreadable mixed text, and the "!" toast icons are cut in half by the left screen edge.
- Images:
  - /tmp/visual_stage3/ui_sizes/shots/hud__1920x1080.jpg and hud__1280x720.jpg
  - crops /tmp/visual_review/hud_tl.jpg and hud_tl720.jpg
  - sheets/hud.jpg
- Likely cause: the toast/notification container and the location/prompt labels are anchored to the same top-left offset, and the toasts have a negative or zero left margin.
- Only the GUI 1.5 hint overflow is known; the overlap at normal sizes was not flagged.

**H5. Light and sky leak through ceiling/wall seams in code-built interiors.**
- Market temple: /tmp/shot_grid/taipei__noon__i_market_temple_v.jpg at (-679, 1.8, -26). A bright line runs along the back-wall/ceiling joint, and cyan sky shows in the upper-left and upper-right ceiling corners. See /tmp/visual_review/temple_zoom.jpg (contrast boosted).
- Lab office: taipei__noon__i_lab_office_v.jpg at (436.5, 6.3, -67). A bright white line runs along the wall-top/ceiling joint on two walls, and it disappears at night (/tmp/visual_review/leak_cmp.jpg). That shows it is sunlight coming through a gap.
- The same seam is visible in taipei__rain__i_lab_office_v and taipei__rain__i_market_temple_v.
- Likely cause: the ceiling slab is shorter than, or sits above, the wall tops, or the walls are single-sided. Check the other code-built rooms for the same gap.
- The black/flat detectors flagged these rooms only as dark or flat, not for the leak.

### MEDIUM

**M1. Interiors are darker by day than by night.** This confirms the known dark-interior item and adds a likely cause.
- The market temple and clinic are pitch black at noon and in rain, but warmly lit at night.
  - taipei__noon__i_market_temple_v / taipei__night__i_market_temple_v
  - taipei__noon__i_market_clinic_v (-687, 1.8, -8) / taipei__night__i_market_clinic_v
- The lab office is also brighter at night than at noon.
- This suggests the interior lights only switch on at night, and the daytime "light" depends on sun and sky that the room's shell blocks.
- The hospital 8F trial lab is black in all three conditions (/tmp/shot_grid/taipei__noon__i_hospital_trial_lab_v.jpg, (-161.9, 27.1, 232)). It has no light source at all.

**M2. Outdoor rain fog fills interiors.** Rooms look washed grey and hazy in rain.
- Images:
  - taipei__rain__i_market_temple_v, i_market_pharmacy_v, i_lab_office_v, i_market_clinic_v (see /tmp/visual_review/rain_int.jpg)
  - also keelung__rain__i_port_hall_v, i_tunnel_inside_v
  - songshan__rain__i_hangar_v, which also shows rain streaks under its roof
- Likely cause: the weather fog/volumetric settings are global, with no indoor override or fog volume subtracted for interiors.

**M3. Shadow acne / striped shadows inside building shadows.**
- Images:
  - /tmp/shot_grid/taipei__noon__r02_00_n.jpg (bottom right), r02_00_e (bottom left) and r02_00_s, eye (0, 8.15, -500)
  - crop /tmp/visual_review/stripe_shadow.jpg
- The ground inside each building's shadow shows regular light/dark stripes.
- Likely cause: the directional shadow bias or normal bias is too low (acne), or there are gaps between stacked facade-band meshes that let light through in strips.
- Most visible from raised or rooftop views; not detected.

**M4. Hillside mesh pokes into the Keelung road tunnel.** The upper half of both tunnel walls shows the green hillside foliage texture instead of tunnel lining, between the white wall panels and the ceiling.
- Image: /tmp/shot_grid/keelung__noon__i_tunnel_inside_v.jpg, eye (-310, 1.65, 3) looking to (-220, 2, 0). Same at night and in rain.
- Likely cause: the tunnel walls are too low, or the hill terrain mesh intersects the tunnel volume.
- Flagged only as "flat".

**M5. Mirrors and glass with no reflections render solid black.**
- Taiwanese alley convex traffic mirror on an orange post: the face is a solid black disc.
  - /tmp/visual_stage3/clips_check/taipei_walk_lane_a_sheet.jpg
  - look_sweep.jpg (top left)
- A glass tower's shaded side is almost pure black at noon, much darker than other shaded walls.
  - /tmp/shot_grid/taipei__noon__g00_00_w.jpg and g00_00_n (left), (-500, 1.8, -500)
- Likely cause: a metallic=1, low-roughness material with no reflection probe, sky reflection or SSR, so it reflects black.

**M6. Placeholder box cars in New Taipei.** Red, grey and white wheel-less boxes with a black "window" slot stand in for cars. They look nothing like the Kenney CarKit cars used elsewhere.
- Images:
  - /tmp/shot_grid/new_taipei__noon__g01_01_n.jpg and _e (-282, 1.65, -64)
  - g02_00_e and g02_00_s (-157.25, 1.65, -139.25) (also /tmp/visual_review/nt_r02.jpg)
  - g02_01_e, g02_02_e and _s
  - tamsui__noon__g01_00_s

**M7. Map-edge void also appears on New Taipei's south side.** Beyond the boundary wall is a flat grey plane fading into a horizon band.
- Images: new_taipei__noon__r02_02_e.jpg and _s, eye (-157.25, 8, 60.75).
- This extends the known west/north void. I confirmed the known west/north edge (new_taipei r00_01_n/e/w at (-382, 8, -64)) and Keelung west (keelung r00_03_e/s/w at (-455, 8, 49)).

**M8. Eastern Taipei is a huge featureless concrete plain.** There are no props, roads or kerbs, only distant skyline.
- Images: taipei__noon__g04_00_*, g04_01_*, g04_02_*, g04_03_*, g04_04_* (x=500, z -500 to 500), g03_02_* at (250, 0), and g02_03/g02_04 partly. Same at night and in rain.
- It reads as unfinished if it is reachable. If it is out of bounds, it needs a boundary.

**M9. The stretched "window strip" facade is used widely, not just in the Keelung alley.** Buildings show big dark horizontal bands stretched across the facade.
- Images:
  - tamsui__noon__g02_00_*, g04_00_w, g05_00_*, r02_00_n/e/w (alleys around (-99, y, -63.5) and (51, y, -63.5))
  - keelung g03_03 alley (-65, y, 49), which is the known one
  - look_sweep.jpg rows 4 and 5 (New Taipei / Tamsui streets)
- In the Keelung alley the dark band also shows blurry reflected lamp blobs: keelung__noon__g03_03_s.jpg, r03_03_s.

**M10. The options screens do not scale with resolution.** At 1920x1080 and 2560x1080, the options panel is a small box in the top-left corner with roughly 8 px text. At 1280x720, the Graphics tab's "Apply changes" button is cut off below V-Sync.
- Images: /tmp/visual_stage3/ui_sizes/sheets/options_gameplay.jpg, options_graphics.jpg, options_audio.jpg, options_bindings.jpg, options_accessibility.jpg.

**M11. Main menu debug entries look broken.** At normal sizes, "Free Roam (debug)", "Framework demo" and "Taipei 101 (showcase)" are squeezed into tiny buttons with tiny text and overlapping borders. They sit between three identical "NEW GAME" slots and Options.
- Image: /tmp/visual_stage3/ui_sizes/sheets/main_menu.jpg, at 1280x720, 1920x1080 and 1680x1050 (not only GUI 1.5).

### LOW

- **L1. Riverbed / underwater spot in Tamsui.** One grid point is under water at noon: pitch black, with a murky ceiling and no visible water surface. If the player can wade or fall in, there is no underwater treatment.
  - Images: tamsui__noon__g01_01_n/e/s/w.jpg (see /tmp/visual_review/tamsui_g01_01.jpg).
  - Coordinates: (-192.56, -1.85, 30.06), with the ground at about y = -3.5.
- **L2. Streetlight lamp heads clip into shop signs.** A big yellow emissive lamp-head box cuts through a red shop signboard.
  - Image: new_taipei__noon__r02_02_w.jpg, at about (-165, 6, 60).
  - The head is also oversized relative to the pole.
- **L3. Songshan taxiway centreline is a raised 3D yellow bar** with a visible end cap, not flat paint.
  - Images: songshan__noon__g00_00_n.jpg (-220, 1.65, -75), g02_00_n (0, 1.65, -75), g04_00_n/s (220, 1.65, -75).
- **L4. Black untextured "desk" box in the lab office**, solid black in all conditions.
  - Image: taipei__noon__i_lab_office_v (foreground).
  - The lab lobby ceiling uses a rough rock/asphalt texture that reads as a cave: taipei__noon__i_lab_lobby_v.
- **L5. Inventory item icons are text placeholders** ("CAN", "H2O", "PIPE"). The stack counts overlap the icon edges, and the "Inventory" panel is empty.
  - Image: /tmp/visual_stage3/ui_sizes/shots/inventory__1920x1080.jpg (crop /tmp/visual_review/inv.jpg).
- **L6. Credits open with the title cut off** at the top, and the text is very small at 1280x720.
  - Image: sheets/credits.jpg.
- **L7. Turntable: crawler still stands upright for its attack** (attack_1 frames 0.18–0.88 s) in rows 4 and 13. This conflicts with the "fixed" note; the turntable may predate the fix, or the fix may not reach this code path.
  - Image: /tmp/visual_stage3/turntable/characters/infected_crawler/sheet.jpg.
  - The crawler's right hand also pushes into its tongue in the hand close-up.
- **L8. Penglai guard holds the rifle one-handed.** The left hand hangs off the gun, and the gun grip passes beside or through the hand in the close-up.
  - Image: /tmp/visual_stage3/turntable/characters/penglai_guard/sheet.jpg.
  - In the lab lobby it reads as a hunched figure: taipei__noon__i_lab_lobby_v at (392, 0, -58).
- **L9. Attack wind-up looks like a T-pose.** The player's and the infected's attack_1 frame at about 0.15 s has the arms spread straight out.
  - Image: /tmp/visual_stage3/turntable/characters/player_zhen_body/sheet.jpg, bottom row.
  - Likely an untrimmed first frame of the attack clip.
- **L10. Hard tree shadows in rain** (overcast scenes still cast sharp sun shadows).
  - Image: tamsui__rain__g02_01_w.
  - Related: a bright specular hotspot on the wet ground in keelung__rain__g02_00_n and noon g02_00_n at (-172.25, 1.65, -341).
- **L11. The "interior" shot for the Keelung crew office is taken outside the building.** This is a shot-config issue, so the office interior is unreviewed.
  - Image: keelung__noon__i_crew_office_v at (116, 1.65, -40).
- **L12. Keelung boundary hillside reads as a flat dark vertical wall** that fills the view.
  - Images: keelung__noon__g02_00_w (-172.25, 1.65, -341), g02_01_w, r02_00_w.

## Known items: confirmed or extended

| Known item | Verdict |
|---|---|
| Void beyond the map edge, New Taipei west/north and Keelung west | Confirmed. New Taipei south (M7) needs adding. |
| Pitch-black daytime interiors | Confirmed, with the day/night lighting pattern described in M1. |
| Untextured flat walls | Confirmed everywhere. |
| Tamsui beach sand flat | Confirmed (tamsui g00_*). |
| Keelung stretched window strip | Confirmed, and it is widespread (M9). |
| Wet ground as a flat mirror at night/rain | Confirmed (e.g. new_taipei night/rain, keelung rain). |
| Dash bar outside the windscreen | Still visible on drivable.sedan and drivable.delivery in turntable_vehicles.jpg, rows 1–2. |
| Crawler standing to attack | Still shown in the turntable (L7). |
| GUI 1.5 overflow | Confirmed. Separate overlap problems exist at normal sizes (H3, H4, M10, M11). |
| Primitive weapon models | Confirmed. The flashlight lens renders as a flat white unshaded disc. |

## Automatic flags I consider false positives

- **flat (159 flags):** Almost all are either the camera placed against or within about 1 m of a wall or container (e.g. tamsui g03_00_e, keelung g03_03_n, tamsui r02_00_s/n, keelung r03_03_n, new_taipei g00_01_n, g04_02_n), or plain-coloured walls and floors (the known untextured walls and beach sand). They are correct about flatness but say nothing new. Flat flags that sat on real issues: keelung tunnel (M4), lab office (H5), the New Taipei and Keelung map edge (known).
- **black (28 flags):** The keelung g03_03_s/r03_03_s type are walls, not darkness. new_taipei g00_01_n is the camera against a blue container. new_taipei i_south_tunnel_v is deliberate red emergency lighting. hospital_lobby and anhe_breakfast are dim but lit. True positives: trial lab, market rooms and MRT (known), tamsui g01_01 (L1), taipei g00_00_w (M5).
- **washed (7 flags):** tamsui g00 is bright sand (known). taipei g04_03 is the empty concrete edge; it is real, but the problem is the emptiness (M8), not exposure.
- **sparkle (6 flags):** taipei g02_02_w/s/e and keelung g04_03_n/e are crosswalk and lane paint or the market lanterns, so they are false positives. taipei g02_02_n hit the see-through car (H2) only by luck.
- **sky_hole (14 flags):** tamsui g04_00_n/w and new_taipei g04_02_n/e and g03_02_n are grey untextured walls mistaken for sky, so they are false positives. new_taipei r00_01_* and r02_02_*, and keelung r00_03_*, are real map-edge void (known, plus M7).
- **clips (pop 48, black 10, flicker 2):** All taipei_store_famiway events are caused by the scripted path walking straight through shelves and the fridge (frames 31–53 are inside geometry, so the frames go black and the "pop" happens when the camera leaves the shelf). Lane-dash pops in drive_keelung_rd, and the bench and tree-branch pops in approach_101 and turn_xinyi, are parallax.
  - Only approach_101 frame 81→82 (a white outline glint beside the street-lamp pole, events/taipei_approach_101_00_pop_f0082.jpg) looks like a real one-frame artefact, and it is minor.
  - No genuine pop-in or flicker was found.
- **Turntable "penglai_guard model centre 0.51 m from its origin":** A false positive; the rifle extends the bounding box forward.

## Missed by the detectors

H1 tree shadows without trees, H2 see-through car, H3 subtitle and HUD over modals (beyond the single HUD-number overlap), H4 HUD top-left text pile-up, H5 seam light leaks, M1 day/night lighting inversion, M2 indoor rain fog, M3 shadow acne stripes, M4 tunnel/hill clipping, M5 black mirror and glass, M6 box cars, M8 empty east Taipei, M10 options not scaling, M11 main menu debug buttons, L2 lamp/sign clipping, L3 raised centreline, L5 placeholder icons, the "Last save 1970-01-01" date, and L7–L9 character pose issues.
