# Systems reference

Each section: what the system does, where it lives, how to use it, and its main signals/API.
Origin: **COGITO** (kept, possibly fixed/extended) or **new**.

---

## Player — `framework/player/` (COGITO, extended)

`PlayerController` (`player_controller.gd`, on `player.tscn`) is a `CharacterBody3D`.
Node layout: `Neck/Head/Eyes/Camera` (first person) with `InteractionRaycast`, colliders for standing and
crouching, `CarryablePosition`, footstep player, timers, `PlayerInteractionComponent`, `CameraController`,
`Body` (visible in third person), `Neck/Head/ThirdPersonArm/ThirdPersonCamera`.

* Movement: walk, sprint (optional stamina), crouch, slide (sprint + crouch), jump, crouch-jump, slide-jump,
  bunny-hop, free look, stairs (test-motion step-up/down), ladders (`ladder_area.gd`), headbob, fall damage.
* **Configuration**: exported properties per instance, or assign a `PlayerMovementSettings` resource
  (`movement_settings`) which overrides them on ready; `settings.apply_to(player)` switches presets at runtime.
  Feature toggles: `CAN_JUMP`, `CAN_SPRINT`, `CAN_CROUCH`, `CAN_SLIDE`, `CAN_FREE_LOOK`, `CAN_USE_LADDERS`.
* **Attributes** are optional children (`CogitoAttribute`), discovered automatically, including ones added to
  an instanced player in a level. Health → `died`; stamina → sprint/jump cost.
* Signals: `jumped`, `landed(fall_speed)`, `died`, `movement_state_changed(prev, new)`, `toggled_interface`,
  `menu_pressed`, `player_state_loaded`.
* Read-only state for animation/AI/audio: `get_movement_state()` → `idle|walk|sprint|crouch|slide|air|ladder|dead`.
* Hooks for subclasses: `_handle_extra_input(event)`, `_setup_attributes()`, `get_move_input()` (AI/replay
  control), `open_pause_menu()`.
* Options: invert Y and mouse sensitivity are read from `user://options.cfg` on ready and after the pause menu closes.
* Registers itself in `EntityRegistry` under `&"player"` and as `CogitoSceneManager._current_player_node`.

## Camera — `framework/camera/player_camera_controller.gd` (new)

`PlayerCameraController` node on the player. First person uses COGITO's rig unchanged; third person uses a
`SpringArm3D` on the head (orbits with the head pitch, shortens against walls). The body visual is on render
layer 2, which the first-person camera does not render.

* Actions: `camera_toggle` (V / gamepad right stick click), `zoom_in` / `zoom_out` (mouse wheel).
* Zoom: FOV between `fov_min` and `fov_default` (first person); arm length `distance_min`–`distance_max` (third).
* In third person the interaction ray is cast from the camera through the crosshair and lengthened by the arm,
  so reach stays measured from the player (`align_interaction_ray`).
* API: `set_mode(mode)`, `toggle_mode()`, `is_third_person()`, `zoom(steps)`, `reset_zoom()`; signal `camera_mode_changed`.
* Ignores input while the player's movement is paused (menus, readables).

## Interaction — `framework/interaction/` (COGITO, decoupled)

`PlayerInteractionComponent` (PIC): reads the interaction ray, emits `interactive_object_detected(nodes)` /
`nothing_detected`, dispatches each action in `interaction_actions` (default `interact`, `interact2`) to the
matching, enabled `InteractionComponent`s of the hit object, and emits `interaction_performed(node, action)`.

* Interactable registration: a collider in the `interactable` group with an `interaction_nodes` array
  (`CogitoObject` does this for you). `get_interaction_nodes_of(collider)` is the safe accessor.
* Distance: `interaction_distance` export or `set_interaction_distance(m)`.
* Feedback: HUD prompts per component, `send_hint(icon, text)` → HUD hint, optional
  `on_interaction_focus(focused, pic)` on the object (for highlights/outlines).
* Carrying: `start_carrying` / `stop_carrying`, signals `started_carrying` / `stopped_carrying`.
* Items: `try_use_required_item(item)` asks the player (returns false without an item module).
* Components: `BasicInteraction` (calls parent `interact`), `HoldInteraction`, `DualInteraction` (tap/hold),
  `CustomInteraction` (any method), `CarryableComponent` (RigidBody carry/throw), `ReadableComponent` (text UI).
* Hooks: `_handle_extra_input`, `_after_interaction`, `can_start_carrying`, `save`/`set_state`.

## Objects — `framework/objects/` (COGITO)

`CogitoObject` (generic interactable/persistent prop), `CogitoDoor` (rotating, sliding or animated; lockable;
synced doors; auto-close), `Cogito_Switch`, `Cogito_Button` (can call `interact()` on other nodes),
`Cogito_Turnwheel`, `door_setter_zone`. Key/item requirements are generic `Resource`s checked through the PIC.
Prefabs: carriable box, doors, button, switch, standing lamp, turn wheel, ladder, test object, particle puff.

## Attributes — `framework/attributes/` (COGITO)

`CogitoAttribute` (current/max, `add`, `subtract`, `set_attribute`, signals `attribute_changed`,
`attribute_reached_zero`, `ValueType` enum), `CogitoHealthAttribute` (`damage_taken`, `death`, spawn/destroy on
death), `CogitoStaminaAttribute`, `HitboxComponent`, `ImpactAttributeDamage`, `hazard_zone.gd` (drain or recover
zone). The HUD builds a bar per attribute and hides the panel when there are none.

## World — `framework/world/` (new)

* `WorldRoot`: optional scene-root script; connectors for scene transitions; finds its streamer/environment.
* `WorldSection`: a placeholder for streamable content (`section_scene`, `bounds_size`, load/unload distances,
  `always_loaded`). Content is instanced as child `Content` in group `world_section_content`.
* `WorldStreamer`: loads sections in the background when the target (player) comes within `load_distance` of the
  bounds, unloads beyond `unload_distance` (hysteresis), caps concurrent loads, keeps unloaded sections' object
  state in memory and in save games (provider key `world_sections:<scene>`). Override `_wants_loaded()` for custom rules.
* `HeightmapTerrain` (@tool): mesh + `HeightMapShape3D` collider from a heightmap texture or `FastNoiseLite`,
  centre flattening, `get_height_local(x, z)`. One node per chunk.
* `EnvironmentController`: WorldEnvironment + sun, optional day/night cycle (`time_of_day`, `day_length_minutes`),
  blended `EnvironmentPreset`s, push/pop stack used by `EnvironmentZone` areas. Saves time of day.
* `NavigationAutoBaker`: `NavigationRegion3D` that bakes at runtime (thread optional) from static colliders,
  optional `bake_bounds`; signal `navigation_ready`.
* `ObjectPool`: `acquire(parent, transform)`, `release(node)`, static `ObjectPool.release_node(node)`, prewarm,
  `max_size`, `recycle_oldest`, optional `_on_pool_acquire/_on_pool_release` on pooled scenes.
* `LodGroup` (@tool): children LOD0, LOD1… shown by distance using Godot's visibility ranges (no per-frame cost);
  `cull_distance`, fade margin.
* `DistanceActivator`: disables (and optionally hides) its target when the player is far away; checks on a timer.
* `Cogito_Spawnzone` (COGITO): spawns scenes inside a box.

## AI — `framework/ai/` (new)

* `AIAgent` (`ai_agent.tscn`): `CharacterBody3D` + `NavigationAgent3D`; `move_to(pos, run)`, `stop()`,
  `has_arrived()`, `get_random_reachable_point(center, r)`, `is_navigation_ready()`; gravity, turning,
  optional avoidance; signals `destination_reached`, `navigation_failed`. Registers in `EntityRegistry`.
* `AIBehaviourSettings` resource: walk/run speed, acceleration, turn speed, arrive distance, idle times,
  wander radius, follow category/distances, repath interval.
* States (`framework/ai/states/`): `AIIdleState`, `AIWanderState`, `AIFollowState` (follows a given target or
  the nearest entity of a registry category). Behaviour = which states you put under the agent's `StateMachine`.

## Core — `framework/core/` (new)

* `StateMachine` / `State`: generic FSM. Children are states; only the active one receives
  `update` / `physics_update` / `handle_input`. `transition_to(name, data)`, signal `state_changed`.
* `EntityRegistry` (autoload): `register(node, categories)`, `unregister`, `get_entities(cat)`, `count`,
  `get_nearest(cat, pos, max_dist, exclude)`, `get_in_radius`; auto-unregisters on `tree_exiting`.
* `RegisteredEntity`: component that registers its parent.

## Animation — `framework/animation/` (COGITO + new)

`player_eyes.tres` (COGITO's jump/land/roll camera animations). `LocomotionAnimator` maps a body's speed to an
`AnimationTree` blend parameter, to idle/walk/run clips on an `AnimationPlayer`, or to a procedural bob for
placeholder meshes.

## Scene management — `framework/scene_management/` (COGITO, fixed)

`CogitoSceneManager` autoload: `load_next_scene(path, connector, slot, mode)`, `transition_to_scene(path,
connector)` (saves temp state first), `start_new_game(path)`; signal `scene_changed`. The loading screen loads on a
thread, restores temp/slot state, places the player at a connector (`cogito_scene.gd` or `WorldRoot`), frees the
old scene. `scene_transition_zone.gd` is the Area3D trigger. `menu_scene_switcher.gd` handles menu ↔ game
(back-to-menu defaults to the project's main scene).

## Save and load — `framework/save/` + `CogitoSceneManager` (COGITO, reworked)

* `save_game(slot)`, `load_game(slot)` (changes scene if needed), `list_save_slots()`, `slot_exists()`,
  `delete_save_slot()`, `reset_scene_states(slot)`, `switch_active_slot_to(slot)`; signals `game_saved`, `game_loaded`.
* Player state (v2): position, rotation, head pitch, attributes **by name**, `global_state`, `extension_data`.
* Scene state: `Persist` nodes (re-created) and `save_object_state` nodes (restored in place) via their
  `save()` dictionaries. Node references are stripped before writing.
* **Save providers**: `register_save_provider(obj)`; the object implements `get_save_key`, `get_save_data`,
  `apply_save_data`, optionally `get_save_priority`. Used by the inventory, wieldables, quests, world streamer
  and environment controller.
* **Global state**: `set_global(key, value)` / `get_global(key, default)` for flags not tied to a node.
* **Configuration** (graphics, audio, controls) lives in `user://options.cfg`, separate from save slots
  (`OptionsConstants`, options menu, `startup_loader`).
* Versioning: `CogitoPlayerState.CURRENT_VERSION = 2`, `migrate()` on load; v1 (COGITO) files still load
  position, rotation, attributes (by order), screenshot and time. See CHANGELOG for what is not migrated.
* The `temp` slot carries state between scenes within a session and is cleared on start.

## UI — `framework/ui/` (COGITO)

`PlayerHudManager` + `player_hud.tscn` (crosshair, prompts, hints, attribute bars, damage vignette, death
screen); main menu with three save slots; pause menu (resume, save, load, options, back to menu, quit);
tabbed options (gameplay: invert Y, mouse sensitivity; graphics; audio; bindings); theme and `CogitoUiButton`.

## Input — `framework/input/` + `project.godot` (COGITO)

InputMap actions with keyboard/mouse and gamepad bindings, `InputHelper` for device detection and rebinding,
`DynamicInputIcon` for prompts. Added actions: `camera_toggle`, `zoom_in`, `zoom_out`.
Movement reads actions through `PlayerController.get_move_input()`.

## Audio — `framework/audio/` (COGITO)

`Audio` autoload (QuickAudio), bus layout (Master/SFX/Music), dynamic footsteps (surface detection by
material/metadata → `FootstepProfile`), `ImpactSounds` component, menu UI sounds.

## Physics — `framework/physics/` (COGITO + new)

`PhysicsLayers` constants: 1 Environment, 2 Interactables (COGITO), 3 Player, 4 AI, 5 Triggers (named in the
project settings), plus `bit()` / `mask()` helpers. `ImpactSounds`.

---

## Optional modules — `modules/`

| Module | Contents | Depends on | Hooks used |
|---|---|---|---|
| `inventory` | `InventoryPD`, item types (consumable, key, combinable…), UI, hotbar, pickups, containers, `InventoryChecker`, **`InventoryPlayer`** (player subclass), **`InventoryPlayerHud`** | core | player subclass, HUD subclass, save provider, `try_use_required_item` |
| `wieldables` | flashlight, toy pistol, laser rifle, pickaxe, projectiles, `WieldableItemPD`, `AmmoItemPD`, viewmodel shader, **`WieldablePlayerInteractionComponent`** | core, inventory | PIC subclass, `can_start_carrying`, save provider |
| `quests` | `CogitoQuestManager` autoload, quest resources, quest HUD, `QuestUpdater` | core | save provider |
| `immersive_sim` | visibility & sanity attributes, light zones, safe zone, keypad | core | attributes |
| `cogito_kit` | COGITO's player and HUD scenes, the five original demo scenes, footstep demo, furniture prefabs, starting inventories | all of the above | — |
