# Architecture

## Layers and dependency rule

```
┌──────────────────────────────────────────────────────────────┐
│ your game / demo/                                             │  game content, scenes
├──────────────────────────────────────────────────────────────┤
│ modules/  (optional)                                          │  gameplay mechanics
│   cogito_kit ─► inventory, wieldables, quests, immersive_sim  │
│   wieldables ─► inventory                                     │
├──────────────────────────────────────────────────────────────┤
│ framework/  (core)                                            │  genre-neutral technology
├──────────────────────────────────────────────────────────────┤
│ addons/ (InputHelper, QuickAudio) · assets/ · Godot 4.2       │
└──────────────────────────────────────────────────────────────┘
```

**Dependencies only point down.** Nothing in `framework/` references a module class, script or scene.
This is enforced by `tools/qa/check_core_only.sh`, which deletes `modules/` from a copy of the project and
runs the whole QA suite on what's left.

Modules plug into the core through **extension points** (subclassing, hooks, signals, save providers),
never by editing core files.

## Folder layout

```
res://
├─ framework/
│  ├─ core/               StateMachine, State, EntityRegistry (autoload), RegisteredEntity
│  ├─ player/             PlayerController, player.tscn, PlayerMovementSettings, ladder_area
│  ├─ camera/             PlayerCameraController (first/third person, zoom)
│  ├─ interaction/        PlayerInteractionComponent + components/ (Basic, Hold, Dual, Custom, Carryable, Readable)
│  ├─ objects/            CogitoObject, Door, Switch, Button, Turnwheel, door_setter_zone + prefabs/
│  ├─ attributes/         CogitoAttribute, Health, Stamina, Hitbox, ImpactAttributeDamage, hazard/heal zones
│  ├─ world/              WorldRoot, WorldSection, WorldStreamer, ObjectPool, LodGroup, DistanceActivator, spawn zone
│  │  ├─ environment/     EnvironmentController, EnvironmentPreset, EnvironmentZone
│  │  ├─ terrain/         HeightmapTerrain
│  │  └─ navigation/      NavigationAutoBaker
│  ├─ ai/                 AIAgent, ai_agent.tscn, AIBehaviourSettings, states/ (Idle, Wander, Follow)
│  ├─ animation/          LocomotionAnimator, player_eyes animation library
│  ├─ physics/            PhysicsLayers, ImpactSounds
│  ├─ audio/footsteps/    Dynamic footstep system (COGITO)
│  ├─ input/              DynamicInputIcon
│  ├─ scene_management/   CogitoSceneManager (autoload), loading screen, cogito_scene, transition zone, menu switcher
│  ├─ save/               CogitoPlayerState, CogitoSceneState
│  ├─ ui/                 hud/ (PlayerHudManager, player_hud.tscn), menus/ (EasyMenus), theme/
│  └─ utilities/          particle controller, rotator
├─ modules/
│  ├─ inventory/          InventoryPD + item types, UI, pickups, containers, InventoryPlayer, InventoryPlayerHud
│  ├─ wieldables/         wieldable scripts/scenes, WieldablePlayerInteractionComponent, item types, viewmodel shader
│  ├─ quests/             CogitoQuestManager (autoload) and quest resources
│  ├─ immersive_sim/      visibility & sanity attributes, light/safe zones, keypad
│  └─ cogito_kit/         COGITO's player/HUD scenes, original demo scenes, prefabs, starting inventories
├─ demo/                  neutral demo (main menu, world, interior, streamed sections, presets)
├─ assets/                shared art/audio/fonts from COGITO (Kenney, prototype textures…)
├─ addons/                input_helper, quick_audio
├─ tools/                 restructure scripts, demo generator, QA harness and tests
└─ docs/                  assessment, progress, COGITO's original docs
```

## Autoloads

| Name | Layer | Purpose |
|---|---|---|
| `MenuTemplateManager` | core (EasyMenus) | Menu templates |
| `InputHelper` | addon | Input device detection, rebinding helpers |
| `Audio` | addon | Fire-and-forget 2D/3D sounds |
| `EntityRegistry` | core | Find live entities by category |
| `CogitoSceneManager` | core | Scene transitions, save slots, save/load orchestration, save providers, global state |
| `CogitoQuestManager` | module `quests` | Quest groups. Remove this line from `project.godot` if you delete the module |

Autoloads are deliberately few. There is no "game manager": each system owns its own state, and the scene
manager only orchestrates saving and loading.

## How systems communicate

1. **Signals** for events (preferred). Examples: `PlayerController.landed`, `movement_state_changed`, `died`;
   `PlayerInteractionComponent.interactive_object_detected`, `hint_prompt`, `interaction_performed`;
   `WorldStreamer.section_loaded`; `CogitoSceneManager.game_saved / game_loaded / scene_changed`;
   `StateMachine.state_changed`; `EntityRegistry.entity_registered`.
2. **Groups as registries** (COGITO's convention, kept): `Player`, `interactable`, `Persist` (re-created on
   load), `save_object_state` (restored in place), `external_inventory`, `world_section_content`,
   `environment_controller`.
3. **EntityRegistry** for "find the nearest X" queries without scene-tree searches (AI targets, landmarks).
4. **Duck-typed interfaces** (method presence), so objects need no shared base class:

| Interface | Methods | Used by |
|---|---|---|
| Interactable | collider in group `interactable` + `interaction_nodes: Array` of `InteractionComponent` | PlayerInteractionComponent |
| Interaction component | `input_map_action`, `interaction_text`, `is_disabled`, `interact(pic)` | PlayerInteractionComponent, HUD |
| Focus feedback (optional) | `on_interaction_focus(focused: bool, pic)` | PlayerInteractionComponent |
| Item requirement provider | `try_use_required_item(item, pic) -> bool` on the player | doors, switches, buttons |
| Persistent object | `save() -> Dictionary` (+ optional `set_state()`) | CogitoSceneState |
| Save provider | `get_save_key()`, `get_save_data()`, `apply_save_data(data)`, optional `get_save_priority()` | CogitoSceneManager |
| Pooled object (optional) | `_on_pool_acquire()`, `_on_pool_release()` | ObjectPool |
| Scene connector target | `move_player_to_connector(name)` on the scene root | loading screen |

5. **Exported references** (NodePath / Node) for wiring inside one scene (player ↔ HUD ↔ pause menu).

## Extension points (how modules attach)

| Core class | Hook | Module example |
|---|---|---|
| `PlayerController` | subclass; `_handle_extra_input(event)`, `_setup_attributes()`, `get_move_input()`, `try_use_required_item()` | `InventoryPlayer` |
| `PlayerInteractionComponent` | subclass; `_handle_extra_input`, `_after_interaction`, `can_start_carrying`, `save/set_state` | `WieldablePlayerInteractionComponent` |
| `PlayerHudManager` | subclass; `_on_player_state_load`, `_on_input_device_change` | `InventoryPlayerHud` |
| `CogitoSceneManager` | `register_save_provider()` | inventory, wieldables, quests, `WorldStreamer`, `EnvironmentController` |
| `StateMachine` | add `State` children | AI states |
| `WorldStreamer` | override `_wants_loaded()` | custom streaming policies |

## Save data flow

```
save_game(slot)
 ├─ CogitoPlayerState  user://COGITO_player_state_<slot>.res
 │    position, rotation, head pitch, attributes (by name), global_state,
 │    extension_data[provider_key] = provider.get_save_data()   ← modules, streamer, environment
 └─ CogitoSceneState   user://COGITO_scene_state_<slot>_<scene>.res
      saved_nodes  ← group "Persist"            (re-instantiated on load)
      saved_states ← group "save_object_state"  (applied in place)
      (nodes inside streamed sections are excluded: the WorldStreamer saves those per section)
```

Scene transitions use the same mechanism with the session-only `temp` slot.

## Design decisions

* **Kept COGITO's names** (`CogitoSceneManager`, `CogitoObject`, `CogitoAttribute`…) and exported property
  names, so existing scenes and COGITO knowledge carry over. New classes have plain descriptive names.
* **Inheritance for player/PIC/HUD variants, composition everywhere else.** The player was one large script;
  rewriting it as a state machine would have risked its tuned feel, so it gained hooks and a read-only
  movement state instead.
* **Streaming is simple on purpose**: distance + hysteresis + background loading. It is enough to build on;
  replace the policy when a real game needs more.
* **Godot 4.2** is kept to avoid an engine migration inside a refactor. Upgrading is a separate, testable step.
