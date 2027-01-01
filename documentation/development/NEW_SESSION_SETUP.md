# Starting a new session from a checkpoint

**Purpose:** everything a new conversation (a new AI session) needs to carry on from a checkpoint ZIP: what is in the ZIP, what to install, the commands used every package, and the way of working the user expects. Written at checkpoint 0111 (D-123); keep it current when a tool or habit changes.

## 1. What the ZIP holds

The checkpoint ZIP holds the whole project as it stands: `EscapeFromTaiwan/` is the project root. It includes every tool used to build, test and document it:

| What | Where |
|---|---|
| The game | `game/`, `framework/`, `modules/`, `taipei101/`, `assets/`, `addons/`, `project.godot` |
| Documentation | `documentation/`: start with `progress/NEXT_SESSION_HANDOVER.md`, `project/CURRENT_PROJECT_STATE.md`, `project/PROJECT_DECISIONS.md` |
| Work package generator | `tools/wpgen/` (data `wp_data_*.py`, `render.py`) |
| Tests and QA | `tools/qa/` (`qa.sh`, `run_checks.sh`, `stress_test.sh`, `run_some.sh`, `qa_full.sh`, `tests/`, `shots/`) |
| Checkpoint tool | `tools/checkpoint/make_checkpoint.py` |
| Voice script and generator | `game/audio/voice/voice_lines.csv`, `tools/voice/generate_voice.py` |
| Sign font | `tools/fonts/make_signage_font.py`, with its source font `tools/fonts/source/NotoSansTC-Bold.otf` (SIL OFL 1.1) |
| Icons, sounds | `tools/items/make_store_item_icons.py`, `tools/audio/make_gunshot.py` |

**Not in the ZIP:**
- **Git history:** about 1.7 GB, too big to carry. The history of decisions and changes is in `documentation/progress/CHANGELOG.md`, `DEVELOPMENT_LOG.md` and `project/PROJECT_DECISIONS.md`. A new session starts a fresh repository: `git init && git add -A && git commit -m "Checkpoint NNNN"`.
- **Godot's import cache (`.godot/`):** rebuilt by the first import.
- **The voice models:** large downloads, see section 2. Only needed to add or change spoken lines; the voiced `.ogg` files are in the ZIP.

## 2. Setting up the machine

Steps 1 to 5 are for Linux: up to checkpoint 0265 the project was built in a Linux container with 2 cores and no GPU. Since 0266 it is also built on a Mac (D-305); see "On a Mac" below.

1. **Godot 4.2.2 (stable, standard, Linux x86_64):** from `https://github.com/godotengine/godot/releases/tag/4.2.2-stable`. Put it on the PATH as `godot`, or set `GODOT=/path/to/Godot_v4.2.2-stable_linux.x86_64`. The scripts use `$GODOT`, else `godot`.
2. **First import** (from the project root): `godot --headless --editor --path . --quit-after 3000`. Run it twice after adding a script with a new `class_name`.
3. **Python 3 with:** `pip install pillow numpy fonttools`. Pillow is used for icons and picture sheets, numpy for the generated sounds, fonttools for the sign font.
4. **Pictures (rendering without a GPU):** Mesa's Vulkan software driver (lavapipe) and Xvfb. On Debian/Ubuntu: `apt install mesa-vulkan-drivers xvfb`. Render with:
   `VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution 1280x720 res://tools/qa/shots/<name>.tscn -- /tmp/<out>`
5. **Voices** (only to add or change lines): run `tools/voice/setup_voice_tools.sh`. It installs the Python packages (sherpa-onnx 2.0.4, soundfile, opencc-python-reimplemented, numpy) and ffmpeg with rubberband. It downloads and unpacks the three models from the sherpa-onnx releases on GitHub (Kokoro v1.0 and v1.1, SenseVoice; about 870 MB) into `~/tts`, or `$EFT_TTS_HOME`. `--check` only reports what is present. Tested at 0112: a fresh download into an empty folder, and a line regenerated from it. On a Mac the same script puts a Python of its own, an ffmpeg with rubberband and Rhubarb (the lips) into that folder; in every new terminal `. ~/tts/env.sh` first. Set up on the owner's Mac on 2027-01-01.

### On a Mac (D-305)

- **Godot:** 4.2.2 in `/Applications`; pass `/Applications/Godot.app/Contents/MacOS/Godot` to the scripts. The other programs the scripts use are part of macOS, except `timeout` (Homebrew's coreutils) and `ffmpeg` (films only).
- **Work in a copy.** Run Godot in a copy of the project (`rsync -rc --exclude .git --exclude deliveries`) and with `HOME` set to a throwaway folder, so that neither the owner's saves nor the project's files are touched.
- **Import with a window:** `tools/build/import_project.sh <godot>`. `--headless --import` loses the levels of detail (KI-083).
- **Pictures and films** need no Xvfb: `tools/qa/visual/drawn.sh <WxH> <godot> <arguments>` opens a window that takes neither the keyboard nor the front (`quietly.sh`, `hands_off.gd`), for the owner may be using the machine.
- **Tests:** `LANES=4 GODOT=<godot> tools/qa/qa.sh quick test_eft_<x> ...` on 8 cores. Nothing else heavy beside it: with four lanes, three films filled the memory and the disk with swap (16 GB).
- **Commits:** the repository refuses messages with a "Co-authored-by" line; leave it out.
- **Case matters on Linux, not on a Mac:** `assets/Textures`, not `assets/textures`.
- **Mac app:** (Python with Pillow) `python3 tools/build/fetch_templates.py --only macos.zip version.txt`, then `python3 tools/build/build.py --godot <godot> --platform macos`.

## 3. The commands of every package

| Task | Command (from the project root) |
|---|---|
| One or a few tests | `tools/qa/run_some.sh test_eft_act2_daan test_eft_mrt_station`. The summary goes to `/tmp/some.log`, each test's output to `/tmp/t_<test>.log`. |
| Builds (WP-099, WP-151) | Install Godot's 4.2.2 export templates with `python3 tools/build/fetch_templates.py` (about 360 MB of the 895 MB `.tpz`, by HTTP ranges, CRC checked: `linux_release.x86_64`, `windows_release_x86_64.exe`, the debug pair and `macos.zip` into `~/.local/share/godot/export_templates/4.2.2.stable/`; `--release` skips the debug pair). The Windows exe's icon needs `pip install pefile pillow --break-system-packages` (D-214); redrawing the icon and splash (`tools/branding/make_branding.py`) needs `cairocffi`. Then `python3 tools/build/build.py --godot godot --platform all`: it must end with `BUILD: OK` (the Linux build's smoke run included). |
| A group of tests (WP-097) | `tools/qa/run_plan.sh act4` (`--groups` lists them, `all` runs every group). A new test goes into a group in `tools/qa/test_plan.json`; then `godot --headless --path . res://tools/qa/plan/write_test_matrix.tscn`. |
| Load test | `tools/qa/stress_test.sh godot <test> 6 3`: 18 runs, 3 at a time, each lane with its own `user://` (since 0115). Logs in `.qa_logs/stress_<test>/`. |
| The check schedule (WP-199) | `tools/qa/qa.sh quick [tests of what changed]` after every package, `periodic` (the full QA) only when the owner asks (D-307), `release` before a release. |
| Full QA (D-096) | `tools/qa/qa_full.sh <checkpoint> <the package's test>`. It runs in the background (about 125 minutes) and writes `/tmp/qa_<n>.log` and `/tmp/stress_<n>.log`, which ends with FINISHED. If a session is cut off mid-run, run the tests the log has not reached with `run_some.sh`. |
| Pictures | A script in `tools/qa/shots/` (one per site or stage), rendered as in section 2.4. Look at every picture: the user wants a picture check each package. |
| Work package files | Edit or add `wp(...)` in `tools/wpgen/wp_data_c.py`, then `rm documentation/work_packages/*.md && python3 tools/wpgen/render.py documentation`. It prints "ok <count>" and also writes the register and the dependency map. |
| Sign font | `python3 tools/fonts/make_signage_font.py` (the source font in the repo is the default), after adding characters to any `*signage.json`, then reimport. |
| Voice lines | Add rows to `voice_lines.csv`, then: `python3 tools/voice/generate_voice.py --verify`, `--check`, and `--script-md documentation/design/VOICE_SCRIPT.md`. |
| Checkpoint | `VK_ICD_FILENAMES=... python3 tools/checkpoint/make_checkpoint.py --number N --godot $GODOT`. It must print "RESULT: VERIFIED". Never reuse a number. |

## 4. The way of working (what the user expects)

- **The user says "next":** build the next work package or stage in roadmap order (`NEXT_SESSION_HANDOVER.md` names it).
- **Each package:**
  1. Inspect first.
  2. Implement, then test.
  3. Do a picture check.
  4. Update the docs and the generator entry.
  5. Commit and push.
  6. Send the pictures and a short report. A checkpoint ZIP, the Mac app and the full QA only when he asks (D-307).
- **The docs each package touches:**
  - `documentation/project/PROJECT_DECISIONS.md`: a D-number and an ACCEPTED row.
  - `documentation/progress/CHANGELOG.md` and `DEVELOPMENT_LOG.md`.
  - `documentation/progress/NEXT_SESSION_HANDOVER.md`.
  - `documentation/project/CURRENT_PROJECT_STATE.md`.
  - `documentation/project/TECHNICAL_ARCHITECTURE.md` (a row per system).
  - `documentation/roadmap/MASTER_ROADMAP.md` (the counts and the next step) and `DEVELOPMENT_PHASES.md`.
  - `CHECKPOINT_MANIFEST.md`.
- **Testing rhythm (D-307):** each package runs its own tests and the related ones. A full QA runs only when the user asks.
- **Never invent results:** report what ran, what failed and what was fixed. Say plainly what was not run.
- **Don't** overwrite existing work, reorganise without a compelling reason, or edit `modules/cogito_kit`.
- **Commit messages** end with the attribution lines the session gives.
- **Rules learnt the hard way** are in `documentation/development/DEVELOPMENT_RULES.md`:
  - navigation openings of at least 2.25 m by 1.6 m;
  - Layers partitioning for multi-storey stairs;
  - moving bodies outside navigation regions;
  - the graphics audit's 5 mm rule;
  - and others.

- **New assets (D-169):** record every new model, texture, image, sound or font in `assets/licenses.json` (and `assets/LICENSES.md`); `test_eft_licensing` fails on any media file outside the register. Then refresh `CREDITS.md`: `godot --headless --path . --script res://tools/licensing/write_credits.gd`.

## 5. Where the story stands

Read `documentation/design/NARRATIVE_BIBLE.md` (the approved story) and the Act 2 plan in `documentation/work_packages/WP-076.md`. Act 1 is complete (WP-071). The story directors are:
- `game/story/act1_director.gd`;
- `game/story/act2_director.gd` (stages run from mission flags in `game/missions/act2/`).
