# Technical assessment of COGITO (Phase 1)

Written before any modification. Describes the project exactly as cloned.

## Baseline

| | |
|---|---|
| Repository | https://github.com/Witoldinio/godot-Cogito (a mirror of Phazorknight/Cogito, no fork-specific commits) |
| Branch / commit | `main` @ `600c7ba5a2178b4aee6794f36c72ceee87007a90` (2024-03-25, "Some more quickfixes to save slot management.") |
| COGITO version | beta 202403.24 |
| Engine | Godot 4.2 (Forward+). Tested here with Godot 4.2.2-stable (headless, Linux) |
| Licence | MIT (code). Assets: Kenney (CC0), freesound (CC0/MIT, one CC-BY 3.0 sound), Poly Haven HDRI (CC0) |
| Size | 109 GDScript files (~8,850 lines incl. addons), 149 scenes, ~57 MB |

### Baseline run results (unmodified project, Godot 4.2.2 headless)

| Scene | Result |
|---|---|
| Editor import | Clean once the class cache exists (first cold import reports class-not-found parse errors, which is normal for Godot 4.2) |
| `COGITO_MainMenu.tscn` (main scene) | Runs, no script errors |
| `COGITO_01_Demo.tscn` | **Fails to load upstream**: parse error at line 1256, a `SubResource("Resource_glg2w")` that is not defined in the file |
| `COGITO_02_SceneTransitionsA.tscn` | Runs |
| `COGITO_04_Demo_Lobby.tscn` | Runs |
| `COGITO_05_Demo_Laboratory.tscn` | Runs |

29 editor temp files (`*.tmp`) are committed in the upstream repository by accident.

## Architecture overview

COGITO is a first-person "immersive sim" template. It is a project (not an addon): everything
lives under `res://COGITO/` plus two third-party addons.

### Autoloads (global singletons)

| Name | Script | Role |
|---|---|---|
| `MenuTemplateManager` | EasyMenus | Holds references to menu templates |
| `InputHelper` | addons/input_helper | Detects input device (keyboard/gamepad), helper queries on InputMap |
| `Audio` | addons/quick_audio | Fire-and-forget 2D/3D sound playback |
| `CogitoSceneManager` | SceneManagement | Scene transitions **and** save/load **and** slot management |
| `CogitoQuestManager` | QuestSystemPD | Quest groups (available/active/completed/failed) |

### How scenes communicate

* **Autoload calls**: `CogitoSceneManager` is called directly from menus, transition zones, loading screen.
  `CogitoSceneManager._current_player_node` is a global player reference set by the player.
* **Signals**: the player and the `PlayerInteractionComponent` emit signals (`interactive_object_detected`,
  `hint_prompt`, `toggled_interface`, `player_state_loaded`…) that the HUD listens to.
  Objects emit `object_state_updated` to their interaction components.
* **Groups as registries**: `Player`, `interactable`, `Persist` (re-instantiated on load),
  `save_object_state` (state restored in place), `external_inventory`.
* **Exported NodePaths** wire the player to its HUD and pause menu, and the HUD back to the player.
* **Duck typing**: interaction raycast collider must expose `interaction_nodes`; components call `get_parent().interact()`.

### Player control

`COGITO/Scripts/player.gd` (763 lines, `CharacterBody3D`). One script handles: mouse/gamepad look,
walk/sprint/crouch/slide, jumping with bunny-hop, headbob, free-look, stair stepping
(`PhysicsServer3D.body_test_motion`), ladders, fall damage, footsteps, pause handling and
inventory/menu input. Node layout: `Neck/Head/Eyes/Camera` with an `InteractionRaycast` on the camera.
Movement is tuned with ~40 exported properties directly on the node. First-person only; no third-person camera, no zoom.
State is represented by boolean flags (`is_walking`, `is_sprinting`, `is_crouching`, `on_ladder`…), not a state machine.

### Interaction framework

* `PlayerInteractionComponent` (PIC): polls the raycast each frame, emits detection signals, dispatches the
  `interact` / `interact2` input actions to every `InteractionComponent` child of the hit object whose
  `input_map_action` matches. Also owns carrying, **wieldable equipment, primary/secondary actions and reloading**.
* `InteractionComponent` base (`input_map_action`, `interaction_text`, `is_disabled`) with subclasses:
  Basic, Hold, Dual (tap/hold), Custom (call any method), Carryable (physics carry/throw), Readable (text UI), Pickup (inventory).
* `CogitoObject` base for interactable props: registers itself in the `interactable` and `Persist` groups and collects its components.
* Object scripts: Door (rotate/slide/animate, lockable with key item), Switch, Button, Turnwheel, Keypad, Container.

### Component architecture

Composition by child nodes found by type: `InteractionComponent` children on objects; `CogitoAttribute`
children on the player (health, stamina, visibility, sanity) discovered with `find_children`. Attributes emit
`attribute_changed`; the HUD builds bars dynamically. Other components: Hitbox, ImpactSounds, ImpactAttributeDamage,
Lightzone, Safezone, DynamicInputIcon.

### Save / load

* `CogitoPlayerState` (Resource) saved with `ResourceSaver` to `user://COGITO_player_state_<slot>.res`:
  position, rotation, attributes (as an ordered `Array[Vector2]`), **inventory resource, quest arrays,
  wieldable charges**, interaction component state, screenshot path, save time.
* `CogitoSceneState` saved to `user://COGITO_scene_state_<slot>_<scene>.res`: nodes in `Persist`
  (re-instantiated from `scene_file_path`) and nodes in `save_object_state` (properties applied in place, then `set_state()`).
* Slots are strings: `A`, `B`, `C` (main menu) plus `temp` (used for scene-to-scene persistence).
* A `version` field exists but is never read.

### Scene management

`CogitoSceneManager.load_next_scene()` adds `LoadingScene.tscn`, which loads the target with
`ResourceLoader.load_threaded_request`, swaps `current_scene`, restores temp or slot state and moves the
player to a named connector node (`cogito_scene.gd` on the scene root). Transition zones are Area3Ds.

### UI

EasyMenus-based main menu, pause menu and tabbed options (graphics, audio, gameplay, key rebinding) writing
`user://options.cfg` via `OptionsConstants`. A HUD scene (`Player_HUD.tscn`) combines prompts, hints,
attribute bars, damage overlay, death screen, **inventory UI, hotbar, wieldable HUD and quest HUD**.
Theme and custom button script (`CogitoUiButton`).

### Input

Standard InputMap actions (`forward`, `back`, `left`, `right`, `jump`, `crouch`, `sprint`, `menu`, `free_look`,
`interact`, `interact2`, `action_primary`, `action_secondary`, `inventory`, `inventory_*`, `quickslot_1..4`, `reload`…),
full gamepad bindings, InputHelper for device detection and runtime rebinding.

### Audio

QuickAudio autoload, `default_bus_layout.tres` (Master, SFX, Music), dynamic footstep system (surface detection by
material/metadata → footstep profile), impact sounds component, UI click/hover sounds in menus.

### State machines

None. Behaviour is flag-driven in the player, the doors and the PIC.

## Systems classified

| System | Verdict | Notes |
|---|---|---|
| Player controller (movement, stairs, ladders, crouch, slide, headbob, footsteps) | **Reusable – keep** | Good quality, but monolithic and coupled to inventory input, `ConsumableItemPD` and the HUD's inventory |
| First-person camera rig (Neck/Head/Eyes) | **Reusable – keep** | No third-person or zoom support |
| Interaction framework (PIC, components, CogitoObject) | **Reusable – keep** | PIC is coupled to wieldables and inventory reloading |
| Carryable / Readable / Hold / Dual / Custom interactions | **Reusable – keep** | Genre-neutral |
| Door, Switch, Button, Turnwheel | **Reusable – keep** | Key/item checks hard-wired to `InventoryPD` |
| Attributes (base, health, stamina), hitbox, hazard zone | **Reusable – keep** | `hazard_zone` uses `ConsumableItemPD.ValueType` |
| Scene manager, loading screen, connectors, transition zones | **Reusable – keep** | Save code hard-wired to inventory, quests and wieldables |
| Save/load | **Reusable – keep, improve** | Several bugs (below) |
| Menus, options, theme, input icons | **Reusable – keep** | |
| Footstep system, impact sounds, QuickAudio, InputHelper | **Reusable – keep** | |
| Inventory system (resources, UI, pickups, containers) | **Game-specific → optional module** | Assumes item-based gameplay |
| Wieldables (flashlight, pistol, laser rifle, pickaxe), projectiles, viewmodel shaders | **Game-specific → optional module** | Combat/tool gameplay |
| Quest system | **Game-specific → optional module** | |
| Visibility, sanity, light zones, safe zones, keypad | **Game-specific → optional module** | Stealth / horror / puzzle mechanics |
| Demo scenes, demo prefabs, demo items, demo quests | **Content → optional module** | Kept runnable as the reference "COGITO kit" |
| World streaming, environment management, pooling, LOD, AI/navigation, generic state machine | **Missing** | Needed for the open-world brief |

## Defects found during inspection

1. `COGITO_01_Demo.tscn` does not load (missing sub-resource) — upstream bug.
2. `CogitoSceneManager.load_scene_state()` only works if `_scene_state` was already created earlier in the
   session; after a restart, loading a slot silently skips the scene state.
3. `loading_saved_game(slot)` loads `_active_slot` instead of the slot it was given.
4. Failed quests are written into the completed-quests array on save.
5. `CogitoObject.save()` stores `interaction_nodes` (live node references) in the save resource; these cannot be
   serialised and are written back over the freshly discovered list on load.
6. Attributes are saved by array index, so adding/removing/reordering attributes corrupts loaded values.
7. Ladder sprinting dereferences `stamina_attribute` without a null check (crash if a player has no stamina attribute).
8. `find_children()` with default `owned=true` misses attributes added to an instanced player from a level scene.
9. `CogitoHealthAttribute` plays the *death* sound when damage is taken.
10. `SafezoneComponent` references a non-existent `brightness_component`.
11. `reset_scene_states()` is an empty stub.
12. `get_interaction_raycast_tip()` compares floating-point vectors for equality (harmless, always falls through).

## Risks for the refactor

* `.tscn` files reference scripts by `res://` path (scripts have no UIDs in 4.2), so file moves must rewrite paths in all text resources.
* Existing scenes set exported properties by name; renaming exported variables silently drops values. Exports are kept as they are.
* Save files are binary `.res` resources typed with module classes. Decoupling modules from the core save state changes the format (documented in CHANGELOG, version field bumped).
