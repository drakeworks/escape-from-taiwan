# Development guide

How to build on the framework without modifying it. Rule of thumb: **game code goes in your own folder
(e.g. `res://game/`) or a new module; `framework/` changes only when you are improving the framework itself.**

## 1. Create a new scene (level, area, interior)

Quickest: duplicate `demo/demo_interior.tscn` (small) or `demo/demo_world.tscn` (streamed world) and replace the
geometry. From scratch:

1. Root: `Node3D` with `framework/world/world_root.gd` (or COGITO's `cogito_scene.gd`).
2. Lighting: add a `Node` with `EnvironmentController`, give it a `WorldEnvironment` (sky material) and a
   `DirectionalLight3D` as children, assign both plus an `EnvironmentPreset`.
3. Ground: `StaticBody3D` geometry, CSG with `use_collision`, or a `HeightmapTerrain`.
4. Instance `framework/player/player.tscn` as `Player`, `framework/ui/hud/player_hud.tscn` as `Player_HUD`,
   `framework/ui/menus/Scenes/PauseMenu.tscn` as `PauseMenu`.
5. Wire them: Player → `pause_menu = ../PauseMenu`, `player_hud = ../Player_HUD`; Player_HUD → `player = ../Player`.
6. Optional: add attributes to the player instance (instance `framework/attributes/HealthAttribute.tscn` /
   `StaminaAttribute.tscn` as children of `Player`). The HUD shows them automatically.
7. To reach it from another scene: add a `Marker3D` connector, list it in the root's `connectors`, and put an
   `Area3D` with `scene_transition_zone.gd` (`path_to_new_scene`, `target_connector`) in the other scene.

Physics layers: static world on layer 1, interactables on layers 1+2 (`collision_layer = 3`), see `PhysicsLayers`.

## 2. Build a large world with streaming

1. Make each area a separate scene (geometry, props, its own `NavigationAutoBaker` if AI walks there).
   Coordinates are local to the section's origin.
2. In the world scene add a `Sections` node with a `WorldStreamer` child and one `WorldSection` per area:
   set `section_scene`, place it, set `bounds_size`. Use `always_loaded` for hubs.
3. Tune `default_load_distance` / `default_unload_distance` (keep unload > load) on the streamer or per section.
4. Persistent objects inside sections (doors, boxes) are saved per section automatically.
   Objects stay with their section: a box carried out of a section is saved where it ends up, under that section.
5. Large terrain: several `HeightmapTerrain` chunks, one per section or around the hub.
6. Distant detail: wrap props in a `LodGroup`; put `DistanceActivator` on expensive simulated objects.

## 3. Add a new interactable object

```
MyObject (StaticBody3D/RigidBody3D/AnimatableBody3D, collision_layer = 3)
├─ script: extends CogitoObject  (or any script that adds itself to "interactable" and fills interaction_nodes)
├─ MeshInstance3D, CollisionShape3D
└─ BasicInteraction.tscn  (input_map_action = "interact", interaction_text = "Use")
```

```gdscript
extends CogitoObject
signal used

func interact(interactor: PlayerInteractionComponent) -> void:   # called by BasicInteraction
	used.emit()
	interactor.send_hint(null, "Used!")

func on_interaction_focus(focused: bool, _pic) -> void:          # optional highlight hook
	$MeshInstance3D.material_overlay = preload("res://my_outline.tres") if focused else null
```

* Other behaviours: `HoldInteraction` (hold to trigger), `DualInteraction` (tap vs hold signals),
  `CustomInteraction` (call any method by name), `CarryableComponent` (on a RigidBody3D), `ReadableComponent`.
* Write a new interaction type by extending `InteractionComponent` and implementing `interact(pic)`.
* To make it remember its state in saves: add it to group `save_object_state` and implement
  `save() -> Dictionary` (must contain `node_path`, `pos_*`, `rot_*`; see `Cogito_Door.gd`) and `set_state()`.
  For objects that can be created/destroyed at runtime, use group `Persist` (they need a scene file) instead.

## 4. Add AI

1. Instance `framework/ai/ai_agent.tscn`; give it an `AIBehaviourSettings` resource.
2. Make sure a navigation mesh exists where it walks (`NavigationAutoBaker` over the floor, or bake in the editor).
3. Behaviour = states. Keep, remove or add `State` children under its `StateMachine`. A new state:

```gdscript
class_name FleeState
extends State

func enter(_prev, data: Dictionary) -> void:
	var agent := target as AIAgent
	var away := agent.global_position + (agent.global_position - data["from"]).normalized() * 10.0
	agent.move_to(away, true)

func physics_update(_delta: float) -> void:
	if (target as AIAgent).has_arrived():
		transition_to(&"Idle")
```

4. Find things with `EntityRegistry.get_nearest(&"player", pos, range)`; make your own things findable with a
   `RegisteredEntity` component.
5. Replace the capsule with a model: put it under `Model`, add an `AnimationTree` or `AnimationPlayer` and point
   the `LocomotionAnimator` at it.

## 5. Extend the player controller

Prefer, in this order:

1. **Configure**: exported properties, or a `PlayerMovementSettings` .tres (shareable presets; `apply_to()` at runtime).
2. **Listen**: connect to `jumped`, `landed`, `died`, `movement_state_changed` from another node
   (e.g. camera shake, sounds, achievements). No player change needed.
3. **Compose**: add child nodes (attributes, your own components that read `get_parent()`).
4. **Subclass** for new input or rules:

```gdscript
class_name MyPlayer
extends PlayerController   # or InventoryPlayer if you use the inventory module

func _handle_extra_input(event: InputEvent) -> void:
	if event.is_action_pressed("my_action") and !is_movement_paused:
		do_thing()

func get_move_input() -> Vector2:   # e.g. auto-run, vehicle, cutscene control
	return super()
```

Assign your script to the root of a copy of `player.tscn` (or of `modules/cogito_kit/player/cogito_player.tscn`).
Don't edit `player_controller.gd` for game rules.

## 6. Add a new gameplay system without touching the core

Create `res://modules/<name>/` (or `res://game/systems/<name>/`) and connect through the public surface:

| Need | Use |
|---|---|
| React to the player | player signals, `EntityRegistry.get_entities(&"player")` |
| Extra player input/data | subclass `PlayerController` (see 5) |
| Extra interaction behaviour | new `InteractionComponent` subclass, or subclass the PIC |
| Items/keys | implement `try_use_required_item(item, pic) -> bool` on your player |
| Save your data | a save provider (below) |
| Global flags | `CogitoSceneManager.set_global()/get_global()` |
| UI | your own CanvasLayer/Control, or subclass `PlayerHudManager` |
| Global service | a new autoload in your module (document it; remove it with the module) |

Save provider example:

```gdscript
extends Node   # e.g. autoload "Reputation"
var values := {}

func _ready() -> void:
	CogitoSceneManager.register_save_provider(self)

func get_save_key() -> String: return "reputation"
func get_save_data() -> Variant: return values.duplicate()
func apply_save_data(data: Variant) -> void: values = data
```

Node-based providers that live in a level should `unregister_save_provider(self)` in `_exit_tree()`, and use a
scene-specific key if several scenes have one (see `WorldStreamer.get_save_key()`).

Good module hygiene: no references from `framework/` to your module; a short README in the module folder;
run `tools/qa/check_core_only.sh` to confirm the core still stands alone.

## 7. Remove or swap an optional module

* Not needed at all: delete `modules/cogito_kit` first (it uses all the others), then any of `immersive_sim`,
  `quests` (also delete the `CogitoQuestManager` autoload line in `project.godot`), `wieldables`, `inventory`.
  `wieldables` needs `inventory`.
* Use the inventory: put `modules/inventory/player/inventory_player.gd` on your player scene's root and
  `modules/inventory/ui/inventory_player_hud.gd` on a HUD that contains the inventory UI nodes
  (copy `modules/cogito_kit/player/cogito_player_hud.tscn`).
* Use wieldables: use `modules/wieldables/wieldable_player_interaction_component.tscn` as the player's
  `PlayerInteractionComponent` and add wieldable scenes under `Neck/Head/Wieldables` (see `cogito_player.tscn`).

## 8. Settings / configuration

Add an option: key in `framework/ui/menus/Scripts/options_constants.gd`, control in
`OptionsTabMenu.tscn`, read/write in `OptionsTabMenu.gd` (`load_options` / `save_options`), apply where needed
(e.g. `PlayerController._reload_options`). Mouse sensitivity is a worked example.

## 9. Testing

```
tools/qa/run_checks.sh  /path/to/godot     # import, parse all scripts, load all resources, run scenes, run tests
tools/qa/check_core_only.sh /path/to/godot # same, with modules/ deleted
```

Single test: `godot --headless --path . res://tools/qa/test_runner.tscn -- res://tools/qa/tests/test_ai.gd`.
A test extends `tools/qa/test_case.gd` and implements `func run()` (may `await`). Helpers: `open_scene`,
`find_player`, `place_player`, `tap(action)`, `press/release`, `send(event)`, `frames(n)`, `seconds(t)`,
`wait_until(callable, timeout)`, `wait_for_scene(name)`, `check(cond, label)`.
Notes: in headless mode use `send()` (viewport `push_input`) for input events; Godot 4.2 does not register
autoloads for `--script` runs, so tools run as scenes.

Add a test for every new system; add new playable scenes to `tools/qa/scenes_to_run.txt`.

## 10. Regenerating the demo

The demo scenes and `framework/ai/ai_agent.tscn` are generated so they stay neutral and reproducible:

```
godot --headless --path . res://tools/demo/build_demo.tscn
python3 tools/demo/clean_instance_overrides.py
```

You can also just edit them in the editor (regenerating overwrites those edits).

## Conventions

* Typed GDScript for new code; `class_name` for reusable types; `##` doc comments on exported properties.
* Kept COGITO names and exported property names for compatibility (including COGITO's UPPER_CASE player exports).
* Signals for events, groups/registry for discovery, exported references within a scene. Avoid new autoloads
  unless something is genuinely global.
