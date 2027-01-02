# game/ – Escape from Taiwan game code

All Escape from Taiwan code, scenes and data live here (decision D-003). The framework (`framework/`, `modules/`) stays genre-neutral; the Taipei 101 level (`taipei101/`) stays a reusable level whose part scenes the game instances.

Folders are created only when a work package puts a file in them. The planned layout is in `documentation/project/TECHNICAL_ARCHITECTURE.md` ("Planned `game/` layout").

## Current contents

| Path | What | Added by |
|---|---|---|
| `menus/eft_main_menu.tscn/.gd` | Main menu (the project's main scene). Its entries are Continue, New Game (save slots → the prologue), Options, Credits and Quit; free roam, the Taipei 101 showcase and the framework's demo are in the test menu (WP-254). | WP-001 |
| `player/eft_player.tscn/.gd` | The game's first-person player (`EFTPlayer`, inherits the framework player): inventory, wieldables, attributes, civilian movement preset (`eft_movement_settings.tres`), 12-slot inventory. The `Wieldables` mount carries COGITO's flashlight (WP-009). | WP-005 |
| `ui/eft_player_hud.tscn` | Game HUD; inherits the COGITO kit HUD (inventory screen, hotbar, wieldable HUD). | WP-005 |
| `systems/inventory/` | Carry weight: `CarrySettings`, `EFTInventoryPD` (weight-limited player inventory), `EFTCarry` player component (D-031). Equipment and quick slots: `EquipmentPD`, `EFTEquipment` (D-032). | WP-012, WP-013 |
| `world/stores/` | Store brands (`StoreBrand`, `brands/`, `brand_assets/`), brand preview, and the store kit (`StoreLayout`, `StoreBuilder`, `StoreInstance`, `StoreAppliance`, `layouts/`); the FamiWay in Xinyi South (D-035, D-036). | WP-113, WP-033 |
| `assets/` | Asset catalog, catalog wrappers, project-made placeholder models (D-041). | WP-004 |
| `characters/infected/` | Infected base character, settings and variants (D-043). | WP-021 |
| `characters/infected/variants/` | Runner, brute, crawler settings (D-063). | WP-026 |
| `characters/humanoid/` | HumanoidVisual wrapper (catalog character + logical clips); HumanoidCharacter (AnimationTree) and humanoid_npc.tscn. | WP-004, WP-006 |
| `debug/dev_tools.gd` | Developer console, overlay, command registry (D-058). | WP-003 |
| `items/weapons/ranged_wieldable.gd`, `items/types/ranged_weapon_item_pd.gd` | Ranged weapons (D-057). | WP-019 |
| `systems/respawn/`, `ui/death_screen/` | Death screen, respawn, death bag (D-056). | WP-042 |
| `systems/save/` | Save version, migrations, autosave (D-055). | WP-041 |
| `world/navigation/door_nav_link.gd` | Navigation links through open doors (D-053). | WP-036 |
| `systems/missions/objectives/`, `ui/hud/mission_tracker.*` | Objective types, world triggers, mission HUD (D-052). | WP-039 |
| `systems/missions/`, `missions/` | Mission framework and mission definitions (D-012). | WP-038 |
| `systems/status/`, `items/types/medical_item_pd.gd` | Status effects, injuries, medical items (D-051). | WP-029 |
| `systems/survival/fatigue*.gd` | Fatigue ("Rest" bar) and its max-stamina penalty (D-061). | WP-030 |
| `world/objects/survival_door*` | Survival doors: planks, forcing, breaking (D-065). | WP-010 |
| `world/regions/taipei/xinyi_south/xinyi_south_dressing.gd`, `world/rendering/` | District dressing; visibility limits (D-066). | WP-037 |
| `world/stores/store_power.gd`, `core/game_time.gd` | Store power, generator, appliances, doors, spoilage (D-068). | WP-115 |
| `world/stores/store_kiosk.gd` | Kiosk screen: news, request board, printing (D-069). | WP-116 |
| `systems/time/`, `world/safehouse/sleep_menu.gd`, `world/objects/alt_interaction.gd` | Time skip and sleeping (D-070). | WP-044 |
| `systems/powers/effects/uncle_rage.gd`, `systems/powers/powers/uncle_rage.tres` | Uncle Rage (D-088). | WP-128 |
| `systems/powers/effects/tapioca_vortex.gd`, `systems/powers/powers/tapioca_vortex.tres` | Tapioca Vortex (D-087). | WP-127 |
| `systems/powers/effects/divine_slipper.gd`, `systems/powers/powers/divine_slipper.tres` | Divine Slipper (D-086). | WP-107 |
| `systems/powers/effects/beehive_blast.gd`, `systems/powers/powers/beehive_blast.tres` | Beehive Blast (D-085). | WP-106 |
| `systems/powers/`, `items/definitions/medical/serum_vial.tres` | Powers framework (D-084). | WP-105 |
| `systems/dialogue/`, `ui/dialogue/`, `dialogues/` | Dialogue (D-082). | WP-053 |
| `characters/survivor/` | Survivor NPC (D-081). | WP-052 |
| `vehicles/drivable_car.gd` | The drivable car (D-089). | WP-057 |
| `core/graphics_quality.gd` | Graphics quality Low / Medium / High (autoload `GraphicsQuality`, D-091). | WP-130 |
| `systems/weather/weather.gd` | Weather and wet streets (D-092). | WP-131 |
| `world/regions/taipei/xinyi_south/garbage_truck.gd`, `truck_switch.gd` | The abandoned garbage truck playing Für Elise: a noise lure the player can switch off (D-095). | WP-134 |
| `world/regions/taipei/xinyi_south/xinyi_south_street_kit.gd` | Taiwanese street details: window cages, rooftop sheds and tanks, lanterns, shrine, mailboxes, mirrors, green strips (D-093). | WP-133 |
| `world/regions/taipei/t101_floor_loot.gd`, `t101_prop.gd`, `missions/t101_*.tres`, `items/loot_tables/t101_*.tres` | Taipei 101 loot and missions (D-080). | WP-050 |
| `world/regions/taipei/t101_access.gd`, `t101_generator.gd`, `items/definitions/quest/keycard_*.tres` | Taipei 101 power, keycards, fire stairs (D-079). | WP-049 |
| `world/regions/taipei/t101_floor_population.gd` (mall, parking, links), `systems/population/` (group caps) | Mall and parking infected (D-078). | WP-125 |
| `world/regions/taipei/t101_floor_population.gd`, `systems/population/` (store / restore), `taipei101/interiors/t101_floor_nav.gd` | Infected on Taipei 101 floors (D-077). | WP-048 |
| `taipei101/interiors/t101_floor_streamer.gd`, `taipei101/core/t101_shapes.gd` (outside game/) | Threaded Taipei 101 floor streaming (D-076). | WP-051 |
| `items/weapons/definitions/` (police shotgun, worn pistol), `items/loot_tables/gang_stash.tres` | Rare firearms (D-075). | WP-123 |
| `items/weapons/definitions/`, `items/definitions/weapon/`, `items/definitions/ammo/` (rocket rack, speargun, flare gun, PVC cannon) | Improvised ranged (D-074). | WP-122 |
| `items/weapons/definitions/`, `items/definitions/weapon/` (wok, bamboo spear, MRT hammer, fire extinguisher, golf umbrella) | Melee arsenal (D-073). | WP-110 |
| `items/weapons/throwing.gd`, `items/types/throwable_item_pd.gd`, `systems/combat/` throw effects | Throwables (D-072). | WP-111 |
| `systems/crafting/`, `crafting/recipes/`, `ui/crafting/`, `world/safehouse/workbench.gd` | Crafting (D-071). | WP-045 |
| `systems/infection/` | Infection exposure, stages, symptoms, blur effect (D-060). | WP-031 |
| `systems/survival/`, `items/types/food_item_pd.gd` | Hunger and thirst, food items (D-050). | WP-028 |
| `systems/population/` | Spawn zones and the population manager (D-049). | WP-025 |
| `items/weapons/`, `items/types/` | Weapon definitions, melee item type, generic melee wieldable (D-048). | WP-018 |
| `player/fp_arms/` | First-person weapon rig: arms, ADS, sway, bob, recoil (D-047). | WP-007 |
| `systems/noise/` | Noise events: NoiseSystem autoload, listeners, sources, player noise (D-040). | WP-017 |
| `systems/combat/` | Damage pipeline: DamageInfo, Damageable, HitZone (D-039); combat feedback (D-062). | WP-016, WP-020 |
| `ui/hud/combat_feedback_hud.gd` | Hit marker and damage-direction indicator. | WP-020 |
| `world/safehouse/` | Starting safehouse: interior, safe zone, bed (save), door bolt, storage chest (D-038). | WP-035 |
| `world/interiors/` | Building interiors: `InteriorKit` helpers, the walk-up apartment and the clinic/pharmacy + office (D-037). | WP-034a, WP-034b |
| `systems/loot/` | Loot tables, entries and lootable containers (D-034). | WP-015 |
| `items/loot_tables/` | Loot table data. | WP-015 |
| `world/objects/containers/` | Placeholder lootable container prefabs. | WP-015 |
| `ui/inventory/` | EFT inventory screen around COGITO's inventory interface (D-033). | WP-014 |
| `items/` | Item schema `EFTItemData`, `ItemDatabase` autoload, definitions/<category>/<id>.tres, placeholder icons, generic pickup (D-030). | WP-011 |
| `core/game_mode.gd` | Autoload `GameMode`: Story / Free Roam (D-024). | WP-104 |
| `debug/free_roam/free_roam_controller.gd` | Free roam: all cameras, invulnerable, noclip (N), teleport panel (F2), help line. | WP-104 |
| `world/regions/taipei/xinyi_south/` | Xinyi South district: `PLAN.md`, `XinyiSouth` (navigation region), `XinyiSouthBuilder` (procedural blockout). | WP-032 |
| `world/regions/taipei/taipei_story_boundary.gd` | Story-mode play area walls and jersey barriers (`TaipeiStoryBoundary`). | WP-032 |
| `world/regions/taipei/taipei_outbreak_dressing.gd` | Outbreak dressing: abandoned cars, scooters, litter, police tape; story-mode barricades on Taipei 101 (`TaipeiOutbreakDressing`). | WP-047 |
| `world/regions/taipei/taipei_pois.gd` | Points of interest for teleports. | WP-104 |
| `world/regions/taipei/taipei_region.tscn/.gd` | The Taipei region (outbreak flag on, WP-047) (`TaipeiRegion`, extends `T101World`). It instances the Taipei 101 part scenes, places the start connector `XinyiSouthSafehouse` in Xinyi South at (-40, 1.15, 150) facing the tower, and keeps story mode first person only. | WP-001 |

## Rules

- Tests go in `tools/qa/tests/test_eft_*.gd`.
- Systems that spawn enemies or apply pressure must respect the game mode (`documentation/development/DEVELOPMENT_RULES.md`, "Game modes").
- Gameplay references models only through the asset catalog (from WP-004).
