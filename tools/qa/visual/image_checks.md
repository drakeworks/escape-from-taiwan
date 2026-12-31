# Shot grid and image checks (WP-193 stage 2)

Two tools that turn "look at the game" into a repeatable, rankable pass:

- `shot_grid.gd` / `shot_grid.tscn` renders the same systematic views of every region on every run.
- `image_checks.py` scores every image for seven kinds of visual fault and ranks the flagged ones on contact
  sheets for a human or AI reviewer, plus a random sample of the unflagged ones to check for misses.

Neither changes game content. Both are deterministic: the views come from the region data and fixed rays, and
the sheets from a fixed seed, so two checkpoints' folders compare file by file (`--previous`).

## Running

```sh
# Render (software Vulkan under xvfb; one Godot at a time on the QA box). Full run: about 75-90 min.
VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json timeout 6000 \
  xvfb-run -a -s "-screen 0 1280x720x24" \
  godot --path . --resolution 1280x720 res://tools/qa/visual/shot_grid.tscn -- /tmp/shot_grid
#   --only taipei[,keelung]   regions (taipei keelung new_taipei songshan tamsui)
#   --quick                   double grid spacing (~1/4 of the grid), half the curated interiors, one store view
#   --res 640x360             image size (default 640x360; the window is resized to it)
#   --no-grid / --no-interiors, --max <n> (stop after n images: probing)

# Check (Python 3, numpy, OpenCV: pip install opencv-python-headless --break-system-packages)
python3 tools/qa/visual/image_checks.py /tmp/shot_grid                         # -> /tmp/shot_grid/checks/
python3 tools/qa/visual/image_checks.py /tmp/shot_grid --previous /tmp/shot_grid_last   # + regression
python3 tools/qa/visual/image_checks.py /tmp/shot_grid --self-test             # prove every detector
python3 tools/qa/visual/shot_grid_sheets.py /tmp/shot_grid                     # contact sheets again
```

Outputs of the render: `<region>__<condition>__<view>.jpg`, `manifest.json` (per image: file, region,
condition, view, kind, eye, look, fov, pitch, hour, weather, ms) and `sheets/<region>__<condition>.jpg`.
Outputs of the checks (in `<dir>/checks/`): `flags.json` (every image's scores and details, ranked), `flags.md`
(counts per detector and the ranked flagged list), `flagged_sheet_<n>.jpg` (24 per sheet, ranked, each with a
box round what fired), `sample_sheet.jpg` (24 unflagged images, seed 193), and with `--self-test`
`self_test.md` + `self_test_sheet.jpg`.

## The views

| kind | where | headings | conditions |
|---|---|---|---|
| grid `gXX_YY` | every SPACING m over the region's `map_rect` (RegionDefinition), serpentine order | n e s w, 3.6 deg down, eye 1.65 m | noon; every 3rd point also night + rain (two opposite headings, alternating pairs) |
| raised `rXX_YY` | the RAISED densest grid points (16 rays at 3 m, 30 m long, most hits), 2.5 spacings apart, 8 m up | n e s w, 15 deg down | noon (4), night + rain (2) |
| interior `i_store_<id>` | every `StoreInstance` (FamiWay, 7GO, ...) from its layout: from the door looking in, from the back looking out | 2 | noon, night, rain |
| interior `i_<name>` | curated rooms (INTERIORS in shot_grid.gd, taken from the region shot drivers): hospital, lab, MRT, market, Anhe, Xinyi South commercial/apartment, Keelung tunnel/port, Songshan terminal/hangar, Yonghe, Zhonghe industrial, the south | 1 | noon, night, rain |
| probe `probe_e0`, `probe_e45` | the bare sky from 500 m under the region, level and 45 deg down | - | each condition (not checked; the sky_hole reference) |

Grid points are snapped to walkable open ground: a ray down from 400 m; the topmost surface must face up
(normal.y >= 0.8), have no floor more than 2.2 m under it above y -2.5 (it would be a roof or a deck; the MRT
is below -2.5), nothing over it (an arcade, a building without a roof collider), no wall within 0.6 m at eye
height. A failing point tries eight nudges (0.17 / 0.35 of the spacing), then is dropped and counted.

Conditions: noon = 12:00 clear; night = 21:00 clear; rain = 12:00 rain, wetness 1. The QA harness's switches
are set (TaipeiRegion.story_clock off, directors and missions off, no infected, god mode); TravelExits are
stopped and the player's collision layers cleared, so no trigger, ambush or exit fires as the camera jumps.

Cost: settling after a move runs frames with the render loop off (streaming and loading need frames, not
drawing) plus SETTLE_S (1 s) of real time, because Taipei's street-lamp pool (T101Life, 0.4 s timer) and the
hospital's and market's polls run on timers: without it, the first WP-193 run drew night views with the lamps
still at the last place and interiors with the last place's light (the regression check between two runs found
it). The first view after a move or light change draws two frames, the other headings one. Measured on the
2-core llvmpipe box at 640x360 with other Godot jobs sharing it (load 3-6): grid image median 2.1 s (1.3 s in
Songshan/Tamsui, 1.9-2.9 s elsewhere), interiors 3-7 s (three light changes each), region load 15-36 s. The full
run (625 images incl. 30 probes) took about 60 min: Taipei 26 min, Keelung + New Taipei 25, Songshan + Tamsui 9.

Determinism: two Songshan runs of the same build give SSIM 1.000 median, 0.966 at worst (rain streaks), no
regression flag. Known nondeterministic content: the hospital's flickering emergency lights (i_hospital_ward_8f),
and whatever else animates on real time.

## Detectors

Scores are measure / limit, so 1.0 is the flag line and the ranking compares across detectors. Images are
640x360 JPEG (q 90); limits are set for that.

1. **magenta**: pixels with R, B > 150, R-G and B-G > 90, |R-B| < 50 (pure-ish magenta, not neon pink), opened
   2x2; the largest 8-connected cluster as a share of the frame against 0.0004 (~90 px). Missing textures and
   failed shaders are magenta in Godot. Neon signs at night are the likely false positive (check the box).
2. **black**: at 160x90, grey < 10, closed 3x3; the largest black region and the mean. Day (noon, rain): region
   0.30 or mean 22; night: region 0.80 or mean 4. Catches unlit interiors, a camera inside a wall, culled or
   inside-out geometry, a dead frame.
3. **washed**: share of pixels clipped in all channels (>= 250) against 0.08, or a frame with no darks
   (2nd percentile > 95 and median > 175). Catches blown highlights, over-bright albedo (pure white paint),
   exposure faults, white fog.
4. **flat**: 8x8 blocks with grey std < 1.0 (and mean 22-248: black and clipped belong to 2 and 3), joined into
   regions only where neighbouring blocks have the same colour (within 4 levels), so a grey wall in front of a
   flat sky is its own region. Regions that are sky (reach the top edge, mostly above the horizon) or lie wholly
   above the horizon (distant backdrop, hills) are left out. The largest region against 0.04 of the frame.
   Catches untextured walls and ground, missing albedo textures, a texture far too magnified.
5. **sparkle**: in the band from 2 px under the horizon (from the camera's pitch and fov) to 10% of the frame
   further down (the far ground), the share of pixels whose grey differs from its 3x3 median by more than 14
   (speckle: isolated pixels, not edges, which a median keeps). Score = min(share / (3 x the median of its
   region, condition and kind (at least 0.008)), share / 0.025). Laplacian variance of the band is reported too.
   Missing mipmaps (KI-059: Keelung's hillside) make distant textures alias into exactly this speckle.
   Interiors are not checked.
6. **sky_hole**: the sky probes give the exact colour the sky shows at every elevation below the horizon
   (ProceduralSky's ground half, azimuth-independent): Lab median per 0.5 deg bin. In every image, pixels on rays
   more than 8 deg under the horizon (near ground: fog cannot make geometry sky-coloured there) whose colour is
   within 4.5 Lab of the probe's at that elevation and as smooth as sky (5x5 grey std < 1.3), opened 3x3; the
   largest region against 0.004 of the frame. Catches holes in the ground, missing terrain or road pieces, gaps
   at a region's edge, backface-culled floors. Not made where the expected colour is darker than L 15 (night:
   cannot be told from dark ground).
7. **regression** (with `--previous`): per matching file name, SSIM of the grey image at 320x180 (limit 0.70,
   rain 0.55: rain streaks differ every run), mean abs difference (22), and the changed area: the share of
   pixels at 160x90 (blurred) that moved by more than 25 levels (0.03). The box is the largest low-SSIM region.
   Missing and new files are listed.

## Proving the detectors (`--self-test`)

The self-test picks up to six clean bases (noon grid views from different regions with a sky probe and every
score < 0.8), plants one fault per detector in each, JPEG-encodes the result as the renderer's output would be,
and checks that the detector fires on every plant and on none of the clean bases (for regression: plant vs
base, and a re-encode of the base vs the base). Plants: a 24x18 magenta block; the left 60% at 3%; the whole
frame at 5%; exposure x1.6 +90; a flat grey 140x100 wall across the horizon; +-55 salt-and-pepper speckle on half
the pixels of the far band; an ellipse of the probe's sky colour (per elevation) in the lower ground; the sky's
corner pasted over the centre. Results go to `self_test.md` and `self_test_sheet.jpg`; exit code 1 on a failure.

## Reading the results

Open `flags.md` and the flagged sheets first: each thumbnail names the file and the detectors with scores and
draws a box round what fired. Then look over `sample_sheet.jpg` for faults no detector caught (add a detector or
lower a limit when one is found). Known false positives: neutral-grey untextured walls low in the frame match the
sky's ground colour (sky_hole fires together with flat: the box is on a wall, so it is a flat-wall finding),
busy streets (trees, cars, dashed lines) just under the horizon (sparkle, scores near 1), wet roads at night and
in rain (flat, hence the 0.10 limit there), pure white road and runway paint (washed: real, if minor), neon at
night (magenta). Flat fires often in this game: most building faces are untextured colour; the ranking puts the
largest first.

## The light in the shot grid (0249)

`shot_grid.gd` draws `SKY_FRAMES` cheap frames after each change of hour: the sky's light is spread over many frames,
and without them a noon picture was lit by the night before. Pictures from checkpoints before 0249 look darker at noon
than the game is, and a `--previous` run against them flags everything.
