# Visual audit, stage 3 (WP-193): motion, models, UI sizes, real GPU

Four tools that find graphics faults a single screenshot cannot show. Each writes pictures and a machine-readable
report, and each has a self-test that plants a known fault and checks that the tool finds it.

Software rendering (no GPU):

    R="VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json xvfb-run -a -s"

Run one Godot process at a time. A region loaded in Godot takes about 2.5 GB of memory.

## 1. Clips: camera paths in motion (`clips.gd`, `clips_check.py`)

    $R "-screen 0 1280x720x24" godot --path . --resolution 640x360 --fixed-fps 12 \
        res://tools/qa/visual/clips.tscn -- /tmp/visual_stage3/clips --fps 12 --seconds 8 [--only taipei,keelung/drive_road]
    python3 tools/qa/visual/clips_check.py /tmp/visual_stage3/clips --out /tmp/visual_stage3/clips_check
    python3 tools/qa/visual/clips_check.py --selftest /tmp/visual_stage3/clips/taipei_walk_lane_a

- **Paths.** Taipei: `walk_lane_a`, `drive_keelung_rd`, `turn_xinyi_rd` (360 degrees on the spot),
  `store_famiway` (into the Famiway and out again), `approach_101`, and `store_auto` (the first store found). Other
  regions are framed from their own data, as the look sweep does: `walk_arrival`, `turn_arrival`, `drive_road`
  (the first dressed road) and `store` (the first store).
- **Setup.** The HUD is hidden, the infected are gone, the weather is clear, the hour is fixed (11:00 by default)
  and day/night is stopped. The player is moved with the camera, so streaming and culling follow.
- **Deterministic time.** `--fixed-fps N` advances the game's clock by exactly 1/N per frame, however slow the
  renderer is. `--fps` must match it. The world settles between clips with drawing off
  (`RenderingServer.render_loop_enabled`).
- **Output.** `<region>_<clip>/f_NNNN.jpg`, `poses.json` (eye, look-at and fov per frame), `<region>_<clip>.mp4`
  (ffmpeg, `-preset veryfast`) and `clips.json`.
- **How the checker works.** For each pair of frames, the previous frame is warped onto the current one, so that
  the camera's own motion cancels out. When the eye did not move (a turn), the warp is the exact rotation
  homography from `poses.json`. Otherwise it is dense optical flow (OpenCV DIS). What is left over is measured on
  16 x 16 blocks, with an allowance for texture.
  - `pop`: a block that changes sharply at frame t but is quiet at t-1 and t+1, so it came and stayed. Its new
    content must also not be found nearby in t-1 (template match), which rejects flow failures on thin poles.
  - `flicker`: a block whose residual stays high while its sign alternates for at least 4 frames in a row.
  - `global`: over 35 % of the frame changes at once.
  - `frozen`: the picture did not change although the camera moved.
  - `black`: a black frame.
- **Report.** `clips_check.md` and `clips_check.json`. Each event gets a strip under `events/`
  (previous frame aligned | frame | next | residual heat), and each clip gets a contact sheet `<clip>_sheet.jpg`
  of its worst moments. Tuning options: `--pop-min` (default 45) and `--flicker-run` (default 4).
- **Self-test.** `--selftest <clean clip>` copies the clip four times and plants a fault in three of the copies:
  - a 36 px crate that appears at the middle frame and then moves with the scene;
  - a 32 px block that darkens every other frame for 10 frames;
  - a repeated frame and a black frame.

  It passes when each plant is found where and when it was planted and the clean copy is quiet there.

## 2. Turntable: every model on its own (`turntable.gd`)

    $R "-screen 0 1280x720x24" godot --path . --resolution 480x480 res://tools/qa/visual/turntable.tscn -- \
        /tmp/visual_stage3/turntable [--tile 480] [--kinds characters,weapons,vehicles] [--only brute] [--no-poses]

- **Characters.** Zhen's body (the player scene in third person), the infected scenes with each settings file
  (walker and `variants/*`), the survivor, the Penglai guard, the bare humanoid NPC, and every catalog
  `character.*` as a bare model.
- **Weapons and held items.** Every catalog `weapon.*`, the first-person arms, and the wieldable pickups.
- **Vehicles.** The drivable sedan, delivery truck and scooter, and every Kenney Car Kit model at its street length.
- **Shots.** Each subject stands alone on a grey floor under a key, fill and rim light:
  - 8 angles (0 degrees is its front, -Z);
  - close-ups: a character's head and hands (from the skeleton's bones), or each end of a weapon or vehicle;
  - for characters, the walk, run and attack_1 clips at 20, 45 and 70 % of their length.

  AI, physics and animation are stopped. Poses are set by seeking, and props on bones are moved by hand.
- **Output.** `<kind>/<subject>/*.jpg` plus `sheet.jpg`, one sheet per kind `turntable_<kind>.jpg` (a row per
  subject, listed in `turntable_<kind>.txt`), and `manifest.json`. For each subject the manifest gives its size,
  lowest point, placeholder state, missing required clips and flags: height outside 1.45-2.3 m, feet not on the
  floor, a model off its origin, or nothing drawn.

## 3. UI sizes: every screen at every window size (`ui_sizes.gd`)

    $R "-screen 0 2560x1440x24" godot --path . --resolution 1280x720 res://tools/qa/visual/ui_sizes.tscn -- \
        /tmp/visual_stage3/ui_sizes [--only hud,inventory] [--configs 1280x720,2560x1080] [--selftest-only]

- **Screens.**
  - Menus: the main menu, each Options tab and the credits.
  - In Taipei (a new game): the HUD with an interaction prompt, a long hint and a subtitle; the inventory; the
    map; the journal's Standing, Routes and Notes pages; pause; the workbench (crafting); the sleep menu; the
    household board; the clerk's dialogue and trade; the serum bench; the death screen; and the end card (first
    and last page).
- **Sizes.** 1280x720, 1920x1080, 1680x1050, 2560x1080, 1280x800, and the largest GUI scale (Options, 1.5) with
  large subtitles (Accessibility) at 1280x720 and 1280x800. The game has no separate text-size option: the GUI scale
  and the subtitle size are its largest-text settings.
- **Checks.** Every visible Label, RichTextLabel and Button is checked for:
  - `text_cut`: text wider than its box, clipped or trimmed;
  - `lines_cut`: wrapped lines not shown;
  - `outside_window`: a control past the window's edge;
  - `spills_parent`: a control out of its panel or container;
  - `overlap`: two text boxes on each other in the same layer.

  The 3D view is drawn at a quarter size (`scaling_3d_scale`) to keep software rendering quick. Layout does not
  depend on it.
- **Output.** `ui_sizes.md` (one line per node and fault, with the sizes and screens it shows at) and
  `ui_sizes.json`. Screenshots are in `shots/<screen>__<size>.jpg` with the faults boxed (red: text cut;
  orange: lines cut; magenta: outside the window; yellow: out of its panel; cyan: overlap). Each screen has a
  contact sheet in `sheets/<screen>.jpg`.
- **Self-test.** This runs first. A test-only CanvasLayer built by the tool holds:
  - a clipped label;
  - a label past the right edge;
  - two overlapping labels;
  - a wrapped label with lines cut off;
  - a label that fits.

  `SELFTEST PASS` means the four faults were found and the fitting label raised nothing. The exit code is 1 on FAIL.

## 4. Real GPU on the owner's Mac (`mac_capture.sh`, `mac_capture.md`)

    bash tools/qa/visual/mac_capture.sh [--with-clips] [--with-ui] [--res 1920x1080]

The script runs the look sweep, the shot grid (`--quick`, if the checkpoint has it) and the turntable at 1920x1080
on the Mac's GPU. It then zips them, with the logs and a note of the machine, to
`~/Desktop/eft_gpu_capture_<date>.zip`. It finds Godot from `$GODOT`, Godot.app in /Applications or ~/Applications,
or `godot` on the PATH. It works with /bin/bash 3.2 and zsh. Plain instructions for the owner are in
`mac_capture.md`.
