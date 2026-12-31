# Installation

## Requirements

* **Godot 4.2.x, standard build** (not .NET). Developed and tested with **4.2.2-stable**.
  COGITO targeted 4.2.1. Newer Godot versions (4.3+) are untested; upgrading is a separate step
  (open a copy in the new editor, let it convert, run `tools/qa/run_checks.sh` with the new binary).
* Renderer: Forward+ (project default). Works headless for tests.
* Optional, for the tools: Python 3 (restructure/demo cleanup scripts) and bash (QA scripts).

## Open and run

1. Get the project (this folder or the `framework` branch of the repository).
2. Open Godot → **Import** → select `project.godot` → **Import & Edit**.
   The first import takes about a minute (≈1,400 assets). Errors about unknown classes during the very first scan
   can appear before the class cache exists; they disappear once the import finishes.
3. **F5** runs the main scene `demo/demo_main_menu.tscn` → choose a slot → the demo world.
   **F6** runs the open scene (e.g. `demo/demo_world.tscn` directly).
4. COGITO's original demo: open `modules/cogito_kit/demo_scenes/COGITO_MainMenu.tscn` and press F6.

Saves and settings go to the Godot user folder (`user://`), e.g.
`%APPDATA%\Godot\app_userdata\Cogito Framework` on Windows,
`~/.local/share/godot/app_userdata/Cogito Framework` on Linux,
`~/Library/Application Support/Godot/app_userdata/Cogito Framework` on macOS.

## Repository and upstream

* Upstream: https://github.com/Witoldinio/godot-Cogito (mirror of https://github.com/Phazorknight/Cogito),
  branch `main`, commit `600c7ba5a2178b4aee6794f36c72ceee87007a90` (COGITO beta 202403.24).
* This work lives on the branch **`framework`**; `main` is untouched. `git log main..framework` lists every change.
* The original LICENSE is unchanged.

## Starting your own game from it

Recommended: copy the project, rename it in Project Settings → Application → Config → Name, and keep your
game in a new folder (e.g. `res://game/`). Then decide which modules you need (see below) and set your own
main scene.

## Removing optional modules

Delete folders in this order, depending on what you want to keep:

1. `modules/cogito_kit` (the original demo; it uses every other module)
2. `modules/immersive_sim`
3. `modules/quests` **and** remove the line `CogitoQuestManager="*res://modules/quests/CogitoQuestManager.gd"`
   from the `[autoload]` section of `project.godot` (or Project Settings → Autoload)
4. `modules/wieldables`
5. `modules/inventory`

The framework and the neutral demo keep working with all of them removed; `tools/qa/check_core_only.sh`
verifies exactly that. Shared art in `assets/` that only modules used can be deleted afterwards if size matters.

## Running the QA suite (headless)

```
tools/qa/run_checks.sh  /path/to/Godot_v4.2.2-stable_linux.x86_64
tools/qa/check_core_only.sh /path/to/Godot_v4.2.2-stable_linux.x86_64
```

On macOS the path is `/Applications/Godot.app/Contents/MacOS/Godot`.

Logs go to `.qa_logs/`. A full run takes roughly 10 minutes. The first run does a cold import.
On Windows, run the scripts from Git Bash or WSL, or run individual steps directly:

```
godot --path . --import                                              # import, with a screen (tools/build/import_project.sh where there is none: a --headless import loses the models' levels of detail)
godot --headless --path . res://tools/qa/check_project.tscn          # parse + load everything
godot --headless --path . res://tools/qa/test_runner.tscn -- res://tools/qa/tests/test_player_movement.gd
```
