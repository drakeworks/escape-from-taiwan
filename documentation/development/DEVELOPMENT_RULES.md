# Development rules

**Purpose:** rules every development session must follow. They are binding; deviations need a decision record in PROJECT_DECISIONS.md.

## Core rules (from the management brief)

1. Read the documentation before changing code (AI_SESSION_PROTOCOL.md step A).
2. Inspect actual files before assuming functionality exists.
3. Respect the existing Cogito/framework architecture where practical.
4. Avoid unnecessary rewrites.
5. Keep each session focused on one work package.
6. Do not add unrelated features.
7. Build modular, reusable systems.
8. Keep project documentation synchronised with the implementation.
9. Record technical decisions.
10. Test changes before marking them complete.
11. Preserve previous working functionality.
12. Commit and push after every package. A ZIP checkpoint, an app and the full QA only when the owner asks (D-307).
13. Prepare the next-session handover.
14. Clearly report incomplete work.
15. Never invent test results or claim unverified completion.

## If a session cannot finish its work package

- Record the partial implementation: what works and what does not.
- Write the remaining steps into the work package file.
- Mark it IN PROGRESS (or BLOCKED, naming the blocker).
- Commit and push the partial state. The project must still import, and the existing tests must pass. If a new feature is half-built, keep it disabled or unreachable rather than broken.
- Update the handover so another session can continue safely.

## Project-specific rules

### Code placement
- Game code and content go in `res://game/` (D-003).
- Do not put game-specific logic in `framework/`.
- Do not modify `modules/cogito_kit` (COGITO demos). Use the other modules through subclassing or composition.
- Changes to `taipei101/` must keep its six test suites passing. If you regenerate its scenes, run `taipei101/tools/build_scenes.tscn` and then `tools/demo/clean_instance_overrides.py taipei101/scenes`.

### Engine
- Godot 4.2.2 APIs only (D-001).
- GDScript only.

### Saves
- Item and other saved resources are referenced by path. **Do not rename or move a saved resource file** (items, loot tables, missions) without adding a migration.
  `test_eft_save_paths` (WP-180, D-249) enforces it for items and the save fixtures: a moved item fails it. A new item file adds its line to `tools/qa/fixtures/item_paths.txt`.
- Item IDs are permanent.
- Change the save format only by bumping a version constant and adding a migration.

### Wording (WP-187, D-254)
- Players never see placeholder text or development notes: no "[PLACEHOLDER", no package, decision or milestone numbers in item descriptions, mission messages, prompts or labels.
- Prompts, labels, hints and button text are in sentence case ("Coffee machine", not "Coffee Machine"); names keep their capitals. Mission titles are chapter headings and keep title case.
- An ellipsis is one character (…). Counts of items read as the inventory names them, with ×N ("AA Batteries ×2").
- `test_eft_wording` checks the game's strings and every prompt seen in Taipei and Keelung. The voice script (voice_lines.csv) is the speech engine's input and is exempt.

### Tests and freed nodes (D-260)
- A `wait_until` lambda must not capture a node that a scene change frees (the old scene, its player, a dialogue box): store `get_instance_id()` first and compare ids (`_scene_id()` in test_case.gd). Reading a freed capture logs an error on every poll.
- Keys in a headless test go through `press()`/`release()` (the viewport); `Input.parse_input_event` alone reaches no node. Escape is a key event (`KEY_ESCAPE`), which carries every action bound to it.

## Screens and the menu key (D-260)
- A screen that leaves the world running (the map, the journal's pages) joins the group `eft_overlay_page` and has `is_open()` and `close()`: Escape or Start closes it before the pause menu opens.

## Visual changes (D-261)
- After a change to geometry, dressing, materials or lighting, run the scene audit for that region; after a change to a screen, run `ui_sizes.tscn --only <screen>` (GUI scale 1.5 included). A screen that can grow keeps itself fitted with `UIFit.keep` (or `fit_design` for a layout at fixed positions).
- A MultiMesh instance's basis must be right-handed (a mirrored instance draws inside out). Every mesh gets a material. Props placed on furniture are settled onto what is under them.
- RangeFade stays off (KI-062) until a real GPU shows the fade drawing.

## Draw distances (WP-190, D-258)
- What stands inside a building (fixtures, goods, furniture, detail) gets an 80 m draw distance: call `InteriorCull.apply(root)` after building; the building's "Shell", its Label3D signs and its lights keep theirs.
- An object with a draw distance that should fade on High calls `RangeFade.mark(node)`; it sets margins only while fading (a margin alone is hysteresis).
- A navigation map that streams regions in and out keeps edge matching off (`map_set_use_edge_connections`): on, Godot 4.2 re-matches every free edge of the map at each change (Taipei: 145-180 ms a floor). Join levels with navigation links.

### Static state
Any `static var` holding RefCounted objects (meshes, materials, Callables, resources) must be cleared when its scene exits. Godot 4.2 otherwise crashes on exit (see `T101Interiors._exit_tree()`).

### Performance
- No unbounded per-frame work. Budget heavy work: raycasts, procedural builds and AI updates.
- Repeated props use MultiMesh.
- Set visibility ranges on detail meshes.

### Assets and names
- No real brands, logos or copyrighted characters. Shop, company and product names are invented (D-013).
- Third-party assets need a licence entry before they are committed (ASSET_AND_CONTENT_PIPELINE.md).

### Input and physics
- Input: add actions in `project.godot` and document them in `documentation/project/CONTROLS.md` (from WP-002). Never hard-code keys.
- Physics layers: use `PhysicsLayers` constants. The framework player is on layer 1, so areas detecting it must filter by type.

### Items (D-030)
- Every game item is a COGITO item resource in `game/items/definitions/<category>/<id>.tres`, carrying `EFTItemData` as metadata `eft`.
- Ids are snake_case, unique and never reused (saves and loot tables refer to them). `test_eft_items` validates them.
- Find items through `ItemDatabase.get_item(id)`, never by hard-coded path, outside data files.

### Carry weight (D-031)
- Give the player items through `inventory_data.pick_up_slot_data` (it may refuse them); use `force_pick_up_slot_data` only to return something the player already held.
- New item routes into the player inventory must go through `EFTInventoryPD`, never write `inventory_slots` directly outside tests.
- Capacity comes from equipped items (`EFTItemData.carry_bonus_kg`, `extra_slots`), applied by `EFTEquipment`; never set `carry.carry_bonus_kg` by hand outside tests.

### Equipment (D-032)
- New equipment fits a slot through its EFT category and tag (`EquipmentPD.SLOT_DEFS`); add a slot there, not special cases in code.
- Weapons (WP-018/019) listen to `EFTEquipment.equipment_changed(slot, item)`.
- Quick-slot bindings use `EquipmentPD.key_of(item)`; never store slot indexes.

### Interiors (D-037)
- Build interiors under the district's navigation region; stairs as visible steps over a ramp collider (slope under 40°).
- Keep navmesh-critical gaps generous: flights at least 1.5 m, landings 1.8 m, doors over about 1.2 m clear if agents must pass (0.4 m agent radius, 0.25 m cells).
- The navmesh rounds the agent up to its 0.25 m voxels (radius 0.5 m, height 2.0 m from a floor rounded up). Openings that agents must pass therefore need tops at least 2.25 m above the floor and about 1.6 m of clear width. Short strips over a drop, such as a door sill across a gap, vanish under the ledge clearance: bridge a gap with one long plate (D-111).
- A multi-storey interior whose stair winds up through the floors over one footprint bakes with `NavigationAutoBaker.partition_type = SAMPLE_PARTITION_LAYERS`. Watershed regions wrap over themselves there: polygons span floors and Godot logs "already-merged edge". Fill the space under a ground-floor flight when its headroom near the landing is walkable (D-114).
- Keys are KeyItemPD items (COGITO's key check needs `discard_after_use`); put them in containers with `guaranteed_items`.

### Store kit (D-036)
- Stores are built with `StoreBuilder.build(layout, brand)`; add fixtures to the builder, not by hand in level scenes.
- Lootable fixtures must not get trimesh collision (use `loose` geometry + a `LootContainer` box), or the interaction ray hits the mesh.
- Keep a full store under 60 draw calls (`StoreInstance.draw_call_estimate()`, checked in `test_eft_store.gd`).

### Store brands (D-035)
- Store code reads everything brand-specific from a `StoreBrand`; never branch on a brand id in code.
- Brand art changes go through `tools/brands/generate_brand_assets.py` (or replace a file and record its source in `brand_assets/LICENSES.md`).
- No real chain names, logos, product names or chimes; `test_eft_store_brands.gd` checks names.

### Loot (D-034)
- Loot lives in `LootTable` resources under `game/items/loot_tables/`; never hard-code item lists in containers. Run `validate()` in a test for every new table.
- Containers placed in levels whose node path may change (generated or streamed content) must set `container_id`, or their loot seed changes.
- Never roll loot on scene load; `LootContainer` rolls when its first search completes.

### Inventory screen (D-033)
- Extend `EFTInventoryScreen`; do not edit COGITO's grids or `inventory_interface.gd` beyond optional, default-off switches.
- New panels go into the screen's columns; anything with focus must be reachable with the gamepad (`focus_mode = FOCUS_ALL`) and covered in `test_eft_inventory_ui.gd`.

### Game modes (D-024)
- Every system that spawns enemies, applies survival pressure (hunger, thirst, injury, infection), damages the player, locks areas or runs mission failure checks must ask `GameMode.is_free_roam()` (WP-104) and stay inactive in free roam. Add a test for it.
- Free roam never writes to story save slots.

### Assets (D-010)
- Gameplay code and scenes reference models through the asset catalog or wrapper scenes, never raw files under `assets/characters/` or `assets/weapons/` (ASSET_AND_CONTENT_PIPELINE.md, section 7).
- CC0 is the default; anything else needs the user's approval first.

### Tests
- Every package adds automated tests for its acceptance criteria (`tools/qa/tests/test_eft_*.gd`).
- Tests must run headless, without a GPU.
- Do not weaken or delete existing checks to make a change pass. If behaviour changes on purpose, update the test and state why in the session report.

### Git and documentation
- Git: one commit per package (`WP-xxx: …`) on branch `escape-from-taiwan`.
- Never commit `deliveries/`, `.godot/` or `.qa_logs/`.
- Write documentation in plain English, with Markdown tables for registers.
- Every new system needs its file paths in CURRENT_PROJECT_STATE.md and its API summary in TECHNICAL_ARCHITECTURE.md (or `SYSTEMS.md` for framework systems).

## Assets (WP-004)
- Gameplay references models only through catalog IDs and wrappers (`CatalogVisual`, `HumanoidVisual`); never `load()` a model path in gameplay code.
- A new external file needs an `assets/LICENSES.md` row (and the pack's licence file next to it) in the same commit; `test_eft_assets` checks this.

## Godot 4.2 pitfalls (collected)
- `Timer.start(t)` also sets `wait_time` permanently.
- `PhysicsRayQueryParameters3D.exclude` returns a copy: build the array, then assign it.
- `AnimationNodeTransition.add_input()` breaks the transition: use `input_count` + `set_input_name()`.
- `Vector3` components are 32-bit floats: compare with `is_equal_approx`.
- A child's `_ready` runs before its parent's `@onready` variables are set: resolve parent references lazily.
- `x as T if cond else y` parses unexpectedly: write the condition out.
- Never name an enum `State`: it collides with the framework class `State` (state machine).

## Missions (WP-038)
- Missions are `MissionDefinition` resources in `res://game/missions/` only; never keep mission state in a resource (COGITO's quests do; that is why D-012 chose a new manager).
- Set world flags through `MissionManager.set_flag()`, not `CogitoSceneManager.set_global()` directly, so objectives and failure flags react.
- An autoload that keeps per-game state connects to `CogitoSceneManager.new_game_started` and implements `reset_save_data()`.

## Developer commands (WP-003)
- A system that wants a debug command registers it with `DevTools.register()`; never edit the console for it. Keep commands out of release behaviour (they are off with `escape_from_taiwan/debug/enabled = false`).

## Combat feedback (WP-020)
- A wieldable that deals damage emits `swing_hit(target, info)` or `impact(pos, collider, info)` after `Damageable.deal`; anything else that hurts infected on the player's behalf calls `CombatFeedback.report_hit(target, info)`.
- Do not write `Camera3D.h_offset` / `v_offset` elsewhere; the camera shake owns them.

## Ranged weapons (WP-019)
- A ranged weapon is a `WeaponDefinition` (kind RANGED) plus a `RangedWeaponItemPD`; no per-weapon nodes. Set `ammo_item_name` to the ammo item's display name (COGITO's HUD matches by name).
- Never add projectile bodies: simulate and ray-cast (`Aim.cast()`), excluding the shooter.
- A new wieldable node must be added to the interaction component's `wieldable_nodes` in `eft_player.tscn`.
- Wieldable `unequip()` that awaits an animation must not undo a newer `equip()` of the same node (see `_equip_serial`).
- Tests that aim at a freshly spawned infected must wait for it to settle (about 1 s) before reading hit-zone positions.

## Death (WP-042)
- Player death pauses the tree; a test that kills the player must answer the death screen (`PlayerDeath.return_to_safehouse()` / `load_last_save()`) or load a new game, or the rest of the test runs paused.
- Penalty numbers live as constants in `PlayerDeath` and are PROPOSED until play-tested.

## Saving (WP-041)
- New state that must survive a load: a save provider (player-level state) or `save()` / `set_state()` in the `save_object_state` group (world objects); add it to the "Save format" table and to `test_eft_save_full_*`.
- Item resources are shared per type: state on an item (charge) must be saved by whoever holds the item (inventory: wieldables provider; equipment: equipment provider).
- Never key saved data by `get_tree().current_scene` (it is still the old scene while a save loads); use the node's own scene root.
- Changing the shape of saved data: bump `EFTSave.VERSION` and add a migration (TECHNICAL_ARCHITECTURE.md "Save format").
- The QA runner turns the region-change autosave off; a test that needs it sets `EFTSave.autosave_on_region_change = true` and a per-process `EFTSave.autosave_slot`.

## Missions in the world (WP-040)
- The QA runner sets `XinyiSouth.auto_start_missions = false`; a test that needs the Supply Run sets it to true.
- Mission text is placeholder until a story pass; keep it in the mission resource (`start_message`, `completion_message`, objective `text`), never in code.

## Encounters and navigation (WP-036)
- District encounters are data in the district script (`SPAWN_ZONES`, `LOOT_GUARANTEES`); change numbers there and in PLAN.md together.
- New doors in baked areas need `DoorNavLink.attach_all()` (or `attach()`) after the bake; the navmesh never changes when a door opens.
- Do not judge player reachability on the game navmesh: it is baked for the wider infected agent. Use a player-size bake (see `test_eft_district_encounters`) or a real walk.

## Objectives (WP-039)
- A new objective type is a `MissionObjective` subclass whose `create_watcher()` returns an `ObjectiveWatcher` that connects to signals; never poll in `_process`.
- Game code tells missions about events with `MissionManager.report(event, key, …)` (look the autoload up with `get_node_or_null("/root/MissionManager")` so the code still runs without it).
- Place `ObjectiveArea` / `ObjectiveTarget` nodes in the world for mission targets; do not reference world nodes from mission resources.
- Godot 4.2: `Input.parse_input_event()` did not reach `_unhandled_input` in a headless test; push key events through the viewport (`test_case.send()`).

## Status effects (WP-029)
- A new effect is a `StatusEffect` .tres added to `StatusEffects.LIBRARY`; do not write per-effect nodes.
- Change the player's speed through `EFTCarry.set_speed_modifier(source, …)`, never by writing `WALKING_SPEED` directly (the carry system recomputes it).
- A new medical item is a `MedicalItemPD` with `cures` / `applies`.

## Infection (WP-031)
- Raise or lower infection only through `Infection.add_exposure()` / `reduce_exposure()` / `rest()`; story events listen to `stage_changed` or the MissionManager event `infection_stage`.
- Change stamina regeneration through `CogitoStaminaAttribute.regen_modifiers[source]`, not by overwriting `regen_multiplier` (that one belongs to hunger/thirst).
- A visual symptom must be skippable by an accessibility setting (`escape_from_taiwan/accessibility/*`).
- Extra rows in the status HUD go through `StatusEffects.set_extra(key, icon, text, alpha)`.

## Weather (WP-131)
- **Shared materials:** anything that changes a shared material (wet asphalt) must put it back when its owner leaves the tree. `.tres` materials are shared across scenes for the whole session.
- **Signals:** a system that runs every frame emits its "changed" signal only on real changes (here 0.01). Listeners such as the lighting re-apply their whole look on each one.
- **Godot 4.2 enums:** store a class's own enum in an `int` variable. Typed self-enum variables, ternaries and casts break the parser in places.

## Lighting and looks (WP-130)
- **Night-lit things** (lamps, signs, windows, lanterns): drive them from `T101Lighting.lamps` (on at sunset) through `night_factor_changed`; never from a fixed hour.
- **Effects:** costly ones (SSAO, SSIL, SSR, volumetric fog, SDFGI) are switched by `GraphicsQuality.apply(env)`, never directly. Colours and amounts belong in the lighting.
- **Judging a look change:** use `look_shots.tscn`, with the same views and hours before and after. Hide the HUD (it is a Control under the region, not a CanvasLayer).
- **Tonemapper:** keep its white point near 1 by day. A high white point flattens every midtone and undoes the ambient.
- **Tests:** they run with the story clock off. A test that needs the clock turns `TaipeiRegion.story_clock` on and back off.

## Completability (WP-126)
- Anything a mission or the critical path needs (an item asked for, fuel for a required generator) must be guaranteed somewhere the player can reach without a key they cannot yet have. Random loot is extra, never the only source.
- A mission step counts what happened (the generator started), never just the interaction: report it from the code that does it when the interaction can fail.
- Playthrough tests stash or drop what a player would; a full bag is a real outcome, not a test failure to hide.

## Vehicles (WP-057)
- Godot's `VehicleBody3D` drives along its own +Z axis. Build a vehicle with its front at +Z and turn it 180° to face north; the player looks along its −Z.
- A seated player's camera goes to the seat's eye point using the camera's measured height above the body origin, never a fixed offset.
- A state that must switch off weapons and powers marks the player with a meta flag (`in_vehicle`) that the wieldable component and `PowerCaster` check. `is_movement_paused` is not used for this, because it also freezes mouse look.

## Draw calls in Taipei 101 (WP-126)
- Loaded but unseen interiors still cost draw calls (no occlusion culling). Hide what cannot be seen (`hide_far_storeys`) rather than unloading what streaming needs.
- `tools/qa/shots/t101_floor_attribution.tscn -- <view>` shows each loaded floor's draw calls.

## Power shots and heights (WP-128)
- The player body's origin is its capsule centre, about 0.8 m above the ground: place held props from the camera's eye height and ground effects on a downward ray, never at fixed offsets from the origin.
- `tools/qa/shots/power_shots.tscn` times its frames in game time (physics frames), not wall time, and holds its infected where they spawn, so they never crowd the camera.

## Area powers (WP-127)
- A power affects only infected with a clear line to it: use `PowerEffect.clear_to()` (it ignores the caster, whose body is on the world layer; a plain ray from the player's chest hits the player first). Projectiles aimed at open ground stop at the first wall (`clip_to_world()`).
- Outside forces on infected go through `Infected.push_external(v)` each physics frame (or `fling()` for a launch), never by setting their position or velocity directly.
- Ground effects stay low and translucent; check them in a render from the player's eye height.
- Tests spawn their infected where the geometry is known (inside the lane), and check what a power did to an infected ("was it pulled"), not whether it moved: noise from the power can draw it a little.

## Held power props (WP-107)
- A prop held in front of the camera sits at arm's length (about 1.1 m ahead, 0.55 m to the side, 0.35 m below the eye), never closer: at 0.4 m a 0.36 m slipper filled a third of the view.
- Check a power's look in renders taken late enough: under the software renderer game time runs slower than wall time, so a frame "0.8 s after the cast" can still show the wind-up.

## Power visuals (WP-106)
- A power's props must not block the view of its target area (the beehive rack stands ahead and to the right).
- Timed callbacks on spawned visuals connect to the node's own method (`timer.timeout.connect(node.queue_free)`), never a lambda capturing nodes that may be freed first. Tests hold freed objects through `weakref()`.

## Powers (WP-105)
- A power is a `PowerDefinition` .tres in `game/systems/powers/powers/` plus one `PowerEffect` script. No per-power nodes on the player, no input handling in effects.
- Effects hurt infected through `PowerEffect.hit()` (damage plus knockback arc), so every power shares the same hit reaction.
- Each power has exactly one ability with a clear start, peak and end (the user's rule, D-083).

## Dialogue (WP-053)
- Conversations are `DialogueDefinition` resources in `game/dialogues/`; no dialogue text in code.
- Write texts as plain English source strings: they are the translation keys. Changing a text changes its key, so update translations with it.

## Survivors (WP-052)
- Infected pick targets through `Perception.find_target()` (the player and the `survivor` registry category); never read the player directly in infected code.
- Test areas in Xinyi South (Lane A, Lane B crossing) must stay clear of survivors: a survivor in sight changes which human infected target.

## Taipei 101 loot (WP-050)
- Containers on streamed floors are placed by `T101FloorLoot` with ids `t101/<floor key>/<n>`. They leave the scene-state groups: their state lives in the `t101_loot` provider. Never put streamed-floor nodes in `save_object_state`.

## Taipei 101 access (WP-049)
- Player-facing lift calls use `T101Elevator.player_request()`; use `request()` only for scripted moves (tests, cutscenes), which bypass the access rules.
- Game rules for Taipei 101 objects go into the showcase through its hooks (`access_gate`, `door_handlers`), set by the region before floors build and cleared on exit; never edit the builders for one game rule.

## Population across visible levels (WP-125)
- Areas the player sees together (the mall atrium) share one alive cap through a zone group; never raise the per-zone counts to fill them.

## Population on streamed areas (WP-048)
- Zones of streamed areas start `enabled = false` and turn on when their navmesh is baked. They are removed with `unregister_zone` (living infected are stored, not killed), never just freed.
- Tests that count a region's zones count their own (Xinyi South: ids not starting `t101_`), since loaded Taipei 101 floors add zones.

## Taipei 101 builders (WP-051)
- Floor builders run on a worker thread. They may create nodes and resources outside the tree, but must not touch nodes in the tree, read node transforms, or fill a shared static cache lazily: add the cache to `T101FloorStreamer.prewarm()`.
- Collision in streamed geometry goes through `T101Shapes` (shape owners), never a `CollisionShape3D` child (Godot 4.2 read thread guard).
- `test_t101_streaming_perf` fails if a streamed floor's main-thread step reaches 16 ms.

## Firearms (WP-123)
- A firearm or its ammo may appear only in its own source tables (`police_locker`, `gang_stash`); `test_eft_firearms_rare` fails if it shows up anywhere else.
- GDScript lambdas capture locals by value: accumulate into a Dictionary or Array, not a local float or int (tests included).

## Improvised ranged (WP-122)
- Per-shot behaviour (several pellets, a fire, a pin, a recoverable projectile) is a `WeaponDefinition` option read by `RangedWieldable`; never a per-weapon script or node.
- The `fired` signal's dictionary is the first pellet plus `pellets` (all of them); read `pellets` when a weapon may fire more than one.

## Melee arsenal (WP-110)
- A new melee weapon is two .tres files (definition and item) plus a catalog model; behaviour that several weapons could share goes in `WeaponDefinition` as an option, never as a per-weapon node or an id check.
- Per-item state beyond durability (spray charges) lives on the item and is saved by the equipment provider.

## Throwables (WP-111)
- A throwable is a `ThrowableItemPD` .tres; its behaviour comes from `kind`, never from its id.
- Preview and flight must use `Throwing.simulate()`; do not add a second trajectory calculation.
- Anything that should explode when hit joins the `damageable` group through a `Damageable`; fires and blasts set off the `butane_prop` group.
- Godot 4.2: connect signals to methods, not to lambdas that call a member function (the butane lambda never fired).

## Crafting (WP-045)
- A recipe is a `RecipeDefinition` .tres in `game/crafting/recipes/`; no recipe logic in code.
- A modified weapon is a new item id with its own `WeaponDefinition` (KI-034); never change a base item's resource at runtime.

## Time skip (WP-044)
- Anything that changes with in-game time joins the group `TimeSkip.GROUP` and implements `on_time_skip(hours, real_seconds)` by calling its own advance code; it must not replay noises or symptoms.
- A second interaction on E for an object: add an `AltInteraction` and give the object `alt_text` and `interact_alt(pic)`.

## Store power (WP-115)
- Anything a store's power drives goes through its `StorePower` (never `set_power` from outside, except tests); appliances return `true` from `StorePower.use_appliance` when handled.
- World systems not on the player use `GameTime.hours_per_second()` / `GameTime.running()` for in-game time.

## Dressing and draw calls (WP-037)
- Repeated props go into a merged `MeshKit` mesh (one surface per material) or a MultiMesh, never a node per prop; small props do not cast shadows.
- Geometry that cannot be seen from afar (inside closed cores, far interiors) gets a visibility range (`VisibilityLimiter`), applied game-side.
- Dressing has no colliders unless it must block; anything that blocks goes through the navigation root and the reachability checks.
- Sign text lives in `signage.json`; after editing it, rerun `tools/fonts/make_signage_font.py` (the test fails on a missing character).
- Measure before and after with `perf_capture.tscn`; find the cause with `drawcall_attribution.tscn`.

## Fatigue (WP-030)
- Do not write `StaminaAttribute.value_max` elsewhere: `Fatigue` owns it (base x tired/exhausted factor).
- Anything that costs stamina tires the player automatically. To restore rest, use `Fatigue.rest(hours)` (sleep) or `FoodItemPD.fatigue_restore` (drinks).

## Survival needs (WP-028)
- New food or drink is a `FoodItemPD` (hunger_restore / thirst_restore); do not route nutrition through `attribute_name`.
- Anything that drains the player over time must stop in free roam, while paused and while a UI is open, and clamp frame time (loading stalls), like `SurvivalNeeds`.
- Tests that need a stretch of time call `SurvivalNeeds.advance(hours, real_seconds)` instead of waiting.
- Tests that save must use a per-process slot name (`"qa_x_%d" % OS.get_process_id()`): stress runs execute in parallel.

## Population (WP-025)
- Do not place infected by hand in regions for ambient pressure: add an `InfectedSpawnZone` under the region's `PopulationManager`.
- The QA runner sets `PopulationManager.default_auto_spawn = false`; a test that needs spawning sets `auto_spawn = true` on the manager and turns it off again.
- Spawn through `PopulationManager.spawn_at()` (pooled, counted, LOD-managed), not by instancing `infected.tscn`.

## Weapons (WP-018)
- A weapon is a `WeaponDefinition` .tres plus an item (`MeleeWeaponItemPD` for melee) pointing at it and at a catalog model; do not add a wieldable node per weapon.
- Melee hits go through `Damageable.deal` once per target per swing; set `DamageInfo.stagger` instead of inflating damage to force a stagger.

## First-person weapons (WP-007)
- New wieldables opt into the rig with metas: `fp_grip` (required for arms), `fp_two_handed`, `fp_ads_fov`, `fp_ads_offset`. Do not write ADS code inside a wieldable.
- Aim with `FPWeaponRig.get_aim_ray()` / `Aim.from_camera()`; never raycast from the camera with the player's own body included.
- Change the first-person FOV through the camera controller's `target_fov`, not `camera.fov`.

## Infected and pooled characters (WP-021)
- Weapons find infected through hit zones on layer 4 (`collide_with_areas = true`) and apply damage with `Damageable.deal(collider, info)`.
- Pooled characters reset everything in `_on_pool_acquire()` and never rely on `_ready()` running again; register in EntityRegistry only while in the world.
- A new infected variant is an `InfectedSettings` resource in `game/characters/infected/variants/`; behaviour differences go through settings fields read by generic code, never `if variant_id == ...`. Changing `settings` on a live or pooled body requires `apply_settings()` (WP-026).
- Shove the player with `PlayerController.push(v)`; do not write its velocity.
- Only infected react to `SCREAM` noises; anything that alerts infected in a chain must be bounded (one hop, cooldown, global cap) like `Infected.try_scream()` (WP-027).
- New noise types are appended at the end of `NoiseEvent.Type` (stored indices).
- Doors are built with `InteriorKit.door()` (survival doors). A door that must stay shut for gameplay (safehouse) sets `breakable = false` / `forceable = false`; never remove its nav link.
- A state that emits a signal whose handler may change state must return if it is no longer current (`state_machine.current_state != self`).

## Animation (WP-006)
- NPC animation goes through `HumanoidCharacter` and logical clip names; never reference a model's own clip names in gameplay code.
- Godot 4.2: build `AnimationNodeTransition` inputs with `input_count` + `set_input_name()`, not `add_input()`.

## Noise (WP-017)
- Anything audible to AI emits through `NoiseSystem.emit_noise(...)` with a `NoiseEvent.Type`; AI hears through a `NoiseListener`, never by polling the player.

## Damage (WP-016)
- Every hit goes through `Damageable` (`Damageable.deal(collider, info)` from weapons, `apply_damage(info)` otherwise) with a `DamageInfo`; never subtract from a health attribute directly in game code.
- Do not combine COGITO's `HitboxComponent` with a `Damageable` on the same object (double damage).

## Safe zones (WP-035)
- Anything that spawns infected or hostile pressure must reject points where `SafeZone.is_safe(get_tree(), point)` is true, and needs a test for it.
- Player storage uses `LootContainer.persistent_storage`; never give a storage container a loot table.

## Status vocabulary (used everywhere)

| Status | Meaning |
|---|---|
| NOT STARTED | Defined, ready when dependencies are complete |
| PLANNED | Outline only, or waiting on later phases |
| IN PROGRESS | Partially implemented; remaining steps documented |
| IMPLEMENTED | Code exists; not verified by tests |
| TESTED | Automated or recorded manual tests pass; acceptance not fully met or awaiting confirmation |
| COMPLETE | Every acceptance criterion met with evidence |
| BLOCKED | Cannot proceed; blocker named |
| NEEDS REWORK | Exists but unsuitable; reason recorded |
