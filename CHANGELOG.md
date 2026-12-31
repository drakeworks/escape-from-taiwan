# Changelog

All changes relative to COGITO beta 202403.24, upstream commit `600c7ba` (branch `main`).
Work is on branch `framework`. Nothing was deleted without being documented here; every COGITO system is
still present, either in `framework/` or as an optional module.

## [0.2.0] — Taipei 101

Branch `taipei101`. New level in `taipei101/`; see `taipei101/README.md`.

### Added
* Taipei 101 level, with every dimension coming from `T101Spec`:
  * procedural tower, podium and Xinyi District (named neighbours, roads, hills)
  * 106 streamed storeys, B5–101RF
  * 20 public lifts with real zoning (observatory lift 1,010 m/min)
  * mall with working escalators, and the B2–B5 car park
  * office floors configured in JSON
  * sky lobbies, the conference floor, restaurants, observatories and the 91F outdoor deck
  * Skyline 460 terrace and the tuned mass damper
  * day/night lighting with the colour of the day
  * pedestrians, signal-controlled traffic and parked cars
* Main menu `extra_entries` option (`MainMenuController`); the demo menu lists Taipei 101.
* Free-orbit third-person camera mode (`PlayerCameraController.CameraMode.ORBIT`, `enabled_modes`), with
  player hooks `look_input_handler` and `move_reference` (`PlayerController.get_move_basis()`).
* Input actions `t101_time_next` (T), `t101_time_cycle` (Y) and `t101_skip` (X); physics layer 6 "Lifts";
  shader globals `t101_night`, `t101_wash`, `t101_crown` and `t101_modules`.
* Occlusion culling enabled in project settings.
* QA: `test_camera_orbit` and `test_t101_*` (level, lifts, mall/parking, offices, upper floors, life).

## [0.1.0] — Framework foundation

### Project structure
* Moved every file from `COGITO/` into `framework/` (core), `modules/` (optional gameplay) and `assets/`
  (shared art), and rewrote all `res://` references. Done by `tools/restructure/restructure.py`; the mapping is in
  that file. COGITO's README and documentation moved to `docs/cogito_original/`.
* Removed 29 editor temp files (`*.tmp`) that were committed upstream by accident.
* `WieldableItemPD` and `AmmoItemPD` moved from the inventory folder to `modules/wieldables/item_types/` so the
  inventory module does not depend on wieldables.
* COGITO's footstep demo scene moved to `modules/cogito_kit/demo_scenes/`.
* Main scene is now `demo/demo_main_menu.tscn`. Project name "Cogito Framework".
* Added `.gitignore` entries for QA logs and Python caches.
* `tab_menu_options.gd` (class `TabMenuOptions`), an unused older copy of `OptionsTabMenu.gd` that no scene
  referenced, moved out of the core to `modules/cogito_kit/legacy_files/`.
* Each module folder has a short README.

### Decoupling (core no longer depends on inventory, wieldables, quests, stealth/sanity)
* `player.gd` → `framework/player/player_controller.gd`, `class_name PlayerController`. Removed: `inventory_data`,
  inventory input, `toggle_inventory_interface` signal, HUD inventory checks, `ConsumableItemPD` type use.
  These moved to `modules/inventory/player/inventory_player.gd` (`InventoryPlayer extends PlayerController`).
  COGITO's player scene (`modules/cogito_kit/player/cogito_player.tscn`) uses `InventoryPlayer`.
* `PlayerInteractionComponent`: wieldable equip/actions/reload and `updated_wieldable_data` moved to
  `modules/wieldables/wieldable_player_interaction_component.gd` (`WieldablePlayerInteractionComponent`).
  `Get_Camera_Collision()` kept there for wieldable scripts; core has `get_camera_collision(range)`.
* `Player_Hud_Manager.gd` → `PlayerHudManager` (core HUD). Inventory interface, external inventories, item drop,
  wieldable HUD wiring, `show_inventory`/`hide_inventory` moved to `modules/inventory/ui/inventory_player_hud.gd`.
  New core HUD scene `framework/ui/hud/player_hud.tscn`; COGITO's HUD scene kept in `modules/cogito_kit/player/`.
* Doors, switches, buttons: `key` / `required_item` are now plain `Resource`s checked through
  `PlayerInteractionComponent.try_use_required_item()`; the inventory module implements it on `InventoryPlayer`.
  Behaviour with the inventory is unchanged (hint "X used.", discard after use).
* `CarryableComponent` asks `pic.can_start_carrying()` instead of reading `is_wielding`.
* `CogitoAttribute.ValueType` enum added (same values as `ConsumableItemPD.ValueType`); `hazard_zone` and the
  light zone use it.
* Quest save/load moved out of `CogitoSceneManager` into `CogitoQuestManager` as a save provider.
* Pause and main menus: scene paths are set on the instancing scene (`PauseMenu.main_menu_scene`,
  `MainMenu.start_game_scene`) instead of being hard-coded to COGITO's demo; back-to-menu defaults to the
  project main scene. COGITO's demo scenes set these to their own menu, so they behave as before.

### Save format (breaking for module data — documented)
* `CogitoPlayerState` **version 2**:
  * removed typed fields `player_inventory`, `saved_wieldable_charges`, `player_active_quests`,
    `player_completed_quests`, `player_failed_quests`, `interaction_component_state`, and the unused
    `player_health`, `player_stamina`, `player_sanity`;
  * added `extension_data` (provider key → data), `player_attribute_values` (name → Vector2),
    `player_head_pitch`, `global_state`;
  * `player_attributes` (by order) still written for compatibility.
* Loading a **v1 (COGITO) save** restores position, rotation, attributes (by order), screenshot and save time.
  Inventory, wieldable charges and quests stored in v1 files are **not migrated** (Godot cannot read the removed
  typed fields back). File names and locations are unchanged.
* `CogitoSceneState` gains a `version` field; node references (e.g. `interaction_nodes`) are no longer written.
* Configuration stays in `user://options.cfg`; new key `mouse_sensitivity`.

### Save/load additions
* Save providers: `CogitoSceneManager.register_save_provider()` / `unregister_save_provider()`.
* `save_game(slot)`, `load_game(slot)`, `list_save_slots()`, `slot_exists()`, `delete_save_slot()`,
  `start_new_game(path)`, `transition_to_scene(path, connector)`, `set_global()` / `get_global()`,
  signals `game_saved`, `game_loaded`, `scene_changed`.
* `reset_scene_states(slot)` implemented (was an empty stub); the temp slot is cleared at startup.
* `CogitoPlayerState` / `CogitoSceneState`: static `load_from_slot`, `exists_for_slot`, `get_file_path`;
  scene capture/apply moved from the manager into `CogitoSceneState.capture()` / `apply()` with optional scope
  (used for world sections).
* Loading screen handles failed loads and scenes without a connector script, and emits `scene_changed`.

### New systems
* Camera: `PlayerCameraController` (third person spring arm, zoom, body render layer, ray alignment).
  New input actions `camera_toggle` (V / right stick click), `zoom_in`, `zoom_out` (mouse wheel).
* Player: `PlayerMovementSettings` resource; feature toggles; `SPEED_CLAMP_MIN/MAX`, `PITCH_LIMIT_DEG`,
  footstep interval exports; signals `jumped`, `landed`, `died`, `movement_state_changed`; `get_movement_state()`,
  `get_move_input()`, `get_attribute()`, `open_pause_menu()`, `_handle_extra_input()`, `_setup_attributes()`.
* Interaction: `interaction_distance` / `set_interaction_distance()`, `interaction_actions`,
  `interaction_performed` and `stopped_carrying` signals, `on_interaction_focus` hook, `get_interaction_nodes_of()`.
* World: `WorldRoot`, `WorldSection`, `WorldStreamer`, `HeightmapTerrain`, `EnvironmentController`,
  `EnvironmentPreset`, `EnvironmentZone`, `NavigationAutoBaker`, `ObjectPool`, `LodGroup`, `DistanceActivator`.
* AI: `AIAgent` + `ai_agent.tscn`, `AIBehaviourSettings`, `AIIdleState`, `AIWanderState`, `AIFollowState`.
* Core: `StateMachine`, `State`, `EntityRegistry` (new autoload), `RegisteredEntity`, `PhysicsLayers`
  (layers 3–5 named: Player, AI, Triggers; render layer 2: PlayerBody).
* Animation: `LocomotionAnimator`.
* Options: mouse sensitivity slider in the Gameplay tab.
* Neutral demo (`demo/`), generated by `tools/demo/build_demo.tscn`.
* QA: `tools/qa/` harness, 12 functional test files, core-only check.

### Bug fixes (COGITO behaviour that was wrong)
1. `COGITO_01_Demo.tscn` failed to load (chest referenced a missing sub-resource); now uses the inventory defined in the file.
2. Loading a slot after restarting the game skipped the scene state (`_scene_state` was null).
3. `loading_saved_game(slot)` loaded the active slot instead of `slot`.
4. Failed quests were saved into the completed list.
5. `CogitoObject.save()` stored node references that could not be serialised and overwrote `interaction_nodes` on load.
6. Attributes were restored by child order (now by name; order used only for v1 files).
7. Ladder sprinting crashed without a stamina attribute.
8. Attributes added to an instanced player in a level scene were not found (`find_children` owned filter).
9. Health attribute played the death sound when taking damage.
10. Synced doors (`doors_to_sync_with`) crashed: `open_door()`/`close_door()` were called without the required argument.
11. Sprint-jumping with bunny-hop disabled doubled `SPRINTING_SPEED` every jump.
12. Landing animation and fall damage only triggered when no movement key was held (landing is now detected on the air→ground transition).
13. `ShaderPrecompiler` read `global_position` before entering the tree (engine error in every scene with a wieldable) and crashed without a camera.
14. Temp scene states from a previous session could be applied in a new game (temp slot now cleared at startup and on new game).
15. Scene transition zones could trigger twice; the player state saved by them carried a stale scene name.
16. Loading screen crashed if the target scene had no connector script.
17. Interaction dispatch now skips disabled components (the HUD already hid their prompts).
18. Main/pause menu "new game"/"back" paths were hard-coded to COGITO's demo.

### Known upstream issues not changed
* `SafezoneComponent` (immersive_sim) references a `brightness_component` that does not exist; it is unused by
  any scene and kept as found.
* `bunny_hop_speed` accumulates but has little effect (COGITO behaviour, kept).
