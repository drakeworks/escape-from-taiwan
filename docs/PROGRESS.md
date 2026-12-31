# Progress record

Status of each phase of the brief, how it was verified, and what is left. Test runs used Godot
4.2.2-stable headless on Linux (dummy renderer: no pixels are drawn, so visual quality was not checked).

## Phase status

| Phase | Status | Evidence |
|---|---|---|
| 1 Inspect & assess | Done | `docs/ASSESSMENT.md` (written before any change) |
| 2 Safe working copy | Done | Branch `framework` on a clone; `main` untouched; upstream commit recorded; LICENSE unchanged; every change in `CHANGELOG.md` |
| 3 Retain core systems | Done | Player, interaction, components, save/load, scene management, UI, input, audio, attributes, footsteps kept in `framework/` |
| 4 Remove game-specific coupling | Done | Inventory, wieldables, quests, stealth/sanity, demo content are modules; core-only check passes |
| 5 Modular architecture | Done | `ARCHITECTURE.md`; dependency rule enforced by `tools/qa/check_core_only.sh` |
| 6 Open-world foundations | Done (foundation level) | World root, sections, streamer, terrain, environment, navigation, pooling, LOD, distance activation — tested |
| 7 Player & camera | Done | Movement + camera tests |
| 8 Interaction | Done | Interaction test |
| 9 AI | Done (foundation level) | AI test |
| 10 Save/load | Done | Save/load, restart and streaming tests |
| 11 Demo | Done | `demo/` (main menu, streamed world, interior) |
| 12 QA | Done | Results below |
| 13 Documentation | Done | README, ARCHITECTURE, SYSTEMS, INSTALLATION, DEVELOPMENT_GUIDE, CHANGELOG |

## Last QA run

`tools/qa/run_checks.sh` (full project):

* Import: 0 errors. Script parse + resource load: all scripts, scenes and resources load, 0 failures.
* Every scene in `tools/qa/scenes_to_run.txt` runs 600 frames with 0 errors: the 3 demo scenes and all
  6 COGITO kit scenes (including `COGITO_01_Demo`, which did not load upstream).
* Functional tests — 12 files, 220 checks, all passing:

| Test | Checks | Covers |
|---|---|---|
| test_player_movement | 29 | gravity, landing signal, walk speed, sprint + stamina, jump, CAN_JUMP toggle, crouch colliders, stairs, mouse look + pitch clamp, settings resource |
| test_camera | 19 | first/third person, body render layer, zoom (arm and FOV), spring-arm wall collision, ray alignment, no toggle while paused |
| test_interaction | 29 | detection, prompts, distance, switch, feedback signal, carry/drop, readable UI + menu close, button → pool, locked door without item system, door open/close |
| test_save_load | 30 | transform/pitch, attributes by name, switch state, persistent objects without duplicates, global state, environment & streamer providers, two slots, cross-scene load, v1 fallback, delete |
| test_save_restart_1/2 | 6 | save in one process, load in a fresh process (upstream bug 2) |
| test_scene_transition | 11 | transition zones, connectors, attributes and objects kept across scenes both ways, temp reset |
| test_streaming | 16 | load/unload by distance, signals, section state through unload and through save/load, hysteresis, scene-level save excludes section objects |
| test_ai | 15 | runtime navmesh bake, registry, Idle→Wander, path around obstacle, arrival, locomotion animator, follow/stop, distance sleep/wake |
| test_world_systems | 29 | object pool, LOD ranges, terrain collision accuracy, time of day/sun, environment zone push/pop, state machine, entity registry, physics layer helpers |
| test_menus_settings | 16 | pause menu, options saved to options.cfg and applied on resume, save from pause menu, back to main menu, new game |
| test_cogito_kit | 20 | modules after decoupling: InventoryPlayer, pickup, inventory UI, inventory/quests/wieldables providers, equip wieldable, carry blocked while wielding |

`tools/qa/check_core_only.sh` (modules deleted): 0 references to `res://modules` in the core; 104 scripts,
60 scenes, 29 resources load; demo scenes run with 0 errors; the 11 core test files (200 checks) pass.

## Not verified here (needs a machine with a display)

* Visual result: lighting, materials, shadows, HUD layout, menu look, third-person framing, LOD transitions.
* Real mouse/keyboard/gamepad feel (tests inject actions and events).
* Audio output.
* Save screenshots (the headless renderer cannot read back the screen).
* Performance on target hardware.

Recommended first manual pass: run the demo, walk to each section, try V and the mouse wheel, carry a box,
read the notice, press the button, enter the interior, save in the pause menu, quit, load from the main menu.

## Known limitations / next steps

* Third person is "over the shoulder": the body turns with the camera. A free orbit camera with
  movement relative to the camera is a natural next extension (`get_move_input()` + a rig that doesn't rotate the body).
* Streaming is distance-based with whole-scene sections; no LOD for whole sections (e.g. low-poly proxies when
  unloaded) and no per-section navigation linking yet (AI stays within the hub's navmesh in the demo).
* Objects stay with the section they were created in; moving objects between sections is not handled.
* The player controller is still COGITO's single large script (with hooks); a state-machine version is possible
  later but was not worth the risk to the tuned movement now.
* Godot 4.3+/4.4 upgrade not done (4.4 adds `.uid` files for scripts; run the QA suite after converting).
* v1 (COGITO) saves don't carry inventory/quests into v2.
* `SafezoneComponent` (immersive_sim) is broken upstream and unused.
