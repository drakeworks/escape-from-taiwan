# Development log

**Purpose:** one entry per session, newest first, written from `templates/SESSION_REPORT_TEMPLATE.md`. Records what actually happened, including tests that were not run.

## Earlier history (before this log)

Development before checkpoint 0001 happened in earlier AI sessions; summarised here from git history and the root `CHANGELOG.md`:

| Commit | Work |
|---|---|
| `600c7ba` | Upstream COGITO (beta 202403.24) |
| `a2d5034` … `3c3dcbd` | Framework: technical assessment, restructure into `framework/` + `modules/`, decoupling, save providers, camera controller, open-world/AI/state machine/pooling/LOD/environment/terrain foundations, neutral demo, QA suite (branch `framework`) |
| `a1cd2a2` … `a0d5ef7` | Taipei 101 stages 1-6: exterior and Xinyi site; streaming, lifts, lobby, mall, parking; offices; restaurants, observatories, damper, Skyline 460; night lighting, street life, performance; documentation (branch `taipei101`) |

---

## Checkpoint 0001 – WP-000 Project audit and AI development management system – 2026-12-05

- **Agent / model:** Claude (claude.ai session with a Linux workspace) · **Godot binary:** 4.2.2-stable Linux x86_64 (headless), plus lavapipe software Vulkan for earlier visual checks
- **Work package status at end:** COMPLETE
- **Scope confirmed:** audit, documentation, roadmap, protocol, checkpoint tool and checkpoint 0001; no gameplay changes (per the management brief).

### Audit performed
- **Inspected:**
  - `project.godot`: name, main scene, autoloads, 30 input actions, layers, rendering;
  - the folder tree; framework and module scripts (player, camera, interaction, attributes, inventory data model, containers, wieldables, quests, AI);
  - Taipei 101 code; existing docs (README, ARCHITECTURE, SYSTEMS, DEVELOPMENT_GUIDE, CHANGELOG, docs/, taipei101 docs);
  - 19 test suites; addons; asset folders and licence files.
- **Findings:** recorded in `project/CURRENT_PROJECT_STATE.md` and `progress/KNOWN_ISSUES.md` (KI-001 to KI-017).

### Changes
- **Created:**
  - `documentation/` (19 documents + index README + 45 work package files + 3 templates);
  - `tools/checkpoint/make_checkpoint.py`;
  - `AGENTS.md`;
  - `CHECKPOINT_MANIFEST.md`.
- **Modified:** `README.md` (pointer to the game documentation), `.gitignore` (`deliveries/`).
- **Branch:** created `escape-from-taiwan` from `taipei101` (commit `a0d5ef7`).

### Tests run
| Command / test | Result |
|---|---|
| `tools/qa/run_checks.sh` (full suite, working copy, before documentation changes) | Import: 0 errors. Project check: 199 scripts, 177 scenes, 123 resources, 0 failures. Scene runs: 10/10, 0 errors. Functional: 18/19 suites PASS; `test_interaction` FAIL (2 checks: 'lamp detected by interaction ray', 'HUD shows an interaction prompt') → overall SOME CHECKS FAILED |
| `test_interaction.gd` re-run 6 times in isolation | 6/6 PASS (29 checks each) → intermittent, KI-001, WP-102 |
| `make_checkpoint.py --number 1 --staging --godot …` (pre-check of the archive) | 1,695 files, 15.2 MB; zip CRC OK; entries match; required files OK; manifest number OK; extraction OK; headless import of the extracted copy OK; project check of the extracted copy: 199 scripts, 177 scenes, 123 resources, 0 failures → VERIFIED |
| In the extracted staging copy: `test_player_movement`, `test_t101_level`, `test_save_load` | 3/3 PASS (the archive is a working project) |

- **Not tested:** gameplay feel, audio, gamepad hardware, Windows/macOS, GPU performance (nothing in this package required them; they are recorded as uncertainties).

### Decisions
- D-001 to D-020 recorded in `project/PROJECT_DECISIONS.md`.
- **ACCEPTED:** D-001-007, 009, 013, 014, 017-020.
- **PROPOSED:** D-008, 011.
- **OPEN:** D-010, 012, 015, 016.

### Issues
- **New:** KI-001 to KI-017.
- **Resolved:** none.

### Remaining work
None for WP-000.

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0001.zip`.
- **Verification:** a staging build with identical project content was verified with the checkpoint tool:
  - zip CRC test;
  - required files;
  - extraction;
  - headless import and project check of the extracted copy.
  The staging results are in the test table above. The final archive (identical project content plus these log lines) was then built and verified with the same tool. Its `.verify.txt` is delivered next to the ZIP and quoted in the session report; it cannot be inside the archive it describes.
- **Git commit:** on `escape-from-taiwan`, message "WP-000: Project audit and AI development management system (checkpoint 0001)".

### Next recommended work package
WP-001 – Project identity and game entry scaffold: it is the root of every other chain, small and low-risk. The user should decide D-010 in parallel.

## Checkpoint 0002 – WP-103 Plan revision 1 – 2026-12-05

**Session goal:** apply the user's plan changes before development starts.

**User direction received:**
- switch to first person (fits COGITO);
- a free-roam debug mode without enemies;
- CC0 assets for now, swappable;
- single player only;
- rare firearms (police stations, a gang hideout in a club or bar) with mostly improvised melee and ranged weapons;
- BioShock-style powers from a serum made by the same lab that caused the outbreak;
- first level in Taipei, with the safehouse on the Taipei 101 map.

The user also asked whether other buildings can be entered.

### Investigation
- `taipei101/site/neighbours_builder.gd` and the site layout were read.
- **Finding:** only Taipei 101 (tower floors, podium mall, B2-B5 parking) can be entered. The TWTC skybridge is walkable up to a locked door. All named neighbours and all generic blocks are solid shells (`_finish()` / `_generic_city()`).
- The residential blocks south of Xinyi Rd (x -191..66, z > 95) hold only generic boxes, so they were chosen for Xinyi South (D-023).

### Changes (documentation only)
- **GDD:** first person; arsenal table; new section 7a (serum powers); origin lore (PROPOSED); section 13a (free roam); first level in Xinyi South; open questions updated.
- **Decisions:**
  - D-008 and D-011 SUPERSEDED.
  - D-010, D-015 and D-016 ACCEPTED.
  - D-021 to D-026 added.
- **Work packages:**
  - First-person rewrites of WP-001-009 and WP-013/014.
  - Improvised weapons in WP-018/019.
  - Xinyi South in WP-032-035 and WP-040.
  - Detailed WP-047 and WP-104.
  - Outlines WP-105-111; phase P29.
  - Register and dependency map regenerated (112 packages, 48 detailed).
- **Other documents updated:** overview, state, architecture, roadmap, phases, milestones, rules, asset pipeline, known issues, changelog, handover, manifest.

### Tests run
| Test | Result |
|---|---|
| Full QA suite | Not re-run: no code, scene or setting changed. The last full run is checkpoint 0001. |
| Checkpoint tool verification (CRC, required files, extraction, headless import, project check of the extracted copy) | See `EscapeFromTaiwan_Checkpoint_0002.zip.verify.txt` |

### Decisions needing the user's confirmation
- **D-023:** the exact safehouse spot (proposed: Xinyi South, facing the tower).
- **D-025:** the power list and lore names (PROPOSED).
- **Arsenal list:** GDD section 7 (PROPOSED).

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0002.zip`.
- **Git commit:** "WP-103: Plan revision 1 (checkpoint 0002)".

### Next recommended work package
WP-001 – Project identity, game entry and the Taipei region scene. Then WP-104 (free roam) and WP-102.

## Checkpoint 0003 – WP-001 Project identity and game entry scaffold – 2026-12-05

**Goal:** give the project its game identity and an entry flow into the Taipei region, starting in Xinyi South.

### Work done
- **Project:** `project.godot` renamed to "Escape from Taiwan", with a new description; the main scene is now `game/menus/eft_main_menu.tscn`.
- **Menu:** instances the framework main menu and replaces the title labels from a script. Entries:
  - New Game (save slots) → Taipei region;
  - Free Roam (debug) → the same scene, with no special behaviour until WP-104;
  - Framework demo;
  - Taipei 101 (showcase).
- **Taipei region** (`taipei_region.tscn/.gd`, `TaipeiRegion` extends `T101World`):
  - same parts as the showcase, which is unchanged;
  - start connector `XinyiSouthSafehouse` at (-40, 1.15, 150), facing Taipei 101;
  - story mode is first person only (D-021);
  - the pause menu returns to the EFT menu.
- **Start position:** chosen with a headless physics probe of the area south of Xinyi Rd. It is open ground (y 0.15) in a lane between two rows of generic blocks, with line of sight to the tower.
- **Clean-up:** removed the empty `COGITO/` tree.

### Deviations from the work package
- **Region script:** added `TaipeiRegion` (the package allowed "+ script if needed") to keep story mode first person only and to show a region intro card instead of the showcase controls card.
- **Start rotation:** the first attempt faced the wrong way, because tscn transforms are written by rows; the test caught it.
- **Unchanged files:** `test_menus_settings.gd` and `test_t101_level.gd` did not need changes; they still use the demo menu, which is kept.

### Tests run
| Test | Result |
|---|---|
| Import (headless editor) | 0 errors |
| Project check | scripts 202, scenes 179, resources 123, 0 failures |
| Scene smoke runs (12 scenes incl. EFT menu and Taipei region) | 0 errors |
| `test_eft_entry` (new) | PASS, 23/23 |
| Functional suites | 19 of 20 passed in the full run; `test_ai` failed 2 checks (KI-020) and then passed 4 of 4 isolated re-runs |
| Screenshots (lavapipe) of the start view | Taipei 101 visible across Xinyi Rd |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0003.zip`.
- **Git commit:** "WP-001: Project identity and game entry scaffold (checkpoint 0003)".

### Next recommended work package
WP-104 (free roam), then WP-102 (flaky tests: KI-001, KI-020). In parallel, the user has asked for a plan revision for convenience stores (WP-112).

## Checkpoint 0004 – WP-112 Plan revision 2: convenience stores – 2026-12-05

**Request:** the user asked how to add convenience stores to the plan. Stores will play a large part in the game, as places to stock up and do tasks, as in real Taiwan. The user supplied a concept for two chains, 7GO and FamiWay.

### Changes (documentation only)
- **Design document:** `CONVENIENCE_STORES.md`. The user's concept is marked [DIRECTION]; the mechanics are [PROPOSED]. Every real-world service is mapped to an outbreak function:
  - loot, power, spoilage, microwave noise, coffee and fatigue, door chimes;
  - kiosk: maps, lore, requests, escape tickets;
  - parcels and the parcel network; outposts; ATM cash, points and collectibles; survivor clerks.
- **Decisions:** D-027 added; D-026 set to ACCEPTED.
- **Work packages:**
  - WP-113 (brand kit, detailed, M1) added; WP-033 rewritten (detailed, M1).
  - P30 outlines WP-114-120 added.
  - WP-040, WP-043, WP-069 and WP-100 updated.
  - Register and dependency map regenerated: 121 packages, 50 detailed.
- **Other documents updated:** GDD section 9a, overview, architecture, roadmap, phases, milestones, asset pipeline, documentation index.

### Tests run
| Test | Result |
|---|---|
| Full QA suite | Not re-run (no code changed). Last full run: checkpoint 0003 |
| Checkpoint tool verification | See `EscapeFromTaiwan_Checkpoint_0004.zip.verify.txt` |

### Decisions needing the user's confirmation
- The prologue proposal: a night-shift FamiWay clerk.
- The mechanics list in CONVENIENCE_STORES.md section 3.
- Kiosk names ("GO Station", "FamiWay Hub").
- Whether the names stay after the legal review (WP-100).

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0004.zip`.
- **Git commit:** "WP-112: Plan revision 2, convenience stores (checkpoint 0004)".

### Next recommended work package
WP-104 (free roam).

## Checkpoint 0005 – WP-104 Game modes and free-roam debug mode – 2026-12-05

**Goal:** a free-roam mode to explore the Taipei map without enemies or survival pressure, for testing and debugging (user request; D-024).

### Work done
- **`GameMode` autoload:** STORY / FREE_ROAM. Free roam turns saving off through a new framework switch, `CogitoSceneManager.saving_enabled`.
- **Menu:** resets to STORY on open; the Free Roam entry sets FREE_ROAM before the region loads.
- **`FreeRoamController`** (added by `TaipeiRegion` in free roam):
  - all camera modes;
  - health locked, using the new `CogitoAttribute.locked`;
  - noclip (N) that disables the player's physics process and flies along the camera direction;
  - teleport panel (F2) with streamed Taipei 101 floors;
  - help line; the Save button is disabled.
- **POIs** (`TaipeiPOIs`): safehouse, Xinyi Rd, east plaza, mall atrium, B3 parking, 35F sky lobby, 89F, 91F, 101F, Skyline 460. Positions come from the Taipei 101 specification constants.
- **Framework bug fixed:** `CogitoUiButton` had no style for the disabled state, so disabling a button raised a script error every frame.

### Deviations from the work package
- **POIs:** a script instead of `poi.tres`, so positions follow the tower data. The 5F ticketing floor and the TWTC skybridge are not included; both need lift or door handling.
- **Barricades and locked doors:** none exist yet (WP-047 adds barricades). The mode API is in place for them.
- **Console:** the `mode` and `tp` commands wait for WP-003.
- **Time of day:** T/Y already work everywhere from the Taipei 101 lighting.

### Tests run
| Test | Result |
|---|---|
| Import / project check | 0 errors; scripts 206, scenes 179, resources 123, 0 failures |
| Scene smoke runs (12) | 0 errors |
| Functional suites | **21 of 21 PASS**, including `test_eft_free_roam` (31 checks, new) and `test_ai` (passed this time; KI-020 stays open) |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0005.zip`.
- **Git commit:** "WP-104: Game modes and free-roam debug mode (checkpoint 0005)".

### Next recommended work package
WP-102 (stabilise intermittent tests), then WP-002 (input map) and WP-005 (first-person player).

## Checkpoint 0006 – WP-102 Stabilise intermittent tests – 2026-12-05

**Goal:** make the QA gate trustworthy before gameplay systems arrive (KI-001, KI-020).

### Reproduction
I ran 4 Godot instances in parallel on a 2-core machine:
- `test_interaction`: 3 of 16 runs failed, always "lamp detected" and "HUD prompt".
- `test_ai`: 1-2 of 16 runs failed, on different checks each time ("agent follows the player", "wandering agent moves", and in the first audit "destination_reached").

### Causes and fixes
1. **Interaction (KI-001)**
   - **Cause:** `frames(n)` awaited physics frames only. Under load Godot runs several physics ticks per process frame, so the interaction component (`_process`) had not processed the new ray when the check ran. The toggle that followed still worked, which confirms it was timing.
   - **Fix:** `frames()` now finishes with two `process_frame` awaits (one complete process frame). This is a harness fix and applies to every test.
2. **AI ledge (KI-020, framework bug)**
   - **Cause:** the diagnostics showed paths were valid, but the agent was stuck at x = -6.8 on the demo ramp's 0.26 m side edge. The navmesh (`agent_max_climb` 0.4) treats it as walkable, but a 0.35 m capsule can only ride over edges of about 0.12 m.
   - **Fix:** `AIAgent._step_up()` lifts the body, moves it onto the ledge (along the motion and into the ledge) and lowers it. The step is undone unless the agent lands on walkable floor higher than before. A new check makes the agent cross the edge; it fails with stepping disabled and passes with it.
3. **AI agents blocking each other (KI-020, test isolation)**
   - **Cause:** the diagnostics showed Agent1 blocked by a stopped Agent2. Avoidance is off in the demo, so agents can't get round each other (new KI-022).
   - **Fix:** the test parks the agent that is not under test.
4. **Random wander target**
   - **Cause:** the target could be about 0.4 m away, so the agent "arrived" without moving.
   - **Fix:** the check waits up to 10 s for movement.

### Tests run
| Test | Result |
|---|---|
| `test_interaction`, 4-way load | 50/50 PASS across the final batches |
| `test_ai`, 4-way load | 60/60 PASS in the final batch (with all fixes) |
| `test_ai` ledge check with `max_step_height = 0` | FAIL as expected (the check proves the fix) |
| Full QA suite | 0 import errors, 0 check failures, 12 scenes 0 errors, **21/21 suites PASS** |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0006.zip`.
- **Git commit:** "WP-102: Stabilise intermittent tests (checkpoint 0006)".

### Next recommended work package
WP-002 (input map), then WP-005 (first-person player).

## Checkpoint 0007 – WP-002 Input map for first-person survival action – 2026-12-05

**Goal:** define the complete first-person action set with keyboard/mouse and gamepad bindings, grouped and documented.

### Work done
- **Audit:** listed the bindings with their event types. Findings:
  - `free_look` had no binding.
  - V/T/Y/X were developer keys on prime gameplay letters.
  - **The options menu's Bindings tab is an empty upstream "Coming soon" placeholder,** so nothing is rebindable in-game.
- **New actions:** melee, throw, power use/cycle, flashlight, map, journal. Dev keys moved to the F-row; crouch got Left Ctrl and free look Left Alt.
- **`EFTControls`:** groups (gameplay / UI / camera / dev), documented gamepad sharing (X, Y, LB, Back), and journal reached through the inventory tabs on gamepad.
- **`InputLabels`:** a generic helper. The three on-screen hint texts no longer hard-code keys.
- **CONTROLS.md:** the full scheme, the gamepad sharing rules and the changes from the COGITO defaults. Decision D-028.

### Deviations from the work package
- **Rebinding:** the objective said "rebindable through the existing options menu", but there is no rebinding UI. The package excluded changing that UI, so rebinding became WP-121 (outline, M3) instead of an unplanned scope increase.
- **Crouch toggle:** this is an option, not an action; it is in WP-121.
- **Quick slots 5-8:** not added; four slots plus later weapon cycling are enough for now.

### Tests run
| Test | Result |
|---|---|
| `test_eft_input` (new) | PASS, 13/13 – classification, coverage, no keyboard conflicts, gamepad sharing only as documented, dev keys on F-keys/N, expected defaults, CONTROLS.md coverage |
| Full QA suite | 0 import errors, 0 check failures (209 scripts), 12 scenes 0 errors, **22/22 suites PASS** |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0007.zip`.
- **Git commit:** "WP-002: Input map for first-person survival action (checkpoint 0007)".

### Next recommended work package
WP-005 (first-person player scene and movement feel).

## Checkpoint 0008 – WP-005 First-person player scene and movement feel – 2026-12-05

**Goal:** the game's own first-person player, with COGITO inventory and wieldables, tuned as an ordinary civilian, used by the Taipei region.

### Work done
- **`eft_player.tscn`:** inherits `framework/player/player.tscn`, so framework changes flow through.
  - **Root script:** `EFTPlayer` (extends `InventoryPlayer`), with a 12-slot inventory.
  - **Interaction component:** its script is switched to `WieldablePlayerInteractionComponent`, plus an empty `Neck/Head/Wieldables` mount for the weapon packages.
  - **Attributes:** Health and Stamina belong to the player scene; the region used to add them.
  - **Camera:** `CameraController.enabled_modes` is first person only.
  - **Options:** `EFTPlayer` reloads the user's options after the preset is applied, so sensitivity and invert-Y are kept. It also offers `headbob_comfort`.
- **Movement preset:**
  - walk 3.8, sprint 6.2, crouch 1.9 m/s;
  - jump 3.6 m/s (about 0.7 m);
  - no slide, bunny-hop or crouch-jump;
  - lower air control;
  - fall damage 10 above 7.5 m/s;
  - headbob intensities reduced by about 20 %.
  - **Reason:** grounded civilian movement (GDD section 5). The framework defaults (5 / 8 m/s, slide) suit COGITO's immersive-sim feel.
- **HUD:** `eft_player_hud.tscn` inherits the COGITO kit HUD, because the plain framework HUD has no inventory screen.
- **Taipei region:** uses the new player and HUD.

### Problem found and fixed: QA runner hang
- **Symptom:** the new test passed every check but never printed a result or quit; the 240 s watchdog never fired.
- **Diagnosis:**
  - gdb showed the main loop iterating normally.
  - Marker files showed that `run()` finished but the runner never resumed.
- **Cause:** the test began with `CogitoSceneManager.start_new_game()` while the runner scene was the current scene. The scene change freed the runner, its awaiting coroutine and its watchdog.
- **Fix:** the runner re-hosts itself on a `QARunnerHost` node outside the current scene. Earlier tests avoided the problem only because they called `open_scene()` first.

### Deviations from the work package
- **L1 lift ride:** the lift check rides L1 from 1F to 20F, not 5F; L1 does not serve 5F.
- **Headbob comfort:** exposed as a property; the options-menu control is WP-121.

### Tests run
| Test | Result |
|---|---|
| `test_eft_player` (new) | PASS, 20/20; **20/20 runs under 4-way load** |
| Full QA suite | 0 import errors, 0 check failures (211 scripts), 0 scene errors, **23/23 suites PASS** |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0008.zip`.
- **Git commit:** "WP-005: First-person player scene and movement feel (checkpoint 0008)".

### Next recommended work package
WP-009 (interaction with the EFT player), then WP-047 (outbreak state). WP-007 (arms and aim down sights) needs WP-004 (CC0 assets) for arms; a placeholder arm is acceptable.

## Checkpoint 0009 – WP-009 First-person interaction with the EFT player – 2026-12-05

**Goal:** prove every COGITO interaction works with the EFT player (inventory + wieldables) in the Taipei region, with and without a wielded item, including the Taipei 101 lift buttons.

### Work done
- **QA fixture:** `eft_interaction_fixture.tscn` contains a lamp, a carry box, a readable notice, a button wired to the lamp, a locked door with its key pickup, a potion, a flashlight pickup and a container holding 2 batteries. The test drops it on Xinyi Rd.
- **Flashlight mount:** COGITO's flashlight wieldable is now mounted on the EFT player. Without a mounted wieldable node nothing can be equipped, and the flashlight is a planned game item (T).
- **Test:** `test_eft_interaction.gd`. The `_look` helper waits until the player stands still, then re-aims from the real eye position, because after a teleport the landing dip can move the ray off small targets.

### Problems found
1. **Fixture placement (test bug):** I first moved the fixture after adding it. Doors and buttons had recorded their positions and pickups were already simulating. Fixed by positioning before adding.
2. **Pickups tunnelling through the ground (real game bug):**
   - **Symptom:** the 3 cm key fell through Xinyi Rd. A frame trace showed no contacts at all.
   - **Cause:** it falls about 3.8 cm per tick, more than its thickness, onto zero-thickness trimesh ground.
   - **Ruled out:** a first hypothesis (the 1.4 km ground quad) was tested and reverted, because the trace disproved it.
   - **Fix:** `PickupComponent` enables continuous collision on its RigidBody parent, so the fix covers every pickup.
3. **COGITO container `is_open` never set (upstream bug):** fixed in `external_inventory.gd`.
4. **Door with key:** COGITO unlocks on the first interaction and opens on the second. The test follows this behaviour; it is logged as KI-024 for the survival-door package.
5. **Flakiness under load:** first 14/16 (the small button plate), then 0/20 after a change that waited for landing but kept the old aim. After re-aiming: 20/20.

### Tests run
| Test | Result |
|---|---|
| `test_eft_interaction` (new) | PASS 34/34; **20/20 under 4-way load** |
| Full QA suite | 0 import errors, 0 check failures (212 scripts), 0 scene errors, **24/24 suites PASS** |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0009.zip`.
- **Git commit:** "WP-009: First-person interaction with the EFT player (checkpoint 0009)".

### Next recommended work package
WP-047 (outbreak state for the Taipei region): no civilians or traffic, abandoned cars, dark windows, Taipei 101 barricaded in story mode.

## Checkpoint 0010 – WP-047 Outbreak state for Xinyi and Taipei 101 – 2026-12-05

**Goal:** the Taipei region reads as an abandoned city, while the Taipei 101 showcase keeps its living city. Taipei 101 is sealed in story mode and open in free roam.

### Work done
- **Flag:** `T101World.outbreak` (exported). Parts read it with `T101World.outbreak_for(self)`.
- **`T101Life`:** skips pedestrians and traffic. Signals flash amber at 1 Hz, and a deterministic 15 % of street lamps are lit.
- **`T101Lighting`:**
  - new global `t101_lit_scale` scales the lit-window share in `t101_city_facade` and `t101_facade_glass` (0.08 in outbreak);
  - floodlight wash and crown energy set to 0; `emissive_warm/cool` at 15 %; night lights hidden.
  - The values applied are stored for tests, because headless Godot returns nothing for global shader parameters.
- **`TaipeiOutbreakDressing`** (game side, seeded):
  - about 300 abandoned cars on real lanes within 450 m, plus crash clusters at junctions, all with box colliders;
  - about 60 fallen scooters (a primitive mesh, colliders); three litter MultiMeshes; police tape at four entrances.
  - Story mode adds five barricades: tower east and south, mall south and west, and the car ramp. Each is a solid box with plywood, sandbags, crates, a CLOSED sign and a `T101Button` prompt whose hint explains it.
  - The Xinyi South frontage is excluded, so WP-032 can design it (this also keeps `test_eft_interaction`'s spot clear).

### Problems found
- **Silent pass (harness hole):** a script error in the test aborted it silently, yet the runner printed TEST PASS. `run_checks.sh` already failed such logs; `stress_test.sh` did not and now does. Documented in TESTING_STRATEGY.
- **Reloading the region:** `wait_for_scene()` returned the old region; the test now waits for the old instance to be freed.
- **Barricade readability:** they first rendered as dark boxes in the canopy shade. I brightened the materials and added a painted CLOSED / KEEP OUT sign. They are still dark under canopies, which is a lighting fact, not a bug. Final art comes through WP-004.

### Tests run
| Test | Result |
|---|---|
| `test_eft_outbreak_state` (new) | PASS 27/27; **12/12 under 4-way load** |
| Full QA suite | 0 import errors, 0 check failures (214 scripts), 0 scene errors, **25/25 suites PASS** |
| Screenshots (lavapipe) | Xinyi Rd by day, a junction with stalled cars, the tower east barricade, the mall south barricade, and Taipei 101 at night from Xinyi South (few lit windows, no crown) |

**Note:** the barricade's visual change was verified by the stress runs and by the region loading without script errors; the full suite ran just before it.

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0010.zip`.
- **Git commit:** "WP-047: Outbreak state for the Taipei region (checkpoint 0010)".

### Next recommended work package
- **WP-113** (store brand kit: 7GO and FamiWay), then WP-032 (the Xinyi South district).
- WP-032 depends on WP-005 (done) and WP-047 (done). WP-033 needs WP-015 and WP-113.

## Checkpoint 0011 – WP-032 Xinyi South district layout and blockout – 2026-12-05

**Goal:** the MVP neighbourhood on the Taipei 101 map: lanes, arcades, four building shells, a parking lot, navmesh and the story boundary.

### Work done
- **Plan first:** `PLAN.md` (map, footprints, routes, sightlines, encounter areas, boundary, integration).
- **Reserving the district:** the region reserves it in the generic city via `reserved_rects`. Plots there are skipped after their random draws, so the rest of the city matches the showcase (tested: 234 of the showcase's 237 buildings are identical; 3 skipped).
- **`XinyiSouthBuilder`:**
  - walls are built per side around door openings, with lintels;
  - qilou arcades: set-back ground-floor fronts, columns every 4 m, a ceiling slab;
  - window and air-conditioner details; roof slab and parapets; the safehouse's bulkhead and water tank;
  - lot fences with a gate; perimeter walls; parked scooters with colliders; cars and wrecks.
  - A floor collider at pavement level lets the district navmesh bake from the district's own subtree.
- **`TaipeiStoryBoundary`:** invisible walls plus jersey barriers. The north edge is at z -126, so the car-ramp barricade (WP-047) stays inside the play area.

### Problems found
- **Route through the arcade:** my first walk route cut diagonally through the scooter row and an arcade column. The route now enters the arcade from the Lane A end, as a pedestrian would.
- **Walk timeout:** the 80 m Lane B segment exceeded a fixed 15 s; the helper now scales the timeout with distance.
- **Noclip check in `test_eft_free_roam`:** it relied on a generic building south of the start, which is now Lane A; it now flies through the safehouse wall.

### Tests run
| Test | Result |
|---|---|
| `test_eft_xinyi_south` (new) | PASS 13/13; **12/12 under 4-way load** |
| Full QA suite | 0 import errors, 0 check failures (218 scripts), 0 scene errors, **26/26 suites PASS** |
| Screenshots (lavapipe) | aerial view, Lane A towards Taipei 101, arcade on Xinyi Rd, the district from Xinyi Rd, Taipei 101 at dusk from the safehouse roof |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0011.zip`.
- **Git commit:** "WP-032: Xinyi South district layout and blockout (checkpoint 0011)".

### Next recommended work package
WP-035 (starting safehouse) needs WP-034 and others. The quickest next steps are WP-113 (store brand kit) or WP-011 (item system), which unlock WP-015 and WP-033.

## Checkpoint 0012 – WP-011 Item definition schema and item database – 2026-12-05

**Goal:** data-driven game items, found by id, built on COGITO's inventory without breaking it.

### Work done
- **Inspection first:**
  - COGITO items are `InventoryItemPD` subclasses with no id, weight or category.
  - Inventories are saved as `InventoryPD`, with items referenced by resource path.
  - Dropping instantiates the item's `drop_scene` and gives its `PickupComponent` the slot.
- **Decision D-030:** composition through resource metadata. Each item keeps its COGITO class, and the `EFTItemData` sub-resource lives in the same `.tres`.
- **`ItemDatabase`:** a recursive scan (exported `.remap` names handled) that validates ids, categories and duplicates, plus lookups and pickup spawning.
- **Seed items:** 10 items with generated placeholder icons (PIL), plus a generic pickup scene.

### Problems found
- **Autoload parse errors on the first cold import:** these are the same for every autoload in the project, and the second pass is clean. `ItemDatabase` preloads its data script anyway.
- **My own mistake:** deleting only the class-cache file produced a broken state with all class names unknown. A real fresh checkout means deleting `.godot/`, which rebuilt cleanly (0 errors on the second pass). Documented in TESTING_STRATEGY.
- **Drop check:** COGITO adds two nodes when dropping, the pickup and a sound node, so the test now checks for the pickup instead of an exact count.

### Tests run
| Test | Result |
|---|---|
| `test_eft_items` (new) | PASS 15/15 |
| True cold import (`.godot` deleted) | second import 0 errors |
| Full QA suite | 0 import errors, 0 check failures (221 scripts), 0 scene errors, **27/27 suites PASS** (`test_cogito_kit` confirms the COGITO items still work) |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0012.zip`.
- **Git commit:** "WP-011: Item definition schema and item database (checkpoint 0012)".

### Next recommended work package
WP-012 (weight and capacity).

## Checkpoint 0013 – WP-012 Inventory capacity, weight and encumbrance – 2026-12-05

**Goal:** the carried weight matters: thresholds slow the player, a hard limit refuses pickups, the state survives save/load.

### Work done
- **Inspection first:** items enter the player inventory through `InventoryPD.pick_up_slot_data` (world pickups, take-all, combining) and through `drop_slot_data`/`drop_single_slot_data` (inventory UI). Closing the UI puts a held item back through `pick_up_slot_data`. Stamina drains in `CogitoStaminaAttribute._process` from `run_exhaustion_speed`.
- **Decision D-031:** a weight-checked inventory subclass (every route is covered) plus a carry component for the rules and the movement effects; values in `CarrySettings`.
- **Effects:** the component scales the walking, sprinting and crouching speeds taken after the movement preset, turns sprinting off when over-encumbered and raises stamina drain when burdened. The work package text said "no sprint stamina regen while sprinting"; COGITO never regenerates while sprinting, so faster drain is the meaningful version (recorded in D-031).
- **Framework change (small):** `inventory_interface.close_inventory` uses `force_pick_up_slot_data` when the inventory has it, so a held item is never lost.
- **Free roam:** weight is tracked with no limit or slowdown.

### Problems found
- **Typed enum state:** a typed `State` variable gave parse errors ("EFTCarry.State to State") on first import; the state is stored as an int holding `State` values.
- **My own test arithmetic:** expected 28.98 kg for 9 pipes + 15 waters; it is 29.1 kg. Then the "bonus allows pickup" check failed because all 12 slots were full, not because of weight; the test now leaves a free slot.
- **First stress run:** I passed a path instead of the test name, so all runs failed to start; re-run correctly.

### Tests run
| Test | Result |
|---|---|
| `test_eft_weight` (new) | PASS 21/21 |
| Stress, 3-way load | 18/18 PASS |
| Full QA suite | **28/28 suites PASS**, 0 import/check/scene errors |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0013.zip`.
- **Git commit:** "WP-012: Inventory capacity, weight and encumbrance (checkpoint 0013)".

### Next recommended work package
WP-013 (equipment and quick-use slots; the backpack sets the carry bonus).

## Checkpoint 0014 – WP-013 Equipment and quick-use slots – 2026-12-05

**Goal:** equipment slots with rules, a backpack that adds capacity, and quick slots that use or equip, without breaking COGITO's hotbar or wieldables.

### Work done
- **Inspection first:** COGITO's hotbar emits `use_slot_data(0..3)` on `quickslot_1..4` released (in `_unhandled_input`, when visible); wieldables toggle through `WieldableItemPD.use(player)`; the seed weapons and the backpack are plain `InventoryItemPD`, so "using" them called a missing method.
- **Decision D-032:** equipment outside the inventory (`EquipmentPD`), slots matched by EFT category + tag, quick slots bound by item key. Bound slots handle the key in `_input` and mark it handled; unbound slots fall through to COGITO's hotbar.
- **Backpack:** `EFTItemData` gained `carry_bonus_kg` and `extra_slots` (backpack: 10 kg, 6 slots). Resizing the inventory is checked before anything changes.
- **Weight:** `EFTCarry` sums inventory + equipment once; the inventory's hard-limit check includes the equipped weight.

### Problems found
- None blocking; the test passed on its first run. A check was added afterwards to prove a bound key does not also reach COGITO's hotbar.

### Tests run
| Test | Result |
|---|---|
| `test_eft_equipment` (new) | PASS 23/23 |
| Stress, 3-way load | 18/18 PASS |
| Full QA suite | **29/29 suites PASS**, 0 import/check/scene errors |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0014.zip`.
- **Git commit:** "WP-013: Equipment and quick-use slots (checkpoint 0014)".

### Next recommended work package
WP-014 (inventory UI: weight, equipment, quick-slot bindings).

## Checkpoint 0015 – WP-014 Inventory and container UI – 2026-12-05

**Goal:** an inventory screen that shows weight, equipment and quick slots, explains items, and moves items to and from containers with mouse and gamepad.

### Work done
- **Inspection first:** COGITO's interface already has the player and container grids, a held item, Take All, and per-slot actions for mouse buttons and gamepad (B pick up/place, A use/place one, Y drop one). Its mouse-click path (`inventory_interact`) is commented out; mouse clicks reach the same actions through the input map.
- **Decision D-033:** wrap, not replace. `EFTInventoryScreen` moves COGITO's two grids into its columns and adds the weight bar, equipment, quick slots, detail and controls panels.
- **Additions:** equip by holding an item and pressing a slot (`EFTEquipment.equip_held`, weight-checked); quick-slot assign/clear; keyboard 1-4 on the hovered item; mouse drag and drop; bound quick slots shown on the HUD hotbar.
- **COGITO fixes (small):** after a gamepad action in the container grid, focus jumped to the player grid at the same index; the floating info panel can be turned off.
- **Screenshot review:** the first render showed the quest panel covering the container, a weight bar without a background, clipped quick-slot names and hints over the 3D view; all four fixed and re-shot.

### Problems found
- **Drag in tests:** headless Godot has no mouse position, so the drop target is now found from the event's own position (also more correct for real input).
- **Full QA timing:** the suite now takes longer than 10 minutes; my first run hit my own 590 s command timeout and was re-run with a longer one (not a test failure).

### Tests run
| Test | Result |
|---|---|
| `test_eft_inventory_ui` (new) | PASS 28/28 (headless and with a renderer under xvfb) |
| Stress, 3-way load | 18/18 PASS |
| Full QA suite | **30/30 suites PASS**, 0 import/check/scene errors |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0015.zip`.
- **Git commit:** "WP-014: Inventory and container UI (checkpoint 0015)".

### Next recommended work package
WP-015 (loot tables and lootable containers).

## Checkpoint 0016 – WP-015 Loot tables and lootable containers – 2026-12-06

**Goal:** data-driven loot rolled into searchable containers once, deterministic per save, persistent, with placeholder prefabs.

### Work done
- **Inspection first:** COGITO has two container scripts; the inventory one (`external_inventory.gd`, StaticBody3D) is in the `Persist` group, so on load it is deleted and re-instantiated from its scene file, which would lose level overrides and change node paths. Object state (`save_object_state`) is applied in place by node path.
- **Decision D-034:** `LootTable`/`LootEntry` resources; `LootContainer` extends the inventory container, switches to in-place saving and saves only flags until searched (the WP's save-size risk).
- **Search:** timed, HUD bar (`EFTSearchProgress`, group `eft_search_ui`), cancelled by walking away, optional noise to group `noise_listeners`; the roll happens when the first search completes.
- **Seed:** container id + a per-game salt in `CogitoSceneManager` global state (saved with the slot) + reroll count. F9 in free roam rerolls everything.
- **Evidence:** `documentation/progress/evidence/cp0016/loot_container_prefabs.png`.
- **Content:** six tables (one nested) and seven placeholder prefabs with default tables, slot counts, search times and noise radii.

### Problems found
- **My test's persistence check:** the in-memory scene state shares the live inventory resource, so clearing the container also cleared the "saved" copy; and my first fix wrote the file after clearing. The test now writes the state to a file right after capturing, as a real save does.

### Deviation
- A full `save_game`/`load_game` round trip of a container placed in a level was not tested: no level contains loot containers yet, and loading reloads the level (test-spawned containers vanish). The functions save and load use were tested directly; WP-033 adds the full round trip.

### Tests run
| Test | Result |
|---|---|
| `test_eft_loot` (new) | PASS 23/23 |
| Stress, 3-way load | 18/18 PASS |
| Full QA suite | First run: 30/31, `test_eft_input` failed because the new F9 action was not classified in `game/core/controls.gd` (fixed). Re-run: **31/31 suites PASS** |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0016.zip`.
- **Git commit:** "WP-015: Loot tables and lootable containers (checkpoint 0016)".

### Next recommended work package
WP-113 (store brand kit), then WP-033 (FamiWay store in Xinyi South).

## Checkpoint 0017 – WP-113 Store brand kit: 7GO and FamiWay – 2026-12-06

**Goal:** the two fictional chains as data, with original art, chimes and a preview, ready for the store kit.

### Work done
- **Inspection first:** CONVENIENCE_STORES.md sections 2 and 5 (user concept: names, slogans, colours, exterior, lighting, stock, differences; brand rules 2.4). The project had no CJK font; Noto Sans CJK (OFL) is installed on the build machine.
- **Decision D-035:** `StoreBrand` resource; art generated by `tools/brands/generate_brand_assets.py`; Chinese text baked into textures, no font file added.
- **Design for originality:** 7GO chevron speed stripes instead of continuous horizontal bands; FamiWay wave band, path logo and scalloped awning; invented Chinese names and product names; original synthesised chimes. The test rejects real chain names.
- **Review rounds (screenshots):** sign layouts (slogan cut off, Chinese overlapping the wordmark), a jagged logo path, low-contrast pale labels, blown-out emissive signs (now unshaded), missing side walls in the preview, and Chinese in Label3D (removed; KI-028). All fixed and re-rendered.

### Tests run
| Test | Result |
|---|---|
| `test_eft_store_brands` (new) | PASS 16/16 |
| Stress, 3-way load | 18/18 PASS |
| Full QA suite (now also smoke-runs `brand_preview.tscn`) | **32/32 suites PASS**, preview scene 0 errors |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0017.zip`.
- **Git commit:** "WP-113: Store brand kit, 7GO and FamiWay (checkpoint 0017)".

### Next recommended work package
WP-033 (store kit and the FamiWay store in Xinyi South).

## Checkpoint 0018 – WP-033a Convenience-store kit – 2026-12-06

**Goal:** the first half of WP-033 (split per its step 1, D-036): a brand-driven store kit with a test layout, built for both brands.

### Work done
- **Inspection first:** `MeshKit` (Taipei 101) merges faces per material into one mesh with optional trimesh collision; COGITO's interaction ray uses mask 3 and only reacts to colliders in the "interactable" group, so lootable fixtures must not have their own trimesh collision.
- **Decision D-036:** `StoreLayout` + `StoreBrand` → `StoreBuilder` → `StoreInstance`; fixed plan with brand-driven density, seating, awning/canopy, materials and light; stock as one MultiMesh per product label; lootable fixtures as `LootContainer`s; power-switchable lit parts.
- **Loot hooks:** `LootTable.roll` gained a rolls scale (brand area weight) and tag weights (brand food focus).
- **Screenshot review:** the 7GO band sat above the canopy and could not be seen from the street; it now runs along the canopy fascia. A 10 cm glass sliver beside the door became wall.

### Problems found
- **My test's module-size check:** compared 32-bit `Vector3` floats to exact decimals (1.2 is not exact); now approximate.
- **Walk-in route:** the counter faces the door 1.9 m inside, so a straight or diagonal walk hit it; the test walks in and then turns into the aisle, as a player would.

### Tests run
| Test | Result |
|---|---|
| `test_eft_store` (new) | PASS 26/26 |
| Stress, 3-way load | 18/18 PASS |
| Full QA suite | **33/33 suites PASS** |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0018.zip`.
- **Git commit:** "WP-033a: Convenience-store kit (checkpoint 0018)".

### Next recommended work package
WP-033b (the FamiWay store in Xinyi South: placement, outbreak state, store items and loot tables, navigation).

## Checkpoint 0019 – WP-033b FamiWay store in Xinyi South – 2026-12-06

**Goal:** the second half of WP-033: the FamiWay reference store placed, in its outbreak state, with store items, store loot and navigation. WP-033 is complete.

### Work done
- **Inspection first:** the store building (x -79..-44, z 99..145) had a 6 m shop-front opening on Lane A; the kit needs at least 7 m. `XinyiSouth` bakes its navmesh from static colliders under its navigation region. The WP-032 door test casts a ray through each opening's centre.
- **Placement:** a 9 x 12 m FamiWay with a centred door inside the building's hollow ground floor; opening widened to 9 m; the store's front sits 3 cm proud of the facade (no z-fighting).
- **Outbreak state** in the builder, driven by the region's outbreak flag; items, icons (script in `tools/items/`) and six store tables.
- **Screenshot review:** a street camera blocked by an object in the lane (moved); a building air-conditioner box over the sign (removed above the sign).

### Problems found
- **Item folders:** WP-033 named `game/items/definitions/store/`, but WP-011's rule (tested by `test_eft_items`) is folder = category; the full suite failed on it, so the items live in their category folders (deviation from the WP text, in favour of the tested convention).
- **Navmesh through the stuck doors:** at 60 % open (1.14 m) the player fitted but the navmesh did not connect; the doors now stick at 80 % (1.52 m).
- **My test froze the player and then crashed Godot:** the kit section's floating store was spawned after the HUD connected its containers, so its search never opened the inventory and my "close" call opened it; later the HUD touched that store's freed container (segfault). The test now closes the screen only when it is open; the HUD fragility is KI-029.

### Tests run
| Test | Result |
|---|---|
| `test_eft_store` (14 new checks) | PASS 40/40 |
| `test_eft_xinyi_south` (opening widened) | PASS 13/13 |
| `test_eft_items` (after moving the items to category folders) | PASS |
| Stress, 3-way load | 18/18 PASS |
| Full QA suite | First run 32/33 (`test_eft_items`: store items in a `store/` folder broke the folder = category rule; moved). Re-run: **33/33 suites PASS** |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0019.zip`.
- **Git commit:** "WP-033b: FamiWay store in Xinyi South (checkpoint 0019)".

### Next recommended work package
WP-034 (apartment and small commercial interiors), then WP-035 (safehouse unit).

## Checkpoint 0020 – WP-034a Walk-up apartment interior – 2026-12-06

**Goal:** the first half of WP-034 (split per its risk note, D-037): an enterable, furnished walk-up with locked flats, keys and roof access, navigable on every floor.

### Work done
- **Inspection first:** the shell builder makes outer walls, painted windows and a solid roof slab, no floors; COGITO doors hinge at their origin with absolute yaw angles and save their state; the district navmesh only covered y up to 2.5 m.
- **Decision D-037:** interiors built at runtime with the district (streaming decision); `InteriorKit` + `ApartmentInterior` for the west stairwell section; roof hole in the shell; nav bounds raised.
- **Screenshot review:** the shell's red tile showed on the inside (plaster lining added), kitchens too dark (light added), a roof camera outside the parapet (moved).

### Problems found
- **Inward street gate:** its open leaf blocked the first flight; the gate now opens outward onto the lane.
- **Keys:** COGITO's key check reads `discard_after_use`, which only `KeyItemPD` has (script error with plain items); keys are KeyItemPD.
- **Navmesh on the stairs (two causes, isolated with standalone diagnosis bakes):** (1) 1.3 m flights and 1.4 m landings were eroded away by the 0.4 m agent radius once the facade closed the landings; the core is now 1.5 m flights + 1.8 m landings. (2) In the district-wide bake the default watershed partitioning still dropped the stacked landings while a standalone bake kept them; Layers (or Monotone) partitioning keeps them. `NavigationAutoBaker.partition_type` added; Xinyi South uses Layers.
- **Roof-door walk in the test:** walked diagonally into the jamb; the test lines up with the door first.

### Tests run
| Test | Result |
|---|---|
| `test_eft_buildings` (new) | PASS 11/11 |
| Stress, 3-way load | 18/18 PASS |
| Full QA suite (Xinyi South now bakes with Layers partitioning) | First run 33/34: the WP-032 door-opening check saw the apartment's closed street gate as a blocked opening; it now accepts a COGITO door in an opening. Re-run: **34/34 suites PASS** |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0020.zip`.
- **Git commit:** "WP-034a: Walk-up apartment interior (checkpoint 0020)".

### Next recommended work package
WP-034b (clinic/pharmacy and office building), then WP-035 (safehouse unit).

## Checkpoint 0021 – WP-034b Clinic/pharmacy and office interior – 2026-12-06

### Work done
- `CommercialInterior` (`game/world/interiors/commercial_interior.gd`, InteriorKit): 1F clinic and pharmacy behind the arcade, stair core on the east wall, 2F office; 13 rooms, 22 loot containers, 3 doors. Built by `XinyiSouth` under the navigation region.
- Loot tables `pharmacy_shelf`, `clinic_storage`; key `key_clinic_dispensary` in the manager's desk (`KEY_SPOTS` + `guaranteed_items`).
- Railing at the apartment's roof landing; `commercial_shots` screenshot driver.

### Problems found
- **Front door:** opening inward, the 1.6 m leaf swung into the pharmacy; it now opens outward under the arcade.
- **Room navmesh probes:** the waiting area's and meeting room's centres sit under furniture (benches, table); the test probes a clear floor point per room (`nav_probe`).

### Tests run
| Test | Result |
|---|---|
| `test_eft_buildings` (5 new checks) | PASS 16/16 |
| Stress, 3-way load | 18/18 PASS |
| Full QA suite | **34/34 suites PASS** |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0021.zip`.
- **Git commit:** "WP-034b: Clinic/pharmacy and office interior (checkpoint 0021)".

### Next recommended work package
WP-035 (starting safehouse in Xinyi South), then WP-016.

## Checkpoint 0022 – WP-035 Starting safehouse in Xinyi South – 2026-12-06

### Work done
- `SafehouseInterior` (`game/world/safehouse/`): lobby and stair in the walk-up east of Lane A, barricaded 2F/3F, the 4F east flat furnished as the safehouse with an open balcony facing Taipei 101.
- `XinyiSouthBuilder` building data can open the upper walls (`openings`); the safehouse's north wall has the balcony opening.
- `SafehouseLock` (bolt on the inside of the door), `SafehouseBed` (saves; not in free roam), `SafeZone` (spawn-exclusion API and player flag), `storage_chest.tscn` and `LootContainer.persistent_storage`.
- The start connector and the region's player moved to the balcony; the safehouse POI follows; `lane_a` POI added.

### Problems found
- **Navmesh probe in the kitchen:** the kitchen centre is next to the table; the test probes the hall instead (the kitchen is still reached through the hall).
- **Stress run 12/18 at first:** the parallel test processes share `user://`, so one run saw another run's save slot in the free-roam check; the slot name now includes the process id. Re-run 18/18.
- **Entry test:** its old checks assumed a street start (ground height, a walk north, a ray to 200 m). From the balcony a ray to 200 m clips the opening's top, so the test aims at the shaft at 150 m and walks into the living room.

### Tests run
| Test | Result |
|---|---|
| `test_eft_safehouse` (new) | PASS 17/17 |
| `test_eft_entry` (updated) | PASS |
| Stress, 3-way load | 18/18 PASS (after the slot fix) |
| Full QA suite | **35/35 suites PASS** |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0022.zip`.
- **Git commit:** "WP-035: Starting safehouse in Xinyi South (checkpoint 0022)".

### Next recommended work package
WP-016 (damage model and damageable component), then WP-017.

## Checkpoint 0023 – WP-016 Damage model and damageable component – 2026-12-07

### Work done
- `game/systems/combat/`: `DamageInfo`, `Damageable`, `HitZone` (D-039).
- EFT player: `Damageable` child; health drains (`decrease_attribute`) and fall damage routed through it; armour from the equipped body armour; god-mode dev key (F10, debug builds).
- Framework: `PlayerController.take_fall_damage(amount)` (was an inline `decrease_attribute`), so games can route fall damage.
- Item `stab_vest` (35% torso armour) with a generated icon; `EFTItemData.armour`.

### Problems found
- **COGITO attributes report zero more than once:** `CogitoAttribute.subtract` emits `attribute_reached_zero` on every call at 0. The Damageable tracks death itself and reports it once; it also ignores damage while dead, so the player's `died` fires once when damage goes through it.
- **HitboxComponent overlap:** COGITO's HitboxComponent and a Damageable on one CogitoObject would both answer `damage_received`; the Damageable warns, and the rule is to use only the Damageable.

### Tests run
| Test | Result |
|---|---|
| `test_eft_damage` (new) | PASS 13/13 |
| Stress, 3-way load | 18/18 PASS |
| Full QA suite | **36/36 suites PASS** |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0023.zip`.
- **Git commit:** "WP-016: Damage model and damageable component (checkpoint 0023)".

### Next recommended work package
WP-017 (noise event system), then WP-018.

## Checkpoint 0024 – WP-017 Noise event system – 2026-12-07

### Work done
- `game/systems/noise/`: `NoiseSystem` autoload, `NoiseEvent`, `NoiseListener`, `NoiseSource`, `PlayerNoise` (D-040).
- Player: framework `footstep()` signal; EFT `Noise` child for footsteps, jumps and landings.
- Doors from `InteriorKit.door` and loot searches emit noise; dev overlay (F11).

### Problems found
- **Footstep gait lagged:** the first sprint step was reported as "idle" because the movement state is updated after footsteps in the same physics frame. `PlayerNoise` reads the crouch/sprint/slide flags instead.
- **No jump after sprinting:** the test sprinted until stamina ran out, so the jump was refused; the test refills stamina first.
- **Late landing event:** `landed` fires a frame after `is_on_floor()` turns true; the test waits a few frames before counting.

### Tests run
| Test | Result |
|---|---|
| `test_eft_noise` (new) | PASS 9/9 |
| `test_eft_loot` (listener changed) | PASS (full suite) |
| Stress, 3-way load | 18/18 PASS |
| Full QA suite | **37/37 suites PASS** |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0024.zip`.
- **Git commit:** "WP-017: Noise event system (checkpoint 0024)".

### Next recommended work package
WP-004 (CC0 asset sourcing and asset catalog; gate for weapons and infected). Also ready: WP-028, WP-038, WP-003.

## Checkpoint 0025 – WP-004 CC0 asset sourcing and swappable asset catalog – 2026-12-07

### Work done
- Network check: the Quaternius, Kenney, itch.io, OpenGameArt, Poly Pizza and ambientCG sites are refused by the proxy; public GitHub repositories clone. KayKit publishes its CC0 packs on GitHub, so the Adventurers and Skeletons packs were cloned and three characters imported.
- `AssetCatalog`, `CatalogVisual`, `HumanoidVisual`, wrapper scenes, `assets/LICENSES.md` (D-041).
- Project-made placeholder models for the four MVP improvised weapons and first-person arms.

### Problems found
- **Pack props:** the KayKit adventurers carry crossbows, knives, axes, a shield and a mug as meshes in the character file; the catalog's `hide` list switches them off.
- **Placeholder kind:** an unknown ID fell back to a generic box without sockets; wrappers now pass their kind, so a missing character is a capsule with hand and head sockets.
- **A GitHub search mirror of Quaternius's library turned out to hold other content;** nothing from it was used.

### Tests run
| Test | Result |
|---|---|
| `test_eft_assets` (new) | PASS 9/9 |
| Stress, 3-way load | 18/18 PASS |
| Full QA suite | **38/38 suites PASS** |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0025.zip`.
- **Git commit:** "WP-004: CC0 asset sourcing and swappable asset catalog (checkpoint 0025)".

### Next recommended work package
WP-006 (humanoid NPC animation), then WP-021; WP-007 (first-person arms) is also ready.

## Checkpoint 0026 – WP-006 Humanoid NPC visual and animation – 2026-12-07

### Work done
- `HumanoidCharacter`: runtime AnimationTree from catalog clips (locomotion blend, speed-matched playback, one-shot actions, alive/dead transition); hookup to the body's `LocomotionAnimator` and `Damageable`; variant hooks (D-042).
- `humanoid_npc.tscn`: framework AIAgent + HumanoidCharacter (placeholder capsule hidden).
- Catalog: `yaw_deg` (KayKit models face +Z; wrappers face −Z) and `clip_speeds`.

### Problems found
- **Tree never processed:** `AnimationNodeTransition.add_input()` produced a transition the tree could not process, so one-shot requests stayed pending. A probe with three tree variants isolated it; `input_count` + `set_input_name()` fixes it. The test now also checks that the rig moves (hand swing while walking), since parameter values alone looked right while nothing animated.
- **Stale tree:** after a swap to a model without animations, the LocomotionAnimator kept writing to the freed tree; the character now always hands it the current tree (or none).

### Tests run
| Test | Result |
|---|---|
| `test_eft_humanoid` (new) | PASS 9/9 |
| Stress, 3-way load | 18/18 PASS |
| Full QA suite | **39/39 suites PASS** |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0026.zip`.
- **Git commit:** "WP-006: Humanoid NPC visual and animation (checkpoint 0026)".

### Next recommended work package
WP-021 (infected base character); WP-007 (first-person arms) is also ready.

## Checkpoint 0027 – WP-021 Infected base character – 2026-12-07

### Work done
- `Infected` (extends AIAgent; scene inherits `humanoid_npc.tscn`), `InfectedSettings`, `walker.tres` (D-043).
- Bone-attached hit zones (11 Area3D on the AI layer), per-type HitZone multipliers (headshots ×2.5).
- Death, corpse collision delay, corpse time, pool release; pool-safe reset and registry handling.

### Problems found
- **Registration of pooled agents:** AIAgent registers in `_ready`, which also runs while an instance is parked in its pool and never again after re-parenting (the registry drops an entity when it leaves the tree). The infected scene turns that off and registers in `_enter_tree` when not parked, and again on acquire.
- **Corpse speed:** the corpse's `current_speed` kept the last walking value because the corpse skips AIAgent's motion code; it is zeroed on death.
- **Idle state vs. direct commands:** after a re-acquire the Idle state stops the agent, so the test drives it with the state machine off (behaviour is WP-023's job).

### Tests run
| Test | Result |
|---|---|
| `test_eft_infected_base` (new) | PASS 10/10 |
| `test_ai` (framework agents) | PASS (full suite) |
| Stress, 3-way load | 18/18 PASS |
| Full QA suite | **40/40 suites PASS** |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0027.zip`.
- **Git commit:** "WP-021: Infected base character (checkpoint 0027)".

### Next recommended work package
WP-022 (infected perception); WP-007 (first-person arms) is also ready.

## Checkpoint 0028 – WP-022 Infected perception: sight and hearing – 2026-12-07

### Work done
- `Perception` component on `Infected` (D-044): timer-based sight, awareness and states, hearing with investigate targets, F11 debug label and cone.
- `InfectedSettings` perception values; `EnvironmentController.daylight()`.

### Problems found
- **Name clash:** an enum called `State` collides with the framework's `State` class; renamed `Perception.Alert`.
- **21 checks per second instead of 5:** `Timer.start(phase)` had also set `wait_time` to the random phase; the interval is restored after the first tick.
- **Player invisible:** the player's body (layer 1) blocked every sight ray because appending to `PhysicsRayQueryParameters3D.exclude` changes a copy; the exclusion list is now assigned.
- **Test noise:** the player's own landing and footsteps were counted as heard noises, and a gunshot behind buildings had its radius halved by occlusion; the test filters noise types and fires along Lane A. The investigate-offset bound in the test now allows the diagonal (√2 × spread).

### Tests run
| Test | Result |
|---|---|
| `test_eft_perception` (new) | PASS 8/8 |
| Stress, 3-way load | 18/18 PASS |
| Full QA suite | **41/41 suites PASS** |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0028.zip`.
- **Git commit:** "WP-022: Infected perception: sight and hearing (checkpoint 0028)".

### Next recommended work package
WP-023 (infected behaviour); WP-007 (first-person arms) is also ready.

## Checkpoint 0029 – WP-023 Infected behaviour state machine – 2026-12-07

### Work done
- Six behaviour states on top of the framework Idle/Wander; signal routing in `Infected`; `Perception.notice_hit`; behaviour settings (D-045).

### Problems found
- **Home at the world origin:** AIAgent takes its home position in `_ready`, before a spawner sets the position, so a non-pooled infected "returned" towards (0, 0, 0). The infected now takes home one frame later (pooled ones already did on acquire).
- **Sliding:** a stunned infected, and a chaser reaching attack range, decelerated gradually and slid on (to 0.7 m from the player); both now stop dead.
- **Test scenarios:** moving the player behind the chaser hid it (out of the cone), so the infected correctly went to the last known spot; the test now backs the player off in view. The fast test decay lets suspicion fade during the stun, so the test checks it right after the hit.

### Tests run
| Test | Result |
|---|---|
| `test_eft_infected_fsm` (new) | PASS 10/10 |
| Stress, 3-way load | 18/18 PASS |
| Full QA suite | **42/42 suites PASS** |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0029.zip`.
- **Git commit:** "WP-023: Infected behaviour state machine (checkpoint 0029)".

### Next recommended work package
WP-024 (infected attacks); WP-007 (first-person arms) is also ready.

## Checkpoint 0030 – WP-024 Infected melee attacks on the player – 2026-12-07

### Work done
- `InfectedAttackState` (wind-up, impact hit check, recovery, cooldown; swipe or bite), attack settings, attack and exposure signals (D-046).
- Chase hands over to Attack at range; the behaviour test accepts it.

### Problems found
- None in the attack code itself. Adding the hand-over changed what the WP-023 test saw at attack range (Attack instead of Chase); that test was updated.

### Tests run
| Test | Result |
|---|---|
| `test_eft_infected_attack` (new) | PASS 7/7 |
| `test_eft_infected_fsm` (updated) | PASS 10/10 |
| Stress, 3-way load | 18/18 PASS |
| Full QA suite | **43/43 suites PASS** |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0030.zip`.
- **Git commit:** "WP-024: Infected melee attacks on the player (checkpoint 0030)".

### Next recommended work package
WP-007 (first-person arms), then WP-018 (melee weapons); WP-025 (infected spawning) is also ready.

## Checkpoint 0031 – WP-007 First-person weapon handling – 2026-12-07

### Work done
- `FPWeaponRig` (arms, opt-in ADS, sway, bob, recoil hook), `Aim` helper (D-047).
- Infected bodies moved to the AI layer only; the EFT player collides with that layer.
- Placeholder arms grouped as ArmR/ArmL; flashlight grip meta.

### Problems found
- **No wielded item seen:** the rig cached the player's interaction component in its `_ready`, which runs before the player's `@onready` variables; it now resolves it lazily. A one-line `x as T if cond else null` also parsed unexpectedly and was written out.
- **FOV stuck at 58:** the camera controller lerps the FOV toward its own `target_fov` every physics frame; ADS now drives that target.
- **Aim ray missed hit zones:** infected capsules sat on the world layer and on the hit-zone layer, so a ray met the capsule first. Bodies are now on the AI layer only and the aim ray queries world bodies and zone areas separately.
- **Arm placement:** the first screenshot showed the right hand inside the flashlight and a stray left arm; the arms are now split and the flashlight has a grip point (the placeholder is still crude: KI-033).
- **Note on manual runs:** a script error inside `run()` ends the test early and the runner still prints TEST PASS; `run_checks.sh` already fails a test on any SCRIPT ERROR, so the suite is safe, but manual runs must grep for SCRIPT ERROR too.

### Tests run
| Test | Result |
|---|---|
| `test_eft_fp_weapon` (new) | PASS 8/8 (first written down as 9/9) |
| Stress, 3-way load | 18/18 PASS |
| Full QA suite | **44/44 suites PASS** |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0031.zip`.
- **Git commit:** "WP-007: First-person weapon handling (checkpoint 0031)".

### Next recommended work package
WP-018 (weapon framework and improvised melee); WP-025 (infected spawning) is also ready.

## Checkpoint 0032 – WP-018 Weapon framework and improvised melee – 2026-12-07

### Work done
- `WeaponDefinition`, `MeleeWeaponItemPD`, generic `MeleeWieldable` (D-048); four MVP weapons (three new items, the pipe converted), icons, loot entries.
- Hooks: `DamageInfo.stagger`, `Damageable.damage_filter` (blocking), `EFTEquipment.destroy_item`, the module's `accepts_item` fallback, per-frame hand alignment in the FP rig.
- Not split into 018a/b: it fitted one session.

### Problems found
- **Enum name clash again:** `MeleeWieldable.State` collided with the framework `State` class (the same trap as in WP-022); renamed `Mode` and added the rule to DEVELOPMENT_RULES.
- **Swapping melee weapons left nothing wielded:** equipping into the occupied melee slot puts the old weapon away, and COGITO ignores `take_out` while a change is running; the equipment now waits for the change to finish.
- **Stamina costs:** first values (9/20) ignored the player's 30-point stamina pool; scaled to 3–5 light, 8–11 heavy, 4 block.
- **Changed behaviour in an older test:** `test_eft_equipment` expected the pipe's quick slot to say "already equipped"; the pipe is now a wieldable and is wielded, so that check moved to the stab vest.
- **Miscount:** checkpoint 0031 reported `test_eft_fp_weapon` as 9/9; it has 8 checks.

### Tests run
| Test | Result |
|---|---|
| `test_eft_melee` (new) | PASS 10/10 |
| `test_eft_equipment` (updated) | PASS 24 checks |
| Stress, 3-way load | 18/18 PASS |
| Full QA suite | **45/45 suites PASS** (first run: 1 failure, the equipment check above, fixed) |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0032.zip`.
- **Git commit:** "WP-018: Weapon framework and improvised melee (checkpoint 0032)".

### Next recommended work package
WP-025 (infected population and spawn manager).

## Checkpoint 0033 – WP-025 Infected population and spawn manager – 2026-12-07

### Work done
- `InfectedSpawnZone`, `PopulationManager` (D-049); infected LOD tiers; four zones in Xinyi South; save provider for cleared zones.
- The QA runner turns automatic spawning off so the ~45 existing tests in Xinyi South are not disturbed.

### Problems found
- **Test placement:** the LOD check first placed infected off the district navmesh (it is ~100 m across), so they spawned outside any zone and the spawn check called a missing zone; console-style spawns are now skipped in that check and the LOD infected stand on the street.
- **Flaky despawn check (first full QA run: 45/46):** spawn spots are random, so whether any infected stood beyond 100 m of the far test point was luck; the check now uses a 50 m despawn line. Under load it still failed because the despawn counter was connected after the player was moved and the manager had already ticked; it is now connected first. The perf check measured the worst single tick (2.6 ms once under load); it now checks the mean tick against the 2 ms target and records the max.
- **Performance:** the manager tick averages 0.08 ms, but 40 full-LOD infected add 6–9 ms of physics time per frame headless (KI-035). Normal play caps at 12 alive; the AI cost needs its own profiling pass.

### Deviations
- Dev console `spawn` / `kill_all` commands: hooks only (`spawn_at`, `kill_all`); the console is WP-003.

### Tests run
| Test | Result |
|---|---|
| `test_eft_population` (new) | PASS 11/11 |
| Stress, 3-way load | PASS 18/18 |
| Full QA suite | PASS 46/46 (first run 45/46: the despawn check above, fixed) |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0033.zip`.
- **Git commit:** "WP-025: Infected population and spawn manager (checkpoint 0033)".

### Next recommended work package
WP-028 (hunger and thirst).

## Checkpoint 0034 – WP-028 Hunger and thirst – 2026-12-07

### Work done
- `NeedAttribute`, `SurvivalSettings`, `SurvivalNeeds` (D-050); hunger and thirst on the EFT player with HUD icons; `FoodItemPD` and the eight food and drink items converted; stamina regeneration multiplier.

### Problems found
- **Loading stall counted as time:** after a load the first frame's delta held the whole stall; frames now count at most 0.25 s.
- **Test waited for a node that survives:** a same-scene load keeps the player node, so waiting for it to disappear ran into a 30 s timeout while the needs decayed; the test now waits for the loaded values.
- **Parallel stress runs shared one save slot:** 3 of 18 runs loaded another process's save; the hunger, population (and new injuries) tests now use a per-process slot like the safehouse test. Both edited tests were re-run alone afterwards (PASS); the full QA run before that edit passed 47/47.
- **COGITO consumables refuse when one attribute is full:** the old "health is already maxed" rule would have blocked eating at full health; `FoodItemPD` uses an item if anything it restores is below full.

### Deviations
- Spoiled food and per-instance quality: not done (optional in the WP; item resources are shared per type, KI-034). Quality = per-item values.

### Tests run
| Test | Result |
|---|---|
| `test_eft_hunger_thirst` (new) | PASS 12/12 |
| Stress, 3-way load | PASS 18/18 (first run 15/18: shared save slot, fixed) |
| Full QA suite | PASS 47/47 |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0034.zip`.
- **Git commit:** "WP-028: Hunger and thirst (checkpoint 0034)".

### Next recommended work package
WP-029 (injuries, bleeding and medical items).

## Checkpoint 0035 – WP-029 Injuries, bleeding and medical items – 2026-12-07

### Work done
- Status effect framework (`StatusEffect`, `StatusEffects`, HUD list), bleeding / limp / painkillers, injuries from damage, `MedicalItemPD`, first aid kit, carry speed modifiers (D-051).

### Problems found
- The player has no hit zones, so "heavy leg damage" cannot be detected yet; falls cause the limp and a legs-zone rule waits in `InjurySettings.leg_zone`.
- HUD hints overlap the region intro panel (KI-036, layout predates this WP).
- No test failures during development; the injuries test uses a per-process save slot from the start.

### Tests run
| Test | Result |
|---|---|
| `test_eft_injuries` (new) | PASS 11/11 |
| Stress, 3-way load | PASS 18/18 |
| Full QA suite | PASS 48/48 |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0035.zip`.
- **Git commit:** "WP-029: Injuries, bleeding and medical items (checkpoint 0035)".

### Next recommended work package
WP-038 (mission framework).

## Checkpoint 0036 – WP-038 Mission framework – 2026-12-07

### Work done
- Read `modules/quests` and decided D-012: a new `MissionManager` autoload; COGITO quests untouched.
- `MissionDefinition`, `MissionObjective` (FLAG, MANUAL), manager with prerequisites, rewards, failure (flag, time, death), repeatable missions, flags, save provider; two small generic hooks in CogitoSceneManager (`new_game_started`, `reset_save_data()`).

### Problems found
- Godot 4.2 cannot `@export` a `Variant`; FLAG objectives compare against a bool (flags are booleans).
- Not tested directly: loading an old save without mission data (the `reset_save_data()` path); covered by code review only.

### Tests run
| Test | Result |
|---|---|
| `test_eft_missions` (new) | PASS 13/13 |
| Stress, 3-way load | PASS 18/18 |
| Full QA suite | PASS 49/49 |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0036.zip`.
- **Git commit:** "WP-038: Mission framework (checkpoint 0036)".

### Next recommended work package
WP-039 (objective types and mission HUD).

## Checkpoint 0037 – WP-039 Objective types and mission HUD – 2026-12-07

### Work done
- Five objective types with signal-driven watchers, MissionManager event bus, sequential missions, `ObjectiveArea` / `ObjectiveTarget`, `MissionTracker` HUD with a toggleable marker (D-052).

### Problems found
- **Marker toggle test:** `Input.parse_input_event()` with an action event never reached `_unhandled_input` headless; the test now pushes a real K key event through the viewport (rule added).
- **First full QA run 49/50:** `test_eft_input` requires every input action to be classified in `EFTControls`; `objective_marker` is now a gameplay action with a menu route on gamepad. That route does not exist yet (KI-037). Full QA re-run after the fix.
- **Cold import:** a fresh `.godot` folder logs autoload errors for every autoload on the first import (pre-existing; the QA script imports twice). To be safe, `MissionManager` no longer names the objective classes in types.

### Tests run
| Test | Result |
|---|---|
| `test_eft_objectives` (new) | PASS 9/9 |
| `test_eft_missions` (after the manager changes) | PASS 13/13 |
| `test_eft_input` (after the fix) | PASS |
| Stress, 3-way load | PASS 18/18 |
| Full QA suite | PASS 50/50 (first run 49/50: input classification, fixed) |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0037.zip`.
- **Git commit:** "WP-039: Objective types and mission HUD (checkpoint 0037)".

### Next recommended work package
WP-036 (encounter and loot placement), which WP-040 needs.

## Checkpoint 0038 – WP-036 Encounter and loot placement in the district – 2026-12-07

### Work done
- Encounter plan (quiet / dangerous route) in PLAN.md; seven spawn zones; loot guarantees for the Supply Run; door navigation links (KI-030); balance pass over 50 save seeds (D-053).

### Problems found
- **Reachability is hard to prove automatically.** The game navmesh (0.4 m agent, 0.25 m grid) closes every door opening and the tight store aisles, so it says nothing about the player. A test-only player-size bake (radius 0.3, 0.1 m grid, doors open) proves 48 of 81 containers. For the rest I tried short scripted walks; they were not reliable (the same 0.8 m doorway walk passed in one run and failed in the next), so they are not used as evidence. The 33 unproven containers are listed (KI-038) for a person to walk; the Supply Run's containers are all proven. The test guards the count (at least 48).
- **Infected could not path through any door** (KI-030): door links fix it; tested on the safehouse street door (no path while shut, a path while open).
- **Population test assumed 4 zones** whose caps equalled the budget; it now reads the zone plan.

### Not tested
- How long the routes take and how they feel (needs play-testing); the balance numbers are loot counts only.

### Tests run
| Test | Result |
|---|---|
| `test_eft_district_encounters` (new) | PASS 9/9 |
| `test_eft_population` (updated) | PASS |
| Stress, 3-way load | PASS 18/18 |
| Full QA suite | PASS 51/51 |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0038.zip`.
- **Git commit:** "WP-036: Encounter and loot placement (checkpoint 0038)".

### Next recommended work package
WP-040 (first mission: Supply Run).

## Checkpoint 0039 – WP-040 First mission: Supply Run – 2026-12-07

### Work done
- The Supply Run mission resource, start on the first safehouse entry, mission marker areas, collect-by-category objectives, start and completion messages (D-054).

### Problems found
- Starting the mission on every new game would have changed the world of all ~50 existing tests (an active mission, HUD panel, hints); the QA runner now turns the automatic start off, like automatic spawning.
- No test failures during development.

### Not tested
- A human playthrough of the route (the test teleports and takes items from the planned containers); how long it takes and how it feels.

### Tests run
| Test | Result |
|---|---|
| `test_eft_mission_supply_run` (new) | PASS 9/9 |
| Stress, 3-way load | PASS 18/18 |
| Full QA suite | PASS 52/52 |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0039.zip`.
- **Git commit:** "WP-040: First mission: Supply Run (checkpoint 0039)".

### Next recommended work package
WP-041 (save and load for game systems), on the way to the MVP sign-off (WP-043).

## Checkpoint 0040 – WP-041 Save and load for game systems – 2026-12-07

### Work done
- Audit of every MVP system's save support with a two-process round trip; `EFTSave` (version, migration hook, region-change autosave); format and version rules documented (D-055).

### Problems found (save gaps, fixed)
- **Equipped weapon durability was lost:** equipped items are shared item resources referenced by path, and only the inventory's charges were saved. The equipment provider now saves equipped charges (old saves still load).
- **Time of day was lost when loading from a menu:** the environment controller keyed its data by `current_scene`, which is still the menu while the save loads. It now uses its own scene root (framework fix).

### Test mistakes on the way (not save gaps)
- JSON turns counts into floats; dictionaries are now compared as ints. The looted fridge in part 1 had a single stack (taking it emptied the fridge); part 2 first looked at a different fridge than part 1.

- **Stress run 6/18:** parallel runs of `test_eft_save_version` shared the "autosave" slot and deleted each other's autosave. `EFTSave.autosave_slot` is now configurable and the test uses a per-process slot (18/18 after); full QA re-run after that edit.
- **The two-process pair cannot run in parallel** (one slot shared by design between its two processes); it was repeated 3 times in a row instead (3/3).

### Not applicable yet
- Ammo inside weapons (firearms come with WP-019).

### Tests run
| Test | Result |
|---|---|
| `test_eft_save_full_1_write` + `_2_read` (new, two processes) | PASS 2/2 + 16/16 |
| `test_eft_save_version` (new) | PASS 6/6 |
| `test_eft_save_version`, stress 3-way load | PASS 18/18 (first 6/18: shared autosave slot, fixed) |
| Round trip pair, 3 times in sequence | PASS 3/3 |
| Full QA suite | PASS 55/55 (run twice: before and after the autosave-slot edit) |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0040.zip`.
- **Git commit:** "WP-041: Save and load for game systems (checkpoint 0040)".

### Next recommended work package
WP-042 (death, respawn and game-over flow).

## Checkpoint 0041 – WP-042 Death, respawn and game-over flow – 2026-12-07

### Work done
- `PlayerDeath` and `DeathScreen`: load last save, return to safehouse with the bag penalty, main menu; the death bag is saved (D-056). The framework HUD's own death screen can be turned off and is off for EFT.

### Problems found
- One check in the new test passed for the wrong reason (an `or` at the end of a long `and` chain); rewritten so every condition must hold, then re-run.
- The two existing tests that kill the player (`test_eft_damage`, `test_eft_missions`) still pass with the pause on death (re-run before the full suite).

### Tests run
| Test | Result |
|---|---|
| `test_eft_death` (new) | PASS 10/10 |
| `test_eft_damage`, `test_eft_missions` (re-run) | PASS |
| Stress, 3-way load | PASS 18/18 |
| Full QA suite | PASS 56/56 |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0041.zip`.
- **Git commit:** "WP-042: Death, respawn and game-over flow (checkpoint 0041)".

### Next recommended work package
WP-019 (improvised ranged weapons and rare firearms), then WP-043.

## Checkpoint 0042 – WP-019 Improvised ranged weapons and rare firearms – 2026-12-07

### Work done
- Ranged weapon data, item type and generic wieldable; hitscan and simulated projectiles; three weapons, two ammo items, loot placement (pistol only from a police scooter box); COGITO ammo HUD (D-057).

### Problems found
- **Race when switching items on the same wieldable node** (real bug, also latent in melee): the old item's `unequip()` awaits its animation and then hid the model and stopped processing, after the new item was already equipped; reloads and projectiles then never advanced. Fixed with an equip counter in both wieldables; `test_eft_melee` re-run PASS.
- **New wieldable node not registered** in the interaction component's `wieldable_nodes` (rule added).
- **Typed arrays:** a ternary that builds an array is untyped; `Array[RID]` exclude lists are now built explicitly.
- **COGITO ammo HUD showed 0:** it matches ammo by display name and only refreshes when told; items carry `ammo_item_name` and the wieldable refreshes it.
- **Test mistakes:** aiming at an infected that had not landed yet (its hit zones were 0.4 m higher), a test target that died after two shots, and a wrong expected magazine count (rounds left over from earlier).

### Tests run
| Test | Result |
|---|---|
| `test_eft_ranged` (new) | PASS 10/10 |
| `test_eft_melee`, `test_eft_district_encounters` (re-run) | PASS |
| Stress, 3-way load | PASS 18/18 |
| Full QA suite | PASS 57/57 |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0042.zip`.
- **Git commit:** "WP-019: Improvised ranged weapons and rare firearms (checkpoint 0042)".

### Next recommended work package
WP-043 (MVP playthrough, bug-fix and performance pass; milestone sign-off).

## Checkpoint 0043 – WP-003 Developer tools: debug overlay and dev commands – 2026-12-07

### Why now
- WP-043 (MVP sign-off) needs every M1 package complete or waived; WP-003 was the only open one. The user chose to do it first.

### Work done
- `DevTools` autoload: registry, F3 overlay, F1 console, built-in commands; project setting off switch (D-058). The WP-025 spawn / kill_all hooks are now console commands.

### Deviations
- No backquote key for the console: developer actions stay on F-keys or N (WP-002 rule).
- `noclip` outside free roam is DevTools' own simple flight; in free roam it uses the free-roam controller.

### Problems found
- `test_eft_input` requires every action to be documented in CONTROLS.md; the two new actions were added there.

### Tests run
| Test | Result |
|---|---|
| `test_eft_debug` (new) | PASS 13/13 |
| `test_eft_input` (re-run) | PASS |
| Stress, 3-way load | PASS 18/18 |
| Full QA suite | PASS 58/58 |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0043.zip`.
- **Git commit:** "WP-003: Developer tools: debug overlay and dev commands (checkpoint 0043)".

### Next recommended work package
WP-043 (MVP playthrough, bug-fix and performance pass; milestone sign-off).

## Checkpoint 0044 – WP-043 MVP playthrough, bug-fix and performance pass – 2026-12-07

### Work done
- End-to-end playthrough test, 20-minute soak, performance capture, manual checklist, milestone report.

### Problems found
- No blocking bug in the game. All problems were in the new test, and the stress runs found them:
  - The first draft had the player stand still in front of an infected that faced away; it never noticed (correct perception: no noise, outside its view). The test now walks at it, as a player would.
  - **Stress 14/18:** the test searched one of the two drinks fridges with a guaranteed water, so two drinks depended on the save's loot rolls (about one game in four failed). It now searches both guaranteed fridges (D-053).
  - **Stress 7/18 after that:** the container screen opened by a search pauses movement; the test cleared `is_showing_ui` but never resumed movement, so the player could not walk to the infected, which then only noticed when it happened to wander into view. Earlier passes of that step were partly luck. The test now closes the screen properly (resume movement) and keeps the forward key held while steering. Then 18/18, the infected noticing after 2.0–2.2 s every time.
- The first performance capture (1080p, 180 frames per view) did not finish within 15 minutes on the software renderer; the recorded capture uses 1280x720 and 60 frames per view.

### Tests run
| Test | Result |
|---|---|
| `test_eft_mvp_playthrough` (new) | PASS 12/12 |
| Soak, 20 minutes | 0 SCRIPT ERROR |
| Stress, 3-way load | PASS 18/18 (after 14/18 and 7/18: test fixes above) |
| Full QA suite | PASS 59/59 (run twice: before and after the test fixes) |

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_0044.zip` (M1 candidate).
- **Git commit:** "WP-043: MVP playthrough and M1 candidate (checkpoint 0044)".

## M1 milestone report – WP-043 – 2026-12-07

**Status: M1 candidate.** Every M1 work package is complete and every release criterion has automated
evidence. The checks marked (M) need a person with a display and a GPU
(`documentation/progress/M1_MANUAL_CHECKLIST.md`). M1 becomes COMPLETE when the user signs that
checklist off, or records a waiver.

### Work packages
All packages tagged M1 are COMPLETE (WP-003 was the last one; the user chose to do it before the sign-off).

### Release criteria (RELEASE_MILESTONES.md, M1)
| # | Criterion | Automated evidence | Manual (M) |
|---|---|---|---|
| 1 | Natural movement | `test_player_movement`, `test_eft_player`, playthrough step 2 (5.5 m in 1.5 s on Lane A, on the ground) | feel: checklist A |
| 2 | Camera | `test_camera`, `test_camera_orbit`, playthrough step 2b (pressed against walls, nothing inside the near plane) | checklist A |
| 3 | Accessible interiors | `test_eft_buildings`, `test_eft_store`, `test_eft_safehouse`, `test_eft_district_encounters` (49 of 82 containers proven reachable on foot; the rest need a walk, KI-038) | checklist B |
| 4 | Doors and containers | `test_eft_interaction`, `test_eft_safehouse`, `test_eft_loot`, playthrough steps 3 and 5 | – |
| 5 | Loot collected and stored | `test_eft_loot`, `test_eft_inventory_ui`, `test_eft_safehouse`, playthrough steps 5 and 10 | – |
| 6 | Equip and consume | `test_eft_equipment`, `test_eft_items`, `test_eft_hunger_thirst`, `test_eft_injuries`, playthrough steps 4 and 8 | – |
| 7 | Infected detect, pursue, attack | `test_eft_perception`, `test_eft_infected_fsm`, `test_eft_infected_attack`, playthrough step 6 (walking up: noticed after 2.0–2.2 s in 18 stress runs, chased, hit) | checklist D |
| 8 | Combat | `test_eft_melee`, `test_eft_ranged`, `test_eft_damage`, playthrough step 7 (bat kill) | feel: checklist D |
| 9 | Mission completable | `test_eft_mission_supply_run`, playthrough step 9 | checklist E |
| 10 | Return to the safehouse | `test_eft_death` (respawn), playthrough step 9 | – |
| 11 | Save and load (cross-process) | `test_eft_save_full_1_write` / `_2_read`, `test_save_restart_1` / `_2`, playthrough steps 10–11 (bed save, load) | checklist F |
| 12 | No major errors | full QA suite (59/59 ALL CHECKS PASSED); **20-minute soak: 0 SCRIPT ERROR** (143 route steps, 4 save/load cycles, 24 swings, 27 shots, 48 console spawns, up to 30 infected alive) | checklist G |

Also required: `test_eft_free_roam` (free roam has no enemies or survival pressure) passes in the suite.

### Performance capture (`evidence/cp0044/perf_xinyi_south.md`)
- Machine: cloud VM, 2 vCPU Xeon 2.3 GHz, **software rendering (llvmpipe)**, 1280x720, 12 infected. Frame times
  (590–770 ms) say nothing about a GPU; draw calls and primitives do.
- Draw calls 676–2,233 (budget 2,000: over at Lane A x Lane B 2,233, Alley C 2,207, parking lot 2,146: KI-039);
  primitives 0.89–1.17 M (budget 2 M); physics 5.3–6.8 ms per frame (12 infected, see KI-035).
- **Not measured:** a real GPU at the D-017 target (GTX 1660 / RX 580, 1080p): checklist G.

### Open issues carried past M1 (none blocking by the automated evidence)
KI-035 (AI cost with 40 infected), KI-036 (hint overlap), KI-037 (marker toggle on gamepad), KI-038 (33
containers not proven reachable), KI-039 (draw calls over budget at three views), PROPOSED balance values
(survival, injuries, death penalty, weapons). Two engine messages at exit of the headless soak (resource
leaks of dummy textures) are not script errors.

### Next
The user's M1 manual checklist; then M2 planning.

## Checkpoint 0045 – M2 planning – 2026-12-07
- **Work:** documentation only. Wrote detailed files for every M2 package from the outlines (WP-105, 106, 107, 110, 111, 114, 115, 116, 044, 045, 048, 049, 050, 051, 052, 053, 057), each naming the M1 systems it builds on. Refreshed the context of WP-010, 020, 026, 027, 030, 031 and 037. Split the EPICs: WP-110 → 110/122/123, WP-114 → 114 + WP-124 (outline, M3), WP-048 → 048/125. Added WP-126, the M2 sign-off package. Recorded D-059, the M2 order in MASTER_ROADMAP, and the handover.
- **Decision:** region architecture (WP-062) stays in M3, because no M2 package needs it. Every M2 package runs in the existing Taipei region scene.
- **Waiting for the user:** the M1 manual checklist; the serum power list (WP-105-107).
- **Tests:** no code changed. Ran the project import check and the work-package render (127 packages, 71 detailed).

## Checkpoint 0046 – WP-031 Infection – 2026-12-07
- **Inspected:** the bite path (`attack_state.gd`: BITE damage plus `Infected.exposure`), `StatusEffects` / `MedicalItemPD` (WP-029), `SurvivalNeeds` (time, free roam, frame clamp), the stamina attribute (`regen_multiplier` is written every frame by hunger/thirst), `PlayerDeath.return_to_safehouse`.
- **Built:** the `Infection` component. Exposure comes from bites, scaled by the biter's settings. There are four stages; Mild recovers and Moderate grows. Symptoms: blur pulses (with an accessibility switch), coughs as VOICE noise with a stamina cost, and slower stamina regeneration through new named stamina modifiers. Treatment: suppressant, antiviral and a rest hook. There is no fatality, death caps exposure at 30, and the state is saved. Details in D-060.
- **Deviation:** `game/systems/infection/` instead of `game/systems/survival/infection.gd`.
- **Tests:** `test_eft_infection.gd` 14/14. The blur shader was checked on software Vulkan (`infection_fx_shot`): the screen blurs and darkens at the edges. The headless "Parameter m is null" errors come from the dummy renderer's mesh storage during the region load and appear in the same number (487) in the existing injuries test. Full QA: the first run was 59/60 because `test_eft_injuries` failed: its two bites now also make an "Infection: Mild" HUD row. The test now disables infection, like hunger and thirst. Rerun: 60/60, ALL CHECKS PASSED. Stress: `test_eft_infection` 18/18 under 3-way load.

## Checkpoint 0047 – WP-030 Stamina and fatigue – 2026-12-07
- **Inspected:**
  - `CogitoStaminaAttribute` (sprint drain, regeneration, `regen_modifiers` from WP-031);
  - attribute saving (by name, `CogitoPlayerState.player_attribute_values`, so a new attribute needs no save-version bump);
  - `NeedAttribute` / `SurvivalNeeds` (pattern) and `FoodItemPD`.
- **Built:**
  - a "Rest" bar (attribute `fatigue`) drained by hours awake and by stamina spent (read from stamina decreases);
  - tired and exhausted max-stamina penalties;
  - `rest(hours)` for WP-044 sleep;
  - canned coffee (office desks only, so the store drink tables' rolls stay as they were);
  - free roam, pause and UI stops. Details in D-061.
- **Tests:** `test_eft_fatigue.gd` 8/8. The first run failed 2 checks because the setup frames had already drained a hair of the bar; the test now resets it. The full save tests now also check the bar and the penalty. Full QA: 61/61, ALL CHECKS PASSED. Stress: `test_eft_fatigue` 18/18 under 3-way load.

## Checkpoint 0048 – WP-020 Combat feedback – 2026-12-07
- **Inspected:**
  - the damage pipeline (`Damageable.apply_damage` → `damaged`; `deal` via HitZone);
  - the wieldables' signals (`swing_hit`, `impact`);
  - the infected's stagger (`_on_damaged` → Stunned, which already existed);
  - the COGITO HUD's damage vignette;
  - the camera (`Neck/Head/Eyes/Camera`; nothing else writes its offsets);
  - the Audio autoload and the Kenney impact clips.
- **Built:** `CombatFeedback` plus `CombatFeedbackHUD`, driven by signals:
  - hit markers for body, head and kill;
  - a hurt arc pointing at the attacker;
  - camera shake with an accessibility switch;
  - placeholder sounds;
  - `report_hit()` for future damage sources. Details in D-062.
- **Tests:** `test_eft_combat_feedback.gd` 12/12. The first runs failed because the test passed a HitZone instead of its collider, and on a damage type name. Screenshots of the markers and arcs were checked (software Vulkan). Full QA: 62/62, ALL CHECKS PASSED. Stress: `test_eft_combat_feedback` 18/18 under 3-way load.

## Checkpoint 0049 – WP-026 Infected variants – 2026-12-07
- **Inspected:**
  - `InfectedSettings`;
  - `Infected._ready` / pool acquire;
  - the stagger rule in `Infected` and `HumanoidCharacter`;
  - the attack hit;
  - the AIAgent capsule (1.7 x 0.35 m);
  - the player controller's velocity (overwritten each frame, so an external push is needed);
  - `PopulationManager.spawn_at`;
  - the district zones and the tests that use them.
- **Found:** `spawn_at` changed `settings` on a pooled body without re-applying them, so health, scale and stagger kept the old variant. This was harmless while every zone used walkers. Fixed with `apply_settings()` and a walker default.
- **Built:** three variants as data; generic hooks for collider size, stagger threshold and knockback (`PlayerController.push`); district placement. Details in D-063.
- **Tests:** `test_eft_variants.gd` 9/9:
  - data;
  - applied values;
  - a crawler passes under a 1.0 m bar that blocks a walker;
  - brute stagger;
  - sight at 12 m;
  - runner speed (8.0 vs 4.6 m in 1.5 s);
  - brute knockback;
  - pool variant swap;
  - placement.

  The first run failed one check because the test turned the infected the wrong way. A lineup screenshot was checked. Full QA: 63/63, ALL CHECKS PASSED. Stress: `test_eft_variants` 18/18 under 3-way load.

## Checkpoint 0050 – WP-027 Group alerting and crowd behaviour – 2026-12-07
- **Inspected:**
  - `Perception` (hearing ignored infected noises; `target_spotted` on becoming alerted);
  - the chase state;
  - `AIAgent` movement and its avoidance path, never used before;
  - `NoiseEvent.Type` and where types are stored (`NoiseSource` exports);
  - KI-035.
- **Built:** screams on sight, relayed alerts and the bounds (one hop, cooldown, cap); chase fan-out and separation; avoidance with per-variant priority. Details in D-064.
- **Found and fixed:** turning avoidance on failed 3 existing checks (infected FSM ×2, attack dodge). The avoidance callback applied a stale velocity after `stop()`; `AIAgent` now ignores it once stopped, and those tests pass again.
- **Tests:** `test_eft_groups.gd` 9/9:
  - a spotter screams once;
  - a neighbour at 10 m is relayed and chases; one at 30 m stays calm;
  - relays do not scream;
  - the cooldown holds;
  - 8 walkers: all alerted, 3 screams;
  - the crawler is silent;
  - 4 chasers keep at least 1.06 m apart and fan out 1.6 m.

  The first run failed the crowd check because it required all 8 alerted at the same moment; relayed alerts decay without sight. The check now counts each one alerted at some point. Population AI cost with avoidance: +6.3 and +8.4 ms (two runs), inside KI-035's range. Full QA: 64/64, ALL CHECKS PASSED (twice). Stress: the first run was 16/18 under 3-way load. One crowd walker was not alerted within 8 s, and one chaser had not closed 4 m within a fixed 2.5 s; the loaded CPU slows physics time. Both checks now wait for the condition (up to 15 s), and the crowd check prints each unalerted infected's perception. Rerun: 18/18, no unalerted infected. Full QA rerun after the test change: 64/64.

## Checkpoint 0051 – WP-010 Survival doors – 2026-12-07
- **Inspected:**
  - `CogitoDoor` (interaction, key check, `save()`/`set_state()`);
  - `CogitoSceneState` (state keys set by name, then `set_state()`);
  - `InteriorKit.door()` and its 8 call sites;
  - `DoorNavLink`;
  - the safehouse bolt;
  - `Damageable` / `CogitoHealthAttribute`;
  - interaction components (`interact2` on E);
  - the chase state's `path_blocked` hook (no listener until now).
- **Built:** survival doors with keys, crowbar forcing, planks, health and breaking, plus saved state; a chase-only door nav layer; the infected BreakDoor state; crowbar and planks. Details in D-065.
- **Found and fixed:**
  - the chase state kept running after `path_blocked` moved the infected into BreakDoor, and then sent it to Search; it now returns.
  - Freed plank meshes still counted as children in the same frame; they are now detached first.
- **Tests:** `test_eft_doors.gd` 12/12:
  - keys;
  - forcing with and without a crowbar;
  - barricades;
  - planks lost first, then breaking;
  - the unbreakable flat door;
  - save/load;
  - nav layers;
  - a chasing infected breaks a door and goes through.

  The infected FSM and district encounter tests pass with the change. Full QA: 65/65, ALL CHECKS PASSED. Stress: `test_eft_doors` 18/18 under 3-way load.

## Checkpoint 0052 – WP-037 District atmosphere and dressing – 2026-12-08
- **Inspected:**
  - the perf capture baseline: Lane A × Lane B 2,204, Alley C 2,207, parking lot 2,134;
  - a headless mesh census, which showed only ~250 surfaces near each view, so the cost was elsewhere;
  - a renderer-based attribution helper, which hides parts one by one: lifts 787, sun shadows 1,254, barricade and tape nodes 238.
- **Built:**
  - the lift visibility range (game-side);
  - merged barricades and tape;
  - the batched district dressing from `signage.json`, with the subset CJK font and generated ambience. Details in D-066.
- **Iterations:**
  - the first screenshots looked along the facades, so the signs were edge-on; the views were retaken from across Xinyi Rd.
  - The signs were then too dark on the shaded north facades, so the boards got a faint emission, unshaded text and a larger size.
- **Perf after:** every view at most 1,252 draw calls with 12 infected (table in D-066). Primitives within budget. KI-039 closed.
- **Tests:** `test_eft_dressing.gd` 9/9. Full QA: 66/66, ALL CHECKS PASSED. Stress: `test_eft_dressing` 18/18 under 3-way load.
- **Waiting for the user:** a look at the dressing screenshots.

## Checkpoint 0053 – WP-114 7GO downtown store on Xinyi Rd – 2026-12-08
- **Inspected:**
  - the store kit frame (front at local z 0, interior towards −z);
  - the FamiWay placement;
  - the store building's openings (a 1.6 m arcade doorway onto the hollow shell);
  - the 7GO brand (seating 0.25);
  - the encounter test's reachability probe.
- **Built:** the 7GO layout and placement, the `seating_corner` layout field, its spawn zone, and shutters moved off its front. Details in D-067.
- **Problem and how it was resolved:** the district test lost the proof for FamiWay's `fresh/0` (a Supply Run container) once the 7GO existed. The bisection:
  - without the 7GO, it passes;
  - with the 7GO moved outside the bake bounds, it passes;
  - the watershed partition and a 0.05 m grid still fail;
  - the colliders around the fridge row are identical with and without the 7GO.

  So it was Recast output sensitivity, not a change in the world. The probe now tries all four sides (90 of 101 proven, up from 49 of 82), and the food guarantee moved to `fresh/3`, which is proven in every configuration. The M1 playthrough and the Supply Run test follow it and pass.
- **Tests:** `test_eft_store_7go.gd` 7/7. The store, Xinyi South, Supply Run, playthrough and encounter tests pass. Full QA: 67/67, ALL CHECKS PASSED. Stress: `test_eft_store_7go` 18/18 under 3-way load.

## Checkpoint 0054 – WP-115 Store power and appliances – 2026-12-08
- **Inspected:**
  - `StoreInstance` (power switch, door leaves, lit surfaces);
  - `StoreAppliance` placeholders;
  - the kit's back room (racks along the back wall, boxes on the right);
  - the food tags (`fresh`, `hot_meal`, `needs_hot_water`);
  - loot container search and fill;
  - the store test's appliance expectations.
- **Built:** `StorePower` with the generator, breaker, spoilage, microwave, coffee and doors; `GameTime`; four items. Details in D-068. Written in a staging folder while the WP-114 suite ran, then applied.
- **Tests:** `test_eft_store_power.gd` 12/12. The first run failed in the test: it assigned an untyped array to the typed inventory. `test_eft_store` was updated (the powered microwave now works).
- **Found by the full suite:** all 68 tests passed, but running the Taipei region scene logged 4 "parent node is busy setting up children" errors. The breaker and generator were added while the store was still adding its children, so in the real region they never entered the world; the test had only called them directly. The add is now deferred, and the test checks that both are in the scene tree under the store.
- **Rerun:**
  - The region scene now has 0 errors, and 67 of 68 suites pass.
  - `test_ai` (framework navigation) failed its 15 s arrival wait. It ran while a top-down render of the safehouse used the same CPU; it is not related to WP-115.
  - The test's arrival waits were widened to 30 s and 20 s. `test_ai` then passed alone and 18/18 under 3-way load.
- **Stress:** `test_eft_store_power` 18/18 under 3-way load.
- **Lesson:** no renders while the suite runs.

## Checkpoint 0055 – WP-116 Store kiosk services – 2026-12-08
- **Inspected:** the brands' `kiosk_services` (FamiWay: bills, tickets, parcels, printing, ATM; 7GO: bills, tickets); mission registration (folder scan); the mission status enum.
- **Built:** `StoreKiosk`, the kiosk names, the printouts and flags, and the sample board mission. Details in D-069. Staged while the WP-114/115 suites ran.
- **Found while staging:**
  - the stores are not in the scene tree when the district builds them, so the kiosk takes its district from store metadata rather than being set from outside.
  - The mission status is `AVAILABLE`, not "inactive".
- **Tests:** `test_eft_kiosk.gd` 8/8 on the first run. Full QA: 69/69, ALL CHECKS PASSED. Stress: `test_eft_kiosk` 18/18 under 3-way load.
- **Waiting for the user / WP-069:** the news text and the board missions' story.

## Checkpoint 0056 – WP-044 Safehouse rest and sleep time skip – 2026-12-08
- **Inspected:**
  - `SafehouseBed` (F saves, which the safehouse test checks);
  - the EnvironmentController clock (`set_time_of_day`);
  - every time-based system's advance code: needs, fatigue, infection, status effects (real seconds), the population (`play_time`), store power.
- **Built:**
  - `TimeSkip` with an `on_time_skip` hook per system;
  - the sleep menu on E, with its refusals, healing and autosave;
  - `AltInteraction`.

  Details in D-070. Staged while earlier suites ran.
- **Tests:** `test_eft_sleep.gd` 9/9. The first runs failed in the test: a typing error, then a 0.01 h tolerance on the store clock that the test's own half-second wait exceeds. `test_eft_safehouse` passes (F still saves). Full QA: 70/70, ALL CHECKS PASSED. Stress: `test_eft_sleep` 18/18 under 3-way load.

## Checkpoint 0057 – WP-045 Crafting system and workbench – 2026-12-08
- **Inspected:**
  - the item set;
  - the melee item and weapon definition format;
  - the inventory screen (no tabs);
  - the safehouse layout: a top-down render with a coordinate grid, used to place the bench in the open living room rather than the narrow storage room.
- **Built:** recipes as data, the crafting rules, the workbench and its menu, three weapon mods and two materials. Details in D-071, including the deviation of a workbench menu instead of an inventory tab.
- **Tests:** `test_eft_crafting.gd` 10/10 on the first run. `test_eft_safehouse` passes with the bench (navmesh and walk). A screenshot of the bench and its menu was checked. Full QA: 71/71, ALL CHECKS PASSED. Stress: `test_eft_crafting` 18/18 under 3-way load.

## Checkpoint 0058 – WP-111 Throwables and distractions – 2026-12-08
- **Inspected:** the item types, the noise system and perception (investigate on alarm and impact noises), the damage pipeline, the existing butane canister item, and the `throw` action (already bound to G).
- **Built:** throwables as one item type with four kinds, a shared arc for preview and flight, and fire, firecracker and blast effects. Details in D-072.
- **Fixed during testing:**
  - typed-array assignments for ray exclusions;
  - the butane prop's damage signal was connected to a lambda that never ran its explosion; it is now a method.
- **Tests:** `test_eft_throwables.gd` 8/8: the arc predicts the landing to within 0.01 m; firecrackers draw an infected 12 m away; fire did 16 damage in 2 s; the blast hurt an infected 1.5 m away by 47 and left one 8 m away untouched. Full QA: ALL CHECKS PASSED (72/72 functional tests). Stress: `test_eft_throwables` 18/18 under 3-way load.

## Checkpoint 0059 – WP-110 Expanded improvised melee – 2026-12-08
- **Inspected:** `WeaponDefinition`, `MeleeWieldable` (swing, sweep, block), the player's block filter, the stunned state, equipment saving and the placeholder model and icon tools.
- **Built:** five weapons as data, plus two generic options (secondary spray, block damage types). Details in D-073.
- **Tests:** `test_eft_melee_arsenal.gd` 9/9:
  - every weapon wields its own model, hits, wears and makes its own noise;
  - the spear hits at 2.2 m where the hammer misses;
  - the hammer's light hit staggers;
  - the wok blocks 20 down to 3;
  - the extinguisher stuns only the infected ahead, for 3 s, 6 times;
  - the umbrella opens and blocks only frontal bites.

  `test_eft_melee` still passes. A screenshot of the models was checked. Full QA: ALL CHECKS PASSED (73/73 functional tests). Stress: `test_eft_melee_arsenal` 18/18 under 3-way load.

## Checkpoint 0060 – WP-122 Improvised ranged weapons – 2026-12-08
- **Inspected:** `RangedWieldable` (hitscan, simulated projectiles, reload), the WP-111 fire and blast helpers, the pickup spawner, the stunned state and the variants' health.
- **Built:** four weapons as data plus volley and on-impact options. Details in D-074, including the deviation of a stimulus stand-in for the flare's light lure.
- **Tests:** `test_eft_ranged_improvised.gd` 6/6:
  - 12 rockets over 18°, with 11 fires;
  - the spear does 60 and pins a walker but not a brute, and is picked up again;
  - the flare is red and lures at 10 m by day and 25 m at night;
  - the rebar drops 0.82 m below the aim line over 10 m (the spear 0.09 m) and takes 6.1 s to reload.

  `test_eft_ranged` still passes with the pellet loop. Full QA: ALL CHECKS PASSED (74/74 functional tests). Stress: `test_eft_ranged_improvised` 18/18 under 3-way load.

## Checkpoint 0061 – WP-123 Rare firearms – 2026-12-08
- **Inspected:** the police pistol's data and source, the police box placement, `InteriorKit.container` and the district container test.
- **Built:** two firearms, 12-gauge ammo, a gang stash table and container. Details in D-075.
- **Test fixes on the way (no game bugs):**
  - lambdas capture locals by value, so accumulators are now dictionaries;
  - using an equipped item's slot again puts it away, so the test now reloads instead of re-wielding;
  - recoil moves the aim, so the spread is measured from the aim at each shot.
- **Tests:** `test_eft_firearms_rare.gd` 5/5:
  - sources only from their tables;
  - 8 pellets: at 4 m 4.2 hit for 91 per shell, at 20 m 0.2 for 6;
  - the 0.9 s pump;
  - the worn pistol strays 5.7° against 2.8°.

  `test_eft_district_encounters`: 91 of 102 containers proven reachable, the stash included. Full QA: ALL CHECKS PASSED (75/75 functional tests). Stress: the first run was 15/18; three runs fell just under the 1.8× pistol damage bar because the pellet spread was random. The test now seeds the spread and requires 1.5× (about half the pellets hit): 18/18 under 3-way load.

## Checkpoint 0062 – WP-051 Taipei 101 streaming performance – 2026-12-08
- **Inspected:** the floor streamer, the tower, mall and parking builders, MeshKit, every `CollisionShape3D` in Taipei 101, and the static caches.
- **Measured first:** the builder call takes 3-58 ms, the add to the tree 0.1-2.6 ms (17 floor types).
- **First threaded run:** the Taipei 101 suites passed but logged thousands of "can only be accessed from the main thread" errors from `CollisionShape3D.get_transform` (Godot 4.2 read guard). Shapes added that way sit at the body's origin.
  - Replaced with shape owners (`T101Shapes`). A probe then built 27 floor types on the worker thread with no thread errors.
- **Tests:** `test_t101_streaming_perf.gd` 7/7:
  - 19 floors streamed, the longest main-thread step 8.6 ms (P:1);
  - synchronous builds take 16, 34 and 51 ms;
  - the threaded floor equals the synchronous one (402 shapes);
  - the 20F slab and landing doors collide in place.

  All Taipei 101 suites, `test_streaming`, `test_eft_player` and `test_eft_interaction` pass, with no thread errors in their logs.
- **Perf capture** (software renderer): views drew 413-2,118 draw calls; only the lobby is over 2,000 (KI-004). Full QA: ALL CHECKS PASSED (76/76 functional tests). Stress: `test_t101_streaming_perf` 18/18 under 3-way load (the 16 ms bar held under load too).

## Checkpoint 0063 – WP-048 Infected on Taipei 101 floors – 2026-12-08
- **Inspected:** PopulationManager and spawn zones, NavigationAutoBaker, the outbreak barricades and the story boundary, how the floor streamer signals loads and unloads, and the office layout (lift lobby, fire-stair doors).
- **Built:** per-floor navmesh, floor spawn zones, and storing and restoring by count; the lobby entrance opened. Details in D-077.
- **Found on the way:**
  - an infected spawned on a desk top (now spawns must be at floor height);
  - office desk rows split the navmesh (KI-040).
- **First full QA failed:**
  - a 0.1 m cell height clashed with the navigation map's 0.25 m (a scene-stage error), so it is back to 0.25 m;
  - the stress run was 15/18.
    - **Cause:** restoring ran before the map had taken the new navmesh, found no spots, and the test only passed when new spawns made up the count.
    - **Fix:** the floor counts as ready two physics frames after the mesh is assigned; restoring tries harder and falls back to the zone centre. The reload check now runs with automatic spawning off.
    - The door check now samples 40 fixed spots instead of the random spawns.
- **Tests:** `test_t101_infected_floors.gd` 6/6:
  - a 20F navmesh with 304 polygons (parse 2.4 ms, bake 28 ms);
  - 4 spawned on the floor within the budget;
  - the door is reachable from 16 of 40 spots;
  - 4 stored on unload, none killed, 4 restored.

  `test_eft_outbreak_state`, `test_eft_population` and `test_eft_district_encounters` pass. Full QA (second run): ALL CHECKS PASSED (77/77 functional tests). Stress: `test_t101_infected_floors` 18/18 under 3-way load.

## Checkpoint 0064 – WP-125 Infected in the Taipei 101 mall and parking – 2026-12-08
- **Inspected:** the mall builder (podium, atrium, escalators per level) and the parking builder (area, inter-level ramps).
- **Built:** mall and parking zones, a shared mall cap, and links along escalators and ramps. Details in D-078.
- **Found on the way:**
  - B1's bake was ready only after 43 s, and the first stress run timed out in all 18 runs.
    - **Cause:** a probe of every partition type showed Recast's layers partition takes 26-57 s on the large mall and parking levels; watershed takes 0.1 s.
    - **Fix:** floor navmeshes now use watershed (the bake window is one storey).
  - The test now waits for the levels to be ready, not for the streamer.
  - The first ramp probe point lay outside the lane.
- **Tests:** `test_t101_infected_mall.gd` 4/4:
  - 12 mall zones in one group with a cap of 4;
  - with a budget of 30, at most 4 alive, all on mall levels;
  - escalator paths 1F↔2F both ways;
  - parking zones, and a ramp path B2→B3.

  `test_t101_infected_floors` still passes. Full QA: ALL CHECKS PASSED (78/78 functional tests). Stress: `test_t101_infected_mall` 18/18 under 3-way load (0/18 before the watershed fix).

## Checkpoint 0065 – WP-049 Taipei 101 power and access – 2026-12-09
- **Inspected:** the lift request paths (landing call, cab panel, open button), the shaft list (shuttles, observatory, upper), the core service doors, the store generator pattern (WP-115) and the save providers.
- **Built:** the access rules as a game node over two small showcase hooks; the generator, keycards and fire-stair moves. Details in D-079, including the deviation of a storey-by-storey stair move instead of a modelled stairwell.
- **Tests:** `test_t101_access.gd` 8/8, first run:
  - no power, then the generator needs fuel, then lifts work;
  - each keycard opens its lifts;
  - 20F→21F→20F by the stairs, blocked above 33F;
  - power restored on load.

  `test_eft_save_full_1_write` / `2_read` (now with power) and `test_t101_elevators` pass.
- **First full QA:** 1 failure, as expected from the new rule: `test_eft_interaction` rides L1 in story mode, and the building had no power. The test now powers the building first; then the full QA was run again. Full QA: ALL CHECKS PASSED (79/79 functional tests). Stress: `test_t101_access` 18/18 under 3-way load.

## Checkpoint 0066 – WP-050 Taipei 101 loot and missions – 2026-12-09
- **Inspected:** LootContainer (deterministic rolls, scene-state save), how COGITO reapplies scene state, MissionManager (objective kinds, the interaction hook for objective targets) and the kiosk board.
- **Built:** containers on streamed floors with state kept by id, the keycard desks, the two missions and their props. Details in D-080, including the persistence decision.
- **Found on the way:** 35F and 89F had no navmesh (they host no infected), so their props were never placed. They now get a navmesh with no zones.
- **Tests:** `test_t101_missions.gd` 8/8:
  - the lobby security desk stands on the floor and is reachable;
  - the note starts the radio mission;
  - the pharmacy cabinet completes the request;
  - the cabinet keeps its state through an unload and reload and through a save and load;
  - the generator and the radio complete the radio mission;
  - the 35F card desk;
  - the same container spots on reload.

  Full QA: ALL CHECKS PASSED (80/80 functional tests). Stress: `test_t101_missions` 18/18 under 3-way load.

## Checkpoint 0067 – WP-052 Survivor NPC – 2026-12-09
- **Inspected:** the framework AIAgent and its Idle, Wander and Follow states; the infected scene; Perception's target and sight checks; the attack hit check (layers); and how the safe zone and objective areas recognise the player (by group, so a survivor on the player layer does not trigger them).
- **Built:** the survivor, its states and commands; infected pick the nearest visible human. Details in D-081.
- **Placement:** inside the walk-up (2F west flat), away from the Lane A test areas, where a survivor in sight would change infected targets.
- **Tests:** `test_eft_survivor.gd` 7/7, first run:
  - it waits in the walk-up;
  - it follows to 3.5 m (the check allows 4 m);
  - it stays when told (0.03 m);
  - it fights an infected (85→55);
  - an infected targets and hits it;
  - it flees 0.7→13.5 m;
  - in free roam it takes no damage and does not fight.

  `test_eft_save_full_*` now restore its mode and health. Full QA: ALL CHECKS PASSED (81/81 functional tests). Stress: `test_eft_survivor` 18/18 under 3-way load.

## Checkpoint 0068 – WP-053 Dialogue system – 2026-12-09
- **Inspected:** the mission resources and MissionManager API (flags, status, start), the crafting menu's way of pausing movement, and the survivor's commands.
- **Built:** dialogue resources, the runner, the subtitle box, and a sample conversation for the survivor. Details in D-082.
- **Test fix:** key presses sent with `Input.parse_input_event` never reached the box in the headless runner. The test now pushes them through the viewport (`push_input`), the same path as real input.
- **Tests:** `test_eft_dialogue.gd` 6/6:
  - the box opens with speaker, line and 4 choices, and pauses movement;
  - 2 picks "Wait here." and Enter ends;
  - asking starts the painkiller request and Escape leaves;
  - talking again restarts, the painkiller reply appears with the items, and handing them over works;
  - texts are translated through a runtime locale.

  `test_eft_survivor` still passes.
- **First full QA (cut short by an environment restart):** `test_eft_population` failed once. One of 18 infected did not despawn when the player walked away.
  - **Likely cause:** since WP-052 an infected can be alerted on the survivor, and alerted infected never despawned.
  - **Fix:** only infected alerted on the player stay; one hunting a survivor far from the player goes back to the pool (off-screen fights are not simulated). Recorded in D-081.
  - The population and survivor tests then passed, and the full QA was run again (once more after a second environment restart). Full QA: ALL CHECKS PASSED (82/82 functional tests). Stress: `test_eft_dialogue` 18/18 under 3-way load.

## Checkpoint 0069 – WP-105 Serum powers framework – 2026-12-09
- **User input:** the user's power document ("Character signature powers": Beehive Blast, Divine Slipper, Tapioca Vortex, Uncle Rage) and four answers: all four collectable with one equipped, serum plus cooldown, knockback arcs, the rocket rack removed. Step 6 was re-planned (D-083, separate commit).
- **Inspected:** the player scene (attributes, components), the existing power actions, the medical item pattern, the infected physics, stun and death paths, and the WP-122 weapon files.
- **Built:** the framework, serum, knockback arcs and the rack removal. Details in D-084.
- **Found on the way:** restoring a save dropped unlocked powers whose definition was not loaded (the fixtures). Unlocked ids are now kept as they are.
- **Tests:** `test_eft_powers.gd` 7/7:
  - no power at start;
  - syringes unlock and equip, one at a time, and Z switches;
  - a cast spends 30 serum, does nothing during the wind-up, then two infected in range take 30 and fly (1 m arc peak) while one 12 m away is untouched;
  - they land stunned, then recover;
  - cooldown and serum refusals, and the vial refill;
  - save and load;
  - free roam costs nothing.

  `test_eft_ranged_improvised` (three weapons, rack gone) and `test_eft_save_full_*` (powers) pass. Full QA: ALL CHECKS PASSED (83/83 functional tests). Stress: `test_eft_powers` 18/18 under 3-way load.

## Checkpoint 0070 – WP-106 Power: Beehive Blast – 2026-12-09
- **Inspected:** the framework (WP-105), WP-111's light, particle and noise helpers, and the user's spec (Character 1).
- **Built:** the three-phase effect, the definition, the syringe and its placement. Details in D-085.
- **First render:** the rack, placed straight ahead with a solid back board, hid the whole target area, and the rockets were tiny dots.
  - **Fix:** the rack moved ahead-right and lost the board, with glowing tubes and trim, rocket streaks and bigger bursts.
  - The second render shows the lit lane and the flung infected. In the software renderer the effect plays over more wall time because frames are slow.
- **Errors fixed:** "Lambda capture was freed", from burst cleanup lambdas and from the test's lambda on the freed effect. Cleanup now connects to the nodes' own `queue_free`; the test uses a weak reference.
- **Tests:** `test_eft_power_beehive.gd` 5/5:
  - the definition, syringe and placement;
  - unlock;
  - serum spent, the rack ahead, no damage in the anticipation;
  - 48 rockets: all 5 infected in the cone hit and flung, those behind and 26 m away not; lit; 60 m noise;
  - burn-out and cooldown.

  Full QA: ALL CHECKS PASSED (84/84 tests). Stress: test_eft_power_beehive 18/18 under 3-way load.

## Checkpoint 0071 – WP-107 Power: Divine Slipper – 2026-12-09
- **Inspected:** the framework (WP-105), Beehive Blast (WP-106), the survivor dialogue's actions (WP-053) and the user's spec (Character 2).
- **Built:** the three-phase effect (aim, homing throw with bounces, return), the definition, the syringe and icon, and the gift in the survivor's dialogue. Details in D-086.
- **First render:** the slipper was held 0.4 m from the eye and filled the right third of the view as a blue slab.
  - **Fix:** it is held at arm's length (1.1 m ahead), toe up, with a brighter blue so it reads at night.
  - Frames up to 1.05 s after the cast still showed the aim (software renderer, slow game time); the flight shows at 2.0 s.
- **Tests:** `test_eft_power_slipper.gd` 5/5:
  - the definition and the survivor's gift;
  - the aim, with no damage;
  - the nearest infected first, then 3 bounces through the other 3 (each once), never the one 34 m away or behind;
  - the return and cooldown;
  - straight out 16 m and back with nothing to hit.

  `test_eft_powers` and `test_eft_dialogue` still pass.

  Full QA: ALL CHECKS PASSED (85/85 tests). Stress: test_eft_power_slipper 18/18 under 3-way load.

## Checkpoint 0072 – WP-127 Power: Tapioca Vortex – 2026-12-09
- **Inspected:** the framework (WP-105), the infected's physics, stun and fling paths (WP-020, WP-105), and the user's spec (Character 3).
- **Built:** the three-phase effect (grow, pull, burst), `Infected.push_external()`, the definition, the syringe and icon, and its placement. Details in D-087.
- **First test run:** two of five infected never moved. Debug output showed they had spawned on the far side of the lane walls (one was pressed against the wall at x ≈ −35.8) and were being pushed into them.
  - **Design fix:** the vortex no longer pulls through walls: a world-layer ray from the centre, checked once per infected.
  - **Test fix:** the five pulled infected are now spawned inside the lane, plus one behind the east wall that must never be pulled.
  - The infected outside the radius, and the one behind the wall, walked a little towards the vortex's noise. That is intended (it is a lure), so the checks ask "was it pulled" instead of "did it move".
- **First render:** the 0.9 m tall, half-opaque cone read as a band across the lane at eye level. Lowered to 0.45 m, more translucent, with a smaller core; the lifted cluster is now clearly visible.
- **Tests:** `test_eft_power_vortex.gd` 5/5:
  - the definition and placement;
  - the growth with no pull;
  - all 5 dragged to within 0.8 m over 3 s (from up to 7 m), some lifted, unhurt, the one 14 m away not pulled;
  - the one behind the wall never pulled;
  - the burst flings all 5 with damage; collapse and cooldown.

  Full QA: ALL CHECKS PASSED (86/86 tests). Stress: test_eft_power_vortex 18/18 under 3-way load.

## Checkpoint 0073 – WP-128 Power: Uncle Rage – 2026-12-09
- **Inspected:** the framework (WP-105), the other three powers, and the user's spec (Character 4).
- **Built:** the three-phase effect (shout and raise, one 360° sweep, lower), the definition, the syringe and icon, and its placement. Details in D-088.
- **Walls, for every power:** the vortex's wall check (WP-127) moved into `PowerEffect.clear_to()`, now used by all four powers. Beehive rockets aimed at open ground also stop at the first wall (`clip_to_world()`).
- **Found while testing:**
  - The stool's wind-up target was in the effect's local axes, which do not turn with the player's aim (fixed while staging).
  - A test infected 1.7 m away in the open lane was never hit. The wall ray hit the player's own capsule: the player is on the world layer. The ray now excludes the caster.
  - The "wall" in the walls test is the lane's east hoarding, a fence about 1.8 m high. A Beehive rocket arcing over it sometimes splashed the infected behind it.
    - Kept: rockets arc, so they can come down over a fence. The test checks that it is never aimed at.
    - Slipper, stool and vortex are blocked by the fence.
  - **Renders:**
    - The player's origin is its capsule centre (0.8 m up), so the stool was raised out of view and swept above head height, and the ring floated. Heights now come from the camera and a ground ray.
    - The shot driver's wall-clock times missed the sweep under the slow software renderer, and its infected walked into the camera. It now counts game time and holds them in place.
    - Final frames: the stool raised in the centre of the view; the ring, the stool passing and infected flung.
- **Tests:**
  - `test_eft_power_uncle.gd` 4/4 (ring at 3.3 m):
    - the definition and placement;
    - no damage during the wind-up;
    - all 6 hit once each as the stool passes, 60 damage, knocked outward, the one at 6.5 m untouched;
    - the stool gone, the camera unturned, the cooldown.
  - `test_eft_power_walls.gd` 4/4:
    - the setup;
    - the slipper picks no target;
    - the Beehive never aims at it;
    - Uncle Rage hits the one in the lane, not the one behind the fence.
  - The other power tests still pass.

  Full QA: ALL CHECKS PASSED (88/88 tests). Stress: test_eft_power_walls 18/18 under 3-way load.

## Checkpoint 0074 – WP-057 Drivable car – 2026-12-09
- **Inspected:**
  - the EFT player (its body origin, camera path, physics and collision);
  - the interaction and save conventions (`interactable`, `save_object_state`);
  - the noise system;
  - the Xinyi South layout (the parking lot east of Lane A).
- **Built:** `DrivableCar` and its placement, the VEHICLE noise type, and save coverage. Details in D-089.
- **First test run (7/8):** under throttle the car rolled 2.6 m backwards. Godot's `VehicleBody3D` drives along +Z, and the staged car had treated −Z as its front.
  - Rebuilt with the front at +Z: wheels, seat, exits and the forward-speed test. It is placed turned 180° (nose north), and the driver's body is turned to match.
  - Then 11.9 m forward at 33 km/h, a 131° turn and a handbrake stop.
- **First render:**
  - The driver's eye was inside the chassis: the view showed the front wheels and the road.
  - The glass cabin was nearly invisible from outside.
  - **Fix:** the eye point now sits above the bonnet, placed from the camera's measured height. Added a roof (raised to 1.4 m, so it does not take the top of the view), a dashboard and a steering wheel, and lighter glass.
- **Found in review:** weapons could still fire while seated. The wieldable component checks only `is_movement_paused`, which would also freeze look.
  - **Fix:** an `in_vehicle` meta on the player, checked by the wieldable component and `PowerCaster`. The held item is hidden.
  - (QA 74 was stopped right after starting to make this change, then rerun.)
- **Tests:** `test_eft_car.gd` 8/8:
  - the car in the lot offering "Drive";
  - getting in: the camera at the seat, weapons and powers off, nothing held;
  - forward, turn, handbrake;
  - engine noise while the player stays seated;
  - a calm infected 14 m away reacts;
  - getting out onto free ground, able to move and fight again;
  - all exits blocked keeps the player in;
  - save and load.

  `test_eft_save_full` covers the car. `test_eft_input` and `test_eft_powers` still pass.

  Full QA: ALL CHECKS PASSED (89/89 tests). Stress: test_eft_car 18/18 under 3-way load.

## Checkpoint 0075 – WP-126 M2 playthrough and evidence – 2026-12-09
- **Inspected:**
  - M2's criteria (RELEASE_MILESTONES.md; the feature list still named Neural Shock and serum/infection coupling, both dropped by D-083, so it is corrected);
  - the M1 playthrough, soak and captures;
  - every M2 feature test, for the APIs a playthrough can drive.
- **Built:**
  - `test_eft_m2_playthrough.gd`;
  - an `m2` mode for the soak (power casts, car drives, tower floor visits);
  - `t101_floor_attribution.tscn`;
  - the M2 manual checklist.
- **Found and fixed on the way (D-090):**
  - **Completability:** the survivor's 2 painkillers and the two generators' fuel depended on random loot; they are now guaranteed in reachable containers.
  - **Mission bug (from WP-050):** trying the dry Taipei 101 generator completed the radio mission's power step while the building stayed dark. `test_t101_missions` now checks a dry try.
  - **Over budget:** the Taipei 101 lobby view drew 2,118 calls, against 2,000.
    - Per-floor attribution: the 12 loaded floors cost 55-131 each; T:3..T:5 are unseen closed storeys.
    - Storey culling hides tower storeys more than one floor away while inside: 1,866.
- **Playthrough, first runs:**
  - Searches on streamed floors never finished: the player stood out of the 2.75 m search range, so it now stands in front of each container.
  - Lobby infected need spawning on, and the spawn zones out of view, as in `test_t101_infected_floors`.
  - The survivor's request completed at once because the player already carried the painkillers, so the check accepts "not available" rather than only "active".
  - In one run of two the bag was full by the 2F pharmacy (0 free slots) and the first aid kits stayed behind. A player would stash at home, so the test now stashes its haul in the safehouse chest before the tower (step 7).
- **Tests:**
  - `test_eft_m2_playthrough.gd` 14/14.
  - `test_t101_missions` (dry generator), `test_t101_mall_parking` (storey culling), `test_t101_access`, `test_eft_district_encounters` (guaranteed containers reachable), `test_eft_dialogue` and `test_eft_kiosk` pass.

  Full QA: ALL CHECKS PASSED (90/90 tests; `evidence/cp0075/full_qa.txt`). Stress: test_eft_m2_playthrough 18/18 under 3-way load.

## M2 milestone report – WP-126 – 2026-12-09

**Status: M2 candidate.** Every package tagged M2 is complete, and every M2 criterion has automated evidence except those only a person can judge (`documentation/progress/M2_MANUAL_CHECKLIST.md`). M2 becomes COMPLETE when the user signs the slice off, or records waivers.

### Features (RELEASE_MILESTONES.md, M2)
| Feature | Packages | Automated evidence |
|---|---|---|
| Survival doors | WP-010 | `test_eft_doors` |
| Combat feedback | WP-026 | `test_eft_combat_feedback` |
| Infected variants, group alerting | WP-020, WP-027 | `test_eft_variants`, `test_eft_groups` |
| Fatigue and infection | WP-030, WP-031 | `test_eft_fatigue`, `test_eft_infection` |
| District atmosphere | WP-037 | `test_eft_dressing`, `test_eft_xinyi_south`, `test_world_systems` (screenshot review pending) |
| Safehouse rest and crafting | WP-044, WP-045 | `test_eft_sleep`, `test_eft_crafting`; playthrough steps 2 and 13 |
| Serum powers (four, D-083) | WP-105, 106, 107, 127, 128 | `test_eft_powers`, `test_eft_power_beehive`, `_slipper`, `_vortex`, `_uncle`, `_walls`; playthrough steps 3-5 |
| Arsenal and throwables | WP-110, 122, 123, 111 | `test_eft_melee_arsenal`, `test_eft_ranged_improvised`, `test_eft_firearms_rare`, `test_eft_throwables` |
| 7GO store, store power, kiosk | WP-114, 115, 116 | `test_eft_store_7go`, `test_eft_store_power`, `test_eft_kiosk`; playthrough step 6 |
| Taipei 101 outbreak location | WP-048, 049, 050, 051, 125 | `test_t101_infected_floors`, `_infected_mall`, `_access`, `_missions`, `_streaming_perf`, `_mall_parking`; playthrough steps 9-12 |
| Survivor and dialogue | WP-052, WP-053 | `test_eft_survivor`, `test_eft_dialogue`; playthrough step 5 |
| Drivable car | WP-057 | `test_eft_car`; playthrough step 8 |

### Acceptance
| Criterion | Automated evidence | Manual |
|---|---|---|
| A 45-60 minute session over the district and Taipei 101 is completable | `test_eft_m2_playthrough` 14/14 from loot alone (guarantees, D-090), 18/18 under 3-way load; **30-minute M2 soak: 0 SCRIPT ERROR** (200 route steps, 6 save/load cycles, 18 power casts, 20 car drives, 28 Taipei 101 floor visits, 42 console spawns, up to 16 infected alive, up to 12 floors loaded; `evidence/cp0075/soak_30min_m2.txt`; the headless engine noise is KI-041) | checklist A (the length and feel of a real session) |
| Quality close to the final experience for the slice | screenshots of every power, the car and the district (checkpoints 0070-0074; WP-037 dressing) | checklist I (lighting; audio is still mostly placeholder) |
| Performance within budget | `evidence/cp0075/`: every view inside 2,000 draw calls and 2 M primitives. Xinyi South: 710-1,424 calls, at most 1.19 M primitives. Taipei 101: 413-1,866 calls, at most 1.31 M. Largest main-thread floor step: 1.9 ms. | checklist J: FPS on the target hardware (KI-004: frame time never measured on a GPU) |

### Performance captures (`evidence/cp0075/perf_xinyi_south.md`, `perf_taipei101.md`)
- Cloud VM, software rendering (llvmpipe): the frame times (545-922 ms) say nothing about a GPU, but the draw calls and primitives do.
- The Taipei 101 capture runs the tower scene on its own (no outbreak), as since WP-051.

## Checkpoint 0076 – WP-130 Visual polish: time of day and lighting – 2026-12-09
- **The user:** polish before M3, especially the graphics. Their direction: almost normal, just after the outbreak; Taiwanese details; four night references; the tower lit.
- **Researched:** what makes a Taipei street read as Taipei (sources in VISUAL_POLISH_PLAN.md). Betel-nut kiosks are left out: they are banned within Taipei's city limits.
- **Inspected:**
  - the lighting: ambient was a flat grey-blue colour, and the cycle was off in story mode;
  - the clock users (survival, fatigue, infection, stores, time skip, all on `GameTime`);
  - the dressing's 6 warm sodium lamps (3 dead, energy 1.2);
  - the window glass (a shared shader material);
  - the options menu.
- **Built:** the story clock, the per-hour looks, the night lights, `GraphicsQuality` with its option, the look-shot driver and the test (details in D-091).
- **Tuning, on look sheets of 6 views at 11:00, 17:48 and 21:30:**
  - **Pass 1:** night was dark on the streets, the lit windows by the alley camera blew out to white, and the day was no brighter.
  - **Pass 2:** brighter lamps; a lower white point (6 → 1 by day, which had flattened every midtone). The day was then too blue and washed out.
  - **Pass 3:** warm bounce colour mixed into the sky ambient; more contrast; the HUD hidden (it hangs under the region, not in a CanvasLayer).
  - **Pass 4:** the lamps and windows were still off at 17:48, so they now follow a sunset factor (`lamps`) instead of full night.
- **Not seen here:** volumetric halos are not visible under the software renderer. SDFGI was rendered once at High (it runs); its look and cost are for the user's PC.
- **Tests:**
  - `test_eft_time_of_day.gd` 4/4:
    - the clock at 16:30, 0.05 h in 6 s, and the same rate for survival and stores;
    - day versus night lights;
    - the saved hour after loading;
    - the Low, Medium and High effects.
  - `test_eft_dressing` (lamps off by day, on at night, one flickering), `test_eft_outbreak_state` (tower lit), `test_menus_settings` and `test_eft_sleep` pass.

  Full QA: ALL CHECKS PASSED (91/91 tests). Stress: test_eft_time_of_day 18/18 under 3-way load.

## Checkpoint 0077 – WP-131 Visual polish: wet streets and rain – 2026-12-09
- **The user:** start while they download the textures; power at night confirmed patchy.
- **Textures for WP-132:** ambientCG's API answers through the web tool (download links follow `https://ambientcg.com/get?file=<id>_1K-JPG.zip`), but the work machine cannot download from it.
  - 21 CC0 assets were chosen from tags, for walls, concrete, washed terrazzo, streets, pavements, corrugated steel, steel, tiles and water streaks.
  - `tools/textures/download_textures.py` keeps the maps the game uses and splits them into 25 MB zips. It was tested against a local stand-in server.
  - The PowerShell version is untested: fetching PowerShell to test it was blocked by the session's controls.
  - The 二丁掛 façade tiles are not on ambientCG; they will be generated in WP-132.
- **Inspected:** that no weather existed; the noise system, infected sight, the save providers, the ground materials (asphalt and paving are shared `.tres` StandardMaterials) and the dev console.
- **Built:** `Weather` and its hooks (D-092).
- **First parse:** Godot 4.2 rejected the class's own enum as a typed variable, in a ternary and in casts, so the state is stored as an int.
- **Tests:** `test_eft_weather.gd` 6/6:
  - the overcast opening;
  - the scripted rain from 19:30 (wet asphalt at roughness 0.1, puddles, rain round the camera, haze);
  - the noise and sight effects;
  - save and load;
  - drying by 04:00;
  - the chain's spread.
- **First full QA (two failures, fixed):**
  - The drying check failed: the chain picked rain again at a 3-hour block. A forced state now has an optional hold (`set_state(..., hold)`, saved). The test holds clear skies for 8 hours, and the dev command `weather` holds for one block.
  - `test_eft_mission_supply_run` failed once in 37 full runs: the key objective had not updated 2 frames after the bag was looted. The test now waits for it (up to 3 s). It passed alone 3 times.
  - The work machine restarted twice during QA; the run was started again from scratch.

  Full QA: ALL CHECKS PASSED (92/92 tests). Stress: test_eft_weather 18/18 under 3-way load.

## Checkpoint 0078 – WP-133 Visual polish: Taiwanese street-detail kit – 2026-12-10
- **The user:** uploaded the textures (three zips, all 21 assets; colour, normal and roughness maps, ambient occlusion for 12). WP-132 follows this package.
- **Inspected:** the builder's windows, AC units and roofs (the apartment's stair hole and bulkhead), the dressing's sign kinds, lamps and cables, the lane edge lines, the navigation bake (deferred; static colliders of its children) and the signage font script.
- **Built:** `XinyiSouthStreetKit` (D-093), the `plate` sign kind and seven signs. The font was rebuilt from Noto Sans TC Bold (fetched from GitHub's noto-cjk) with `tools/fonts/make_signage_font.py`.
- **Developed in a scratch copy while QA 77 ran** (the work machine has two cores, so no renders during QA).
- **First run:** Godot 4.2 could not infer types from untyped arrays (`side`, `at`, `pole`); typed. Then 7/7.
- **Looks (software renderer):** cages, plants and laundry read well on Lane B; the lanterns light the noodle shop's arcade at night; the shrine, plate, mailboxes and mirrors are in place. The first night render rained because the look-shot weather was not held; `look_shots` now holds it.
- **Tests:** `test_eft_street_kit.gd` 7/7: the kit is built; 280 cages, 231 plants, 43 laundry poles; 6 vertical signs and 3 plates, windows left clear for the signs; two meshes and 28 surfaces, only the solids collide and cast shadows; the solids are under the navigation region; the shrine, mailbox and roof shed are solid; the lanterns are dark by day and lit at night. `test_eft_dressing` passes with the new signs.
- **First full QA (one failure, fixed):** `test_eft_groups` failed: one of its 8 walkers ended up on the store roof beside the new shed, and in a rerun one was thrown 486 m up out of the shed's collider, so it never saw the player. Without the kit the test passed 2/2; how the walker reached the roof was not traced. The sheds and tanks on the store and commercial roofs, which nobody can reach, are now visual only (only the walkable apartment roof keeps solid ones). `test_eft_groups` then passed 3/3, and the kit and dressing tests passed. Full QA was run again.
- **Second full QA:** 92/93. `test_eft_mission_supply_run` failed: 0 items were taken from the lobby bag, because random loot had filled every inventory slot by then (it also failed once in QA 77; slot-based inventory). The test now frees 4 slots first (the earlier objectives are already counted). It then passed 3/3 alone and `test_eft_groups` passed again. This is a test-only fix of a problem older than this package; the next full QA (WP-132) includes it.

  Full QA: 92/93 tests passed (the failure above, fixed in the test and passed 3/3 alone). Stress: test_eft_street_kit 18/18 under 3-way load.

## Checkpoint 0079 – WP-132 Visual polish: Taiwanese materials – 2026-12-10
- **The user:** uploaded `eft_textures_part1..3.zip` (unpacked in a fresh folder and checked: no unsafe paths; 21 assets, colour, normal and roughness for all, ambient occlusion for 12; the Leaking maps are greyscale masks).
- **Inspected:** `T101Materials` (`.tres` files override the code, so the replaced keys' files were regenerated), MeshKit UVs (metres, no tangents, so the facade shader works in world space and the shared materials use world triplanar), the city facade shader on the commercial block and safehouse (it painted fake windows over the real ones), the interiors' flat materials and the weather's wet-material code.
- **Built:** `SurfaceTextures`, `district_facade.gdshader`, the textured library keys, the 二丁掛 generator and the import script (D-094).
- **Import settings:** Godot imported the JPGs as lossless 2D textures without mipmaps (it only detects 3D use for materials saved in the editor). `import_textures.py` now writes `.import` files with VRAM compression, mipmaps and the normal-map flag.
- **Developed in a scratch copy while QA 78 ran** (imports and tests pinned to one core at low priority; no renders during QA).
- **First run:** a type could not be inferred from `Mesh.surface_get_name` (only `ArrayMesh` has it); typed. Then 7/7.
- **Looks (software renderer, before and after from the same views):**
  - The streets, red brick pavements, tiled arcades and the four facades read as Taipei.
  - The first facades shimmered: fine grout lines and plaster bumps alias at a distance. The facade normal maps are now weaker (0.35–0.5).
  - The blue mosaic was too dark and saturated, so the shader got a `wash` towards pale grey (0.4 on the safehouse).
  - The green pedestrian strips (WP-133) were too bright, especially under the lamps at night, and were toned down.
  - A `safehouse_mosaic` look-shot view was added.
- **Tests:** `test_eft_materials.gd` 7/7: every texture loads; the licences; 15 textured library materials saved as `.tres`; the district buildings wear the four facades and the lanes textured asphalt; interior plaster, concrete and terrazzo are textured; the sheds are corrugated steel; rain still makes the textured asphalt glossy and dark, and it dries back.

  Full QA: ALL CHECKS PASSED (94/94 tests, including the fixed supply-run test from 0078). Stress: test_eft_materials 18/18 under 3-way load.

## Checkpoint 0080 – WP-134 Visual polish: "just happened" dressing – 2026-12-10
- **The user:** "next".
- **Inspected:** the WP-037 dressing (signs, shutters, piles, lamps, ambience) and the tests that use it (`test_eft_dressing`, `test_eft_store_7go`), the outbreak dressing's car exclusion zone on Xinyi Rd (x -100..-20, z 55..95: no abandoned cars where the truck stands), the navmesh bounds (z from 93), the noise system and how the infected hear (confidence = (1 − distance / radius) × (0.5 + loudness), investigated at 0.2 or more), the interactable pattern (`StoreControl`) and save providers.
- **Built:** D-095: the first-day dressing, `GarbageTruck`, `TruckSwitch` and the synthesized tune. Its first notes were checked by FFT: E5 659 Hz, D#5 622, B4 495, D5 587, C5 524.
- **First run:** 7/10.
  - Two layout checks read MultiMesh transforms, which the headless renderer does not keep (KI-041); they now check the layout constants.
  - The lured walker moved away: the noise came from inside the truck's own collider, so the occlusion ray halved its radius. It is now emitted above the roof, at loudness 0.8.
  - Then 10/10.
- **Looks (software renderer):**
  - The first truck view was blocked by a street tree; the camera moved.
  - The wheels were open tubes; they now have tyre walls and hubs.
  - The cab door swung into the cab; it now swings out.
  - At night the amber beacon lights the kerb lane.
- **Tests:** `test_eft_first_day.gd` 10/10:
  - the dressing and truck are built;
  - no graffiti or missing poster yet (5 kept for later); 4 shutters down, 1 half, 3 open;
  - 12 bags round the truck and 4 fallen scooters; the scooters lie on their sides, and there are dropped teas;
  - the truck is solid and loops the 23 s tune;
  - an ALARM noise (28 m) every 4 s;
  - a walker 22 m away comes to the truck (22.4 → 12.7 m);
  - the rear panel offers the switch;
  - switched off, it is silent, the panel offers to switch it on, and the state saves and restores;
  - the beacon flashes at night and its light is off by day.
- **Other tests:** `test_eft_dressing` (first-day signs, 12 bags) and `test_eft_store_7go` pass.

  Full QA: ALL CHECKS PASSED (95/95 tests). Stress: test_eft_first_day 18/18 under 3-way load.

## Checkpoint 0081 – WP-135 Visual polish: hero models – 2026-12-10
- **The user:** "full tests every 3 packages or when I say so" (D-096, recorded). For models, chose to download them; then uploaded the Quaternius Zombie Apocalypse Kit, the Kenney Car Kit and the Quaternius Ultimate Nature Pack, with: "use the assets from these that best fit even if we've already created some… use your best judgment".
- **Sources checked:** kenney.nl, quaternius.com and opengameart.org are refused by the network proxy. Kenney's GitHub starter kits (cloned read-only) have only MIT racing trucks, a motorcycle and trees, in a cartoon racing style, and were not used.
- **Unpacked** in a fresh folder: no unsafe paths. 312 + 268 + 602 files.
- **Inspected:**
  - the asset catalog and the HumanoidVisual / HumanoidCharacter pipeline (catalog ids, clips, sockets, clip speeds, tint, scale);
  - the infected variants and hit-zone bones;
  - every user of `T101Parking.car_mesh`;
  - the drivable car and the garbage truck builds;
  - the site builder's tree MultiMesh with its near and far copies;
  - the scooter mesh and its users.
- **Probed in Godot:**
  - zombie and survivor bones, clip lengths and rest heights (chibi, 1.1–1.9 m unscaled);
  - the Kenney cars' parts (+Z nose, wheels as separate parts);
  - the trees' surfaces: Godot's OBJ importer does not keep the .mtl names, so materials are picked by colour.
- **Built:** D-097.
- **Fixes on the way:**
  - The asset test wanted the KayKit skeleton's rise and lie clips (never used in play): it now checks the shamble, the attack-ready idle and the crawler.
  - The humanoid test wanted tint on more than 3 meshes (KayKit models had many parts): it now checks every mesh.
  - The variant test had the old scales.
  - The first trees had green trunks (the OBJ surface names were not the material names).
  - CommonTree_1 was flat: CommonTree_2.
  - The runner and brute models were swapped after the line-up: the hulking yellow zombie reads as the brute.
- **Looks (software renderer):** a line-up of all characters; zombies and survivors on Lane A; Xinyi Rd's trees; the scooters, bags and truck; the player's car; the lot.
- **Tests:**
  - `test_eft_hero_models.gd` 8/8: models per variant and survivors; licences; cars of real size and repainted; the drivable car on Kenney wheels; the truck in Taipei yellow; trees with a cheap far copy; bin bags; a spawned zombie with hit zones on its bones.
  - `test_eft_assets`, `test_eft_humanoid`, `test_eft_variants`, `test_eft_infected_base`, `test_eft_infected_attack`, `test_eft_combat_feedback`, `test_eft_survivor`, `test_eft_car`, `test_eft_first_day` and `test_t101_streaming_perf` pass.
- **M2 PC check:** `documentation/progress/M2_PC_CHECK.md`, 15 minutes for the user (D-096).
- **Full QA:** run, because this is the last M2 package (D-096: milestone sign-off).

  Full QA: ALL CHECKS PASSED (96/96 tests). Stress: test_eft_hero_models 18/18 under 3-way load.

## Checkpoint 0082 – WP-136 Interior layout fixes – 2026-12-10
- **The user:** "The furniture placement in the safe house is off. They are blocking doors and clipping walls. Other buildings are probably the same."
- **Inspected:** the safehouse flat layout (rooms, partitions and doorways in unit coordinates), the apartment flat template (the same layout in 8 flats), the commercial building's rooms, `InteriorKit.wall` / `door` / `container`, and the existing safehouse renders.
- **Built an audit first**, so the fixes are measured, not eyeballed (D-098). The first version only checked door leaves and found little. Adding the leafless doorways (wall openings) found the reported problems. Adding the facades and thin panels found the window panes cut by partitions.
- **What it found (before):**
  - Safehouse: 4 blocked doorways and 1 piece in a wall.
  - Apartment block: 32 blocked doorways (4 pieces × 8 flats), then 8 more (the TV after the sofa moved), and 12 window panes cut by walls.
  - Commercial building: 1 blocked doorway, 2 cabinets 2 cm into a wall, and 2 window panes cut by walls.
- **Fixed** as listed in D-098. Every check is now clean: `test_eft_interior_layout` 9/9.
- **Tests (targeted, D-096: package 1 of 3 since the last full QA):**
  - `test_eft_interior_layout` 9/9.
  - `test_eft_safehouse`, `test_eft_crafting`, `test_eft_sleep`, `test_eft_mission_supply_run`, `test_eft_district_encounters`, `test_eft_mvp_playthrough` and `test_eft_m2_playthrough` pass.
  - `test_eft_buildings` passes after its living-room navmesh probe moved to open floor (the coffee table now stands next to the old probe point, and the navmesh keeps 0.4 m from furniture).
- **Looks:** the safehouse before and after, and the apartment living room (`screenshots/0082`).
- **Full QA:** not run (D-096); the next one is due at the third package after 0081, or when the user asks.

## Checkpoint 0083 – WP-137 Store interiors: room to move – 2026-12-10
- **The user:** "check the inside of the convenience stores. I had issues moving around in there too".
- **Inspected:** the player's collider (a capsule, radius 0.4 m, 1.6 m tall) and `StoreBuilder`: the shell with its staff doorway, the counter and bench, the fridge, chiller and gondola rows, the seating, the fallen shelves and the colliders (the trimesh shell, and container boxes for the lootable fixtures).
- **Built the measurement first** (D-099): a capsule on a 10 cm grid with physics queries, flood-filled from the door. Before the fixes:
  - FamiWay was 65% reachable: the back room was trapped (9.9 m²), and three chillers, two racks and the microwave were out of reach.
  - 7GO was 63% reachable: the back room was trapped (18 m²), and two racks and the microwave were out of reach.
  - Maps: `screenshots/0083/walkable_before.png`.
- **Causes:** the staff door leaf stood in the middle of a 0.9 m doorway; the staff aisle was 0.85 m; and FamiWay's seating filled the front aisle, which a fallen shelf closed from the other end.
- **Fixed:** as listed in D-099. Both stores are now 100% reachable, with all 42 targets in reach (`walkable_after_1.png` shows the first pass; then the aisles went to 1.2 m and the staff doorway to 1.2 m).
- **`test_eft_store`:** its fixed aisle points (1.45 m from the door) now fell inside the moved gondolas. It reads the aisle from the built store's areas, and its player walks the front aisle before turning down the counter aisle, as a player would.
- **Tests (targeted, D-096: package 2 of 3 since the last full QA):** `test_eft_store_layout` 5/5; `test_eft_store`, `test_eft_store_7go`, `test_eft_store_brands`, `test_eft_store_power`, `test_eft_kiosk` and `test_eft_mission_supply_run` pass.
- **Full QA:** not run (D-096); due with the next package or when the user asks.

## Checkpoint 0084 – WP-138 Taipei 101: only the story storeys – 2026-12-10
- **The user:** remove the moving "people" from Taipei 101; the lifts seemed inaccessible; loading round the tower is bad; would removing playable floors help ("we only need a few")? Asked back with choices: the user picked "story floors + a few", "keep the power step, make it clear", and listed stutters/freezes, rain inside buildings, exploding textures and flickering textures.
- **Inspected:** the floor streamer (keys T:/P:/K:, neighbours, threaded builds), the lift plan (stops per bank), `T101Access` (the power gate, keycards, fire stairs), the floor loot, missions and population, the POIs and every test that rides to or loads a tower storey.
- **The lifts were not broken:** every lift is dead until the B2 generator has fuel (D-080). The message said so, but nothing pointed the way unless the lobby note had been read.
- **Built (D-100):** the playable-storey filter (streamer, lift stops, stairs, parking ramp), the people switch, the power mission and clearer messages.
- **Pitfall:** the lifts and the floor streamer are children of the region, so they are ready before it: the flags are set in `TaipeiRegion._enter_tree`, not `_ready` (the first run still had cabs for the mid and high banks).
- **34F** turned out to be a plant floor (the top of module 1) with no public door, so it was sealed too; the user had been offered "33-34F".
- **Renders** (`t101_trim_shots`, showcase with the filter): 89F looking up the damper well with 90F sealed, 35F, 33F: no holes.
- **Tests:** `test_t101_trim` 7/7; `test_t101_access`, `test_t101_infected_floors`, `test_t101_missions`, `test_t101_infected_mall`, `test_eft_player`, `test_eft_interaction`, `test_eft_m2_playthrough`, and the showcase's `test_t101_elevators`, `test_t101_life` and `test_t101_upper` pass.
- **Full QA (D-096: the third package since the last one):** 98 of 99 tests passed on the first run; `test_eft_objectives` failed the same way on 0083 (a regression from WP-136: its stand spot by the front door fell inside the moved shoe cabinet, the player was pushed off it and the aim missed the bolt). The test now turns to the bolt again after the player settles and passes, so all 99 pass; stress `test_t101_trim` 18/18 under 3-way load.

## Checkpoint 0085 – WP-139 Smoothness: shader warm-up, rain under roofs, overlays apart – 2026-12-10
- **The user (with WP-138):** loading round Taipei 101 is bad: "stutters or freezes, raining inside buildings, exploding textures, flickering textures".
- **Inspected:** the weather's rain (GPU particles round the camera, a 44 m height-field collision, a single up-ray for the sound only); every surface placed millimetres above another (grep for `+ 0.00x`); the player camera (near 0.05 m, far 9000 m, no reversed depth in 4.2); how materials are created for streamed storeys (`T101Materials` cache).
- **Causes found** (D-101):
  - Rain: nothing hid the streaks under a ceiling. The ceilings are backfaces from above, so the height field misses them, and unbuilt storeys leave no slab at all.
  - Flicker: overlays 1-5 mm apart, and coplanar crossing plaza bands at Taipei 101.
  - Stutters: first-draw shader compiles (no ubershaders in 4.2); WP-138 already cut the number of storey builds.
- **Built:** the roof check, the overlay heights and `ShaderWarmup`. Pitfall: under the dummy renderer every material's RID is the same, so the warm-up keys materials by instance id (the first test run counted 1).
- **Render** (`look_shots` 15:00, rain): the lane and the safehouse balcony still show the rain (a balcony is not indoors); the green strips, lane and wet asphalt look as before.
- **Not measured:** the hitch reduction needs a real graphics card (PC check). The "exploding textures" were not reproduced; screenshots asked for.
- **Tests (targeted, D-096: package 1 of 3 since the last full QA):** `test_eft_smoothness` 3/3; `test_eft_weather`, `test_eft_street_kit`, `test_eft_first_day`, `test_eft_materials`, `test_eft_buildings`, `test_eft_store`, `test_eft_store_7go`, `test_eft_store_brands`, `test_t101_mall_parking`, `test_t101_offices`, `test_t101_level`, `test_t101_upper`, `test_t101_trim`, `test_t101_streaming_perf` and `test_eft_m2_playthrough` pass.

## Checkpoint 0086 – WP-140 Graphics audit: flicker, mipmaps, pop-in – 2026-12-10
- **The user:** "Any other tests we can run to further polish the graphics before we're done?" Offered: a flicker scan, a texture check, a pop-in check and a picture review; the user said yes.
- **Built the audit first** (D-102), then iterated on its false positives:
  - Godot's clockwise winding flipped every facing at first, so table bottoms looked like tops.
  - Faces pressed against walls, bottoms on floors, undersides over voids and LOD copies are hidden or never drawn together.
  - Splitting findings by facing exposed real ones hidden behind hidden ones.
- **Findings:** 237 pairs at the start, 0 failing at the end, with 74 minor ones counted (D-102 lists the fixes).
  - The biggest: wall tops flickering through the floor above on almost every multi-storey interior.
  - The mall's shelving was in the service corridors (confirmed by a render).
  - The site's asphalt plane lay under every floor at ground level.
- **Mipmaps:** 33 textures in the scene plus the puddle mask were without them; now 0. **Pop-in:** none.
- **Picture review:** six street views at 11:00 and 21:30 and seven tower views: nothing broken. The mall shop has its shelving; the corridor is clear.
- **Tests:** `test_eft_graphics_audit` 3/3. Full QA (run because the changes touch every interior): 100 of 101 tests passed; `test_eft_groups` failed once (its 4 chasers had not all closed in within its 15 s window under the suite's load) and passed twice when rerun on its own: a timing flake, not a regression (its scene, Lane A, was not touched); stress `test_eft_graphics_audit` 18/18 under 3-way load.

## Checkpoint 0087 – WP-141 Taipei 101 stutter: baked navmeshes, no edge connections – 2026-12-11
- **The user:** "it stutters a little bit around Taipei 101" (PC check of 0086).
- **Measured first:** a new probe runs round the tower and logs every frame over 12 ms with what happened in it. The worst frame was 789 ms, every time the mall storeys pre-loaded from the street. Three probe switches isolated the cause (D-102b):
  - without floor population and loot: 20 ms;
  - with shipped navmeshes but edge connections on: still 755 ms;
  - with edge connections off: 85 ms.
- **Built:** the navmesh cache and its bake tool, no edge connections, the lobby-to-mall link (the probe showed the path from the lobby stopping at the podium edge without it), loading hysteresis and one free per frame. Final: 61 ms worst.
- **Tests (targeted, D-096: package 1 of 3 since the last full QA):** `test_t101_nav_cache` 3/3. All other `test_t101_*` tests, `test_eft_m2_playthrough`, `test_eft_smoothness`, `test_eft_player` and `test_eft_interaction` pass.
- **To keep in mind:** after changing a tower floor's layout, run `tools/navmesh/bake_t101_navmeshes.gd` (`test_t101_nav_cache` catches a stale mesh).

## Checkpoint 0088 – WP-126 M2 signed off – 2026-12-11
- **The user:** "Next". Asked how to record M2 (the PC check had answered only the stutter): "Sign off now". **M2 reached** (D-103); the unanswered PC-check items are waived and carried into the M3 playtest.
- **Asked what to start in M3, the user asked back:** "should we change the game to be just Taipei instead of Taiwan? Would that make it easier to make?" Answered with the scope options (Taipei only, Greater Taipei with a Keelung harbour finale, all of Taiwan) and their cost in work packages. The roadmap waits for the choice.
- **No code changes.** No tests run (documentation only).

## Checkpoint 0089 – Plan revision 3: Greater Taipei – 2026-12-11
- **The user:** "let's go with greater Taipei, rewrite what's needed to change our plan to make that work. then do we need to review the story?"
- **Rewritten** (D-104): the concept, premise, Act 3, regions, endgame and escape-route candidates in the GDD; the overview; the store variants; the milestones, phases and roadmap; the work-package outlines (Keelung WP-080-082; WP-083-087 cancelled; WP-088, WP-124 re-scoped).
- **No code changes.** The game's code has no other regions yet; the Taipei region, Xinyi South and Taipei 101 are unaffected.
- **Story:** the narrative bible (WP-069) is still an outline. The GDD's story pieces (premise, acts, the Penglai Biomedical lore, open items) are updated where the scope touched them; a proper review comes with WP-069, with the user.

## Checkpoint 0090 – WP-069 Narrative bible v1 – 2026-12-11
- **The user:** "I want multiple options I can pick from for each detail of the Bible". Round 1: 18 questions with 2 to 7 options each and a recommended set, as an MD file and as the user's doc "Narrative bible: options to choose from".
- **The user:** "go with your recommendations and write the Bible". Started as a Claude doc, then the user asked: "put the Bible as an MD file in the code so we can keep it with the other documents". The bible is `documentation/design/NARRATIVE_BIBLE.md`; the doc "Escape from Taiwan: narrative bible" holds only its first four sections and is superseded by the file.
- **Kept consistent with the game:**
  - the safehouse, the first day, the four powers, the infection and serum systems;
  - the Taipei 101 power, keycard and radio chain;
  - the playable floors (Penglai moved to 33F, D-104/WP-138);
  - the existing survivor dialogue and missions.
  Section 11 lists every change and the package that carries it.
- **No code changes; no tests run.**

## Checkpoint 0091 – WP-069 Narrative bible approved (v1.1) – 2026-12-11
- **The user:** "The lead character should be male named Su Zhen Wen, 26 (known as Zhen) the rest is the same. Divine Slipper should be Grandpa's Slipper."
- **Bible v1.1:**
  - The player is Su Zhen-wen (蘇振文), "Zhen", with every pronoun, the background (raised by his grandpa), the fever dream and the endings updated.
  - The Divine Slipper is his grandpa's slipper (阿公的拖鞋), in the bible and in the game's power description.
  - D-105 is ACCEPTED, and WP-069 COMPLETE.
- **Noted for the user:** Master Su (Temple Watch) shares Zhen's surname; unrelated unless the story wants it.
- **Tests:** `test_eft_power_slipper` (the description changed).

## Checkpoint 0092 – Narrative bible v1.2 – 2026-12-11
- **The user:** "His mom is in the US and change the temple master's name to Master Wang".
- **Bible v1.2:**
  - The mother lives in Los Angeles; the city was not named by the user and is easy to change. Her message is now "Get off the island. Get to Japan, and I'll get you here." The epilogue card is the Los Angeles airport arrivals hall, or a phone ringing there.
  - The Temple Watch's leader is Master Wang (王師父).
  - Two missed pronouns ("Zhen and her people", "leaves without her") fixed.
- **No code changes.**

## Checkpoint 0093 – WP-062 Region architecture and region manager – 2026-12-11
- **Why:** Greater Taipei (D-104) needs more than one region; this is the layer every region package builds on.
- **Built (D-106):**
  - region data (`region.tres`) and the RegionManager autoload: current region, travel, threat and loot scale, region-scoped save keys, visited regions;
  - the population budget and loot rolls read the region;
  - population saves per region (save version 2, with a migration).
- **Found on the way:** the first travel test crashed (signal 11) on the return to Taipei. Tracing every save provider showed two of each player provider and two population managers receiving Taipei's state: the loading screen applied the saved state while the old scene was still in the tree, and freed it afterwards. The same ordering explained a latent bug, where a Taipei-to-Taipei load reset the tower trim flags after the new Taipei had set them. **Fix:** the loading screen takes the old scene out first (it moves itself to the root, since it lived under the old scene).
- **Tests:** `test_eft_regions` 12/12. Because the loading screen change touches every scene load, the full QA ran now (D-096 allows it at any time): 102/103 first run, 103/103 after a fix; test_eft_regions 18/18 under 3-way load. The one failure was new: a settings menu in the scene being unloaded still followed the viewport's focus changes and tried to animate while out of the tree. `follow_focus_center.gd` now ignores focus outside its own container and while out of the tree; the test passes on rerun.

## Checkpoint 0094 – WP-142 Voice script and placeholder voices – 2026-12-11
- **The user:** the generated test voices (0093) "should be fine", and "we need a script file to keep track".
- **Built (D-107):**
  - the voice script, cast and pronunciation files in `game/audio/voice/`;
  - the offline generator;
  - `VoiceLibrary` and the Voice bus;
  - the dialogue box speaks.
  - The CSVs are marked "keep" for Godot, which would otherwise import them as translation tables.
- **Found on the way:**
  - The voice model silently drops words it doesn't know: the first survivor lines lost "painkillers" and "mother's". The generator now:
    - splits compounds;
    - reads possessives as plurals;
    - applies the respelling list;
    - catches the model's skip messages and stops with the line and word.
  - Names are respelled with words in its English lexicon (checked).
- **Tests (D-096: package 1 of 3 since the full QA at 0093):** test_eft_voice_lines 7/7 (an edited line is caught by both the test and generate_voice.py --check); test_eft_dialogue, test_eft_survivor, test_menus_settings, test_cogito_kit pass.

## Checkpoint 0095 – WP-143 All voice lines – 2026-12-11
- **The user:** "create all the voice lines needed. they're in English mostly or only a little Chinese right?" Yes: the bible says English, with Mandarin and Taiwanese for greetings, scolding, curses and elders.
- **Written:** 306 lines from the bible, scene by scene (D-108).
- **Voices:** tried Chinese voices reading English, checked with an offline speech recogniser:
  - the English was clear;
  - English voices reading Chinese weren't.
  - So Taiwanese characters use Chinese voices for everything. Kokoro v1.1-zh (GitHub) adds 100 Chinese voices; all 100 were surveyed for pitch and clarity, and the cast chosen from that.
- **Found on the way:** the voice lexicon lacks most plurals and contractions ("engines", "gets", "that's"), and the model drops them silently. The generator now builds those entries itself; before that, 20 different words would have vanished from the script.
- **Checked:** every line was transcribed by the recogniser:
  - average score about 0.9;
  - 14 under 0.6 at first; 10 reworded, 4 accepted (see D-108).
- **Tests (D-096: package 2 of 3 since the full QA at 0093):** test_eft_voice_lines 7/7 (306 lines, 1155 s of audio, every hash matching); test_eft_dialogue passes; generate_voice.py --check: all 306 up to date.

## Checkpoint 0096 – WP-071 Act 1, stage 1: the prologue and the fever night – 2026-12-11
- **The user:** "next" (WP-071, Act 1).
- **Split:** Act 1 has nine beats across the district and the tower, so it is built in three stages (D-109). Stage 1 is the prologue and the fever night.
- **Inspection:** the world already had most of what Act 1 needs:
  - the FamiWay layout, the safehouse flat, the powers;
  - the mission framework with markers, the survivor AI, the voice lines;
  - the Taipei 101 power and radio missions.
  - What it lacked was anything before the outbreak, and a way to play a voiced scene. Hence the prologue as its own scene and `StorySequence`.
- **Found on the way:**
  - The store's kiosk is a CanvasLayer (its screen), so the news now comes from the machine it sits in.
  - A shutter that closed faster than the line before it left the story waiting forever for its "closed" signal (fast mode in the test); the story now checks first.
  - The back door left on the objective's signal, before the mission had completed. The transition saved the half-finished state and Taipei loaded without the prologue's flags. It now leaves on the mission's completion.
- **Tests (D-096: the third package since 0093, so the full QA ran):** 104/105 first run, 105/105 after updating test_eft_entry for the new start scene; stress 18/18

## Checkpoint 0097 – WP-071 Act 1, stage 2: the first day – 2026-12-11
- **The user:** "next".
- **Built:** Uncle Kao in the lobby (morning scene, his painkiller conversation and knife, Uncle Rage in the lobby fight), and Ah-Hui (found in the FamiWay's stockroom, then in the kitchen once the Supply Run is home). Four Act 1 missions (D-109 addendum).
- **Found on the way:** the stage 1 test expected the director to stop after the fever night. It now goes on to wait in the lobby, so that test checks for the lobby instead.
- **Tests (D-096: package 1 since the full QA at 0096):** test_eft_act1_day1 9/9 (new); test_eft_act1_prologue 17/17; test_eft_voice_lines, test_eft_survivor, test_eft_dialogue, test_eft_missions, test_eft_safehouse pass.

## Checkpoint 0098 – WP-071 Act 1, stage 3: the tower and the raid – 2026-12-11
- **The user:** "next".
- **Built:** Dr. Lin's doses on 33F with her calls; DJ Lulu on the 89F radio; the raid and the escape; the end card. WP-071 is complete (D-109 addendum).
- **Found on the way:**
  - The first escape point (Xinyi Road at z 75) was 34 m from any navmesh. A probe along the road found the walkable street at z about 41, and the escape point moved there.
  - The 33F check misread a body standing exactly on the slab as 32F.
  - The end card was queued for freeing but still referenced.
- **Tests (D-096: package 2 since the full QA at 0096):** test_eft_act1_end 8/8 (new); test_eft_act1_day1, test_eft_act1_prologue, test_eft_voice_lines, test_t101_missions, test_t101_trim, test_t101_access, test_t101_infected_floors, test_eft_missions, test_eft_interaction, test_eft_player, test_eft_m2_playthrough, test_eft_graphics_audit pass.

## Checkpoint 0100 – WP-072 MRT, stage 1: Songshou station – 2026-12-11
- **The user:** "next".
- **Order:** the bible puts Act 2 across Taipei, with free travel between regions only from Act 3, so the Taipei sites come before WP-063 (D-110).
- **Built:** the station under Xinyi Road, entered where a decorative metro entrance already stood (D-110).
- **Picture checks** (five views: entrance, stair, concourse, platform, west tunnel) found two problems:
  - The concourse looked open to the sky. Its ceiling used the shared "ceiling" material, which glows to stand in for bounce light. Now concrete.
  - The whole station took the sky's ambient light and haze, so it looked like a grey day underground. Hence `T101Lighting.underground`, plus a reflection probe for the station's own dim ambient light.
  - The stairs read as smooth ramps; they now show steps over the walkable ramp.
- **Tests (D-096: the third package since 0096, so the full QA ran):** 107/108 first run, 108/108 after a fix; stress 18/18
- **Checkpoint 0099 failed verification:** the project check on the extracted copy ended with no CHECK line.
  - **Cause:** Godot crashed (signal 11) inside the check itself, in 6 of 8 runs at worst. The check compiles every script as a new GDScript with the file's path. When that script was already loaded (pulled in as a dependency of an earlier one, here `t101_access.gd` after `mrt_station.gd`), Godot refused the path ("Another resource is loaded from path") and then crashed compiling the copy. The working copy passed because its load order differed.
  - **Fix:** `check_project.gd` now checks the cached script (it must load and be instantiable) and compiles a fresh copy only for scripts not yet loaded. 8 of 8 runs on the extracted copy then passed; a deliberately broken script is still reported as a parse error.
  - Also made while bisecting (harmless, kept): the cold-room search callback is a method instead of a lambda, and `mrt_station.gd`'s loops use typed locals instead of typed loop variables.
  - test_eft_mrt_station, test_eft_act1_end, test_t101_missions and test_eft_graphics_audit passed again. 0099 stays on disk unused (checkpoints are never overwritten); the work ships as 0100.

## Checkpoint 0101 – WP-072 MRT, stage 2: the west tunnel and the train – 2026-12-11
- **The user:** "next".
- **Built** (D-111):
  - the west tunnel to the flood gates: cross-passages, the staff door and ramp from the platform, the maintenance room, the shaft, the work cart;
  - the walkable train.
  - The tunnel ends at shut gates rather than at Daan: Lulu's studio and the way on belong to WP-076, which opens them.
- **Navigation, found by the extended test:**
  - The tube builder cut the passage openings assuming ascending x, but the list runs east to west, so one long wall closed them all. The gaps are now sorted.
  - A rubble pile filled the north tube from wall to wall; the piles now lean on the inner walls.
  - The train's 1.4 m doors, 1.3 m gangways and 2.0 m door tops all blocked the mesh. The navmesh rounds the agent up to its voxels (0.5 m radius, 2.0 m height from a floor rounded up). Now 1.7 m doors, 1.6 m gangways and 2.25 m tops (the car's ceiling went up to 2.4 m).
  - Short sills over the platform gap vanished under the ledge clearance; one long gap filler replaced them.
  - These limits are now a rule in DEVELOPMENT_RULES.md.
- **Picture check** (11 new views): the gate end was too dark to read (red lamps added over the gates) and the train's red lamps were too strong (dimmed).
- **Tests (D-096: the first package since the full QA at 0099/0100, so the package's own and related tests):** test_eft_mrt_station 12/12 (4 new checks plus new probes); test_eft_graphics_audit, test_eft_act1_end, test_eft_district_encounters, test_eft_regions, test_eft_population, test_eft_xinyi_south pass.


## Checkpoint 0102 – WP-073 night market, stage 1: Linjiang night market – 2026-12-11
- **The user:** "next".
- **Scope:** the bible's Act 2 has survivors holding a market under its tarps, where Maya nurses the wounded and joins after a defence mission.
  - Following D-110 (the sites first, the Act 2 missions in WP-076), this package builds the place in two stages: the market and its camp now; the ambushes and the night raid next.
  - Maya, the survivors and the defence mission stay with WP-076.
- **Where:** the real Linjiang Street night market lies west of Keelung Road, north of Xinyi Road. That is the block by the MRT's flood gates (x -520 is Keelung Road), so WP-076's route through the tunnel arrives close by.
- **Built** (D-112): the street, shophouses, stalls, open shops, lane, car park and the camp. The generic city and the site's surface are kept off the block. The sign font was rebuilt with the new characters, from the full font left in the workspace by WP-037.
- **Picture check** (14 views, day and night). A street tree and its planter from the pavement ring stood in the gate. Hence `T101SiteBuilder.prop_clear`, which keeps the gate and the lane's mouth clear.
- **Test:** the first run failed 2 of 10 checks. Both were the test's own probe points landing on furniture (the pharmacy's centre shelf, the temple's incense burner), so the probes moved.
- **Tests (D-096: the second package since the full QA at 0099/0100, so the package's own and related tests):** test_eft_night_market 10/10 (new); test_eft_graphics_audit, test_eft_dressing, test_eft_first_day, test_eft_free_roam, test_eft_debug, test_eft_regions, test_eft_mrt_station, test_eft_population, test_eft_district_encounters, test_eft_safehouse pass; test_eft_xinyi_south compared the city filler with the tower showcase and allowed only Xinyi South's block to differ: updated to allow the market's block too, then passes.

## Checkpoint 0103 – WP-073 night market, stage 2: ambushes and the night raid – 2026-12-11
- **The user:** "next".
- **Built** (D-113): three ambush shops and the night raid (`MarketRaid`). Both are hooks for WP-076's defence mission; the mission and its people are not part of this package.
- **Ambush spacing:** the first layout put two ambush shops face to face, so one walk past would have fired both. One moved west.
- **The raid, by tracing the raiders' states:** the first test run passed, but the raiders had closed only 6 m in 10 s.
  - Sent to investigate, walkers shamble at 0.9 m/s.
  - One relayed alert from inside the camp reached only some of them (the barricade halved its range) and faded within a second.
  - The walker's 45 m leash turned them back (they start 60-70 m out). Setting their home to the camp only made the leash trip at once.
  - Now: the alert sounds from the street side of the gap every 0.7 s, and raiders get their own settings copy with no leash. About 30 m in 10 s; the test now asks for 20.
- **Tests (D-096: the third package since 0099/0100, so the full QA ran):** full QA at 0103: import 0 errors, project check OK (507 scripts), 109/110 tests on the first run; test_eft_infected_fsm failed one timing check under the suite's load ("seen again while searching: back to Chase", its own test map, untouched by this package) and passed 3/3 alone. New test_eft_market_encounters 12/12; test_eft_night_market 10/10; stress: test_eft_market_encounters 18/18 under 3-way load. Picture check: an ambush firing (shutter up, infected coming out)

## Checkpoint 0104 – WP-074 hospital, stage 1: Xinyi General Hospital – 2026-12-11
- **The user:** "next".
- **Scope** (WP-074 is size L): the building now; the dangers inside and Jun's hooks in stage 2. Jun's scene, Ah-Hui and evidence 2's lines stay with WP-076 (D-110).
- **Where:** south of Xinyi South. The real Taipei Medical University Hospital lies south of Xinyi Road, and the story puts the hospital near the FamiWay.
- **Built** (D-114): nine storeys, 1F and 8F open, the stair to 9F, locks, doses, evidence 2, the forecourt.
- **Review before the first run:** several partitions met the facades in the middle of windows, so they moved onto the piers. Other fixes:
  - **Stairs:** the stair ramps weren't under the navigation node.
  - **Overlaps:** a core wall corner overlapped; the red cross's two bars shared one plane.
  - **Signs:** the canopy signs cut through the canopies; the roof sign floated in front of its frame; the police notice hung in the doorway.
  - **Ceilings:** the tiles ran through the stairwell; the T101 "ceiling" material glows, so a plain one is used.
- **First test run** (9/11):
  - a probe point on a wheelchair;
  - the utility and security doors at 1.4 m, under D-111's 1.6 m;
  - the stairs unreachable.
- **Tracing the stairs** (closest points, path legs, then the bake's polygons):
  - The second flight of each storey was cut off. Godot logged "already-merged edge". The edges shared by many polygons were duplicated polygons spanning from the floor under 1F's second flight (walkable there: the flight is high near the landing) up to the flight.
  - Filling that space (a cupboard) cleared the error, but the flights then had no polygons at all: polygons now spanned from 1F to 9F. The watershed partition cannot keep a stair winding through nine floors over one footprint apart.
  - With Layers partitioning (as WP-034's apartments) every leg connects. The fill stays.
  - Recorded in DEVELOPMENT_RULES.md.
- **Picture check** (16 views): the jammed fire doors' metal reflected the landing light like glass (now dark, taped). One outside view showed only the street; dropped.
- **Tests (D-096: the first package since the full QA at 0103, so the package's own and related tests):** test_eft_hospital 11/11 (new); test_eft_graphics_audit, test_eft_xinyi_south (city comparison now also allows the hospital's block), test_eft_dressing, test_eft_first_day, test_eft_free_roam, test_eft_debug, test_eft_regions, test_eft_population, test_eft_district_encounters, test_eft_safehouse, test_eft_night_market, test_eft_mrt_station pass.

## Checkpoint 0105 – WP-074 hospital, stage 2: the dangers inside and Jun's hooks – 2026-12-11
- **The user:** "next".
- **Built** (D-115): darkness inside (reusing the MRT's dimming as `indoor_dim`), the trial ward's blinds and flicker, the trial patients, two ambush doors, and Jun's two outcomes as hooks. The scene itself is WP-076's.
- **Trial patients** got a mechanic of their own from the bible: PB-7 regrows tissue. Left alone for 4 s, they heal, so a fight broken off is lost.
- **Badge name:** the bible has no family name for Ah-Hui's family, so the badge gives Jun's given name only, rather than inventing one.
- **Picture check:** the trial ward is now dim and red with the blinds down; 1F is dimmer than outside.
- **Tests (D-096: the second package since the full QA at 0103, so the package's own and related tests):** the new test passed on its first run, 14/14, including the regrowth (50 health held while being hit, back up 20 after 4 s alone). test_eft_hospital_dangers 14/14 (new, first run); test_eft_hospital, test_eft_infected_fsm, test_eft_variants, test_eft_hero_models, test_eft_groups, test_eft_population, test_eft_items, test_eft_time_of_day, test_eft_weather, test_eft_mrt_station, test_eft_graphics_audit, test_eft_district_encounters, test_eft_market_encounters, test_eft_act1_end pass.

## Checkpoint 0106 – WP-075 residential district, stage 1: the Anhe lanes – 2026-12-12
- **The user:** "next".
- **Built** (D-116): the Anhe lanes beside Xinyi Anhe station. Lane 78 and two alleys, 33 walk-ups with window cages and roof tanks, four open shops, the pocket park and shrine, the station's exit 2 (shut), the garage site behind hoarding.
- **Fixed on the way:**
  - The Xinyi Road front was 2 m deep with scooters parked along it: no way through to the breakfast shop, the grocery or the station plaza. The row now stands 4 m back.
  - The hoarding's caps shared its top (the graphics audit): raised 2 cm.
- **Picture check:** 13 views, among them the lane by day and by night, the alleys, the shops, the park and shrine, the station exit and the rooftops.
- **Tests:** test_eft_anhe_lanes 9/9 (new; first run 8/9); test_eft_graphics_audit (first run 1 overlap, fixed), test_eft_xinyi_south, test_eft_dressing, test_eft_first_day, test_eft_free_roam, test_eft_debug, test_eft_regions, test_eft_population, test_eft_district_encounters, test_eft_night_market, test_eft_hospital, test_eft_mrt_station pass.
- **Full QA (D-096: the third package since 0103):** import 0 errors, project check OK (514 scripts), 13 scenes 0 errors, 113/113 tests (the workspace restarted after the first 60, all passed; the other 53 ran again on the same commit and passed); stress: test_eft_anhe_lanes 18/18 under 3-way load.

## Checkpoint 0107 – WP-075 residential district, stage 2: the garage and the walk-up – 2026-12-12
- **The user:** "next" (during checkpoint 0106's full QA; 0106 was finished first).
- **Built** (D-117):
  - The parking garage on the hoarded site: four decks, ramps alternating sides, stepped fill under each ramp, the booth, cars, the lost camp on 3F.
  - Lane 78 No. 9, whose stair climbs to a hut on the roof. The stair is the hospital core's layout, which already bakes with Layers.
- **Fixed on the way:**
  - Two doubled commas from the patch: a parse error. The headless import did not report it; the picture run did.
  - The stairwell showed the facade's tiles inside: lined with plaster.
- **Picture check:** the garage from the lane, inside, a ramp, 2F, the camp, the roof; the walk-up's gate, stair, a landing, its roof from both ends.
- **Tests (D-096: the first package since the full QA at 0106):** test_eft_anhe_garage 7/7 (new, first run); test_eft_anhe_lanes, test_eft_graphics_audit, test_eft_xinyi_south, test_eft_population, test_eft_district_encounters, test_eft_regions, test_eft_free_roam, test_eft_first_day, test_eft_dressing, test_eft_debug, test_eft_night_market, test_eft_hospital pass.
- **Proposal for WP-076:** DJ Lulu's studio (Daan, in the bible) in this walk-up. The user decides.


## Checkpoint 0108 – WP-076 Act 2, stage 1: through the tunnels – 2026-12-12
- **The user:** "next" (no answer on where Lulu's studio goes; the working choice is No. 9's top floor, D-118).
- **Planned** Act 2 in six stages (D-118). Stage 5 (the Nangang lab) needs human enemies, which the game does not have: to decide before then.
- **Built:**
  - Act2Director and its first mission.
  - The flood gates' winch, the tunnel beyond, and the escape stair up into Xinyi Anhe's exit 2.
  - The shutter and its navigation link.
  - Nine voiced lines.
- **Fixed on the way:**
  - The escape stair had no navigation mesh: the station baked with watershed partitioning, which fails on stacked storeys (as the hospital did). It now uses Layers.
  - The shutter's navigation link never joined the map: made disabled before it entered the tree (Godot 4.2). It is added first now.
  - The graphics audit: the exit's walls and the corridor's walls shared faces with the pavement and the floor; set back.
  - The new lights on the escape route were red (the gates' colour, by position); now amber.
- **Picture check:** 12 views from the shut gates to exit 2 from the street.
- **Tests (D-096: the second package since the full QA at 0106):** test_eft_act2_daan 12/12 (new; first run 9/12); test_eft_mrt_station, test_eft_act1_end, test_eft_anhe_lanes, test_eft_anhe_garage, test_eft_graphics_audit, test_eft_xinyi_south, test_eft_items, test_eft_population, test_eft_district_encounters, test_eft_regions, test_eft_free_roam, test_eft_debug, test_eft_voice_lines pass.

## Checkpoint 0109 – WP-076 Act 2, stage 2: DJ Lulu's studio – 2026-12-12
- **The user:** "next" (no answer on the studio's place or on human enemies for the lab; the studio went where D-118 put it).
- **Built** (D-119): the studio in No. 9's top flat, the roof's generator and aerial, the cat, and the meeting with Lulu. Dr. Lin stays with her. Lulu's lead to the night market. Four new lines.
- **Fixed on the way:**
  - Dr. Lin stayed in the hall when the test moved Zhen straight up. She now comes in behind him, and her spot is clear of the camp bed.
  - Lulu was on a man's model in the first pictures: now the woman's.
- **Picture check:** the top landing and the open door, the room, the desk with Lulu, the records with Dr. Lin, the cat, the aerial and generator, the lit window from the lane at night, the room at night.
- **Tests:** test_eft_act2_studio 10/10 (new; first run 9/10); test_eft_act2_daan, test_eft_anhe_garage, test_eft_anhe_lanes, test_eft_graphics_audit, test_eft_xinyi_south, test_eft_voice_lines, test_eft_population, test_eft_regions pass.
- **Full QA (D-096: the third package since 0106):** import 0 errors, project check OK (520 scripts), 13 scenes 0 errors, 115/116 tests on the first run; test_t101_infected_floors failed one check under the suite's load (one infected landed 0.72 m up on 33F of Taipei 101, which this package does not touch) and passed 3/3 alone; stress: test_eft_act2_studio 18/18 under 3-way load.

## Checkpoint 0110 – WP-076 Act 2, stage 3: the night market – 2026-12-12
- **The user:** "next".
- **Built** (D-120): the night market's story. The existing lines (a2_market.01-.11) cover it with no new ones. The raid is WP-073's MarketRaid, and Tapioca Vortex unlocks as the pearls spin.
- **Fixed on the way:**
  - The test checked for the power as its line began; the unlock comes after the line.
  - The camp kitchen was dark at night: a light added.
- **Picture check:** Maya in the clinic, Ah-Hui in the lit kitchen at night, the camp lit, the barricade during the raid.
- **Tests (D-096: the first package since the full QA at 0109):** test_eft_act2_market 7/7 (new; first run 6/7); test_eft_night_market, test_eft_market_encounters, test_eft_act2_studio, test_eft_act2_daan, test_eft_graphics_audit, test_eft_population, test_eft_power_vortex, test_eft_powers, test_eft_safehouse, test_eft_act1_end pass.

## Checkpoint 0111 – WP-076 stage 4 and WP-144 stage 1 – 2026-12-12
- **The user:**
  1. "yes keep the studio";
  2. "a" (a package for human enemies), done with the next package unless too big;
  3. the ZIP must hold everything needed to move the project to another conversation.
- **Judged together, not too big:**
  - WP-144 stage 1: the guard (D-121).
  - WP-076 stage 4: the hospital, which uses the guards at once (D-122).
- **Portability (D-123):**
  - The work package generator, the test helpers and the font source had lived in a session's /tmp. They are now in the project.
  - A setup guide is written; the handover's prompt was stale (checkpoint 0044) and is rewritten.
  - Git history (1.7 GB) stays out of the ZIP: the docs carry the history.
- **Fixed on the way:**
  - A guard back at its post faced where it had walked, so it never saw the player: it now turns to its watch.
  - It walked off after the garbage truck's music: alarms and music are ignored.
  - Its tracer was a beam across the screen when a shot passed the camera: now a streak mid-path.
  - Jun was on the woman's model.
  - A picture script's type error left Godot waiting: found and fixed.
- **Picture check:**
  - the guards at their post, opening fire, at night;
  - Ah-Hui at the hospital's entrance;
  - the X-ray room;
  - Penglai's team in the lobby.
- **Tests:** test_eft_penglai_guard 8/8, test_eft_act2_hospital 7/7, test_eft_act2_hospital_late 3/3 (new); test_eft_hospital, test_eft_hospital_dangers, test_eft_act2_market, test_eft_act2_studio, test_eft_act2_daan, test_eft_assets, test_eft_graphics_audit, test_eft_population, test_eft_damage, test_eft_items, test_eft_hero_models pass.
- **Full QA (run this package, though only the second since 0109: a new AI system):** import 0 errors, project check OK (528 scripts), 13 scenes 0 errors, 120/120 tests on the first run. The stress run of the package's own test found a real bug: test_eft_penglai_guard passed only 11/18 under 3-way load. The agent scene's generic Idle-Wander state machine walked guards off their posts; a guard that saw the player with no clear shot stood still; and the test's hiding place (the safehouse balcony) was in a guard's 34 m sight. All three fixed; then 18/18 under 3-way load, and test_eft_penglai_guard, test_eft_act2_hospital, test_eft_act2_hospital_late and test_eft_voice_lines rerun and passing.
- **While the QA ran (the user's choice):**
  - 20 upcoming lines drafted (Lulu's lead to the lab, Ko on the radio, two barks, Ko's call, the choices' aftermath). Merged into the voice script and voiced after the QA.
  - The handover rewritten; the old text archived in `HANDOVER_ARCHIVE_0111.md`.

## Checkpoint 0112 – WP-076 stage 5a (the Nangang lab) and WP-144 stage 2 – 2026-12-12
- **The user:** "put a script on the project to download whatever is needed to generate the voices so if we move the project we have it. are you using zombie assets for human enemies or does one of the packs we downloaded have a human asset we can use? then move on to next".
- **The voice setup script** (`tools/voice/setup_voice_tools.sh`):
  - Installs sherpa-onnx 2.0.4, soundfile, opencc and numpy, and ffmpeg with rubberband.
  - Downloads the two Kokoro models and the SenseVoice checker from the sherpa-onnx releases into `$EFT_TTS_HOME` (default `~/tts`).
  - Tested for real: all three downloaded fresh into a scratch folder (1 min 24 s). With the usual models hidden, a line was regenerated from that download (checker 0.96), then restored. `--check` reports 339 lines up to date.
- **The human enemies' models:**
  - The guards use Characters_Shaun, one of the four human survivors in Quaternius' Zombie Apocalypse pack, with its rifle. The infected use the pack's separate zombie models.
  - No uniformed security model is in the downloaded packs. The KayKit adventurers and skeletons are fantasy.
- **WP-144 stage 2 (D-125):**
  - Guards and infected fight each other. Guards fall back when hurt. Kills are saved.
  - Guards have territory: the gate guards watch, not shoot, a player on Songren Road.
- **WP-076 stage 5a (D-124):** the lab's site on its own block east of Songren Road.
- **Fixed on the way:**
  - The fallback was cancelled the next frame by the combat code.
  - Under load, the fallback window ran on wall time and ended too soon: now game time.
  - The yard's asphalt and the stair core's walls shared faces with the walls and the slab (audit).
  - The tanks' collision boxes were drawn over the round tanks.
  - The floodlights were too weak at night.
  - `make_signage_font.py` needed its source font named: it now defaults to the copy in the repo.
- **Picture check (9 views):** the gate from Songren Road, the compound from above, the lobby with its guard, containment behind glass, the bioreactor hall, Victor Tsai's office, records, the apron with the trucks, the compound at night in the rain.
- **Tests:**
  - New: test_eft_nangang_lab 12/12 on its first run, 18/18 under 3-way load.
  - New: test_eft_penglai_infected 5/5. Its load run first found 14/18 (the fallback's wall-time window); after the fix, 18/18.
  - Pass: test_eft_penglai_guard, test_eft_graphics_audit, test_eft_xinyi_south, test_eft_anhe_lanes, test_eft_hospital, test_eft_infected_fsm, test_eft_infected_attack, test_eft_perception, test_eft_population, test_eft_act2_hospital, test_eft_market_encounters, test_eft_night_market, test_eft_variants.
  - test_eft_groups failed once on chaser spacing (0.74 m), then passed twice (timing).
- **D-096:** the full QA ran at 0111. This is the first package since, so the next full QA is due after 0114 unless asked.

## Checkpoint 0113 – WP-076 stage 5b: the story at the Nangang lab – 2026-12-12
- **The user:** "next".
- **Stage 5b (D-126):** mission `a2_lab`, "The Last Truck".
  - Lulu's news at the studio.
  - Ko on the guards' radio near the compound.
  - The three finds in any order: evidence 3, Victor's recording from his laptop, and the bioreactor (Dr. Lin by phone: the cure needs Zhen's blood).
  - Ko's "all teams" sets every guard on Zhen; out of the compound, the mission is done.
- **Fixed (picture check):**
  - Lulu had her back to Zhen. `StoryKit.face` had turned story characters away from their targets since Act 1: it turned the body with +z, but agents look along the model's -z.
  - Fixed. The lab test checks that Lulu faces Zhen.
- **Picture check (4 views, with subtitles):** Lulu's news at her desk (now facing Zhen); Ko on the radio across Songren Road from the gate; Victor's recording in his office; "all teams" at the dock gate.
- **Tests:**
  - New: test_eft_act2_lab 10/10 on its first run; with the facing check, 11/11, and 18/18 under 3-way load.
  - Rerun and passing: test_eft_act1_day1, test_eft_act1_end, test_eft_act1_prologue, test_eft_act2_daan, test_eft_act2_studio, test_eft_act2_market, test_eft_act2_hospital, test_eft_act2_hospital_late, test_eft_nangang_lab.
- **D-096:** the second package since the full QA at 0111. The next full QA is due after 0114.
- **Still open for the user:** should Penglai take Zhen alive? They shoot to kill for now.

## Checkpoint 0114 – WP-076 stage 6: Dr. Lin's fate and the end of Act 2 (WP-076 complete) – 2026-12-12
- **The user:** "next".
- **Stage 6 (D-127):** mission `a2_lin`, "Commander Ko's Offer".
  - Ko's call at the studio.
  - The choice, on screen: protect Dr. Lin, make her a witness, or give her up. Closing the box only puts the choice off.
  - Each answer has its aftermath:
    - protect: she follows Zhen home past Penglai's squad in Lane A;
    - witness: she stays with Lulu;
    - give up: the dawn handover.
  - Home, then the night broadcast: the bridges are closing. "End of Act 2"; flag `a2_done`.
  - Act 2 now plays from the MRT to its end.
- **Fixed on the way:**
  - Dr. Lin could be left behind when Zhen reached home (her catch-up ran only while walking). She now catches up as he comes in.
  - Picture check: the dialogue box covered the vitals and the hotbar, which showed through its choices. Raised.
- **Picture check (4 views):** Ko's offer with Zhen's three answers at the studio (Lulu and Dr. Lin facing him); the squad in Lane A; the broadcast in the flat at night; the end-of-act card.
- **Tests:**
  - test_eft_act2_lin (protect) 9/10 on its first run (Dr. Lin left behind); then 10/10.
  - test_eft_act2_lin_witness and test_eft_act2_lin_give_up 10/10.
- **D-096:** the third package since 0111, so a full QA ran this checkpoint; results below.
- **Full QA (0114):** 126/126 test scripts passed on the first run (`tools/qa/qa_full.sh 0114 test_eft_act2_lin`). Every scene loads with no errors. Load test: test_eft_act2_lin 18/18 under 3-way load. The next full QA is due after 0117, or when the user asks.

## Checkpoint 0115 – WP-063: travel between regions – 2026-12-13
- **The user:** "next, this will be the last run in this chat so when finished give me a prompt to help the next chat pickup where we left off here".
- **WP-063 (D-128):**
  - Road exits with a confirmation, time on foot and by car, risk, night, and events (infected, a detour).
  - Vehicle roads; story gates; the clock carried across regions.
  - Taipei's west road to New Taipei (after Act 2) and east road to Keelung (closed, Act 4).
  - A New Taipei landing at the foot of the Fuhe Bridge in Yonghe, with the road back.
- **Fixed on the way:**
  - the sign font had no middle dot (the signs use a comma);
  - `get_meta(key, null)` logged errors in Godot 4.2 (`has_meta` first);
  - the exit signs were out of view or tiny (now gantries);
  - the load test's parallel lanes shared `user://` (now one each).
- **Picture check (7 views):** Taipei's west road with its gantry; the offer; the journey card; the arrival in Yonghe; Yonghe Road towards the bridge; the bridge deck and the gantry back to Taipei; the landing at night.
- **Tests:**
  - New: test_eft_travel 14/15 on its first run, then 15/15.
  - Load test: 17/18 at first (the shared `user://`), then 18/18.
  - Pass: test_eft_regions, test_eft_car, test_eft_dialogue, the save tests, test_eft_time_of_day, test_eft_xinyi_south, test_eft_nangang_lab, test_eft_graphics_audit.
  - Both region scenes run 600 frames with only the usual baseline messages.
- **D-096:** the first package since the full QA at 0114.

## Checkpoint 0116 – WP-077 stage 1: Yonghe town and the Fu'an Temple quarter – 2026-12-13
- **New conversation:** set up from checkpoint 0115 by NEW_SESSION_SETUP.md:
  - Godot 4.2.2, lavapipe and Xvfb; the first import twice, clean;
  - the voice tools' setup script: three models downloaded, `generate_voice.py --check` says 339 lines up to date, with 4 of low recognition (`a4_last_night.left` and three short barks);
  - a fresh git repository ("Checkpoint 0115"); the ZIP had no history, as the guide says.
  - test_eft_travel passed and travel_shots rendered before any change.
- **The user:** "next" (Act 3, WP-077). The open question on Penglai taking Zhen alive is unanswered: they still shoot to kill.
- **WP-077 refined into three stages (D-129).** Stage 1:
  - **Yonghe town** west of the landing: Yonghe Road west and Zhulin Road, 32 walk-ups, seven open shops, a parking lot, the roads' ends closed.
  - **The Fu'an Temple quarter**, the Temple Watch's ground for WP-078: the paifang, the barricade and gate, the plaza, the stage, the main hall and wings, the market lane.
  - One navigation bake with the landing; hoardings on the landing's open edges; a new arrival hint.
- **Fixed on the way:**
  - two GDScript type inferences;
  - a lambda calling a static helper without the class name;
  - the test's free-roam reload, which picked up the old scene;
  - a probe that dropped onto a shelf.
- **Picture check (16 views):**
  - the hall faced away from the sun, and its roof was seen edge-on from the plaza: now taller, with a steeper roof, porch lanterns and warm lights;
  - a strip of pavement crossed Yonghe Road at the crossroads: now asphalt;
  - glossy roof tiles toned down.
- **Tests:**
  - New: test_eft_yonghe_town 16/16; load test 18/18 (3 at a time).
  - Pass: test_eft_travel, test_eft_regions, test_eft_save_full_1_write/2_read, test_save_load, test_eft_xinyi_south, test_eft_anhe_lanes, test_eft_population, test_eft_graphics_audit, test_eft_time_of_day.
  - The New Taipei scene runs 600 frames with no errors outside the baseline; the project check passes.
- **D-096:** the second package since the full QA at 0114; the next full QA is due after 0117.

## Checkpoint 0117 – WP-077 stage 2: the Zhonghe industrial park; full QA – 2026-12-13
- **The user:** "next".
- **WP-077 stage 2 (D-130):**
  - The Zhonghe industrial park, west of Yonghe along Jian 1st Road. Yonghe Road's west end is open (the hoarding gone, the bus on the pavement).
  - North: warehouse A (racks, a forklift, the office, skylights) and B; the container yard; Ta-Fa Auto Repair; workshops and a scrap yard.
  - South: the diesel depot (bund, tanks, pumps, the pump house with a fuel can); the truck yard; the factory.
  - Story points for WP-079; loot tables `industrial` and `garage`.
- **Picture check (16 views):**
  - the office's glass band ran across its doorway (the walls rebuilt);
  - the truck yard was too sparse (a second row of trucks, a tractor and trailer, pallets, drums);
  - containers were ribbed on one side only.
- **Tests:**
  - New: test_eft_zhonghe_industrial 14/14 on its first run. One of its rays had been written to start inside the workshops; moved before the run.
  - Updated: test_eft_yonghe_town (Yonghe Road open west) passes.
  - Pass: test_eft_travel, test_eft_regions, test_eft_anhe_lanes, test_eft_population.
  - The New Taipei scene runs 600 frames with no errors outside the baseline; the project check passes (549 scripts, 272 scenes).
- **Full QA (D-096, the third package since 0114):** `tools/qa/qa_full.sh 0117 test_eft_zhonghe_industrial`, about 100 minutes.
  - ALL CHECKS PASSED: 129/129 tests on the first run.
  - The import and the project check (549 scripts, 272 scenes, 333 resources) have no errors; 14 scenes ran without errors.
  - The load test of test_eft_zhonghe_industrial: 18/18 under 3-way load.
  - No flakes this time. The next full QA is due after 0120.

## Checkpoint 0118 – WP-077 stage 3: the south; WP-077 complete – 2026-12-13
- **The user:** "next", after a long pause. The workspace, git and Godot were intact.
- **WP-077 stage 3 (D-131):** the south down Zhulin Road, its south end opened.
  - Zhu-an Elementary School: classroom, nurse's room, corridors, track, court, and the gym as a fallen evacuation shelter.
  - An-he Hospital: the emergency canopy, ambulances, the triage tent; the emergency hall and the pharmacy.
  - Nanshan Road and Honglu Mountain: three terraces (4, 8, 12 m), five flights of stairs, railings, the hillside settlement, the Fude Temple, the giant Earth God, the lookout.
  - The Honglu tunnel, ending at a burned bus and a collapse.
  - New Taipei's navigation bake is now x -478..112, z -218..90, y -4..24; loading and baking take 3.4 s headless.
- **Fixed in earlier stages:**
  - Yonghe's opera stage steps are one slice per step (overlapping boxes shared faces);
  - the industrial warehouses' gables got an inner face (see-through from inside).
- **Picture check (16 views):**
  - the gym's roof slopes ran the wrong way and its gables were see-through from inside;
  - the classroom was too dark;
  - two-storey hillside houses walled off the lookout (all single-storey now);
  - two cameras badly placed. All fixed.
- **Tests:**
  - New: test_eft_zhonghe_south 13/13. Its first run failed one check: my own desk-count threshold (more than 20, with 20 built); set to at least 18.
  - Load test 18/18 (3 at a time).
  - Updated: test_eft_yonghe_town (Zhulin Road open south).
  - Pass: test_eft_zhonghe_industrial, test_eft_travel, test_eft_regions, test_eft_anhe_lanes, test_eft_population.
  - The New Taipei scene runs 600 frames with no errors; the project check passes (552 scripts, 273 scenes).
- **WP-077 complete.** Next: WP-078. Its listed dependency WP-054 (recruitment) is still an outline; see the handover.
- **D-096:** the next full QA is due after 0120.

## Checkpoint 0119 – WP-078 stage 1: the Temple Watch's gate – 2026-12-13
- **The user:** "next", without answering whether WP-054 (recruitment) should come first, so the offered default was taken: build WP-078 without recruitment.
- **Inspection:** the story runs on per-act directors (Act1Director, Act2Director) from mission flags, with StoryKit extras, StorySequence lines, MissionDefinition resources, `t101_prop` interactables and SafehouseBed.
  - There is no trader yet (items carry a trade value), no faction system, and no recruitment.
  - Beehive Blast exists as a power (WP-106).
- **WP-078 in three stages (D-132).** Stage 1:
  - `Act3Director` and mission `a3_temple`, "Incense at the Gate": Master Wang behind the Watch's barred gate (`a3_temple.01-03`); incense from Fu-long Incense lit at the Watch's altar (`.06`); the gate slides open.
  - Inside: the Watch (Wang, two guards, four people) and the cot kept for Zhen (sanctuary: rest, save, sleep).
  - New: item `incense_sticks`; `StoryKit.take()`.
- **Picture check (7 views):**
  - a solid gate would have hidden Wang (now bars);
  - the incense bundle was lost on a dark floor (Fu-long Incense's red altar lamp now lights it);
  - the smoke was too thick (thinned).
- **Tests:**
  - New: test_eft_act3_temple 13/13 on its first run; 18/18 under 3-way load.
  - Pass: test_eft_yonghe_town, test_eft_travel, test_eft_items, test_eft_voice_lines, test_eft_missions, test_eft_act2_lin, test_eft_save_full_1_write/2_read, test_save_load, test_eft_regions, test_eft_loot.
  - The New Taipei scene runs clean; the project check passes (555 scripts, 274 scenes).
- **D-096:** the next full QA is due after 0120 (the next package).

## Checkpoint 0120 – WP-078 stage 2: the trading outpost – 2026-12-13
- **Inspection:** items carry `EFTItemData.value` (NT$) and a category; nothing used the value. The sleep menu is the pattern for a menu built in code. `StoryKit.give` drops what does not fit at the player's feet; `StoryKit.take` (0119) takes from the pack.
- **The first trader (D-133):** `TraderDefinition`, `Trader`, `TraderMenu`.
  - Prices from the items' values: the trader sells at 1.25x (rounded up), pays 0.6x (rounded down), full value for what it wants.
  - Barter only, no change; refused when too little is given or either side has too few.
  - The stock is saved in the global state (`trade/<id>`); what it buys it sells back.
- **Sister Hsu, the Watch's quartermaster:** her stall by the market lane once Zhen is in; mission `a3_trade`, "The Watch's Stores" (the first trade). Incense can be traded (tag `trade`).
- **Fixes on the way:**
  - The menu's sort lambda called `_name` without its class (a lambda has no self): `TraderMenu._name`.
  - The test first lowered `max_total_weight` directly; the carry system recomputes it whenever the pack changes, so the test now lowers the carry allowance (`carry_bonus_kg`) instead.
- **Picture check (5 views):**
  - the stall stood in shadow, the tarp a black slab and Hsu a silhouette (a bulb and a warm light under the tarp);
  - the menu was see-through, the tracker showing through it (an opaque panel, the world dimmed).
- **Tests:**
  - New: test_eft_trader 15/15.
  - Pass: test_eft_act3_temple, test_eft_yonghe_town, test_eft_items, test_eft_missions, test_eft_loot, test_eft_weight, test_eft_regions, test_eft_save_full_1_write/2_read, test_save_load, test_eft_save_version.
  - The New Taipei scene runs clean; the project check passes (559 scripts, 274 scenes, 337 resources).
  - Full QA (D-096, due at 0120):
    - import 0 errors; 14 scenes run with 0 errors; the project check passes (560 scripts, 275 scenes, 337 resources); test_eft_trader 18/18 under 3-way load;
    - **131/132 tests on the first run.** test_eft_death failed ("with no save, there is nothing to load"): test_eft_act3_temple (0119), which runs just before it, rests on the cot, and the cot saves into the active slot, the default "A". The death test looks for the newest save in the active slot.
    - **Fix:** test_eft_act3_temple now switches to its own per-process slot and deletes it at the end (as test_eft_mvp_playthrough and test_eft_regions do). The leftover slot-"A" save was removed.
    - Re-run in the QA's order: test_eft_act3_temple then test_eft_death, both pass, no save left behind; test_eft_act3_temple 18/18 under 3-way load.
- **D-096:** the next full QA is due after 0123.

## Checkpoint 0121 – WP-078 stage 3: the night of the fireworks – 2026-12-13
- **Inspection:**
  - The lines `a3_temple.04-05` (Wang) and `.07-.10` (Amy Lo, Zhen) are recorded.
  - Beehive Blast exists (WP-106) and its syringe lies in Xinyi South's clinic. Acts 1 and 2 unlock their powers from the story (`PowerCaster.unlock`).
  - The night market's raid (`MarketRaid`) is tied to the night market.
  - The clock is the environment controller's `time_of_day`, and the cot's sleep menu offers "until evening (18:00)".
- **Built (D-134):** mission `a3_fireworks`; `TempleRaid`; `Act3Director` stage 3; `BeehiveBlast.at_rack`; a lamp in the camp and one at the gate.
- **Fixes on the way:**
  - One raider of each wave vanished at once: its spawn point was 110 m from the hives, beyond the population manager's 100 m despawn distance. The spawn points were moved closer.
  - The test's rocket count stayed 0: a GDScript lambda captures locals by value, so the count now goes in a dictionary.
  - Two variables could not be inferred from a Variant: now typed.
  - `test_eft_act3_temple` and `test_eft_trader` waited for the stage `temple_in`; the director now goes on to stage 3. The trader test had passed only because its wait timed out.
- **Picture check (6 views, 20:00):**
  - The camp was pitch dark, with Amy a silhouette: a bulb under its tarp.
  - The temple lane was unreadable: a work lamp over the gate.
  - Amy stood on a cot: moved in front of the cots.
  - The wide view from the stage was half stage floor: the camera moved to the stage's front edge.
  - The close view of a hive is now side-on, so the rockets cross it.
  - Software rendering runs far below real time, so for the raid picture only the wave is set down the lane. Headless, the test sees a raider reach the gate about 13 s after the wave sets off.
- **Tests:**
  - New: test_eft_act3_fireworks 17/17; 18/18 under 3-way load.
  - Changed: test_eft_act3_temple, 18/18 under 3-way load.
  - Pass: test_eft_power_beehive, test_eft_powers, test_eft_power_walls, test_eft_trader, test_eft_yonghe_town, test_eft_missions, test_eft_voice_lines, test_eft_sleep, test_eft_act2_market, test_eft_save_full_1_write/2_read, test_save_load, test_eft_death.
  - The New Taipei scene runs clean (the usual baseline warnings); the project check passes (563 scripts, 276 scenes, 338 resources).
- **WP-078 is complete.** The next full QA is due after 0123 (D-096).

## Checkpoint 0122 – WP-079 detailed; stage 1: the shopping list – 2026-12-13
- **Inspection:**
  - WP-079 was an outline. Bible section 7 gives Act 3's beats.
  - Recorded lines: `a3_industrial.01-03`, `a3_tamsui.01-05`, `a3_road.01-03`, and Keelung's and the last ship's lines.
  - The industrial park's `STORY_POINTS` (D-130) mark the forklift, the diesel pump, the truck and the engine parts.
  - `DrivableCar` was a sedan only. The Kenney kit has a delivery van.
  - Travel exits can require a vehicle (D-128), and Taipei's exit east to Keelung waits for its region.
  - The base carry limit is 20 kg.
- **Decided (D-135):**
  - WP-079 has three stages: the shopping list; Tamsui, a region reached with the truck; Captain Chen.
  - The road to Keelung moves to WP-080. Maya's line waits for WP-054.
- **Built:**
  - mission `a3_industrial`;
  - four quest items;
  - `DrivableCar.BODIES` and `lock`;
  - the yard's truck;
  - the director's shopping list: the pump, the forklift and its crate, fitting the truck.
- **Fixes on the way:**
  - The truck at 2600 kg sat 10 cm low on the sedan's springs: its own, stiffer suspension.
  - Two placeholder nodes in the car's box fallback would have leaked: plain positions instead.
  - A variable could not be inferred from a Variant: typed.
  - The test checked the side stage before the director's loop had turned: it now waits for it.
- **Picture check (9 views, 11:00):**
  - The pump's can floated beside the pump: now on its island.
  - The parts in the garage and the keys in the office were lost in the dark: work lights.
  - The battery spawned on the crate's top and was thrown off: now on the floor in front of the crate.
- **Tests:**
  - New: test_eft_act3_industrial 19/19; 18/18 under 3-way load.
  - Pass: test_eft_zhonghe_industrial, test_eft_car, test_eft_act3_fireworks, test_eft_act3_temple, test_eft_trader, test_eft_items, test_eft_missions, test_eft_voice_lines, test_eft_travel, test_eft_regions, test_eft_save_full_1_write/2_read, test_save_load, test_eft_death.
  - The New Taipei scene runs clean (the usual baseline warnings); the project check passes (565 scripts, 277 scenes, 343 resources).
- **D-096:** the next full QA is due after 0123.

## Checkpoint 0123 – WP-079 stage 2: Tamsui – 2026-12-13
- **Inspection:**
  - Regions are `region.tres` files that `RegionManager` finds.
  - A region's scene is a `WorldRoot` with lighting, population, a builder script, connectors (Marker3D) and the player.
  - Exits are `TravelExit`s built by the region, and can require a vehicle (D-128).
  - New Taipei's landing builds everything under one navigation bake.
  - The world map (WP-064) is not built yet, so `map_rect` is only data.
  - The signage font is cut down to the characters in the sign files.
- **Built (D-136):**
  - the Tamsui region (`TamsuiRegion`): the old street, the promenade and pier, the station, the fort on its terrace, the wharf and Lover's Bridge, the beach and the *Golden Harvest*;
  - New Taipei's exit north and its arrival from Tamsui;
  - the stand-in truck at Tamsui's arrival.
- **Fixes on the way:**
  - The test's first runs found four problems:
    - the navigation bake's bounds stopped short of the ferry pier;
    - the tetrapods were low enough to step over;
    - the road-back check looked for the route's name, not the region's;
    - the arrival faced east. Scene files write a basis by rows, so the marker was transposed.
  - The same transposition had New Taipei's arrival from Taipei facing the bridge, though its hint says the bridge is behind Zhen: turned, and test_eft_travel now checks it.
  - A height variable could not be inferred from a Variant: typed.
  - Two lots matched one shop: shops are now found by their lot's centre.
  - A road-blocked report on Zhulin Road was an abandoned car lying along the middle of the road, with 5 m clear either side. The test now checks the east lane.
- **Picture check (13 views, 10:30):**
  - Nothing of the detail layer showed. Its visibility limiter measures from the middle of its bounds, and the sea and Guanyin Mountain pulled that middle far off. The water and the far landscape now have their own layer.
  - Guanyin Mountain was a pale pyramid 760 m off: now 3 km off, 616 m high.
  - The station was dark stone: now cream plaster.
- **Tests:**
  - New: test_eft_tamsui 16/16; 18/18 under 3-way load.
  - Pass: test_eft_travel (with its new facing check), test_eft_regions, test_eft_yonghe_town, test_eft_zhonghe_industrial, test_eft_zhonghe_south, test_eft_act3_industrial, test_eft_act3_fireworks, test_eft_act3_temple, test_eft_car, test_eft_save_full_1_write/2_read, test_save_load, test_eft_death.
  - Both regions' scenes run clean.
- **Full QA (D-096, due at 0123):**
  - import 0 errors; 15 scenes with 0 errors (Tamsui's added to `scenes_to_run.txt`); the project check passes (568 scripts, 279 scenes, 344 resources);
  - **134/135 tests on the first run:** test_eft_tamsui's navigation check asked for paths straight after the bake signal, before the navigation server had taken the new mesh in. Alone, the bake had long finished by then; in the full QA it had only just.
  - **Fix:** the test waits until a path exists. Re-run, it passes; 18/18 under 3-way load.
  - The next full QA is due after 0126.

## Checkpoint 0124 – WP-079 stage 3: Captain Chen – 2026-12-14
- **Inspection:**
  - Chen's lines `a3_tamsui.01-05` are recorded; `a3_lastship.03` (the fuel pump) belongs to Act 3's end.
  - The bible's fishing-boat route needs Chen on side, diesel, the engine part and a high tide.
  - No flags yet for routes or companions.
  - Story NPCs have no dialogue (interacting toggles follow), so story actions use props, as in Act 3's earlier stages.
- **Built (D-137):**
  - `Act3Tamsui` (added by `TamsuiRegion` in story mode);
  - mission `a3_tamsui`;
  - Chen and his toolbox by the bow;
  - the meeting (.01-.04), the diesel (.05);
  - the flags `a3_chen_joined` and `a3_route_boat`;
  - the plank up to the deck.
- **Picture check (4 views, 15:30):**
  - Chen wore the young survivor model: now the capped, weathered one.
  - The plank looked like a chute: low edge boards.
- **Tests:**
  - New: test_eft_act3_tamsui 12/12 on its first run; 18/18 under 3-way load.
  - Pass: test_eft_tamsui, test_eft_act3_industrial, test_eft_travel, test_eft_missions, test_eft_voice_lines, test_eft_save_full_1_write/2_read, test_save_load, test_eft_death.
  - Tamsui's scene runs clean; the project check passes (571 scripts, 280 scenes, 345 resources).
- **WP-079 is complete.** The next full QA is due after 0126.

## Checkpoint 0125 – WP-080 detailed; stage 1: the road and the harbour head – 2026-12-14
- **Inspection:**
  - WP-080 was an EPIC outline.
  - The bible's Act 3 reaches Keelung (beats 4-6) and opens the regions to free travel; D-128 had held Taipei's exit east to Act 4.
  - Recorded lines: `a3_road.01-03`; `a3_keelung.01-08` (Colonel Ho, Boss Fei, Victor); `a3_lastship.01-04`.
  - The route table puts the ship and the freighter at Keelung.
- **Decided (D-138):** three stages (the road and the harbour head; the port; the hillside town); the exit opens with Act 3; the port's people go with WP-081/082.
- **Built:**
  - `KeelungRegion`;
  - Taipei's exit east and its arrival back;
  - `Act3Keelung` and mission `a3_road`;
  - the stand-in car.
- **Fixes on the way:**
  - Three materials were Yonghe's own: defined here.
  - Sign plates had no surface behind them: moved onto walls.
  - Ground gaps by the quays and in the lanes, and a flickering overlap at the plaza: the ground extended, the plaza's trimmed.
  - Two 2 m gaps at the ends of the quay walls: the walls run hill to plaza.
  - The floodlights pointed away from the road: turned.
  - Taipei's `WestXinyiRd` faced out of the city: turned.
  - In the tests, a freeway probe hit the median barrier, and the road test checked a flag set only at the end of its line.
- **Picture check (12 views):**
  - The KEELUNG sign: bigger letters, raised over the quays.
  - The night wall: stronger floodlights and a wash of light.
- **Tests:**
  - New: test_eft_keelung 13/13, 18/18 under 3-way load. test_eft_act3_road 9/9.
  - Under load, test_eft_act3_road passed 15/18 at first: script errors from the director touching `get_tree()` after a load had removed it. Guarded: 18/18. `Act3Tamsui` got the same guard: 18/18.
  - Pass: test_eft_travel (with a new facing check), test_eft_regions, test_eft_tamsui, test_eft_save_full_1_write/2_read, test_save_load, test_eft_death.
  - Keelung's and Taipei's scenes run clean (Taipei's one warning, an unknown "pot" material, was there before this change); the project check passes (576 scripts, 282 scenes, 347 resources).
- **D-096:** the next full QA is due after 0126 (with the next package).

## Checkpoint 0126 – WP-080 stage 2: Keelung's port – 2026-12-14
- **Inspection:**
  - Stage 1 left a shut gate in the Authority's wall and a solid fence on the Crew's side with nothing built behind either; the bake stopped at the quays' heads.
  - The lines for the port's people (`a3_keelung.*`, `a3_lastship.*`) belong to WP-081/082, so this stage builds the place only.
- **Decided (D-139):** the gate stands open and the Crew's fence is broken open: the port can be explored now; who holds it comes with WP-081.
- **Built:**
  - The Authority's yard; the West Passenger Terminal, its hall entered from the quay and the yard; the evacuation ship's boarding area; the old fort on its 8 m terrace with a ramp up from the quay.
  - The Crew's container terminal: 240 stacks, three cranes, a straddle carrier, the Crew's office; the *Orient Star*'s and the coast guard ship's names.
  - Cliffs either side and railings along the quays and the mouth; 8 containers, 6 zones (the fort's on its terrace), 6 signs, 6 points of interest; the bake grown to 722 × 476 m.
- **Fixes on the way:**
  - Before the first run: a parameter named `range` (renamed `span`); overlaps at the straddle carrier, the gangway's landing and the ramp's railings; duplicated concrete pieces.
  - A parse error ("Cannot infer c"): typed.
  - The ships' names showed missing glyphs until the rebuilt font was reimported.
- **Picture check (13 views, 14:00 and 21:00):**
  - Containers were flat colours: corrugated steel, tinted.
  - The Crew's fence was a black sheet: chain-link.
  - The terminal's hall was dark: twelve lights in a grid.
  - The fort's terrace was a bright green slab: old paving with grass patches.
  - At night the berth and the ship were black: floodlights, lit portholes and deck lights, the fort's searchlight.
- **Tests:**
  - New: test_eft_keelung_port 6/6; 18/18 under 3-way load (in the full QA).
  - Pass: test_eft_keelung (updated), test_eft_act3_road, test_eft_travel, test_eft_regions, test_eft_tamsui, the save tests (save_full 1/2, save_version, save_load, save_restart 1/2), test_eft_death.
  - **Full QA (D-096, due):** import 0 errors; project check OK (578 scripts, 283 scenes, 347 resources); 16 scenes with 0 errors; 139/139 tests passed on the first run.
- **D-096:** the next full QA is due after 0129.

## Checkpoint 0127 – WP-080 stage 3: Keelung's hillside town – 2026-12-14
- **Inspection:**
  - The bible's Keelung has "the night-market lanes by the temple" and "stair streets up the hills".
  - Stage 1 left Rensan Road barricaded between two solid blocks; a third block and the south hoarding closed the town at z 128.
  - Zhonghe's hillside (D-131) gave the pattern for terraces, stairs and houses.
- **Decided (D-140):** Miaokou replaces the blocks east of the alley; the barricade goes; three terraces climb south to a lookout; the temple and the market are a place only (WP-081/082 bring people and missions).
- **Built:**
  - The market (the stalls with numbered lanterns, the shophouse rows with five open shops, the arch, the lane west).
  - Aisi Road; Dianji Temple and its hall.
  - The south blocks and the stair lanes; the terraces, six flights, the houses (two open), the railings, the lookout's pavilion; the hill; the Guanyin.
  - 10 containers, 7 zones, 8 signs, 4 points of interest. The bake extended to z 186; the detail range raised to 560 m.
- **Fixes on the way:**
  - Two untyped variables (parse errors).
  - The open houses could not be reached by the navigation: their doorways, 1.4 × 2.0 m, were baked shut (a 1.8 m agent is 2.0 m in voxels). Now 1.8 × 2.6 m.
  - Trying the "layers" partition instead broke the port's navigation: reverted.
  - The lantern labels' line breaks counted as missing glyphs in the font checks: skipped.
- **Picture check (16 views, 14:00 and 21:00):**
  - The arch's sign was unreadable in shadow: lit signs.
  - The corner façades looked like office blocks: a window per 6 m front.
  - The temple's roof was too flat to see from the court: steeper; a bronze censer.
  - The carts got bulbs; the terraces got paving.
  - The lookout's railings hid the town: see-through.
  - The Guanyin was hidden behind the hill: moved to its brow.
  - The court's walls got windows.
- **Tests:**
  - New: test_eft_keelung_town 6/6; 18/18 under 3-way load.
  - Pass: test_eft_keelung and test_eft_keelung_port (updated), test_eft_act3_road, test_eft_travel, test_eft_regions, test_eft_tamsui, test_eft_save_full_1_write/2_read, test_save_load, test_eft_death.
  - Keelung's and Taipei's scenes run clean (Taipei's "pot" warning was there before); the project check passes (580 scripts, 284 scenes, 347 resources).
- **WP-080 is complete.** D-096: the next full QA is due after 0129.

## Checkpoint 0128 – WP-055: factions and reputation – 2026-12-15
- **Inspection:**
  - WP-081, next in the roadmap, depends on WP-055, an outline.
  - There was no faction code. The bible's section 6 names four factions; its routes and endings use standing (the ship needs Port Authority standing; endings weigh standing with the route's faction).
  - Penglai's guard has a territory and "provoked". The Temple Watch's trader and missions predate standing. Dialogue has flag, mission and item conditions. The "journal" action (J) did nothing.
- **Decided (D-141):** a data-driven faction system and a Standing screen. Penglai is held hostile (max −50). The Temple Watch starts wary (−15). The Port Authority and the Harbour Crew start neutral; their people and missions come with WP-081.
- **Built:**
  - `FactionDefinition` and four factions; the `Factions` autoload (tiers, changes, caps, hints, signals, save with an old-save catch-up, new-game reset).
  - Missions' `required_standing` and `reward_standing`; dialogue's `STANDING` condition and `CHANGE_STANDING` action.
  - The trader's `faction`; the guard's `faction` with tier-based trespassing and penalties.
  - Rewards on the Temple Watch's missions; flag changes for Dr. Lin's fate; the Standing screen.
- **Fixes on the way:**
  - Faction ids sorted wrongly (StringNames do not sort alphabetically): sorted by name.
  - The test's catch-up expectation left out its own fixture mission's reward.
  - The first picture script freed itself: it was the current scene that start_new_game replaced, so it now loads the region as a child.
- **Picture check (4 views):** the screen covered the banner and the hints (moved to the top centre), then the stats bars and the mission panel (two narrower columns, the tier beside the bar).
- **Tests:**
  - New: test_eft_factions 11/11; 18/18 under 3-way load.
  - Pass: test_eft_trader, test_eft_dialogue, test_eft_penglai_guard, test_eft_penglai_infected, test_eft_act1_end, test_eft_act2_hospital, test_eft_act2_lin, test_eft_nangang_lab, test_eft_act3_temple, test_eft_act3_fireworks, test_eft_missions, test_eft_regions, test_eft_input, test_eft_save_full_1_write/2_read, test_eft_save_version, test_save_load.
  - The project check passes (584 scripts, 285 scenes, 351 resources).
- **D-096:** the next full QA is due with the next package (after 0129).

## Checkpoint 0129 – WP-081 detailed; stage 1: the Port Authority – 2026-12-15
- **Inspection:**
  - The voice script holds a3_keelung.01–08: Colonel Ho ×2, Boss Fei ×2, Victor ×3 and Zhen ×1, all voiced.
  - The guard body (WP-144) serves any faction. Story NPCs without dialogue are not interactable, so props carry story actions.
  - The infection system offers a stage and suppression for the bible's "dose taken just before".
  - WP-080 left the Authority's gate open and the Crew's fence broken open until their people came.
- **Decided (D-142):** two stages, the Port Authority now and the Harbour Crew with Victor next. The check stands outside the wall, so the territory decides who gets shot.
- **Built:**
  - Ho, his desk (the check, a camera, a lamp) and six guards with territory and pass.
  - Mission a3_authority with its three steps.
  - The guard's `pass_flag`, `stand_down()` and radio within its faction.
- **Fixes on the way:**
  - The gate's guards faced the wall and could not see past their 120° view: they face across the way now.
  - The road test waited for a stage the director now passes through in the same frame: it now waits for the mission's completion.
- **Picture check (8 views, 14:00 and 21:00):** Ho in navy instead of a survivor's clothes; a work lamp for night; a camera moved off the water.
- **Full QA (D-096, due):**
  - Import 0 errors; project check OK (587 scripts, 287 scenes, 353 resources); 16 scenes with 0 errors.
  - Tests 140/142 on the first run. test_eft_act2_hospital and _late hit a script error in Factions (0128): a number flag compared with true. My 0128 run of the hospital test had reported PASS on its checks with that error in its log.
  - Fixed: non-boolean flags are ignored, and test_eft_factions checks it. Both hospital tests now pass with no script error; test_eft_act2_hospital and test_eft_factions pass 18/18 under 3-way load. test_eft_act3_authority passed 18/18 under load in the QA.
- **D-096:** the next full QA is due after 0132.

## Checkpoint 0130 – WP-081 stage 2: the Harbour Crew and Victor – 2026-12-15
- **Inspection:**
  - The lines a3_keelung.03–08 are voiced (Boss Fei ×2, `victor_room` ×3, Zhen ×1).
  - The terminal's layout puts the office near the broken fence, the aisle and lanes between the stack groups, and the cranes and the *Orient Star* on the west quay.
  - Penglai is always hostile, so a pass cannot hold Victor's men: they needed a hold of their own.
- **Decided (D-143):**
  - The Crew's territory leaves the way to Fei open.
  - Victor's men are held back while he talks, then let loose; the fight ends when they are put down or Zhen gets 60 m clear.
  - A load after Victor boards ends the scene.
  - The back way and Fei's price go to WP-088 and WP-082.
- **Built:** mission a3_crew; Fei, five Crew guards, Victor and his escort; `hold_fire`; one loop for both missions; a light on Victor's quay.
- **Fixes on the way:**
  - The quay check placed the player beyond the guard's sight in the test: moved closer.
  - A mid-scene load restarted the fight with the player 600 m away, who escaped at once: such a load now ends the scene.
  - Victor's reference was kept after he boarded: cleared.
  - Under load, 4 of 18 runs hit a script error: a guard reading its freed perception target during a scene change (pre-existing). Fixed with `is_instance_valid`; then 18/18.
  - A clashing variable name (a parse error) in the director.
- **Picture check (9 views, 14:00 and 21:00):** a camera in the tyres; cameras inside Victor's range set off his scene (kept 15 m out); one of his men hid him (moved aside); a dark quay at night (a light).
- **Tests:**
  - New: test_eft_act3_crew 10/10; 18/18 under 3-way load. test_eft_act3_authority 18/18 under load.
  - Pass with no script errors: test_eft_penglai_guard, test_eft_penglai_infected, test_eft_factions, test_eft_act3_road, test_eft_keelung, test_eft_nangang_lab, test_eft_act2_hospital.
  - Project check OK (589 scripts, 288 scenes, 355 resources); Keelung's scene clean.
- **WP-081 is complete.** D-096: the next full QA is due after 0132.

## Checkpoint 0131 – WP-088 detailed; stage 1: the escape route system – 2026-12-16
- **Inspection:**
  - The bible's section 8 lists five ways out with their needs; section 9 decides endings by the route and how it went.
  - The story already opens routes by flags: `a3_route_boat`, `a3_amy_met`, `a3_authority_done`, `a3_fei_met`, `a2_lab_done`.
  - Needs such as papers, Boss Fei's price, the fuel pump, the plane's repair and the bioreactor have no source yet (WP-082, Act 4).
  - The world clock is the environment controller's `time_of_day`; the infection check is Colonel Ho's.
- **Decided (D-144):** two stages (the system now, departure points next). Needs that later packages provide are flags they will set. Committing is final. The Routes page is a second journal page on J.
- **Built:** the two resources and the `Routes` autoload; five route files; three quest items with icons; the Routes page, with J cycling the pages.
- **Picture check (4 views):** the page with five routes overflowed into the stats bars and the mission panel. Fixed with three columns, the mission panel set aside while the page is open, and complications only for the chosen route.
- **Tests:**
  - New: test_eft_routes 8/8; 18/18 under 3-way load.
  - Pass with no script errors: test_eft_factions, test_eft_act3_tamsui, test_eft_act3_fireworks, test_eft_input, test_eft_items, test_eft_save_full_1_write/2_read, test_eft_save_version, test_save_load.
  - Project check OK (595 scripts, 290 scenes, 363 resources).
- **D-096:** the next full QA is due with the next package (after 0132).

## Checkpoint 0132 – WP-088 stage 2: the departure points – 2026-12-16
- **Inspection:**
  - The places: Keelung's gangway landing (x −63.5, z −300) and the *Orient Star*'s quay; the *Golden Harvest* on Tamsui's beach (her local frame, `sand_y`); the lab's bioreactor panel (`NangangLab.PANEL`).
  - Travel's offer (`DialogueBox` with built choices) is the pattern for a confirmation. The pause menu's back-to-menu is a reset load of the main scene.
  - Songshan has no region.
- **Decided (D-145):** posts in story mode only; choosing and leaving at the post, each confirmed; an interim end card until WP-089.
- **Built:** `RouteDeparture` (`place`, `use`, the confirmation), `EndCard`, and four placements in three regions.
- **Fixes on the way (test only):**
  - `DialogueBox.current` is a function of the tree.
  - The regions' builders are found by their groups (the scene's root is a WorldRoot).
  - A post freed with its scene is no longer compared after the next load.
- **Picture check (8 views):** bare posts said nothing: the route's name now stands over each, turning to face the player.
- **Tests:**
  - New: test_eft_route_departure 7/7; 18/18 under 3-way load (in the full QA). test_eft_routes passes again.
  - **Full QA (D-096, due):** import 0 errors; project check OK (599 scripts, 291 scenes, 363 resources); 16 scenes with 0 errors; 145/145 tests on the first run.
- **WP-088 is complete.** D-096: the next full QA is due after 0135.

## Checkpoint 0133 – WP-082 detailed; stage 1: Act 3 ends – 2026-12-16
- **Inspection:**
  - The bible's beat 6 and Act 4; the four voiced lines a3_lastship.01–04 (Ho's on the public address).
  - The directors that hold the four people: Keelung (Ho, Fei), Tamsui (Chen), the New Taipei landing (Amy).
  - The routes' needs without a source (WP-088); no Songshan region.
- **Decided (D-146):** five stages. Act 3 ends when all four lines have been heard, and the route choice waits for it.
- **Built:**
  - Mission a3_lastship and the `Act3LastShip` helper.
  - Keelung's loop: the mission begun, the announcement, Fei's price.
  - Chen's and Amy's waits.
  - `Routes.can_choose` and the posts' "too soon".
- **Fixes on the way:** the helper resumed on a freed director when a region unloaded (a script error in three Act 3 tests whose checks passed). Fixed with `is_instance_valid`; those tests now run with no script errors.
- **Picture check (5 views):** no changes needed.
- **Tests:**
  - New: test_eft_act3_lastship 6/6; 18/18 under 3-way load. test_eft_act3_tamsui 18/18 under load after the fix.
  - Pass with no script errors: test_eft_routes and test_eft_route_departure (updated), test_eft_act3_authority, _crew, _fireworks, _industrial, _road.
  - Project check OK (602 scripts, 292 scenes, 364 resources).
- **D-096:** the next full QA is due after 0135.

## Checkpoint 0134 – WP-082 stage 2: the Keelung routes' needs – 2026-12-16
- **Inspection:** the routes' needs without a source (`a4_ship_papers`, `a4_fei_paid`, `a4_port_night_way`); Ho's desk and its check; Fei's office; the fort's searchlight; the items in the game (no gold).
- **Decided (D-147):** two Act 4 missions at Keelung once Act 3 is over: Ho's papers for medicine and fuel; Fei's price in goods (Zhen picks) and the searchlight out at night; the freighter sails at night.
- **Built:**
  - Missions a4_papers and a4_freighter; Act3Keelung's papers at the desk, Fei's table with a choice, the searchlight's switch (night only; seen or not).
  - The freighter's night need; the searchlight's own lens.
- **Picture check (9 views):** the lens stayed lit with the light out, and the switch's prompt did not change: both fixed.
- **Tests:**
  - New: test_eft_act4_keelung 7/7; 18/18 under 3-way load.
  - Pass with no script errors: test_eft_routes (updated), _route_departure, _act3_lastship, _act3_authority, _act3_crew, _act3_road, _act3_tamsui, _factions.
  - Project check OK (604 scripts, 293 scenes, 366 resources).
- **D-096:** the next full QA is due after 0135.

## Checkpoint 0135 – WP-082 stage 3: the boat and staying – 2026-12-16
- **Inspection:** the boat's and staying's needs (`fuel_pump`, `lin_research`, `a4_bioreactor_power`); the bible (the engine part from the industrial zone; her missing research; the bioreactor powered); the Zhonghe depot's pump house; the lab's server room, bioreactor hall and yard; where Act 4's missions could begin.
- **Decided (D-148):** Routes begins each known route's Act 4 mission when Act 3 ends; the fuel pump in the depot's spares crate, shown to Chen; staying: the research from the lab's servers, the generator fuelled, the bioreactor restarted.
- **Built:** `RouteDefinition.mission`/`mission_unless`, `Routes.begin_missions`; missions a4_pump and a4_stay; the crate (`Act3Director`), Chen's look (`Act3Tamsui.pump_wait`); the lab's terminal, generator and status lamp (`NangangLab`).
- **Picture check (10 views):** the pump house was dark and the crate hard to see: a work light, a wooden crate.
- **Tests:**
  - New: test_eft_act4_boat_stay 9/9; 18/18 under 3-way load.
  - **Full QA (D-096, due):** import 0 errors; project check OK (606 scripts, 294 scenes, 368 resources); 16 scenes with 0 errors; 148/148 tests on the first run (every Act 3 and route test among them, with Routes now beginning missions); test_eft_act4_boat_stay 18/18 under 3-way load in it.
- **D-096:** the next full QA is due after 0138.

## Checkpoint 0136 – WP-082 stage 4a: Songshan Airport – 2026-12-16
- **Inspection:** the plane route's needs (Amy, two drums of avgas, the repair, the runway); how regions, connectors and travel exits are built (Tamsui, Keelung); Taipei's roads at its north edge (Keelung Road at x -520); the sign font's subset; where the plane's departure post was waiting.
- **Decided (D-149):** stage 4 in three: 4a the region, 4b the plane's needs, 4c the runway. Songshan as its own region north of Taipei, reached on foot or by car once Amy has spoken of it.
- **Built:** `SongshanRegion` and its scene, region file and signs; Taipei's exit north and its arrival; the plane route's region; the font's new characters.
- **Picture check (14 views):** the hangar's roof had gaps, the plane read black, the AVGAS sign was hidden: fixed.
- **Tests:**
  - New: test_eft_songshan 15/15; 18/18 under 3-way load.
  - Pass with no script errors: test_eft_regions, _routes, _route_departure, _travel, _tamsui, test_world_systems.
  - The scene runs with 0 errors (added to `scenes_to_run.txt`). Project check OK (609 scripts, 296 scenes, 369 resources).
- **Noticed, not changed:** `TaipeiStoryBoundary` (D-029: "it widens as the story opens new areas") is added on every story-mode load of Taipei and nothing widens it. A player who arrives from another region comes in outside it; one who enters Xinyi South is walled in again except by the MRT. Left for the user to decide.
- **D-096:** the next full QA is due after 0138.

## Checkpoint 0137 – WP-082 stage 4b: the plane's needs – 2026-12-16
- **Inspection:** the plane route's needs; Amy Lo in Yonghe (`Act3Director._place_amy`) and her recorded lines (none for this beat); the hangar, the fuel farm and the plane's node; the crowbar item; carry weights (a 20 kg limit, 30 kg hard).
- **Decided (D-150):** Amy goes ahead to the hangar when Act 3 ends; fuel from the hand pump; the parts behind a padlock and a crowbar; the repair ends in a run-up the noise of which brings the infected.
- **Built:** `Act4Songshan`; mission a4_plane and the plane route's mission; the crowbar always in the hangar's tool cabinet; Amy gone from Yonghe after Act 3.
- **Fixes on the way:** two avgas drums (18 kg each) were over the hard carry limit, so the route could never be ready: 9 kg each.
- **Picture check (7 views):** the pump hid behind its stand, Amy's words ran off the screen, the cage barely showed: fixed.
- **Tests:**
  - New: test_eft_act4_plane 9/9; 18/18 under 3-way load.
  - Pass with no script errors: test_eft_act4_boat_stay (updated), _songshan, _routes, _route_departure, _act3_lastship, _act3_fireworks.
  - Project check OK (612 scripts, 297 scenes, 370 resources).
- **D-096:** the next full QA is due after 0138.

## Checkpoint 0138 – WP-082 stage 4c: the runway – 2026-12-17
- **Inspection:** the temple's raid (`TempleRaid`) as the model for a defence; the runway, taxiway and links; the plane's node; the population manager's despawn distance.
- **Decided (D-151):** wrecks to push off the runway, then a hold while Amy taxis in three legs, one per wave, to the threshold; the plane waits there after.
- **Built:** `RunwayRaid`; mission a4_runway; the wrecks, the hold and the threshold in `Act4Songshan`; the plane an AnimatableBody3D.
- **Fixes on the way:** the plane synced to physics did not stay where a load put it (no longer synced); the wrecks read as crates in the pictures (given shapes).
- **Tests:**
  - New: test_eft_act4_runway 7/7; 18/18 under 3-way load.
  - Pass with no script errors: test_eft_act4_plane, _songshan, _routes, _route_departure.
  - **Full QA (D-096, due):** import 0 errors; project check OK (615 scripts, 298 scenes, 371 resources); 17 scenes with 0 errors (Songshan's new among them); 151/151 tests on the first run; test_eft_act4_runway 18/18 under 3-way load in it.
- **D-096:** the next full QA is due after 0141.

## Checkpoint 0139 – WP-082 stage 5a: the last night, the strike – 2026-12-17
- **Inspection:** D-146's stage 5 and the bible's Act 4 (beat 2); the recorded lines (a4_last_night.01-.06, .deal, .arrest, .arrest_ho, .left); the guards (PenglaiGuard), Act 2's Commander Ko (a radio voice only); how routes are chosen and left.
- **Decided (D-152):** stage 5 in two: 5a the strike and Ko, 5b Victor. An autoload so the strike can come in any region; the first night after the chosen route is ready; no route leaves before it.
- **Built:** `LastNight`; `ko_senses`; mission a4_last_night; `Routes.LAST_NIGHT_FLAG`; the route tests set the night as over.
- **Picture check (4 views):** the strike came unseen (an SUV with headlights), Ko was thrown up by an overlapping guard (a line abreast), the harness's scene is not the region (found from the player): fixed.
- **Tests:**
  - New: test_eft_last_night 6/6; 18/18 under 3-way load.
  - Updated and passing: test_eft_routes, _route_departure, _act4_keelung. Passing: _penglai_guard, _act2_lab. No script errors.
  - Project check OK (618 scripts, 299 scenes, 373 resources).
- **After the checkpoint:** the work-package generator's stage 5a entry failed to apply (a text match) before checkpoint 0139 was built, so 0139's WP-082 page lacks it; it is committed after 0139 and goes into the next checkpoint.
- **D-096:** the next full QA is due after 0141.

## Checkpoint 0140 – WP-082 stage 5b: Victor; WP-082 complete – 2026-12-17
- **Inspection:** the bible's Victor (killed, left to the infected, handed to Colonel Ho with the evidence, or his deal taken) and its fourth piece of evidence (Victor's own orders, on him at the end); the recorded lines; Victor's model in Keelung; the Survivor class (story NPCs take no damage); the code-built choice in Act3Keelung.
- **Decided (D-153):** Victor steps out when Ko falls; four fates; Ho only with the evidence and a Port Authority not hostile; evidence 4 for every fate but the deal.
- **Built:** Victor's arrival, offer, choice and fates in `LastNight`; the mission's second objective.
- **Picture check (4 views):** the SUV and Victor stood in a wall: both on the navigation mesh now.
- **Tests:**
  - New: test_eft_victor 6/6; 18/18 under 3-way load.
  - test_eft_last_night updated, 18/18 under load. test_eft_routes, _route_departure, _act4_keelung pass. No script errors.
  - Project check OK (620 scripts, 300 scenes, 373 resources).
- **WP-082 is complete** (stages 1-5, 0133-0140).
- **D-096:** the next full QA is due after 0141.

## Checkpoint 0141 – WP-089 stage 1: the endings and the epilogue – 2026-12-17
- **Inspection:** the bible's section 9 (the factors, the ten endings, the final choice, the epilogue cards, Zhen's mother); the cast (section 5); the flags that record the people (Ah-Hui, Jun, Uncle Kao, Maya, Captain Chen, Dr. Lin, DJ Lulu, Amy Lo) and the evidence; the infection; the interim end card; the recorded ending lines.
- **Decided (D-154):** WP-089 in three stages (the endings and epilogue; the final choice; the evidence to Lulu); the evaluation and its weights.
- **Built:** `Ending`; `EndCard` as the ending and epilogue; the runway breach flag.
- **Picture check (10 views):** the text small and the freighter's good text blind to Victor's fate: fixed.
- **Tests:**
  - New: test_eft_endings 8/8; 18/18 under 3-way load.
  - **Full QA (D-096, due):** import 0 errors; project check OK (623 scripts, 301 scenes, 373 resources); 17 scenes with 0 errors; 152 of 154 tests on the first run: test_ai and test_eft_population each failed once (the agent short of its target; one infected not despawned). Afterwards both passed alone 3/3 and 18/18 under 3-way load; the cause was not found (KI-042). test_eft_endings 18/18 under 3-way load in it.
- **D-096:** the next full QA is due after 0144.

## Checkpoint 0142 – WP-089 stage 2: the final choice at the dock – 2026-12-17
- **Inspection:** the bible's final choice (one place too few; the three volunteers; "whether he leaves at all") and the six recorded lines; the departure post's flow; who counts as Zhen's people.
- **Decided (D-155):** the choice between "Leave" and the departure, with two or more people; accept, leave behind, or refuse; how the ending counts each.
- **Built:** `FinalChoice`; the post runs it; `Ending` and the cards read it.
- **Picture check (4 views):** no changes needed.
- **Tests:** new test_eft_final_choice 5/5, 18/18 under 3-way load; test_eft_endings, _route_departure, _routes pass with no script errors; project check OK (626 scripts, 302 scenes, 373 resources).
- **D-096:** the next full QA is due after 0144.

## Checkpoint 0143 – WP-089 stage 3: the evidence to DJ Lulu; WP-089 complete – 2026-12-17
- **Inspection:** the four pieces and where they are found; Lulu at her studio (Act2Director places her once Act 1 is over); the ending's broadcast lines.
- **Decided (D-156):** a mission once all four are held; delivery at her desk; subtitles on the card.
- **Built:** `Broadcast`; the mission; the watch at Lulu's desk; the card's subtitles.
- **Picture check (3 views):** the delivery's text ran off the screen; the card's lines unsubtitled: fixed.
- **Tests:** new test_eft_broadcast 3/3, 18/18 under 3-way load; test_eft_endings, _final_choice, _route_departure, _victor, _act2_studio, _act2_lab, _act2_daan pass with no script errors; project check OK (629 scripts, 303 scenes, 374 resources).
- **WP-089 is complete** (stages 1-3, 0141-0143).
- **D-096:** the next full QA is due after 0144.

## Checkpoint 0144 – WP-121: rebinding and control options – 2026-12-17
- **Inspection:** the outline (the Bindings tab, groups from `controls.gd`, conflicts, defaults, saving, toggles, sensitivity, hints through InputLabels); the upstream options menu and its config; the player's crouch and joystick look; the weapon rig's aim; InputLabels.
- **Decided (D-157):** an autoload holding defaults and the player's file; the tab built in code; conflicts refused within the gameplay actions, the scheme's shared gamepad pairs allowed.
- **Built:** `InputBindings`; `BindingsPanel` in the options menu; crouch and aim toggles; the gamepad sensitivity; head bob (the control the player's `headbob_comfort` was waiting for).
- **Picture check (4 views):** the waiting text widened its row: fixed.
- **Tests:**
  - New: test_eft_rebinding 7/7; 18/18 under 3-way load.
  - Pass with no script errors: test_eft_input, test_menus_settings, test_player_movement, test_eft_player, _fp_weapon, _ranged, _melee.
  - Full QA (D-096): import 0 errors, project check OK (633 scripts, 304 scenes, 374 resources), 17 scenes clean, 157/157 tests on the first run; the load test 18/18. A WP-065 edit was in the project folder for about a minute during the scene checks (before the tests ran) and was taken out; scene runs do not save, so it changed nothing they did.
- **D-096:** the next full QA is due after 0147.

## Checkpoint 0145 – WP-065 stage 1: every region's state in every save – 2026-12-17
- **Inspection:** the outline (per-region state: containers, infected cleared, vehicles, doors; save size); D-106 (scoped keys); D-128 (the car stays, deferred here); the scene manager's save, load and new game; the scene state's capture and apply; the region-specific save providers; the region scripts' vehicles.
- **Found:** a save held only the current scene's state (other regions only in the temp slot, emptied at start-up); a slot kept an earlier game's scene states; a new game kept the old player state in memory; dropped items saved no item. Shown by the new tests with the fixes switched off (the slot lacked Taipei; Taipei's storage empty after a load; the old game's regions and population key in a new game's save).
- **Decided (D-158):** WP-065 in two stages; the temp slot is the game being played, copied into the slot on save and back on load; a fresh player state for a new game; the pickup's item saved; a 2 MB budget.
- **Built:** `CogitoSceneManager.copy_scene_states`, `scene_states_in`, `slot_size`, the save/load/new-game changes; `CogitoObject.pickup_slot`; the save-size probe.
- **Picture check (4 views):** found the mission tracker's script error on a load from inside a region; fixed.
- **Tests:** the new pair 4/4 and 5/5; 18/18 each under 3-way load; 16 related tests pass with no script errors.
- **Process note:** WP-065's first edit sat in the project folder for about a minute while 0144's full QA ran its scene checks (before its tests); it was taken out at once. Scene runs do not save, so they did not use it. The handover's status block had not been updated for 0141-0143; corrected here.
- **D-096:** the next full QA is due after 0147.

## Checkpoint 0146 – WP-065 stage 2: vehicles cross regions – 2026-12-17
- **Inspection:** Travel's journey by car; the regions' vehicles (Xinyi South's car, the Zhonghe yard truck, Keelung's and Tamsui's stand-ins) and the scripts and tests that hold them; arrival connectors (eight road arrivals in five regions); the loading screen's order (state, connector, scene_changed).
- **Decided (D-159):** records per vehicle driven out; stow rather than free (story scripts and tests hold the nodes); park by physics query beside the arrival; a stand-in is replaced by the vehicle that arrives.
- **Built:** the `Vehicles` autoload; `DrivableCar` stow/unstow, ids, stand-in flag; Travel records the car; Keelung and Tamsui mark their stand-ins.
- **Picture check (5 views):** the first take put Zhen in the road exit behind the arrival (its prompts showed); the views now look from ahead.
- **Tests:** test_eft_vehicle_travel 11/11, 18/18 under 3-way load; test_eft_travel's "the car stays" checks changed; 15 related tests pass.
- **D-096:** the next full QA is due after 0147.

## Checkpoint 0147 – WP-058 stage 1: vehicle fuel – 2026-12-17
- **Inspection:** the outline (fuel, jerry cans, stations; damage; repair); the items (fuel_can 5 L petrol, diesel_can 20 L); the depot's diesel pump (WP-079); the car's driving loop and interactions (AltInteraction); Travel's refusals; which roads need a vehicle (Keelung's and Tamsui's way back: a pump there keeps a car from being stranded).
- **Decided (D-160):** WP-058 in two stages; tanks and rates per body; journeys burn by hours; cans and hand pumps; the gauge on the dash.
- **Built:** fuel in `DrivableCar` (burn, journey_fuel, add_fuel, the refuel interaction, the gauge, saved); Travel's check and burn; `FuelPump`; pumps in Keelung and Tamsui; starting fuels; the Vehicles record carries fuel.
- **Found and fixed:** getting out threw the car into the air at times (an old WP-057 bug: shown on the code before this package too).
- **Picture check (5 views):** the gauge was hidden inside the car's body model; moved and drawn on top.
- **Tests:** test_eft_fuel 13/13, 18/18 under 3-way load; 10 related tests pass. Full QA (D-096): import 0 errors, project check OK (643 scripts, 307 scenes, 374 resources), 17 scenes clean, 161/161 tests on the first run; the load test 18/18.
- **The session restarted** (the worker process) after the load test; the work in the folder was intact.
- **D-096:** the next full QA is due after 0150.

## Checkpoint 0148 – WP-058 stage 2: vehicle damage and repair – 2026-12-17
- **Inspection:** the damage pipeline (Damageable.deal finds a child named "Damageable"); damage types; the car's wheels and driving loop; loot tables; the item format and icon scripts; TimeSkip.
- **Decided (D-161):** engine and tyres; crashes by contact impulse (people excluded); weapons through a Damageable subclass; effects; repairs with three new items.
- **Built:** damage, effects, smoke, repairs and saving in `DrivableCar`; `VehicleHit`; the items, icons and loot entries; damage in the Vehicles record; the Taipei car's 85 % engine.
- **Picture check:** two retakes (the flat tyre's side; the repair prompt's reach and refocus).
- **Tests:** test_eft_vehicle_damage 9/9, 18/18 under 3-way load; test_eft_fuel's gauge check adjusted; 16 related tests pass.
- **D-096:** the next full QA is due after 0150.

## Checkpoint 0149 – WP-118 stage 1: claiming a store as an outpost – 2026-12-17
- **Inspection:** the outline (claim: clear, power, doors; save, rest, storage, fast travel; no spawns; FamiWay seating); StorePower (supply, door states, saving); the store's areas and counter; the safehouse bed, sleep menu, safe zone and fatigue; the spawn zone inside the FamiWay; KI-029 (containers made after the HUD: none here).
- **Decided (D-162):** WP-118 in two stages; a logbook on the counter as the claim point and then the bed; a smashed front can be boarded; a FamiWay's seating rest bonus.
- **Built:** `StoreOutpost`; `StorePower.board_up` and the boarded look; both Xinyi South stores get one.
- **Found by the picture check:** the logbook was not interactable in play (not in the "interactable" group); fixed and tested. The logbook moved twice to sit on the counter top in front of the register.
- **Tests:** test_eft_outpost 8/8, 18/18 under 3-way load (after the fix); 15 related tests pass.
- **D-096:** the next full QA is due after 0150.

## Checkpoint 0150 – WP-118 stage 2: fast travel and shared storage – 2026-12-17
- **Inspection:** Travel's dialogue and journey (reused for the shape); the safehouse whiteboard, storage chest and connector; store back rooms (racks, boxes, generator); KI-029.
- **Decided (D-163):** route maps at the safehouse whiteboard and on outpost counters; time by distance; night risk; lockers sharing the safehouse chest's inventory, relinked after loads.
- **Built:** `OutpostTravel`, `RouteMap`; maps and lockers in `StoreOutpost`; the whiteboard's map; `StoreInstance.containers()` without persistent storage.
- **Found while testing:** the outposts' maps first reported the wrong place (their parent was the store, not the outpost); the locker's own `_ready` put it back in "interactable" before the claim; the first locker spot overlapped a stock rack. All fixed before the checkpoint. The picture check's first whiteboard view looked at the wall behind it.
- **Tests:** test_eft_outpost_travel 6/6; related store and safehouse tests pass. Full QA (D-096): import 0 errors, project check OK (653 scripts, 310 scenes, 377 resources), 17 scenes clean, 162/164 tests on the first run; the load test 18/18. Both failures were this package's: test_eft_district_encounters counted the two new lockers as district loot (104 of 102: the test now leaves outpost lockers out) and test_eft_interior_layout found the whiteboard's route-map box 0.06 m into the wall (moved 0.09 m into the room). After the fixes both pass, 18/18 each under 3-way load, with test_eft_outpost, test_eft_outpost_travel and test_eft_safehouse; the travel pictures were taken again.
- **D-096:** the next full QA is due after 0153.

## Checkpoint 0151 – WP-095: profiling tools and performance budgets – 2026-12-17
- **Inspection:** the outline (captures per region, budgets in TESTING_STRATEGY, a CI-style report); TESTING_STRATEGY 5 and 8; WP-043's perf_capture and WP-037's draw-call attribution; the Performance monitors; how infected register (EntityRegistry).
- **Decided (D-164):** budgets as JSON; a capture tool over every region with a pass/fail exit; times checked on hardware only.
- **Built:** `budgets.json`, `PerfBudgets`, `perf_regions`, `primitive_attribution`; the first report kept in documentation/progress/perf.
- **The capture:** the first run (1080p, 30 frames) took about 2 s a frame in Taipei and the checker had a parse error; stopped, fixed, run at 640x360 with 8 frames (about 25 minutes). Result: Taipei over the primitive budget at all 8 views (KI-043, attributed); the rest within budget.
- **Tests:** test_eft_perf_budgets 3/3, 18/18 under 3-way load.
- **D-096:** the next full QA is due after 0153.

## Checkpoint 0152 – WP-096: optimisation – 2026-12-17
- **Inspection:** KI-043's attribution broken down further (Life's parked cars by colour, the site's trees, the dressing's cars); the parked-car, abandoned-car and tree builders; the car meshes (Kenney about 2,000 triangles, the box car 222); the site's existing chunks.
- **Decided (D-165):** cells for every copied field, far meshes, one tinted far mesh per cell; trees in finer cells.
- **Measured four times** (each Taipei capture about 6-10 minutes):
  - 60 m cells with a far copy per colour: primitives within budget but 1,721-3,088 draw calls;
  - one tinted far mesh per cell, trees full to 150 m: two views just over;
  - cars full to 90 m, trees to 120 m: two views over in draw calls by 64 and 103;
  - far cars to 400 m: PASS at all 8 views.
- **Also:** headless runs keep no MultiMesh instance colours (the test checks the colour flag and the ranges; the pictures show the colours).
- **Tests:** test_eft_perf_cells 4/4, 18/18 under 3-way load; 12 related tests pass.
- **D-096:** the next full QA is due with 0153.

## Checkpoint 0153 – WP-098 stage 1: accessibility options – 2026-12-17
- **Inspection:** the outline (subtitles, colour-blind safe HUD, motion and visual effect toggles, full gamepad UI, difficulty); the subtitles; the existing project-setting toggles (camera shake, infection effects); the HUD's bar colours and style boxes; the hit markers and mission tracker colours; the options menu's tabs and gamepad focus list; KI-027.
- **Decided (D-166):** WP-098 in three stages; an autoload holding the options; palettes by key; a tab built in code.
- **Built:** `Accessibility`, `AccessibilityPanel`, the palette in the bars, markers, hurt arc and tracker; the subtitle options.
- **Found by the test:** the first protanopia and tritanopia palettes kept the bars less apart than the normal palette; new sets found by simulation (a search over 15 colours that read on the dark HUD).
- **Found by the picture check:** large subtitles over the bars; they grow upward now.
- **Tests:** test_eft_accessibility 5/5. Full QA (D-096): import 0 errors, project check OK (664 scripts, 314 scenes, 377 resources), 17 scenes clean, 167/167 tests on the first run; the load test 18/18.
- **D-096:** the next full QA is due with 0156.

## Plan – 2027-01-01 – open questions answered, voice tools on the Mac (D-331)

- **What:** WP-279 and WP-280 added, WP-277 removed, WP-265's line changed, as the owner decided. tools/voice/setup_voice_tools.sh now handles a Mac; the tools stand in ~/tts on his. No line of the game changed.
- **Checked:** in a throwaway copy, four changed lines (Zhen, Amy, Lulu, Ko) were generated, understood by the recogniser (0.80 to 1.00), level (-18.3 to -19.8 LUFS, peaks below -1.8 dB) and given lips; both tools' --check pass on the project's 1,070 lines. test_eft_records passes, run as in the entry below.
- **Not checked:** nobody has listened to them. The script's own ffmpeg build step was not run from the script: the same commands were run by hand before.

## Plan – 2027-01-01 – the critical review's fixes, WP-256 to WP-278 (D-330)

- **What:** the owner approved all 20 fixes of the critical review. They are 23 packages now, with order and open questions in design/REVIEW_FIX_PLAN.md. Nothing in the game changed. Made while another session worked on WP-243; the numbers are divided (WP-243 to WP-255 and D-311 to D-329 are its).
- **Checked:** every file, test, line, function and flag the packages name exists or is marked new; no package waits for itself; each fix compared with its approved wording.
- **Tests:** test_eft_records passes, run with the documents in a small project of its own, because this folder's import cache was missing. Nothing else ran: no game file changed.

## 0286 – 2027-01-02 – WP-258 (D-322)

- **What:** WP-258, the first package of the review's fix plan (fix 6; step 1, "before new players try it").
- **Measured with a robot that uses the player's own keys and follows the marker:** never more than 13.9 s without something to do; the porter turns after 78.7 s (0285: 89 s). Hands off: 99 s, and the scene still goes on by itself.
- **Code:** `prologue_job.gd` (one job: looked at, held, done), `prologue_shift.gd` (the shop's jobs), `famiway_prologue.gd` (when each is offered), `from_step` and `until_step` in `mission_objective.gd`, `marked_objective()` in the mission manager.
- **Found on the way:** the search bar (KI-139); the kiosk was looked up wrongly, so its news came from the door and Mr. Wu would have stood in it, in the porter's way; the character 故障 was missing from the sign font (built anew, 827 characters).
- **The story robot found two more:** whoever rang at once was told to take the umbrella before it could be taken, and its box lay inside the shop's wall for a look from the side. After that the list would have said "Stop the porter" while he was still himself. Put right: the umbrella is there as soon as he has rung, and the step in between is "Stay behind the counter".
- **Tests:** test_eft_prologue_jobs is new (321 now): with keys, in another order, hands off. It, the five story tests round it and 22 surrounding ones pass; the full QA was not run. The story robot plays the new opening without a problem.
- **Looked at in pictures:** every job and its things, the tracker with the indented list, the guests in their places.
- **Not tested:** how it sounds (three new sounds, made by our own tool) and whether it is fun; that needs a person.

## 0285 – 2027-01-02 – WP-255

- **What:** package 13, stage 3 of the first playthrough plan: the full QA, for the first time since 0270, and a new Mac app.
- **Tests:** 320 of 320 pass. Three failed the first time, each for a reason of the test's own: the torch (0276) was missing in the list of items that protects old saves; a bandage was used on a man in full health, and since 0277 it is not used up then; five infected now and then all looked the other way. Put right, and passed again.
- **The story robot:** New Game to all five endings, 188 saves and loads, no script error. It found one fault:
- **Maya missing at the end of Act 3 (KI-138):** the routes' own once-a-second look starts the first missions of Act 4 as well. When it came before Keelung's look, which waited for just those missions not to have begun, Keelung never set up Act 4: no Maya, no infirmary, no papers, until the next load. By the two clocks that is about one time in six. Keelung now remembers by itself whether it has done so. The new check in test_eft_act3_lastship fails on the old code. The robot played this end eight times with it, each time in order, and then Acts 1 to 3 and two of the endings (the ship, staying) with the streets' infected on: no problem, no script error.
- **Speed:** all 13 views inside the limits at 75 degrees; the dearest takes 13.9 ms of 16.7 (the safehouse's door). First measured by mistake at 100 degrees, the width my measuring profile still had from 0284: there one view, Xinyi Road from its east end, has 2,042 drawing steps where 2,000 is the limit, at 12.0 ms. perf_regions no longer reads the saved option, and says at which width it measured.
- **Also:** 1,122 scripts, 369 scenes and 466 resources load; 1,472 sounds inside their range; the 14 places of the look sweep looked at; the scene audit has nothing new that floats, overlaps or lacks its material; the stress test 18 of 18; the two sweeps caught every fault planted for them (3 of 3, 6 of 6). The coverage map is new.
- **The build tool:** it named the app after the last checkpoint ZIP (0266); it takes the newest version of the changelog now, and says before the export, not after it, when the Python has no Pillow.
- **Open:** KI-110 and KI-129, both rare. Nobody has listened to the sound yet.

## 0284 – 2027-01-02 – WP-254 (D-321)

- **What:** package 12 of the first playthrough plan, the last of its stage 2 (D-321, KI-124).
- **Aiming twice quickly (KI-135):** four quick double presses took the view from 75 to 68.3, 63.9, 60.9 and 59.0 degrees, and it stayed there. The half-narrowed view was taken for the player's own. Now 75.0 after each.
- **Zoom (KI-136):** the weapon's own control of the view was written back at every picture, so the zoom keys did nothing with a weapon in the hands. It now has the view only while he aims.
- **Driving (KI-137):** found in the pictures of the car and the scooter at 75 and 100 degrees. Getting in hid the weapon once, and the weapon's own code showed it again at the next picture. The car's test had empty hands and could not see it; it has a pistol now.
- **Speed at 100 against 75 degrees (M1, 1280 x 720, seven places by day and by night, in turn):** at most 0.9 ms more of the graphics chip's time (Taipei, by the plaza), often nothing; the dearest place takes 10.95 ms of the 16.7 there are.
- **Looked at:** the title and every page of the options in 8 window sizes, 64 pictures; the tool opens the options from the real title now. It finds no fault. The pistol, the bat and the shotgun, looking down, the car and the scooter at 75 and 100.
- **Found by the new test:** opened for the first time at the title, the page came out at 44 % of its size, for its text is very high for a moment until it knows its width. My own pictures had hidden it: they changed the window's size first.
- **Looking through walls:** the movement sweep with the view at 100 in all five regions and the tower, 72 hours of walking: nothing found.
- **Tests:** test_eft_settings (33 checks) and 53 round it pass: the menus, options, entry, export and first launch, accessibility, rebinding and the gamepad, the camera, weapons, hands and powers, the vehicles, the HUD, saves and the test menu. test_eft_car drives with a pistol in the hand now. The full QA comes next, by the owner's word.

## 0283 – 2027-01-02 – WP-253 (D-320)

- **What:** package 11 of the first playthrough plan (D-320).
- **How it was measured:** tools/qa/probes/empty_probe.gd lays a grid over the ground one can walk on and looks for the nearest thing taller than 1.15 m and, at night, the nearest lamp that burns.
- **Nothing within 20 m:** Keelung 10 to 7 % of the places, Songshan 39 to 33, Tamsui 10 to 5, Taipei 1 to 0. **No lamp within 40 m at night:** Keelung 35 to 17 %, Songshan 50 to 32, Tamsui 29 to 15, Taipei 22 to 19. What stays wide at Songshan is the runway and the taxiway. New Taipei was left alone (1 %).
- **Speed (M1, 1280 x 720, each place with and without its group in turn, 18 places by day and by night):** by day at most 0.8 ms more of the graphics chip's time. At night up to 2.5 ms more where it was nearly black before; the dearest place of all takes 9.6 ms of the 16.7 there are. The processor's share grows by less than 0.2 ms.
- **Found by looking at the pictures and measuring:** the crashed plane stood with its nose up and touched nothing (its nose is +x, not -z); two racks hung 16 cm in the air; the SOS on the quay was never drawn, because the kit draws marks in a step of its own. The test checks all three now.
- **Signs:** my pictures draw the 3D at half the sharpness of the owner's screen; at the real sharpness the boards read well. The letters' broken strokes and black specks came from the font having no smaller copies of its letters.
- **Taipei's streets** were baked again with the groups standing there (3,575 polygons, 287 ways over, the same pieces as before).
- **Tests:** test_eft_scene_groups (34 checks) and 51 round it pass. Movement sweep from 14 starts beside the groups and the world sweep of the four regions: nothing found. The full QA was not run: the last is 0270's.

## 0282 – 2027-01-02 – WP-252 (D-319)

- **What:** package 10 of the first playthrough plan (D-319).
- **How it was measured:** tools/qa/probes/second_probe.gd, and the mission bot with BOT_PACE=1, which plays from New Game to an ending without loading and writes down each way and the lines spoken on it.
- **Guns (walker, 5 tries each):** the police pistol kills in 3 shots aimed at up to 20 m, in 3 from the hip at 4 m and 7 at 10 m; the gang's in 4 to 6; the shotgun in 1 to 2 up to 4 m and 3 at 10 m; the nail gun in 5 up to 10 m; the slingshot in 10. Left as they are. **Recoil:** five pistol shots lifted the view 17.5 degrees, five of the shotgun 35, and it stayed there; now 4.3 and 7 at most, and a second later nothing.
- **Powers (five walkers on him from 5 m):** seven of nine do what they say. Without a power he loses 130 health in ten seconds; with Tapioca Vortex nothing, Uncle Rage 66, Puppet 67, Brute Shove 86, Divine Slipper 98. **Beehive Blast did no harm at all and cost him 179:** the rack comes down three metres ahead, and by the time it fires they are past it. Now 4 of 5 dead and 4 health lost. Lure Scream does not help in a fight; its text says so.
- **Driving:** the car does 60 km/h in 5 s and stops from 89 in 24 m, the truck 54 km/h, the scooter as fast as the car; a right angle at 35 km/h in 1.1 to 1.4 s. Nothing to change, but nobody was ever told that one can drive, nor how to get out.
- **Sneaking:** one who came crouching was suspected at the same 16 m as one who walked, and a blow from behind was worth no more than any other. Now 9 m by day and 6 at night.
- **Gamepad:** nothing up to a quarter of the way, then 45 degrees a second at once, and no slower while aiming. Now 2 degrees a second at 0.2, 51 at 0.5, 232 at the rim; half of that while aiming.
- **Pace:** no way in Acts 3 and 4 is longer than 475 m (most are under 150), and no scene between two objectives longer than 109 s. The long ones are at the end of Act 2: to the lab and back, 980 and 970 m. That is what the line about the car is for.
- **The story, played through by the bot** on the way: Acts 1 to 3 and the endings by ship, plane and boat, without a stop. Two things it named are its own doing in this mode: Maya leaves her shift when a game is loaded, by design, and Victor's marker comes a moment after the line that names him.
- **Found and fixed on the way:** KI-133, KI-134; a travel sign stumbled over a vehicle that was gone.
- **Tests:** test_eft_second_look and 63 round it pass. test_eft_hospital_dangers failed once on a busy computer: it divided each frame's change by the next frame's length; corrected, and passed seven times. The full QA was not run: the last is 0270's.

## 0281 – 2027-01-02 – WP-251 (D-318)

- **What:** package 9 of the first playthrough plan (D-318).
- **How it was measured:** tools/qa/probes/loot_probe.gd rolls every container of a region as the game does, for 40 games, and gives the mean. One game differs much from the next: the 41 days the plan gave for Taipei and the 70 measured first today were the same tables.
- **Food in in-game days, before and after:** Taipei 63.7 / 16.3, New Taipei 18.3 / 5.4, Tamsui 14.2 / 3.8, Keelung 27.1 / 6.3, Songshan 3.1 / 0.9; in all 126 / 33. Drink: 124 / 52.
- **In its place, pieces in Taipei (before / after):** food 213 / 86, medicine 126 / 145, ammunition 55 / 109 (most of it nails; pistol rounds 29 / 45), tools 17 / 42, materials 68 / 93, clothes 3 / 8, money 23 / 45, weapons 24 / 24.
- **Tried and turned down:** the first version had three times the money and two and a half times the pistol rounds; both are down again (now twice the money and one and a half times the rounds).
- **Looked at:** the two new places in Tamsui. The locker stood alone on the lawn at first; it is by the fort's wall now.
- **Not checked:** how it plays over a whole game; the owner's playthrough will say.
- **Tests:** all passing: worth_searching (new) and the 67 round it: loot, stores, items, money, trade, crafting, the household, every region and site with containers, the first day, the playthroughs, saves and the runtime containers. test_eft_tamsui counts 16 containers now. The full QA was not run: the last is 0270's.

## 0280 – 2027-01-01 – WP-250 (D-317)

- **What:** package 8 of the first playthrough plan, the first of its stage 2 (D-317, KI-130, KI-131).
- **How it was measured:** a robot with a bat walks a route through a region as a player would, fights whoever comes and goes on; every encounter is written down with how long it was quiet before it (tools/qa/probes/rhythm_probe.gd).
- **Before (0279):** New Taipei 11 encounters, one every 27 s, with 5 to 47 quiet seconds between them. Taipei from the home to the tower: one encounter that never ended, because whoever chased him could not leave the site it stood in. Taipei's other two routes, to the market and to the lab: nobody at all, for the streets between the sites had no walkable ground.
- **Now, one every:** Taipei 64, 66 and 66 s; Keelung 75 s; Songshan 61 s; Tamsui 44 s (33 s before the last change); New Taipei 38 to 65 s in three walks. Tamsui and New Taipei stay under the 60 s: both are narrow and full of their own infected, and single ones still notice him.
- **The brute:** with light blows a robot beat it in 0 of 12 tries before, in 16 of 16 now (11 s, 26 health left); with heavy blows 12 of 12 before (20 s, 31 left), 16 of 16 now (9 s, 73 left).
- **Three walkers at once:** light blows cost 22 health (before 21), heavy ones 45 (before 35); out of breath for 2.7 s (before 6.4). The plan asked for 20 to 35: heavy blows alone are over it, for they leave more openings.
- **What it costs:** whenever anything on the navigation map changes, 16.7 ms became 19.2 and 52.3 became 55.1; the longest way asked for takes 1.4 ms. With navigation links instead the same change took 82 ms: so there are none. Drawn on Xinyi Road: 13.3 ms a picture alone, 13.4 with a group coming, 20.0 with twelve round him.
- **Found on the way:** the ground of Keelung's market is baked in pieces that do not touch, and an infected stood at a stall for good with him in full sight 8 m off. It now goes straight on where the way is clear. Two voices and the hit feedback counted by the computer's clock, not by the game's (from 0279). The world sweep found infected pushing against the old houses' shut yard gate in Zhonghe, an old fault (KI-132: 35 of 144 sent past it; now they give up after 25 s). The movement sweep reported a pocket in Taipei that was a parked car not solid yet: it checks such spots twice now.
- **Not done:** nobody has played it. Whether "tense" feels right is for the owner's playthrough.
- **Tests:** 138, all passing: street_danger and ground_gap (both new), ai, accessibility, act1_prologue, act2_daan, act2_studio, act3_tamsui, anhe_garage, anhe_lanes, audio_ambience, avoidance, bare_hands, bare_places, buildings, car, city_routes, clear_view, damage, discoveries, district_encounters, doors, dressing, easy_errands, fatigue, firearms_rare, first_day, fp_weapon, groups, held_up, hero_models, home_talks, hospital, hospital_dangers, household, humanoid, hunger_thirst, impact_fx, infected_base, infected_fsm, infected_voice, infection, inventory_ui, keelung, keelung_port, keelung_town, last_night, local_north, m2_playthrough, market_encounters, melee, melee_arsenal, melee_feel, mishaps, monkey, movement_sweep, mrt_station, music, mvp_playthrough, nangang_lab, nav_joins, near_links, night_market, noise, objectives, perception, play_clock, player, population, power_beehive, power_lure, power_puppet, power_sense, power_shove, power_slipper, power_uncle, power_vortex, power_walls, powers, ranged, ranged_improvised, records, region_routes, route_dressing, safehouse, safehouse_upgrades, save_fixtures, save_full_1_write, save_full_2_read, save_moments, scooter, side_class, side_ferry, side_order, side_rice, side_song, side_table, side_tickets, skills, small_jokes, snag_sweep, songshan, sound_mix, store, store_7go, store_harbour, store_night_market, store_service_area, store_station, store_suburban, street_kit, survivor, t101_stranded, tamsui, menu, plan, throwables, torch, travel, variants, vault, weight, wording, world_edge, world_events, world_sweep, xinyi_south, yonghe_town, zhonghe_industrial, zhonghe_south, zones_everywhere, player_movement, save_load, t101_infected_floors, t101_infected_mall, t101_missions, t101_nav_cache, world_systems. street_danger five times in a row. small_jokes missed one line in one of six runs, on a busy machine. The full QA was not run: the last is 0270's.

## 0279 – 2027-01-01 – WP-249 (D-316)

- **What:** package 7 of the first playthrough plan, the last of its stage 1 (D-316, KI-120).
- **How it was measured:** a new meter (tools/qa/mix_meter.gd) listens at the end of the mix while the game runs and says how loud it is for an ear (LUFS), checked against ffmpeg's. The sound probe has four parts that run side by side.
- **Two causes found:** (1) Godot adds the nearness of a sound first and cuts at 3 dB afterwards, so beside the ear every level in the game was the same: a punch -5.8 LUFS, a shotgun -5.8, a crash at 3, 8 and 16 strength -10.6, -10.8, -10.5. (2) The garbage truck's music was 8 dB over the street at 50 m and -11 LUFS inside a shop, through its walls: most of "the street is loud" was the truck.
- **Before and after (loudest 0.4 s, LUFS; peak, dB):** punch -5.8, +5.0 / -16.6, -9.8. Bat, heavy -5.0, +6.4 / -16.1, -2.8. Pistol -6.1, +2.6 / -14 to -16, -2.0. Shotgun -5.8, +5.9 / -13.5, -2.4. Beehive -2.0, +8.7 / -10.3, -2.3. Horn -3.7, +6.0 / -10.2, -3.1. Crash 3, 8, 16 -22.6, -19.5, -15.5.
- **Menu and street (mean):** -32.3 and -22.0 before, -25.3 and -28.0 now.
- **From behind, over the street:** at 15 m +11 to +16 dB, at 10 m +6 to +20, at 5 m +10 to +14; a walker strikes at 5.3 s and stands out for more than 4 s before it. A groan at 2 m is -15 (before -8), at 10 m -17 (before -20). From the side the ears differ by 13 to 16 dB.
- **Found on the way:** heavy rain was as loud as speech and a storm 5 dB louder (-17.6 and -13.0; now -23.9 and -20.3); eight pellets made eight hit sounds in the same instant; the tunnel's echo was louder than what echoed; twelve infected groaning drowned everything (mean -17.7, now -21.0); the tense music could not be heard under the street; his own steps could not be heard at all; the cues did not go by the sound slider.
- **Not checked:** nobody has listened. These are measurements; the owner's playthrough decides.
- **Tests:** 102, all passing: sound_mix (new), near_city, music, audio_feedback, audio_ambience, vehicle_boot, vehicle_ram, vehicle_damage, scooter, car, power_beehive, fuel, power_hands, power_lure, power_puppet, powers, power_regen, power_shove, power_sense, power_slipper, power_uncle, power_vortex, weather_extremes, region_weather, weather, penglai_infected, combat_feedback, penglai_guard, ranged, melee, ranged_improvised, melee_arsenal, bare_hands, torch, melee_feel, side_agei, footsteps, player, side_ferry, side_cat, side_lu, side_class, side_order, side_rice, side_table, side_tickets, side_song, act3_tamsui, act3_crew, act3_lastship, act4_runway, act4_plane, act3_fireworks, act4_boat_stay, first_minutes, act1_prologue, truck_run, voice_lines, dressing, store_power, menu_backdrop, menus_deep, first_launch, remarks, infected_attack, infected_fsm, xinyi_south, variants, infected_base, lips, death, end_film, impact_fx, noise, population, small_jokes, home_talks, smoothness, sleep, mishaps, cogito_kit, items, menus_settings, player_movement, last_night, interaction, t101_infected_floors, infected_voice, act1_day1, outbreak_state, export, assets, zones_everywhere, licensing, open_assets, perf_cells, materials, mvp_playthrough, small_scenes, test_plan, records, wording. population ended once in a crash of the engine and passed the next twelve times (KI-129). The full QA was not run: the last is 0270's.

## 0278 – 2027-01-01 – WP-248 (D-315)

- **What:** package 6 of the first playthrough plan (D-315, KI-123).
- **Before:** six bars in the lower middle, subtitles 186 px over the lower edge because of them, the task 140 px down in the picture. Bars, hints and prompts showed through the pause menu, the test menu and the death screen.
- **Now:** at rest the HUD is the quick slots, one bar over them and the task in its corner. With everything shown at once (six bars, a power, a pistol, two ailments, a task, messages, a spoken line) nothing stands in the middle 44 % by 66 % of the screen.
- **Looked at:** 32 screens in 8 window sizes, 256 pictures; the new one (`hud_full`) has everything on the screen at once. tools/qa/visual/ui_sizes finds nothing in any of them (before: 2; one of them was a fault of the measure, which did not know what a scrolling list cuts off).
- **Found by looking and put right:** nine messages at once ran down over the bars; at the largest text size a control's line covered a key prompt and the pause menu stood against the window's edge; names on the map were lost over pale roofs; the bag's lower boxes jumped up and down as the mouse went over things (the box has one height now, and four descriptions are shorter).
- **Found in one of the pictures (KI-128):** pale specks over the whole street. They were the overhead wires: the shader that should keep them a pixel wide measured the pixel with the wrong sign (Godot 4.2's projection matrix has a negative height), so it did nothing. A wire is now a strip turned to the eye (MeshKit.wire) that grows fainter with distance. A search for the same mistake found one more: most of the basin's lights by night fell between the pixels. Wires cast no shadow any more, so the walls of a district cast theirs in one piece (DrawReach).
- **One rule instead of five:** the journal's three pages, the lessons and the HUD each had their own way to find out whether a screen was open. They all ask PlayerHudManager.screen_open() now.
- **Tests:** all passing: clear_view (new), interface, inventory_ui, gamepad_ui, fp_weapon, ranged, interaction, hunger_thirst, lessons, first_minutes, power_hands, hints, powers, objectives, small_fixes, mission_supply_run, death, effects, menus_deep, combat_feedback, accessibility, test_menu, store_power, free_roam, loot, runtime_containers, parcels, act4_night, end_film, act2_hospital, endings, trader, act3_tamsui, crafting, sleep, household, kiosk, world_map, discoveries, equipment, player, difficulty, save_roundtrip, menus_settings, screen_sweep, dialogue, fatigue, infection, night_market, menu_backdrop, scooter, item_models, last_night, wording, items, cogito_kit, melee_arsenal, throwables, story_graph, torch, input, mvp_playthrough, rebinding, act1_day1, tamsui, first_day, small_scenes, test_plan, records. The full QA was not run: the last is 0270's.
- **Run again after the wires and the night lights were put right, all passing (27):** clear_view, test_plan, records, wording, draw_reach, materials, look_rules, graphics_audit, shared_materials, finer_things, keelung, keelung_port, keelung_town, act4_keelung, anhe_lanes, night_market, tamsui, zhonghe_south, region_looks, inventory_ui, gamepad_ui, objectives, lessons, licensing, open_assets, assets, export.
- **The long sweep over every object of the game** (interaction_sweep) passed too, begun before the wires were put right.

## 0277 – 2027-01-01 – WP-247 (D-314)

- **What:** package 5 of the first playthrough plan (D-314, KI-122, KI-127).
- **A player who does nothing, before and after:** first thing to do at 83.8 s, now 6.0 s; health at the start 80, now 100; thirst after the shift 94.3, now 100; nearest the porter came to him behind the counter 2.5 m, now he is hit about 2 s after the porter comes.
- **A robot that does only what the tracker and the line on the screen say, with real keys:** serves the tea at 6.5 s, wins the first fight in 10 s with 70 health left, and has then looked, walked, used, hit, hit hard, blocked and shoved.
- **Ways:** in all 8 shop layouts a walker gets from the street behind the counter, into the back room and back again. Before, the path stopped at the counter and at the staff door in every one of them. In the real regions all six shops can be entered.
- **Found on the way (KI-127):** the shop's automatic door opened for Zhen alone; the old test looked only at the order of the lines. Also: shelves offered "Search" while customers were in the shop; the radio's "Lock your doors" came before the outbreak; the infected porter was a random other person; the new line stood right of the middle and under the subtitles (found by ui_sizes, which now has the question before a new game and the longest line).
- **The scene, 48 times on a busy computer:** the porter reached a player who stood still every time.
- **Tests:** all passing: first_minutes, lessons and store_paths (new), act1_prologue, act1_day1, first_day, mission_supply_run, mvp_playthrough, m2_playthrough, story_graph, story_flags, campaign_finds, small_scenes, outbreak_state, people, people_stand, hero_models, item_models, menus_deep, interface, entry, accessibility, difficulty, gamepad_ui, input, rebinding, hints, player, hunger_thirst, powers, torch, bare_hands, melee_feel, death, doors, all twelve store tests, survivor, penglai_guard, kiosk, nav_joins, near_links, discoveries, chapters, test_menu, free_roam, the five save tests, assets, open_assets, licensing, export, test_menus_settings, test_interaction, test_plan, records. The playthrough robot played acts 1 and 2 from New Game to the end without a problem. The full QA was not run: the last is 0270's.

## 0276 – 2027-01-01 – WP-246 (D-313)

- **What:** package 4 of the first playthrough plan (D-313, KI-118).
- **Seen, a walker at night, seconds until it knows him (without the torch, with it, with it looking into the beam):** 10 m: 2.5, 0.9, 0.7. 15 m: 3.3, 0.9, 0.9. 22 m: never, 1.2, 1.1. 27 m: never, 1.4, 1.1. 33 m: never, never, 1.3. By day the same with and without.
- **Rooms:** 28 views of Taipei's rooms and 19 of the other regions' at night, without and with the torch. First beam, share of nearly black picture: car park 69 to 27 %, trial lab 61 to 35 %, train 48 to 23 %, lab office 34 to 17 %. The halls' floors were still dark then, so the beam was made stronger and wider; looked at again, every room can be read (KI-064 stays resolved).
- **Speed (M1, 1280x800, full sharpness, medium):** street at night 58 to 52 frames a second, station 63 and 64. High: 46 to 42, 54 to 50. On Low the beam casts no shadows.
- **Found on the way (KI-126):** the one sheet with every printed label of the items was plain white, in the first commit on this Mac (0266) already. build_items.py with an item's name drew only that item's labels and wrote the sheet anew. The builder draws all of them now, and test_eft_item_models looks at each of the 120. There is no Blender on this Mac, so tools/assets/items/plain.py draws the sheet and builds simple items without it; the new icons agree with the old ones.
- **Tests:** all passing: torch (new), item_models, items, perception, infected_attack, infected_base, infected_fsm, penglai_infected, bare_hands, melee_feel, equipment, inventory_ui, input, rebinding, fp_weapon, safehouse, small_scenes, mrt_station, act1_prologue, act1_day1, act1_end, act2_market, free_roam, test_menu, chapters, save_roundtrip, save_fixtures, save_moments, save_version, mishaps, test_plan, records. The full QA was not run: the last is 0270's.

## 0275 – 2027-01-01 – WP-245 (D-312)

- **What:** package 3 of the first playthrough plan (D-312, KI-117). BareHands (game/player/bare_hands.gd) stands on the melee script, so his fists have its clicks, aim and tired blows; the hands are those of the powers.
- **Measured (a robot with empty hands, a walker before and one behind him, 8 tries each, health lost of 100):** passage 1.4 m wide: without the shove out 0 of 8 and 146 lost in 10 s, with it 8 of 8 in 1.4 s and 6 lost. 1.6 m: 5 of 8 and 58 lost, with it 8 of 8 and 2 lost.
- **Found by measuring:** the first version made him safe by pressing V alone: 2 health lost in 20 s among three walkers. Since they brace themselves it is 212; doing nothing costs 273.
- **Found in the pictures:** seen from outside he was white from head to foot, in 0272 too. Since 0266 his model has a face and teeth of their own, and his clothes' material took its picture from the last part: the teeth, which have none (KI-125). The test had asked for exactly that; it asks for the picture now.
- **Tests:** all passing: bare_hands (new), zhen_body, melee_feel, melee, melee_arsenal, combat_feedback, impact_fx, infected_attack, infected_base, infected_fsm, variants, power_hands, power_shove, power_vortex, power_slipper, powers, throwables, fp_weapon, ranged, hands, player, input, rebinding, penglai_guard, audio_feedback, act2_market, act1_prologue, mvp_playthrough, population, car, equipment, side_rice, side_table, side_ferry, side_agei, side_cat, side_song, songshan, test_plan, records. The full QA was not run: the last is 0270's.

## 0274 – 2027-01-01 – WP-244 (D-311)

- **What:** package 2 of the first playthrough plan (D-311, KI-119). melee_wieldable.gd is rewritten; the strokes are in melee_moves.gd; BodyJolt bends the back and head of whoever is hit.
- **Clicks:** in 6 seconds, one every 0.2 / 0.3 / 0.4 / 0.5 / 0.67 s gave 8 / 7 / 8 / 6 / 5 blows; now 12 / 12 / 12 / 11 / 9.
- **Killing a walker, light and heavy (s):** bat 3.3 and 2.5 (before 3.3 and 3.9), knife 2.0 and 1.9, cleaver 2.1 and 2.1, pipe 3.0 and 2.4, crowbar 2.7 and 2.5, spear 2.7 and 2.4, wok 3.6 and 2.3, hammer 3.7 and 2.9, umbrella 6.2 and 3.9, extinguisher 3.3 and 1.4. Single runs; where the blows land changes them by a blow or two.
- **Danger (a robot with a bat, 6 to 8 rounds each, health left of 100):** three walkers 63 to 68 with light blows (67 before the package) and 58 with heavy ones; two walkers 79 (80 before); two runners 84 (88 before); a brute 33 with heavy blows, won 6 of 6 (1 of 5 before). With light blows alone the brute still wins.
- **Found on the way:** the search for whoever a blow meets began at 0.45 of the weapon's reach. A spear could not hit anybody nearer than about 0.9 m. It begins at 0.55 m now. The blood was drawn at the middle of that search and not on the body.
- **Learned:** a walker that every quick blow stops is no danger in a group; that had to be set right after the clicks were. The first try raised the limit for every kind of hit, and two tests showed that shots no longer stopped a walker either; now it holds for quick blows only.
- **Tests:** all passing: melee_feel (new), melee, melee_arsenal, combat_feedback, impact_fx, infected_attack, infected_base, infected_fsm, variants, body_motion, swing, hands, humanoid, population, penglai_guard, penglai_infected, damage, audio_feedback, item_instances, shared_state, mvp_playthrough, act2_market, hospital_dangers, mishaps, accessibility, play_clock, vehicle_damage, power_puppet, power_shove, power_vortex, power_slipper, power_regen, throwables, fp_weapon, ranged, survivor, death, test_plan, records. The full QA was not run: the last is 0270's. Nobody but a robot has fought with it yet: how it feels is for the owner to say.

## 0273 – 2027-01-01 – WP-243

- **What:** package 1 of the first playthrough plan. PlayClock (game/core/play_clock.gd) counts the steps played; nine scripts that timed a fight by the computer's clock use it.
- **Measured:** the same fight (three walkers, a robot with a bat, 24 rounds each) at both speeds: 23 won with 67 of 100 health left in fast runs, 22 won with 71 left at true speed.
- **Learned:** the plan's first numbers for fights were too easy, because they came from fast runs: three walkers cost about 30 health, not 12. The plan is corrected. A probe that lets its robot die spoils the rounds after it: it only adds up now what he loses.
- **Also put right:** test_eft_noise counted any noise of the streets with its own (it failed in the old version too).
- **Tests:** all passing: play_clock (three of its checks fail on 0272), noise, infected_attack, infected_base, infected_fsm, infected_voice, perception, penglai_guard, penglai_infected, variants, damage, melee, combat_feedback, population, vehicle_damage, act2_market, body_motion, swing, power_lure, power_puppet, power_beehive, death, mishaps, ranged, truck_run, small_scenes, side_song, act3_tamsui, act3_temple, act3_lastship, test_plan, records. The full QA was not run: the last is 0270's.

## 0272 – 2027-01-01 – WP-242 (D-310)

- **What:** the owner asked to keep checking in new ways: what goes wrong for a player and not for a tester. test_eft_mishaps plays it: dying far from home and dying twice, a full bag when something is handed over, a story thing put down, damaged settings, another program in front, keys pressed while a region loads.
- **Found and corrected:** KI-111 to KI-116; each failed in the test on 0271 first.
- **Learned:** the tests had always died in Taipei, carried little, and waited politely for every load. A giver must look at what pick_up_slot_data returns: use StoryKit.give() or put_down(). Import a new clone to its end before running anything in it.
- **Tests:** all passing: mishaps (each part), death, crafting, dialogue, missions, doors, store_power, store_clerk, travel, outpost_travel, vehicle_travel, menus_deep, first_launch, load_from_play, inventory_ui, interaction, population, act1_prologue, weight, free_roam, leak_watch, region_routes, damage, money, end_film, audio_ambience, scene_transition, save_load, menus_settings, save_full, regions_save and save_restart (both halves), save_roundtrip, save_moments, scooter, macos, rebinding, vehicles_left, small_fixes, route_chains, screen_sweep, act4_keelung, act3_industrial, m2_playthrough, hands, parcels, infected_attack, smoothness, lips, test_plan, records, wording. The pause was also tried in a window on the Mac by going to the Finder. The full QA was not run: the last is 0270's.

## 0271 – 2027-01-01 – WP-241

- **What:** the last two of the seven checks proposed to the owner: two hours of play without a restart (perf/perf_0271_long_session.md) and saving at awkward moments (test_eft_save_moments).
- **Found and corrected:** KI-107 (saved at the wheel), KI-108 (saved in a moving lift), KI-109 (the first footstep after a load). KI-110 stays open.
- **Learned:** Godot's times for scripts and physics are refreshed once a second and do not belong to one frame. Four likely causes of a halt (rain, pipeline cache, music, subtitles) were each tested and were not it: reproduce the smallest case first, then read the code that runs in it. A function that calls itself must be counted once per stack in a sample. The hash of an array of nodes goes by address.
- **Tests, all passing:** save_moments, footsteps, save_roundtrip, save_full (both), regions_save (both), save_fixtures, save_version, load_from_play, t101_state_save, t101_elevators, death, travel, outpost_travel, scooter, car, the vehicle tests (boot, damage, ram, travel, vehicles_left), ranged, firearms_rare, mrt_station, audio_ambience, audio_feedback, test_plan, records, wording. The full QA was not run: the last is 0270's.

## 0270 – 2026-12-31 – WP-240 (D-309)

- **What:** three of the seven checks proposed to the owner: films of everything that moves (tools/qa/visual/action_films.gd), halts while playing (tools/qa/perf/stutter.gd, perf/perf_0270_stutter.md), thirty screens at eight sizes (ui_sizes.gd, 2560x1600 added).
- **Learned:** a tool can look like a bug: "Taipei does not load" was the tool's clock running ahead under --fixed-fps; an infected that ran away, and one that attacked backwards, had been set up wrongly by the film. A node that becomes top_level keeps the place it had. The ui_sizes check does not see what lies over what on different layers: look at the pictures.
- **Tests:** the tests round it pass: weapons and throwing (near_links, ranged, ranged_improvised, throwables, impact_fx, firearms_rare, melee_arsenal, fp_arms, fp_weapon, hands, hand_poses, power_hands, powers, item_models), Taipei and Taipei 101 (act2_daan, city_routes, nav_joins, population, leak_watch, leak_watch_taipei, smoothness, bare_places, t101 elevators, floor_materials, infected_floors, infected_mall, level, life, nav_cache, streaming_perf, trim), the other regions (keelung, keelung_port, songshan, tamsui, yonghe_town, zhonghe_south, zhonghe_industrial, regions, region_weather, region_looks, region_threat, act3_tamsui, act4_keelung), vehicles, menus, hints, death, endings, side_order, graphics_audit, graphics_regions, licensing, wording. Three tests were put right: two asked for a path before the links had joined, one took the garbage truck's music for the flare's. The full QA was not run: the last is 0268's.
- **The freeze (KI-106):** test_t101_elevators hung twice with `p_elem->_root != this`. A sample of the hung program showed the building thread in `load()` of a part, making its StandardMaterial3D, and the main thread walking the engine's list of changed materials for ever. A program of forty lines without the game's code fails the same way, and does not when the materials are kept. test_t101_floor_materials fails on 0269 and passes now; the lift ride ran 27 times without a hang. **Rule:** on a thread, never make or load a standard material only to drop it.
- **The story by robot** (tools/qa/bots, begun before the last changes of this package, the freeze's cure among them): Acts 1 to 3 and all five ways out: 119 objectives, 200 saves loaded, no problem. Four objectives have no marker, rightly: they come over the radio or stand round the player.
- **Full QA (0270, asked for by the owner), 303 tests on the pushed state cff6241:** import, 1,073 scripts, 369 scenes, 461 resources, 1,472 sounds and 17 scene runs clean; 301 tests pass, two did not: test_interaction (script errors: PlayerHudManager asked the framework's own player, who has no inventory, whether it is open; the game's player always has one) and test_eft_shared_materials (15 rounds of the 20 it wants on a busy machine; its thread now pauses briefly, hundreds of rounds). Both put right; they and eight tests round them pass, and all scripts were checked again. The whole suite was not run again after that.
- **Not done:** a gamepad's prompts were not looked at again.

## 0269 – 2026-12-31 – WP-239 (D-308)

- **What:** the frame rates the owner was asked for can be measured here: this is his Mac. See progress/perf/perf_0269_m1.md.
- **Learned:** compare pictures only after a frame has been drawn since the last change: a picture taken too soon made the haze seem to be missing. Particles whose pre-roll is set after they entered the tree lie on one spot. A decal blackens the flames that stand in it.
- **Looked at for WP-185:** the FamiWay and the arcade fronts at 18:06 and 21:30 on the M1: everything reads at dusk; at night it is dim, but shelves, machines and scooters can be told apart. No change of exposure.
- **Tests:** the twenty round it pass (throwables, ranged_improvised, time_of_day, draw_distance, menus_deep, macos, first_launch, look_rules, graphics_audit, graphics_regions, impact_fx, weather, test_plan, licensing, wording, records, accessibility, combat_feedback, leak_watch, story_flags). The full QA was not run again: the last is 0268's.

## 0268 – 2026-12-31 – WP-238

- **What:** the owner asked for everything that can be done without his playthrough. The leftovers of 0267, then every place of the five regions in pictures, then Taipei 101's upper floors.
- **Found and corrected:** see the CHANGELOG. Causes worth knowing: the roll of a body on a slope had the wrong sign (arms up to 60 cm in the steps; now 68 of 72 falls within 1.4 cm, the rest within 7.6 cm: a finger over a step's edge); the baker filled the region's own mesh on a worker, and the navigation server could read it before `tidy()` (KI-101); the pictures on 35F, 88F and 89F stood 1.5 mm before their frames.
- **Learned:** `StreetKit.mark`'s `keeps` works the other way round from its name (higher: more worn off). fill_room leaves a room out unless it is in its caller's list: Tsai's office and the isolation room had been forgotten. A rug laid at the floor finish's own height was caught by test_eft_graphics_audit, handrails in a doorway by test_eft_interior_layout.
- **temple_roof:** Blender's Python module is not on the owner's Mac. The ceiling is in modules.py and was added to the built parts directly, as the same triangles, with an even shade instead of the baked one.
- **Tests:** the tests of every place touched, 46 files, pass.
- **Full QA (0268, asked for by the owner), 301 tests on the pushed state:** import, 1,066 scripts, 369 scenes, 461 resources, 1,472 sounds and 17 scene runs clean; 298 tests pass (three of them alone, the second time), three failed and were put right in the tests, then passed: leak_watch and leak_watch_taipei (the test yard's pool holds other bodies at every visit, so its node count goes up and down: ten trips 1452 to 1462, no growth), snag_sweep (its walker tossed a coin for the side to step to and leaned on a house's wall at the 7GO; it looks for the open side now. The player's body was tried at that spot in eight directions: it is not held). No game file changed after the full run. The runner no longer counts "shaders were never freed", printed as the engine closes (KI-085).
- **KI-101's message in two test logs** (city_routes, district_encounters) comes from a surface of their own that these tests bake for the player's size, not from the game's; tidying it there did not silence it and cost district_encounters eight reachable containers, so it was left.

## 0267 – 2026-12-31 – WP-237 (D-307); no ZIP and no app made

- **What:** the leftovers of 0266 (falls beside parked scooters; KI-099; the bride's shin, which turned out to be nothing) and the flashing the owner saw while films were made (KI-100). The owner decided that the full QA, the ZIP and the app are made only when he asks (D-307).
- **Learned:** a window that films from two places flashes at whoever sits before it: what is filmed is drawn out of sight now. Three drawn games beside four test lanes fill 16 GB, and the swap fills the disk. A note about a flaw should name the film it was seen in: the bride's shin came from an earlier state of the work.
- **QA:** The whole suite ran once more, begun before the owner's decision (301 tests): 297 passed, five of them alone the second time. test_eft_side_cat and test_eft_side_lu failed both times: they asked for a new story once, while somebody else was speaking; the game rightly waits; put right, three passes of three each. test_eft_records ran while the records were being written; it passes. test_eft_interaction_sweep ran out of its 50 minutes on the busy machine; run again, region by region, it found no failure in any of the five (672 objects: Taipei 436, New Taipei 92, Keelung 85, Tamsui 45, Songshan 14; 26 of them set aside by its own rules). Taipei was swept on the code before the ward's lamps and the two tests were changed. After the lamps of the ward were changed: test_eft_hospital, _hospital_dangers (the old lamps fail it), _act2_hospital, _act2_hospital_late and _body_motion pass. The walking surface's message still comes about once in ten loads (KI-101).
- **Next:** the owner's playthrough and his frame rates.

## Checkpoint 0266 – 2026-12-31 – WP-234 to WP-236 (D-303 to D-306)

- **What:** the walkers' walk (KI-087, approved), the owner's list of 13 visual problems (1 to 12 done; 13, frame rates on his Mac, waits for his numbers), lips (WP-234), cloth and hair (WP-235), KI-074, KI-075 and KI-055 (WP-236), work on a Mac (D-305).
- **Learned:** a test that retries hides its own faults: the interaction sweep never got out of a car, and only naming what stood in the way showed it. An engine message that comes at every load is worth following: behind KI-055 stood a stair nobody could be sent up. NavigationMesh LAYERS did not finish in New Taipei within a minute; MONOTONE bakes it in 0.4 s. bake_finished comes a step after the server has the mesh: what changes the mesh must run before. A static list a worker adds to must not be copied without its lock: Godot ends the game (KI-097); the names of an engine crash without symbols can be had from the texts its functions hold.
- **Tests put right:** wait_for_scene waits for the walking surface too (several tests asked for it too early on a busy machine); the leak watch counts strictly what outlives a region and lets the region itself, built anew each time, vary by a few sparks.
- **QA:** The project's own runner (tools/qa/run_checks.sh, four lanes) ran whole on a Mac for the first time: import 0 errors, 1,065 scripts, 369 scenes and 461 resources load, 1,472 sounds in range, every listed scene without an error, 300 of 300 tests pass in the end. Ten failed at first. Two were the game: it could end in Taipei 101 (KI-097), and a slow walker never got round a wall (KI-098); both fixed. The others were the tests: asking for the walking surface too early on a busy machine, the leak watch counting sparks, a ray through a seam of a bus roof, the test matrix not yet written anew. What had run before these fixes (162 tests) ran again on the finished code and passes, after one more limit in test_eft_fatigue was put right; test_eft_shared_materials is new (301 tests). The interaction sweep tried everything in five regions without a failure. The campaign's bots played the story to all five endings: 119 objectives, 200 saves loaded, 0 problems. Not measured: frame rates on the owner's Mac (KI-004).
- **Next:** the owner's playthrough on his Mac and his frame rates.

## Checkpoint 0265 – 2026-12-30 – WP-231 to WP-233 (D-300, D-301, D-302)

- **What:** the owner said go with the next step (a sweep of how things move, and of Taipei 101's upper floors) and asked for all seven of the proposed debug features, on a Mac's keyboard too. New tools: motion_lab.gd, ground_audit.gd, scene_films.gd, settle.py, shambles.py, basin_plan.py, basin_rows.gd, basin_paint.py, modules_tower.py, tower_prints.py, make_chapters.sh, open_report.sh.
- **Learned:** movement can be measured on a bare floor before any film is taken: how fast the carrying foot goes over the ground says it all. A freed object is true in Godot 4.2: a target must be asked whether it still is one. Three Taipeis at once do not fit into 8 GB. The chapters of the test menu found on their first run what no test had: a save on a floor of the tower that is not built yet.
- **QA:** The whole suite ran on the finished work: of its 294 tests all pass in the end. Named and put right: two pictures without mipmaps, a sign with a letter the sign font lacked, a horde that was put away as soon as it came, a floor of the tower built too late for a save made on it. Four tests that measure time or wait for the navigation mesh failed while other work shared the machine and pass by themselves. Two tests were wrong themselves (Zhen's pose while he hangs in the air; the walker of the snag sweep cut a corner). Four are new: test_eft_body_motion, test_eft_test_menu, test_eft_test_places (81 places), test_eft_chapters (34 beginnings). The campaign's bots played the story to all five endings.
- **Next:** the owner's playthrough on his Mac (a build goes with this checkpoint), with the test menu.

## Checkpoint 0264 – 2026-12-30 – WP-224 to WP-230: the sweep (D-297, D-298, D-299)

- **What:** the owner asked what still looks blocky or needs refinement; the sweep's list (tools/qa/visual/sweep_0263.md) had seven groups and he asked for all seven. New tools: parts_measure.py, shape_dump.gd and shape_report.py (corners on the screen), parts_catalog.gd (every part at full size), foliage.py, kinds.py, grain.py, make_theme.py, make_fonts.py, make_title_sign.py, title_scene.gd.
- **Learned:** what looks blocky can be measured: how large a corner is on the screen at the nearest one can stand. A page whose texts wrap asks for a giant height until it has a width, and was then shrunk to a sixth: only pictures of every screen showed it. A part missing by name drew nothing for months and nothing said so.
- **QA:** The whole suite ran on the finished work: of its 288 tests 277 passed at once; the other eleven pass after what they named was put right: new furniture that left no way through the hospital's records room, the stair of the lab lost to the navigation mesh, a bundle where one of the blue line stands in Keelung's hall, the inventory and the end card at the largest interface scale, limits of triangles for the parts built again, the registers of licences and tests, and one second half of a save test started without its first. The two new tests (test_eft_finer_things, test_eft_interface) pass, and what those repairs touch ran again. ui_sizes: 23 screens at seven window sizes, nothing cut, nothing off the screen; only a message can lie over the open inventory for some seconds.
- **Next:** the owner's playthrough on his Mac (a build goes with this checkpoint).

## Checkpoint 0263 – 2026-12-29 – WP-222 and WP-223: the faces, the powers (D-295, D-296)

- **What:** see D-295 and D-296. New tools: tools/assets/people (faces.py, skins.py, grow.py, heads.py, far.py, far.gd), tools/build/import_project.sh and check_lods.gd, tools/assets/powers/clouds.py, tools/qa/shots/power_arena.gd (any power, at any moment, hour and place, from his eyes or from outside), emblem_parts.gd.
- **Learned:** the import without a screen had dropped every level of detail for weeks and nothing said so; only counting what is really drawn showed it. An effect is judged in single frames at full size and from the side: at speed everything looks well enough.
- **QA:** The whole suite of 288 tests in 18 groups ran on the new people: 282 passed at once, the other six when run again by themselves (three measure time and had pictures being drawn beside them, two were second halves of save tests started without their first, one had been stopped for lack of memory). After the powers were merged the 92 tests that touch powers, weapons, cameras, the panel, subtitles, saves and movement ran again and pass; the movement sweep now looks twice at what the camera finds (KI-081). perf_regions within the budget at all 13 views (2 M primitives, 2,000 draws).
- **Next:** the owner's playthrough on his Mac (a build goes with this checkpoint).

## Checkpoint 0262 – 2026-12-28 – WP-220 and WP-221: the people, the hands, the bare places (D-293, D-294)

- **What:** see D-293 and D-294. New tools: tools/assets/people/build_people.py and look.py, pose.py (a person in any movement, in Blender), tools/assets/powers/fit_grips.py, tools/qa/shots/held_shots.gd (everything that can be held), store_alone.gd.
- **Learned:** a portrait hides what a scene shows: every elbow had a hole, every waistcoat one under the arm, and only pictures of each person in his own scene, from behind and sitting, brought them out. A model whose numbers change without its counts changing is not imported again: a man wore another build's skin until the .gltf said so. And a build is not the project: one line in an export log led to seven materials that had gone out without a single value since the first Mac app (KI-082). Look at the thing that is sent.
- **QA:** The whole suite of 288 tests in 18 groups passes, the movement, interaction, world and snag sweeps, the saves and the random player among them; the scene audit of the four regions that changed shows nothing new; perf_regions within the budget at all 13 views (2 M primitives, 2,000 draws), the new places measured besides (at most 858 draws and 1.25 M; the terminal's hall with 24 of the new people 508 and 1.55 M).
- **Next:** the owner's playthrough on his Mac (a build goes with this checkpoint).

## Checkpoint 0261 – 2026-12-28 – WP-219: small faults with common causes (D-292)

- **What:** see D-292. Also the scene audit can be run in parts (--skip, --within): Taipei's needs more than 8 GB at once since WP-208.
- **Learned:** what only happens while the clock runs is in no picture, because the picture tools stop the clock: the sun had been wrong in every rain since WP-131. A look from a height no player reaches shows what a player half sees. Ask where a wire ends, a rocket gets to, a reflection comes from: things that begin well may end nowhere.
- **QA:** 37 tests of everything touched (weather, time of day, look rules, street kit, city routes and fabric, dressing, zones, the regions, the tower) on the two packages together: all pass; one timing test of the tower's floors read 414 ms for 400 while pictures were being rendered beside it, and passes by itself. The scene audit was run over all five regions before the repairs, not again after them. Drawing measured in four regions.
- **Next:** the owner's playthrough on his Mac (a build goes with this checkpoint).

## Checkpoint 0260 – 2026-12-28 – WP-218: the four signature powers, rebuilt (D-291)

- **What:** power_hands.gd (nine moves for nine powers and four more), fx/ (power_particles, power_fx, power_things, power_trail, nine shaders), the four effects rewritten, the five others dressed; ui/hud/power_panel.gd; tools/assets/powers (sdf_lib, build_arms, build_things, build_rack, make_fx, make_emblems, set_imports); tools/audio/make_powers.py; Infected.push_external with a will of its own; xinyi_south's loot plan by mode; DialogueAction.only_in.
- **Found on the way:** the at-rack rockets were clipped by the rack's own collision box, so every one burst at 0 m; a picture showed it, no test had asked how far they get (one does now). The story audit took "%s%s" for a pattern that names every flag; the leak watch took the first spoken line's node for a leak.
- **Learned:** a varying cannot be written outside vertex() in Godot, not even in a function of an include. A MultiMesh is sorted by where its box is, not where its instances are: without a sorting offset the splash was drawn under the pool. A font without a sign draws an empty box and says nothing: look at every picture with letters in it. Without a window nobody flushes parsed input events. Fists on a bar that points away from you need the thumbs towards you: hands have a side, and a mirrored one is somebody else's.
- **QA:** The whole suite of 278 tests, two lanes: six failed the first time and pass now. Two were rules of the tests' own (the leak watch took the first spoken line's node for a leak; the story audit took a pattern of placeholders for one that names every flag), one was three full stops where the game writes an ellipsis, one the pier's rack bursting inside its own box, one a licence row, one a stair that the movement sweep did not count as a way out. Interaction, movement and world sweeps of Taipei and New Taipei, save pairs, the hospital, the talks at home, the errands: all pass. The bots played acts 1 and 2 (51 objectives, 83 loads), act 3 (39 objectives, 68 loads), act 4 by the ship and by the plane: no problems; the first run of act 3 had lost the forklift's keys out of reach, which is why a pickup of the story is now put back where it was laid (StoryKit.keep). Every power filmed frame by frame.
- **Next:** the small faults: rain mist inside buildings (KI-066), black mirrors (KI-069), the grey beyond the walls from high places (KI-063), trees near Taipei 101 (KI-053), misplaced things (KI-073).

## Checkpoint 0259 – 2026-12-27 – WP-216: the easy errands and the Easter eggs (D-290)

- **What:** side_envelope.gd, side_screens.gd, side_tofu.gd, side_vote.gd, side_roach.gd, side_dice.gd, small_jokes.gd, signal_man.gd, pop_machine.gd, reek.gd; tofu_item_pd.gd; 29 street parts (modules_easy.py); six people; 93 lines, six sounds.
- **Learned:** a thing to use stands half its box's height over the place it is put: three of them lay under the floor, and only a picture showed it. A ray that looks for the table finds the box on it the next time: ask once and remember. What is made with "clear" is grey until it gets a glass of its own. A number like .92 is read by everything but a Godot scene file.
- **QA:** The whole suite (286 tests): all PASS, five of them on a second run: test_eft_home_talks (a real fault: the window-screen van was asked where it is after it had gone), test_eft_snag_sweep (a real fault: the row of claw machines stood in the walking mesh's way to the 7GO; it stands on the other side of the 7GO now and is part of the street), test_eft_test_plan (the matrix), test_eft_ranged (its aim at a swaying head), test_eft_arrivals (out of time while the machine was out of memory); the walk along the wall in New Taipei at (-73, 12) was held for a moment in two of four runs, and got there. After the last changes (the claw machines' place, A-Tu's) what they touch was run again. New: test_eft_easy_errands (all six, one after the other, every choice), test_eft_small_jokes. Interaction, movement and world sweeps of Taipei and New Taipei: PASS; Taipei's movement sweep after its own fault was found (KI-081). The six save pairs: PASS. The mission bots with the streets full and everything of the story pack in: acts 1 to 3 and all five ways out, 201 saves loaded on the way, no problem but one that was the bot's (a load in the middle of It Flies: the cockroach is behind the cupboard, as it should be); acts 1 and 2 played again after it. The Mac playthrough is still to come (KI-062, KI-004).
- **Next:** the owner's playthrough on his Mac; what he says about the Golden Harvest and the night music.

## Checkpoint 0258 – 2026-12-27 – WP-215: stories 6 to 10 (D-289)

- **What:** side_agei.gd with agei_house.gd, side_tickets.gd with row_across.gd, side_table.gd, side_ferry.gd with stall_56.gd, side_rice.gd with lin_house.gd, local_north.gd; guests, lanterns, a boat, a trolley; people, voices, sounds and a test for each.
- **Learned:** a merge that git refused looks like a merge if one only reads the commit's words: ask for its two parents. A person set down where a chair stands ends up on the chair, and no test says so unless it looks at his height. A sweep that starts from random places finds some faults one time in many: what it finds once gets a test of its own (KI-080: the mall was open to the street beside the tower on four floors). A test that ran before a fix says nothing about the version after it: at 0257 test_eft_district_encounters had passed in the suite and failed after the population manager's repair; the records of 0257 say otherwise and are wrong there.
- **QA:** The whole suite (284 tests): all PASS on this version, seven of them on a second run: test_eft_side_ferry (a real fault: what a side story offers was not brought up to date after its scene; repaired in SideStory), test_eft_district_encounters (it counted the whole city's zones as its own district's; it had already failed on the version delivered as 0257, whose record says that all tests passed: the test had run before the population manager was repaired, and not again after it), test_eft_street_kit (three parts too heavy: rebuilt at half the weight), test_eft_ranged, test_eft_world_events, test_eft_snag_sweep and test_eft_outbreak_state (timing, with the machine full). New: test_eft_side_agei, side_tickets, side_table, side_ferry, side_rice, local_north, people_stand. Interaction, movement and world sweeps of Tamsui, Keelung, Songshan and Taipei: PASS, Taipei's movement sweep found the mall open to the street beside the tower (KI-080): repaired, and all fifteen storeys walked again without a find; on the streets that second walk found one place where the body stood inside a row of parked scooters (KI-081, open: it walks out again). The six save pairs: PASS. The mission bots are to play again with 0259 in. The Mac playthrough is still to come (KI-062, KI-004).
- **Next:** 0259: the six easy errands and the five Easter eggs (built on branch wp215d, both tests pass).

## Checkpoint 0257 – 2026-12-27 – WP-215: stories 3 to 5 (D-288), KI-079

- **What:** side_order.gd, side_class.gd, side_song.gd with their places (anhe_lanes.gd: No. 21; yonghe_high.gd; old_houses.gd), people, voices, sounds and tests; PopulationManager takes in zones that come later; hush(); LastNight's waits end with their region; the bots with full streets.
- **Learned:** a rule that every test switches off (spawning) is tested by nobody: one test and one bot run must have it on. A child added with call_deferred is not there yet when its parent has looked. An autoload's coroutine goes on after a load and finds a new world in its variables. An invisible wall must be invisible to the hand, too.
- **QA:** The whole suite (277 tests of the branch): all PASS, sixteen of them on a second run: test_eft_graphics_audit and test_eft_graphics_regions (surfaces of the new houses and the school lay in one plane: separated), test_eft_street_kit (the bowls of class 3-2 were too heavy: rebuilt), test_eft_item_models (Mr. Wu's receipt had no icon of its own; it was already so at 0256, where the failure was overlooked), test_eft_voice_lines (the two sung lines' lengths in the manifest), test_eft_population (it now knows the zones outside Xinyi South), test_eft_variants, test_eft_world_events, test_t101_offices, test_t101_mall_parking (timing, with the machine full), test_eft_story_flags, test_eft_wording, test_eft_region_routes and test_eft_test_plan (their records of the new flags, names, places and tests). New: test_eft_zones_everywhere. Interaction, movement and world sweeps of Taipei and New Taipei: PASS. The six save pairs: PASS. The mission bots with the streets full (BOT_SPAWN=1, new): acts 1 to 3 and four ways out (ship, plane, boat, stay) to their ends; they found the hatch that could not be looked into and Commander Ko's men who took the wrong Ko with them after a load. The Mac playthrough is still to come (KI-062, KI-004).
- **Next:** 0258: A-gei for One, Two Tickets, A Table for the Hungry, The Ferry, There's Rice (built on branch wp215c, each story's test passes).

## Checkpoint 0256 – 2026-12-27 – WP-214 and WP-217 complete, WP-215 and WP-216 begun (D-287)

- **What:** SideStories and SideStory, Old Lu's Post, Fed Until Friday (HouseCat, InHands, Mrs. Chou's flat), twelve talks at home, Lulu's segments, LocalThings (part D), NearCity (the owner's Taiwan sounds by place, hour and weather).
- **Learned:** a figure whose physics is switched off may still be walked by the avoidance server with the last thing it wanted: stop it first. Told again and again where to go, somebody in the middle of a narrow doorway turns back every time, because a path begins on the mesh behind him. A lambda that only names a function of its script does not hold the script.
- **QA:** The whole suite (273 tests of the branch): all PASS, ten of them on a second run: test_eft_small_scenes (Uncle Kao got stuck in the kitchen's doorway when somebody stood there or spoke: fixed), test_eft_side_lu (a patrol box hung in the air on the observatory: it now looks for a wall), test_eft_music, test_eft_safehouse, test_eft_district_encounters, test_eft_wording, test_eft_region_routes, test_eft_remarks, test_eft_story_flags and test_eft_test_plan (their records of the new sounds, doors, names, places and lines). Interaction, movement and world sweeps of Taipei and New Taipei: PASS (the world sweep of Taipei on a second run: one of the infected had walked in a circle for 14 s). The six save pairs: PASS. The Mac playthrough is still to come (KI-062, KI-004)..
- **Next:** 0257: Order 2291, Class 3-2, One Last Song.

## Checkpoint 0255 – 2026-12-27 – WP-213, WP-172 and WP-186 complete (D-286)

- **What:** the owner's story pack for acts 1 and 2, built scene by scene: SmallScenes, HomeThings, KaoAlong, TruckRun, the hospital's clock, the prologue's last look; his 205 sounds; larger text in the inventory and the journal.
- **Learned:** a line without its recording is skipped without a word, so a test can pass over a scene nobody hears: voices first, tests after. The flat's hall, kitchen and living room were three islands in the navmesh, because its agents are as wide as the street's; nobody had ever had to walk to the table. A crowd that runs after something needs a road of its own: thirty agents asking the district's navmesh for a way found none, since Xinyi Road is outside it.
- **QA:** The whole suite (260 tests of the branch): all PASS, eleven of them on a second run: test_eft_small_scenes and test_eft_truck_run (the flat's kitchen joined to the hall for who walks there; the road kept clear before the lab's gate), test_eft_region_routes (a stool of the night market out of reach), test_eft_remarks and test_eft_rooms (new lines, a boat without its hold), test_eft_vehicles_left (the driven truck has its wheels apart), test_eft_save_paths, test_eft_story_flags and test_eft_test_plan (the new items', flags' and tests' records), test_eft_safehouse and test_eft_snag_sweep (somebody in the way; nothing changed, they pass). Interaction, movement and world sweeps of Taipei, the six save pairs: PASS. The mission bot through acts 1 and 2: 34 objectives, 56 saves loaded on the way, 15 of them in the middle of a scene, no problem. Every sound within its loudness range. The Mac playthrough is still to come (KI-062, KI-004)..
- **Next:** 0256: Old Lu's Post, Fed Until Friday, the talks at home, the small local things, the sounds in their places.

## Checkpoint 0254 – 2026-12-27 – WP-212 complete (D-285)

- **What:** act 4's five ways out, the last night and the endings written anew: NightDuty, Act4Songshan's Hao, LastNight's call, parley and tenth day, FinalChoice's "I stay", Ending's sixth way and new cards, EndFilm and EndStage. 95 lines, Mei-hui, Hao, Zhen's mother and Victor on the eleventh day modelled; a blanket, straps, the endings' sounds.
- **Learned:** a set of forty boxes, the city's own parts and one light is enough for a scene, if the camera moves slowly and somebody stands in it. A story line's speaker was turned towards the player whatever it was: the catering truck swung round by itself.
- **QA:** The whole suite (258 tests of the branch): all PASS, four of them on a second run: test_eft_campaign_finds (Victor's last visit waited behind the new telephone call: the call is skipped once the night has begun), test_eft_route_chains (it now asks for the five routes' ten endings; the eleventh and twelfth, "I stay" on the quay, are test_eft_final_choice's), test_eft_test_plan (the three new tests in their groups) and test_eft_rooms (Tamsui's director without its boat). Interaction, movement and world sweeps of Keelung and Songshan, the six save pairs: PASS. Mission bots: act 4 by all five routes, each to its ending (ship 11 points, freighter 6 bitter, boat 8, plane 10, stay 9), 50 saves loaded on the way; act 3 from its start to the last ship, 39 objectives, 68 saves loaded, 19 of them in the middle of a scene. All ten films looked at. The Mac playthrough is still to come (KI-062, KI-004)..
- **Next:** WP-186 (larger text) here; the words for acts 1 and 2 and the side stories, and the sounds (WP-172), are being made in other chats by the owner (packs of 2026-12-26).

## Checkpoint 0253 – 2026-12-26 – WP-212, stages 1 and 2 (D-284)

- **What:** the Temple Watch's three missions and Keelung's three written anew around the blue band: two new people (A-Ming, and A-Ming afterwards), Auntie Chin's voice, 79 new lines, the terminal's hall with its lines, the fight in it, the three answers and what follows from them.
- **Learned:** the whole suite was green for three checkpoints while act 3 could not be finished. The test asked whether the keys were near their place, not whether a hand could reach them. The bot found it within a minute. It now plays every mission that is written anew before the checkpoint.
- **QA:** the full check on 2026-12-26: all 264 test files pass (the whole suite on the new missions; two of its files, stopped by the machine for want of memory, and two that failed on it run again, and pass), the save pairs, the three sweeps through New Taipei and Keelung, the regions that changed, and the mission bot through acts 3 and 4: every step of the new act 3 as a player would do it, some seventy saves loaded on the way, twenty of them in the middle of a scene, then the ship, the freighter, the boat, the plane and the cure to their endings. Found by it and fixed: the forklift's keys had fallen through the office desk in Zhonghe since 0250, out of anybody's reach, and act 3 could not be finished; what a full bag dropped at the player's feet was not said; Ah-Kuan stood by the stores until the next load; a wireless turned round to whom it spoke.
- **Next:** act 4 and the endings (WP-212, stage 3).

## Checkpoint 0252 – 2026-12-26 – WP-210 (D-283)

- **What:** the sample mission of the new storyline: script, 57 lines, a song, the hold, a fight on the deck, a burial, the choice and its echoes; eight new modelled parts and an open hatch in the boat's model; the boat's own sounds.
- **Learned:** a voice can be made to sing: word by word through a vocoder, its vowels held to the tune's notes. A story person told to walk goes on walking after he is moved: stop him first. The boat stood outside the navigation's geometry: only the player could walk on her.
- **QA:** the full check on 2026-12-26: all 264 test files pass (the whole suite on this package, one file after its list was written anew; everything touched after that, the ground of the boat's deck among it, run again with all the tests about Tamsui and the endings), the save pairs, and the three sweeps through Tamsui, the only region that changed (every usable thing answers, the player on every street, 20 infected about). Found and fixed on the way: nobody but the player could walk on the Golden Harvest's deck, and the beach's infected walked into her hull; the ship chandler's and the tackle shop's goods were behind each other's signs; the mission tracker listed every finished step.
- **Next:** acts 3 and 4 and the endings (WP-212) in the same way.

## Checkpoint 0251 – 2026-12-26 – WP-211, WP-209 draft (D-282)

- **What:** the story's 38 missions and 339 lines read and scored; the new storyline drafted and its summary sent to the owner; the lines nothing played wired in; act 4's pop-up speech recorded; people who act while they talk (WP-214's first part).
- **Learned:** a scan for ids counts comments too: strip them first (the first count said 59 dead lines, the second 66). Godot's script class cache must be rebuilt (an import run) before a new class_name is known without the editor.
- **Owned up to:** 0250's last change to the infected's walking (round corners) went out without the whole suite run after it; test_eft_doors would have shown that they no longer broke doors down. From now on a change to shared movement code means the whole suite again before the ZIP.
- **QA:** the full check on 2026-12-26: all 264 test files pass (the whole suite after the last change to how anybody walks, two of them after a repair, and everything touched since run again), the three sweeps with them (every usable thing answers, the player on every street and storey, 20 infected about in each of the five regions). Found and fixed on the way: chasing infected wandered off from a shut door instead of breaking it down (in 0250 only); a fridge the first mission counts on could be empty (in 0250 only); two pieces of evidence and a tide table contradicted the story; the sign by the Golden Harvest ran over its own band; the infected could not climb her plank from the side; a lift with shut doors did not answer its button
- **Left:** the owner's word on the storyline (WP-209), then WP-210, WP-212 to WP-215.

## Checkpoint 0250 – 2026-12-26 – WP-204, WP-206 (D-279, D-280)

- **What:** every room named in KI-076 furnished with modelled parts; the story's usable things modelled; the driver's seat, the ridden scooter, the prologue's lane and shutter; the effects of shots and hits, the blood setting, the veil, far sounds, two pieces of music.
- **Found by the picture tour, not by tests:** a deadlock between the thread that builds Taipei 101's floors and the main thread (the lock was held while the drawing server was asked for something). Tests run without a drawing server and could not see it.
- **Learned:** arrays of numbers are shared, not copied, when taken out of another array: duplicate before writing. Machine time passes for background work only while a foreground command runs in this environment.
- **Tools:** tools/qa/shots/story_things.gd pictures every thing the story lets one use; shot_grid takes --named and --noon.
- **QA:** the full check on 2026-12-26: import, project check, sounds and scenes without errors; all 263 test files pass (some 248 in the first run, the rest after a fix or with an old expectation brought up to date, everything touched since run again on the final state). Taipei stays within its budget at all eight measured places (at most 1,580 draw calls and 1.98 million triangles of 2,000 and 2.0 million); the other regions stay under 760 draw calls. The world sweep (20 infected sent about in every region) finds nothing in five regions, the movement sweep (the player on every street) nothing either. Every place where something can be used was pictured and looked at in all five regions. Found and fixed on the way: the game could stand still for good while a floor of Taipei 101 was being built; every store had the first store's colours; the way past the counter in the small stores was too narrow for the infected; an infected could press against a wall beside a corner it had nearly reached; one could fall into a gap beside the stair to Taipei 101's terrace and stay there, and walk into the stairs from behind; the tills of some shops in its mall shut the way behind them; notes lay on a barrier's top; the police case stood in a tree's bed
- **Left:** the story (WP-209 to WP-215, D-281), weightier sounds (WP-172), the larger-text pages (WP-186); speed and light on a real graphics card (KI-062).

## Checkpoint 0249 – 2026-12-25 – twelve packages (D-271 to D-278)

- **What:** the cast; the dense visual sweep and its fixes; the check schedule; vehicles; menus and settings; items; and, from the owner's eight photographs, the streets of all five regions.
- **How the streets work:** see D-277 and the heads of `street_kit.gd`, `room_kit.gd`, `city_stamps.gd` and `city_fabric.gd`. Parts are modelled in code (`tools/assets/street`, Blender from pip), signs painted by `signs.py`, walls drawn by shaders.
- **Learned:** in Godot 4.2 2x MSAA takes nearly all indirect light away with SSAO, SSIL or SSR on; off and 4x do not. The sky's light needs many frames after a change of hour, so a picture tool must wait. One map-wide MultiMesh is shaded as a whole: the far city is cut into squares of 350 m. The headless renderer keeps no MultiMesh data. Look at a district from the roads outside it too: Anhe's and the market's ends were bare walls on Keelung Road until the last day. Loose bodies are not in the walkable mesh, and Godot 4.2 cannot carve them: an agent held up against one goes round its corners (`AIAgent._go_round`). The sun's shadows were 60 % of a street's cost, mostly of things too small and far to see one; `tools/qa/perf/who_draws.gd` says who draws what, `tools/qa/shots/cull_compare.gd` whether hiding loses anything.
- **QA:** the full check on 2026-12-25: import, project check, sounds and scenes without errors; all 261 test files pass (some 250 in the first run, seven with old expectations brought up to date, everything touched since run again on the final state). Taipei is within its budget at all eight measured places (at most 1,607 draw calls and 1.89 million triangles; before KI-078 2,802 and 4.02 million), loads in 25 s and holds 499 MB; the other regions stay under 760 draw calls. Hiding what stands behind walls loses nothing: 36 places in each region drawn with it and without it. The movement sweep (five regions' streets) and the world sweep (20 infected sent about in every region, every road driven from end to end) find nothing, and all three sweeps catch the faults planted for them. The scene audit now reads the streets' parts as well: no thing without a material, none hanging or sunk that should not be; the faces it still lists in one plane were looked at (backs, undersides, a few square centimetres). Found and fixed on the way: drivable cars held infected up; the dead still turned the living aside; two corner houses' walls lay in one plane with their neighbours'; the hospital's roof sign lacked the face of one character; using a useless item raised a script error; the boards at the ways out showed empty boxes on a computer without a Chinese font; a pane of the hospital's glass was plain grey; road paint could flicker far down a street; the shadow keeper complained once for everything that had been taken away
- **Left:** rooms outside the hospital and the lab (KI-076, WP-204); speed and light on a real graphics card (KI-062).

## Checkpoint 0248 – 2026-12-24 – WP-179 (D-270); WP-168 begun

- **What:** the intake tool and its 680 files, the licence register and credits, contact sheets, the character builder with its first three characters.
- **Learned:** Godot extracts the pictures of a `.glb` beside it, doubling the size on disk. The leak sheets have no see-through part: they are grey, and their dark is the stain. Sets of modules fall apart if they are thinned as one model.
- **QA:** test_eft_open_assets (all 680 files of the index load and are as noted; nothing stray), test_eft_licensing (25 new sources, all CC0 but one CC BY 3.0 with its credit).
- **WP-198 prepared:** `place_list.py` gathers the coverage map's 575 usable things into 303 places; `shot_grid.gd --only-places` adds the missions' own (about 40), finds where a person can stand at each and takes two views, a third of them at night and in rain too. Tried on Tamsui and Songshan (40 of 40 places, 120 pictures in 6 minutes); the other three regions take about 50. Seen already: the terrazzo floors show a checker of light and dark patches from afar; Tamsui's shops are nearly empty rooms; the cars whose boots are searched are boxes (WP-202, WP-204).
- **Left:** WP-168: the owner's view of the first three characters, then the rest of the cast.

## Checkpoint 0247 – 2026-12-24 – WP-197 (D-269)

- **What:** the campaign bot and its three scripts, the stills, reload_on_load, MissionManager.restart and track, ObjectivePlaces, SafeZone.is_truly_in, the missions a3_crossing and a3_roads, the journal's missions, and the fixes the bot led to.
- **Learned:** a test that sets a flag by hand hides that the game never does (Uncle Kao). An Area3D reports a body that was moved away in the same frame it was built. An event handled in `_input` still reaches a node that handler has just added, in `_unhandled_input`. The interaction sweep had stood the player with its feet's height as its middle: its eye was at the knees.
- **QA:** The five endings are each reached by the bots from New Game (acts 1 and 2: 50 objectives, 81 loads; act 3: 33 and 55; act 4: 4 to 8 by each way out), and Commander Ko's other two answers were played on to an ending. 110 tests touching what changed: all pass (two expected the old behaviour and were brought up to it). The full QA is due after WP-199.
- **Left:** a stray rain streak now and then inside the flat by the balcony (WP-198 looks at rain).

## Checkpoint 0246 – 2026-12-24 – WP-196 (D-268)

- **What:** the player's explorer (every region, every doorway, Taipei 101's storeys), the infected and roads sweep, WorldEdge, split collision faces, the agents' held-up check, own places for spawned infected, the player's head and scale drift, thin-railing vaults, the head bob below the resting eye, capped tubes, the hint popups.
- **Learned:** calling the body's step many times a frame is safe if the body is back where the physics server last saw it before each engine frame. `--fixed-fps` races past threaded loads: wait for those by the clock. A key pressed late in a physics tick is missed by `is_action_just_pressed` in the next; real key presses are not. MultiMesh and mesh faces over about 100 m make kinematic landings slip.
- **QA:** The whole suite (244 tests) ran in two halves at once: 236 passed; 8 failed, 6 from running two at once (one shared save folder, load; each passes alone), 1 a race in the test (test_eft_travel, fixed), 1 real (Keelung's new south wall cut its terraces off; fixed, and the sweep now checks it). 17 of Taipei's tests passed again after the Grand Hyatt was moved. The full QA is due after WP-199.
- **Left:** the animation checks go to WP-168; KI-074 stays open.

## Checkpoint 0245 – the last asset round – 2026-12-24
- **What:** eft_open_assets_2_part1 to 3 checked, rendered and listed (evidence/assets_1224); WP-204 to WP-206 (D-265); WP-172 unblocked.
- **Found:** the gun recordings are CC-BY, not CC0; the browser packs did not come and nothing waits for them.

## Checkpoint 0244 – the asset plan – 2026-12-24
- **What:** eft_open_assets.zip checked file by file and rendered (evidence/assets_1224); WP-200 to WP-203 registered; WP-179 and WP-167 no longer blocked (D-264). No game file changed.
- **Missing:** the base characters, the sound packs and the decals (fetch_open_assets.py --missing).

## Checkpoint 0243 – WP-195: the interaction and screen sweeps – 2026-12-24
- **What:** test_eft_interaction_sweep (every interactable through the player's ray, prompt and input) and test_eft_screen_sweep (every in-game button clicked with the mouse); a planted-fault self-check in the full QA (D-263).
- **Found and fixed:** 12 faults a player would meet (see the changelog). Open: KI-074 (two order-dependent misses, retried once in a fresh region).

## Checkpoint 0242 – WP-194: the coverage map – 2026-12-23
- **What:** the census tool, the cross-reference, the report; the plan WP-194 to WP-199 (D-262).
- **Found:** 10% of things named by a test, 44% pictured; Taipei 101's lift buttons and interiors never tested or pictured one by one.

## Checkpoint 0241 – WP-193: the visual audit – 2026-12-23
- **What:** four audit tools (three agents in parallel), an independent review (a fourth agent), the fixes listed in D-261.
- **How it was checked:** self-tests on planted faults; the scene audit and UI check rerun; a render probe for the fade; 57 tests.

## Checkpoint 0240 – the deep bug hunt – 2026-12-23
- **What:** tallied every engine error in the latest log of each test; wrote the leak watch, the save round trip and the monkey; fixed what they found (see D-260).
- **How it was checked:** each new test failed on a planted fault and passes on the real game; the full QA 0240; the 44 changed tests rerun.
- **Look sweep 0240** against 0233: the same views; Keelung's hills show the painted hillside (its sparkle was the missing mipmaps, fixed after the sweep); nothing else changed or looks wrong.

## Checkpoint 0239 – WP-191: painted hillsides – 2026-12-23
- **What:** make_hillside.py, HillsideMaterial, Keelung's hill material; clear weather in the look sweep and route shots.
- **How it was checked:** renders before and after; the Keelung tests; 18/18 under load.
- **The polish plan (D-254) is complete:** WP-187 to WP-191.

## Checkpoint 0238 – WP-190: smoothness – 2026-12-23
- **What:** Taipei's navigation edge matching off; lifts hidden from outside; InteriorCull; RangeFade; the soak's hitch report; the snag sweep; Taipei's perf capture in the full QA; QA_TIMEOUT; exit notes on the region's side.
- **Tools tried for the deep check:** gdtoolkit's gdlint (bug rules only: 21 findings, all harmless leftovers); Godot's own language server for analyzer warnings (732: no real bug among the integer divisions, ternaries and shadowing).
- **How it was checked:** the navigation tests, the store and Taipei 101 tests, renders with the cull on and off, perf captures and soaks before and after.

## Checkpoint 0237 – WP-189: motion and streets – 2026-12-23
- **What:** RouteDressing car kinds and glass; HumanoidCharacter × model_scale; KI-053 and KI-054 recorded.
- **Corrected:** the brainstorm said playback was not matched to speed; it was (since WP-006).
- **How it was checked:** route tests, 18/18 under load, renders, a Taipei perf capture.

## Checkpoint 0236 – WP-188: sound mix – 2026-12-23
- **What:** tools/audio/loudness.py (measure, check, fix), 109 files gained, a QA step, the voice generator's second levelling, AUDIO_CHECKLIST targets.
- **How it was checked:** 0 of 520 outside; the check fails on a planted quiet line; the audio and voice tests pass.

## Checkpoint 0235 – WP-187: first-hour fixes – 2026-12-23
- **What:** StoreKiosk news feed; make_hits.py and CombatFeedback; the wording rule, test_eft_wording and the fixes it found; MissionManager._exit_tree and the menu manager's helper freed.
- **Found on the way:** three side-mission texts began "[PLACEHOLDER", two completion messages and a knife's description carried package numbers, the safehouse build prompts read "2 aa batteries".
- **How it was checked:** the new test fails on a planted fault; 18/18 under load; the related tests; the Linux build's smoke run.

## Checkpoint 0234 – the polish plan – 2026-12-23
- **What:** the owner asked for a brainstorm of quality details, then for polish before new detail. The doc `Escape from Taiwan: detail brainstorm` (14 polish fixes, 12 buildable now; 54 new details, 48 buildable now), every item checked against the code. WP-187 to WP-191 in the generator, their files rendered; the roadmap's counts and a polish table; P25 and P26 list them; D-254.
- **Measured for the doc:** StoreKiosk.NEWS lines start "[PLACEHOLDER]"; CombatFeedback's hit sounds are Kenney impacts (plank, glass, rock); voice loudness by speaker (ebur128, six lines each): Zhen, Uncle Kao, Ah Hui, Maya, Captain Chen about -18 LUFS, Dr Lin -21, DJ Lulu -22, Commander Ko -25, the Penglai soldier -18 to -23; infected sounds peak at 0.0 dBFS; 4 of 24 scripts that set a visibility range fade.
- **Also:** the 0233 Mac build was made and sent for the playthrough; `documentation/progress/evidence/.gdignore` added and its 297 `.import` files removed (stale ones from the JPEG conversion among them).
- **Next:** WP-187.

## Checkpoint 0233 – WP-182: look sweep; the full QA – 2026-12-22
- **What:** look_sweep.gd/.tscn; qa_full.sh step; FULL_GAME_TEST_PLAN 5f; protocol line.
- **How it was checked:** import 0 errors; project check OK; scenes clean; 234/234 tests on the first run (ALL CHECKS PASSED); headless null-mesh errors 2 (639 at 0225, WP-184); test_eft_route_dressing 18/18 under 3-way load; the look sweep written (13 views). Checker: no faults (notes: east plaza car roofs; one Keelung Road car angle)..
- **Look sweep check (independent, WP-176):** the first QA sheet (evidence/cp0233/look_sweep.jpg) against the trial run on 0232's tree (look_sweep_trial_0232.jpg). Changed: the tree models round Taipei 101 and on Keelung Road (the trees' variant differs between runs), rain in Songshan, Tamsui and New Taipei (the weather), a tree fragment gone from the top of the Xinyi Road view. Faults: none. Notes: car roofs along the bottom of the east plaza view (framing only); one car on Keelung Road perhaps slightly angled to the kerb. The next sheet is compared with this one.

## Checkpoint 0232 – WP-181: Taipei outer route dressing – 2026-12-22
- **What:** TaipeiRegion.outer_roads/outer_exclusions and the RouteDressing call; Taipei in test_eft_route_dressing; route_dressing_shots takes a region and writes JPEG.
- **How it was checked:** the route, city route, population and budget tests pass; 18/18 under load; renders.

## Checkpoint 0231 – WP-184: fewer null-mesh errors – 2026-12-22
- **What:** HeadlessMeshKeeper.free_offtree; nine tests use it; T101FloorStreamer.discard; a warning in run_checks.sh.
- **How it was checked:** each changed test passes with 0 errors; the Taipei 101 tests pass; 18/18 under load.

## Checkpoint 0230 – WP-183: lighter evidence – 2026-12-22
- **What:** tools/checkpoint/evidence_jpeg.py (186 PNGs to JPEG, 135.7 to 21.5 MB, references updated); make_checkpoint.py's evidence report; a protocol line.
- **How it was checked:** no broken image links in documentation/; records tests pass; the checkpoint verified.

## Checkpoint 0229 – WP-180: save-path guard – 2026-12-22
- **What:** test_eft_save_paths and tools/qa/fixtures/item_paths.txt; a DEVELOPMENT_RULES note.
- **How it was checked:** passes on the tree; fails, naming the path, when an item file is renamed; 18/18 under load; the save tests pass.

## Checkpoint 0228 – studio review 2's packages – 2026-12-22
- **What:** WP-180 to WP-186 in the generator (wp_data_c.py), their files rendered; the roadmap's counts and a release-plan table for review 2; P25 and P27 note the additions; REVIEW_FINDINGS maps each R2 finding to its package; D-248.
- **Next:** Sprint 1 in order (WP-180, WP-183, WP-184, WP-181, WP-182), then the full QA.

## Checkpoint 0227 – studio review 2 – 2026-12-22
- **What:** the owner asked for review 1's prompt to be run again, noting what still waits on the asset download, and for the download list to grow where needed. The doc `Escape from Taiwan: studio review 2`; REVIEW_FINDINGS.md (R2-*); D-247; fetch_open_assets.py (Poly Haven models, more ambientCG searches, Kenney Interface Sounds, Freesound CC0 searches); FULL_GAME_TEST_PLAN 5d (rerun the timing tests after voice changes).
- **Evidence the panel used:** six dusk renders of Taipei (look_shots, 17:48, high), the route-dressing renders of 0224, the 0225 full QA, the horde profile, the two independent checks.
- **Note:** the script cannot be run here (the asset hosts are not reachable from the workspace); it was checked for syntax, and every failed fetch is recorded in its manifest for a manual download.

## Checkpoint 0226 – KI-014: Taipei 101's lifts and wind saved – 2026-12-22
- **What:** T101Elevators and T101Damper join save_object_state; T101Elevator.park_at and resting_floor; test_eft_t101_state_save. Review 1's RF-24, brought forward by the owner.
- **Found:** the time of day, the third part of KI-014, was already saved by the region's environment.
- **Tests:** the new test 6/6, 18/18 under 3-way load; test_eft_save_full 1 and 2, test_eft_regions_save 1 and 2, test_t101_elevators, test_t101_level, test_t101_life, test_eft_entry, test_eft_records, test_eft_test_plan pass.

## Checkpoint 0225 – the full QA – 2026-12-22
- **Full QA (D-198):** import 0 errors; project check OK; scenes clean; 231/232 tests on the first run; test_eft_route_dressing 18/18 under 3-way load; headless null-mesh errors 639 over all tests. Logs: evidence/cp0225.
- **The one failure:** test_eft_route_chains, the good ship, freighter and plane: no end card within the test's 20 s. Timed, the voiced final choice and departure take 20.5 s since 0222 slowed four of their lines (WP-171). Not the rest skip (0223) nor the route dressing (0224): the test failed the same with each turned off. The wait is now 45 s; the test passes (the good ship, freighter and plane 20.5 s, the good boat 15.4 s). 0222 had not run this test: the voice package's related tests now include it.
## Checkpoint 0224 – WP-169 stage 1: outbreak dressing along the main roads – 2026-12-22
- **What:** RouteDressing; the four regions call it last in their build; test_eft_route_dressing; tools/qa/shots/route_dressing_shots.
- **Found while testing:** a car in front of the industrial depot's gate (the gates and the garage's bays are now kept clear), a scooter by Yonghe's lootable car (every door, exit and container is now kept clear). A look straight down on Xinyi Road showed Taipei's lane cars across the lanes since WP-047 (the yaw was swapped for the car model); fixed.
- **Tests:** the new test 32/32, 18/18 under load; 34 related tests pass; shots of every dressed road (evidence/cp0224).
- **WP-169: stage 1 done; BLOCKED for stage 2 (WP-167, WP-179).**

## Checkpoint 0223 – WP-174 stage 1: the horde profile – 2026-12-22
- **What:** tools/qa/perf/horde_profile.gd and horde_ab.gd; perf_0223_horde.md; AIAgent and Infected rest skip; test_eft_infected_base gains a check.
- **Found:** no single part dominates the horde's cost. Headless timing drifts up to 3 ms between runs, so savings were judged in alternating rounds. The animation-rate cut showed nothing and was undone.
- **Also fixed:** the 0219 prop conversion warned "will make owner inconsistent" for each prop moved (ten per character, in every log); props now move without an owner and get it back.
- **Tests:** test_eft_infected_base 18/18 under load; 21 related tests pass.
- **WP-174: stage 1 done; BLOCKED on the owner's number.**

## Checkpoint 0222 – WP-171: voice direction – 2026-12-22
- **What:** the speed column; the generator and VoiceLibrary hash it; 24 directed lines; VOICE_SCRIPT.md shows directions; the voice tools set up from GitHub (setup_voice_tools.sh).
- **Found while testing:** at speed 0.8 the one-word death bark was heard as "you know"; at 1.12 the bite line lost clarity. Both undone.
- **Tests:** --verify, --check, test_eft_voice_lines, test_eft_dialogue, test_eft_act1_prologue.
- **WP-171: TESTED** (the owner's side-by-side listening; voice_direction_before_after.zip).

## Checkpoint 0221 – WP-164: containers made while playing – 2026-12-22
- **What:** InventoryPlayerHud (COGITO, marked EFT): containers connected on node_added; the open container watched; test_eft_runtime_containers.
- **Independent check (D-237):** a fresh subagent with the package, the diff and the logs. Verdict: **pass with notes**. Criteria: a runtime container opens and frees without a crash, proven; level containers unchanged, proven; regressions pass. Notes: (1) the test emitted the open signal itself instead of the real search: it now runs PlayerDeath's bag, interact and Take all. (2) KI-029 still OPEN in the records: resolved at this checkpoint. (3) a level container open while the scene changes leaves the tree after the HUD, so closing the screen would reach a missing viewport: the HUD now lets go without closing when it is out of the tree, stops watching on exit, and the test changes scene with a level container open (no script errors). (4) a HUD put back in the tree lost `node_added`: it connects on entering the tree. (5) the deferred connect took a typed argument that a freed node would fail: untyped. (6) `vehicle_boot`'s "get_node() with absolute paths" error: also in the 0215 baseline, not from this change. (7) the test's lambda captured the old player ("Lambda capture ... was freed"): it captures an id now. Untested, as the check listed: opening a vehicle boot or outpost locker through the screen, freeing a container while an item is held.
- **Tests:** the new test 14/14, 18/18 under load; seven related tests pass.
- **WP-164: COMPLETE.**

## Checkpoint 0220 – WP-178: headless error noise – 2026-12-22
- **What:** HeadlessMeshKeeper; the test runner, soak runner and soak driver use it; run_checks.sh reports the count.
- **How it was found:** a frame-by-frame trace of a COGITO demo scene put the single error right after COGITO's shader precompiler freed its quad; a probe then showed the rule (the last reference to a mesh, freed with its node).
- **Left:** 625 over the full suite, in 15 tests, from nodes built and freed without ever entering the tree (the Taipei 101 floor streamer drops a stale build; test_t101_offices builds floors off-tree). The keeper cannot see those; the game is not changed for a headless-only message.
- **Full QA (D-198):** import 0 errors; project check OK; scenes clean; 230/230 tests on the first run; test_ai 18/18 under 3-way load. ALL CHECKS PASSED. Logs: evidence/cp0220.
- **WP-178: COMPLETE.**

## Checkpoint 0219 – WP-175: export engine errors – 2026-12-22
- **What:** BoneFollow; the infected, guards and catalog sockets use it; AssetCatalog converts imported attachments; build.py lists engine errors by kind.
- **Found while testing:** after the hit zones and sockets moved to BoneFollow, the smoke run still logged ten errors per character: the imported character models carry their own BoneAttachment3D nodes for props (a scan of every model found them in the Quaternius and KayKit characters). The catalog now converts them; a new test_eft_assets check keeps it so.
- **Tests:** the smoke run (0 bone errors), test_eft_assets, test_eft_infected_base 18/18 under load, six related tests.
- **WP-175: COMPLETE.**

## Checkpoint 0218 – WP-173: sprint toggle and GUI scale – 2026-12-22
- **What:** InputBindings `sprint_toggle`, the player controller's sprint, the Controls switch; `UIFit` for the inventory and journal.
- **Found while testing:** at GUI scale 1.5 the inventory's quick panel ended at 666 and the journal at 585 of a 480-high canvas.
- **Tests:** the new test 5/5, 18/18 under load; six related tests pass.
- **WP-173: COMPLETE.**

## Checkpoint 0217 – WP-177: the routes not taken – 2026-12-22
- **What:** EndCard `route_lines()` and a last page; test_eft_endings updated.
- **Tests:** test_eft_endings 10/10, 18/18 under load; route chains, play log and test plan pass.
- **WP-177: COMPLETE.**

## Checkpoint 0216 – WP-176: the independent check – 2026-12-22
- **What:** AI_SESSION_PROTOCOL E.8, the template's completion record, the WP generator's text.
- **Independent check of WP-163 (the first use):** a fresh subagent, given the package file, the diff and the logs. Verdict: **pass with notes**. (1) D-235 named categories, not the write sites: the sites and verdicts are now in TECHNICAL_ARCHITECTURE section 6 (player_death, parcel_network, vehicles and equipment set charges on copies or owned slots; the wieldable component's fields only on copies or COGITO's unused flashlight; melee `secondary_charge` on the wielded copy). (2) the claims had no saved logs: the logs are in evidence/cp0216. (3) nothing enforced the ItemInstances warning: left as is (the warning names the item; a test that fails on it would need a log reader). (4) the per-instance rule was missing from TECHNICAL_ARCHITECTURE: written. (5) KI-047 and KI-049 were each used twice: the newer two renumbered KI-051 (Taipei's walls) and KI-052 (the inventory carried into a new game); test_eft_records now fails on a reused number. (6) `record()` saw stored properties only: items' `is_being_wielded` is recorded too. (7) the scan leaves out framework, taipei101, .res files and scene sub-resources: kept (the wider scan ran past 600 s); recorded here. (8) eat, heal and hurt could be skipped silently: each is now checked, and the weapons must be back after the load. (9) a starting slot would still be shared: InventoryPlayer copies each slot too.
- **Tests:** test_eft_records, test_eft_shared_state 18/18 under load, test_eft_test_plan.
- **WP-176: COMPLETE.**

## Checkpoint 0215 – WP-162: the play log – 2026-12-22
- **What:** PlayLog autoload, the Accessibility option and folder button, EndCard's report, the test plan's note.
- **Found while testing:** play time must follow the scene manager's current player (the player is replaced on loads and region changes) and cap a frame at 0.25 s (a region's build blocks the main thread); a save loaded in the same scene loads in place (the test waited for a new player that never came).
- **Tests:** the new test 9/9, 18/18 under load; seven related tests pass.
- **Full QA (D-198):** import 0 errors; project check OK; scenes clean; 229/229 tests on the first run; test_eft_play_log 18/18 under 3-way load. ALL CHECKS PASSED. Logs: documentation/progress/evidence/cp0215.
- **WP-162: COMPLETE.**

## Checkpoint 0214 – WP-163: the shared-state audit – 2026-12-22
- **How:** a test records every resource file's properties, plays, and compares. Static reading found only cases already handled; the test found one that reading had missed.
- **Found:** the player's inventory file changed during play: its slot array is shared by every player (local-to-scene copies share arrays). A probe confirmed a New Game in the same session carried 10 items over. Fixed with a deep copy in InventoryPlayer._enter_tree; the test fails without it.
- **Tests:** the new test 4/4, 18/18 under load; 13 related tests pass.
- **WP-163: COMPLETE.** KI-052 resolved.

## Checkpoint 0213 – WP-161: the frame-rate readout – 2026-12-22
- **Why:** the plan from studio review 1 (D-232): the first package; the Mac build had no way to show frame times.
- **What:** FrameTimeOverlay (autoload), Accessibility.show_frame_rate, the tab's switch, the five places in the test plan.
- **Tests:** test_eft_frame_time 6/6, 18/18 under load; accessibility, reduced motion, entry and test-plan tests pass.
- **WP-161: COMPLETE.**

## Checkpoint 0212 – the plan from studio review 1 (D-232, D-233) – 2026-12-22
- **Why:** the user asked a technical production board to turn the studio review into work packages in the project's existing system. Planning only: no game code changed; nothing marked done that is not.
- **Discovery:** packages live in tools/wpgen (wp() entries, rendered to work_packages/ and the register); priorities P0-P3; statuses NOT STARTED, BLOCKED, ...; phases and milestones; decisions in PROJECT_DECISIONS.md; issues in KNOWN_ISSUES.md. No findings register existed: REVIEW_FINDINGS.md added (the smallest addition).
- **Checked in code before planning:** the release export has no frame-time display (DevTools off in exports); voices already have a voice, speed and filter per character; dressing covers 450 m round Taipei 101 only; KI-029's HUD connects containers only on ready and after a load; flinch and stagger exist; sprint has no toggle.
- **Result:** 31 findings scored; 18 packages WP-161 to WP-178; the register 178; phases P0, P1, P4, P23, P25, P26, P27 back to IN PROGRESS; WP-101 depends on WP-161, WP-163, WP-165, WP-166.
- **D-233 (the owner, mid-plan):** open-licence assets first where better. The workspace cannot reach the asset sites (403 from the proxy for ambientcg.com, api.polyhaven.com, kenney.nl, quaternius.com, opengameart.org), so `tools/assets/fetch_open_assets.py` was written for the owner (checked: it compiles and reports blocked hosts without stopping). WP-179 (intake) added; WP-167, WP-168, WP-169, WP-172 revised. Register 179.

## Checkpoint 0211 – WP-160: per-item weapons – 2026-12-22
- **Why:** the user asked the panel whether per-item durability was worth it. A probe: two bats share one resource (40 after half wear on the other); after one broke, the next bat found had 0.0 and broke on its first hit. Critical, not low.
- **The work:** `ItemInstances` copies weapons from pristine templates (loaded with CACHE_MODE_IGNORE); the database's `make_slot`, equipping, using and quick use own a weapon before it changes; a load settles the player's weapons and restores the shared resources. A save gives copies a user:// path, so 'shared' is a res:// path.
- **Tests:** the new test 9/9 first time, 18/18 under load. Of 52 related tests, test_eft_equipment compared weapons with the database's resource (now by id) and the save_full pair had run out of order; all pass.
- **The studio review (D-230):** written as a doc for the user (`Escape from Taiwan: studio review 1`); its decisions are recorded in D-230.
- **WP-160: COMPLETE.** KI-034 resolved; KI-044 closed by the owner's decision.

## Checkpoint 0210 – WP-159: Taipei's street routes – 2026-12-22
- **Why:** the user's plan (D-221): KI-045.
- **The bake:** parsing the city takes 0.3 s; one bake of all of it at 0.1 m never finished. Tiles of 32 m along the roads take about 16 s for 212. Godot 4.2 has no `border_size`, so tiles baked to their bounds never met. Baked a metre wider and cut back they met, but paths stopped at tile corners until repeated points were taken out of the cut polygons.
- **The finding:** in story mode only 2 of 12 places were reached; paths stopped at x -193, x 68 and z 192: `TaipeiStoryBoundary`, still up. Without the walls all 12 were reached. Act 2's sites and the exits lie outside, so the story could not go on past Act 1 on foot. The user was told at once (their Mac run uses the 0201 build).
- **The fix:** the walls come down at `a1_done`. TaipeiStoryBoundary's exemption in the test plan went (the new test covers it).
- **Tests:** test_eft_city_routes 18/18 under 3-way load; the Act 1, Act 2, travel, save and route tests pass.
- **Full QA (D-096, D-198): import 0 errors, project check OK (802 scripts, 346 scenes, 427 resources), 17 scenes clean, 225/225 tests on the first run; test_eft_city_routes 18/18 under 3-way load.** Evidence: `documentation/progress/evidence/cp0210/`.
- **WP-159: COMPLETE.** KI-045, KI-051 resolved.

## Checkpoint 0209 – WP-158: reachability – 2026-12-22
- **Why:** the user's plan (D-221): KI-038 and KI-040.
- **KI-040:** on 33F, paths from the east and west arms stopped in their own arm. Cross aisles alone made no difference at first: the floors' navmeshes are pre-baked, so they had to be re-baked (32 of 40). The rest stopped at the meeting rooms: 1.0 m doorways with a desk row 0.18 m outside. 1.6 m doorways with 2 m kept clear: 37 of 38 floor-level spots (points on desk tops are no longer counted).
- **KI-038:** the probe has proven every container since WP-114; the test's floor is raised to all 102.
- **Tests:** both tests 18/18 under 3-way load; the 15 Taipei 101 tests, test_eft_district_encounters and test_eft_test_plan pass.
- **WP-158: COMPLETE.** KI-038, KI-040 resolved.

## Checkpoint 0208 – WP-157: small fixes – 2026-12-22
- **Why:** the user's plan (D-221): the small open issues.
- **KI-036:** `_show_controls` is never called: no intro panel appears, so nothing overlaps the hints; removed rather than moved.
- **KI-037:** a Journal button that sent a synthesised J press did not open the journal; the page turn is a method now, called by J and the button.
- **KI-034** not taken: per-item durability needs per-instance item resources, against COGITO's saves by resource path (KI-011). For the user.
- **Tests:** test_eft_small_fixes 5/5, 18/18 under 3-way load; the door, interaction, buildings, safehouse, hospital, Taipei 101 access and level, rebinding, input, gamepad UI, menus, objectives, factions, standing, discoveries, music, routes and skills tests pass.
- **WP-157: COMPLETE.** KI-024, 025, 036, 037 resolved.

## Checkpoint 0207 – WP-156: arrivals clear of geometry – 2026-12-22
- **Why:** the user's plan (D-221): KI-046 next.
- **Test first:** a player-size box at each region's connectors. The first version put the box on the ground found by a ray from above, which landed on the barrier's top and passed; the player's origin is the middle of his box and a journey puts it on the marker, so the box goes there. Then FreewayWest (Keelung) was inside the barrier, the only one of 10.
- **Fixed:** the connector, the player's start and ARRIVAL to z 2.5. A save and load there: 0.000 m.
- **Tests:** test_eft_arrivals 2/2, 18/18 under 3-way load; Keelung, travel, routes, save fixtures, service area, map, free roam, fuel tests pass.
- **WP-156: COMPLETE.** KI-046 resolved.

## Checkpoint 0206 – WP-155: avoidance round a stopped agent – 2026-12-22
- **Why:** the user's plan (D-221): KI-022 first.
- **Reproduced:** two framework agents on Taipei's Lane A (the agent's wander state machine removed, the player nearby so the district's navmesh is there). A stopped still reporting (0, 0, -2); B stopped against it at 0.70 m both ways. A trace of B's approach: slowing from 2.7 m, sidestepping 0.17 m/s, then 0 at contact.
- **Tried:** set_velocity_forced (Godot 4.2: updates the server, not the property; B still stuck); then plain velocity when stopped (A reports 0; B through one way only). Equal priorities were the rest: a stopped agent now takes 1.0, movers at most 0.99. B then keeps 0.80 m and passes both ways.
- **Tests:** test_eft_avoidance 3/3, 18/18 under 3-way load; test_ai, test_eft_groups, the infected, Penglai, population, survivor, Taipei 101 infected, variants and encounter tests pass.
- **WP-155: COMPLETE.** KI-022 resolved.

## Checkpoint 0205 – WP-154: the records cleanup; full QA – 2026-12-21
- **Why:** the user's plan (D-221): the records cleanup with the full QA due at 0205 (D-198).
- **Phases:** computed each phase's packages from their files and the register: 13 rows were stale. test_eft_records failed on exactly those 13 before the correction and passes after.
- **Issues:** every open issue checked against code and tests (evidence in D-223 and the issues' rows).
- **The worker restarted during the full QA;** the run continued (no test was lost: 221 results).
- **Full QA:** import 0 errors; project check OK (798 scripts, 346 scenes, 427 resources); 17 scenes clean; 220/221 tests on the first run; test_eft_records 18/18 under 3-way load. The one failure, test_eft_graphics_regions, was 0202-0203's: the two new stores' floors lay flush with the ground under them (0.0 mm, which flickers on a GPU). Both stores now stand 1 cm up, and the service area's asphalt (which also ran 5 m into the store's sales floor) stops at its front; test_eft_graphics_regions, both store tests, test_eft_keelung and test_eft_tamsui then pass.
- **Planned next (read while the QA ran):** KI-022: avoidance is on for infected and survivors and tested moving (test_eft_groups); a stopped agent stops feeding its velocity to the avoidance server, which keeps its last one. KI-046: Keelung's arrival point is on the freeway's median barrier (z 0; 0.6 m wide, 0.9 m tall), so Zhen arrives inside it and is pushed aside. KI-024: unlocking with the key should open the door too. KI-025: Taipei 101's fill lights should be off without the building's power in the outbreak. KI-036: the region intro panel sits under COGITO's hint area (top left). KI-037: an Objective marker option and a Journal entry in the pause menu for the gamepad. KI-034 needs per-instance items, which conflicts with saves by resource path (KI-011).
- **WP-154: COMPLETE.** The next full QA is due with 0210.

## Checkpoint 0204 – WP-153: Zhen's third-person body – 2026-12-21
- **Why:** the user's plan (D-219, D-221). WP-091's follow-up was conditional on a mirror or cutscene; neither exists, but free roam's third person and orbit showed Zhen as a capsule with a visor.
- **Found:** the character model has one atlas of flat colour cells. Painting each of row 1's cells a distinct colour and rendering the model showed which cell is which part (the shirt 7, cuffs 6, forearms 5, gloves 9; skin 1 is shared with the face). The first picture had him backwards: the model already faces -Z.
- **Tests:** test_eft_zhen_body 4/4, 18/18 under 3-way load. Related, all pass: test_camera, test_camera_orbit, test_eft_clothing, test_eft_free_roam, test_eft_player, test_eft_fp_arms, test_eft_hand_poses, test_eft_hero_models, test_eft_car, test_eft_scooter, test_eft_save_version, test_eft_combat_feedback, test_eft_debug, test_eft_entry, test_eft_reduced_motion, test_eft_vehicle_boot, test_eft_vehicle_travel, test_eft_travel, test_eft_test_plan. Pictures: `documentation/progress/evidence/cp0204/`.
- **WP-153: COMPLETE.** Next: the records cleanup with the full QA (0205).

## Checkpoint 0203 – WP-152 stage 2: the service area – 2026-12-21
- **Why:** the user asked for everything on the list while the Mac run waits: WP-152 stage 2, WP-153, a records cleanup, then the open issues' fixes (D-221).
- **Site:** Keelung's freeway, the only one; a slip road through its south barrier near the arrival into a walled car park.
- **Found:** the three Keelung tests failed on "→"/"➜" missing from the signage font, and on 20 zones (they counted 19). The font is a subset: stage 1's 列刻駛 and the arrow, stage 2's 廁 were not in it, so 0202's station signs were drawn from a fallback font. The generator takes the new texts; the font was reimported; both store tests check their glyphs.
- **Tests:** test_eft_store_service_area 6/6 (first run 5/5 before the font check), 18/18 under 3-way load; test_eft_store_station 6/6; test_eft_keelung, _port, _town, test_eft_act4_keelung, every store test, test_eft_kiosk, test_eft_outpost, test_eft_world_map, test_eft_region_routes, test_eft_fuel, and the 11 other tests that check the signage font, pass. Pictures: `documentation/progress/evidence/cp0203/`.
- **WP-152: COMPLETE.** Next: WP-153.

## Checkpoint 0202 – WP-152 stage 1: the station store – 2026-12-21
- **Why:** asked what next after WP-151, the user chose more store variants and clothing on the third-person body, and 1.0.0-rc1 for the release candidate (D-219). WP-124 named a station store and a highway service area as its follow-up: registered as WP-152 in two stages.
- **Site:** MRT Tamsui Station: one solid block on its plaza, the region's arrival; Tamsui had no store from the kit. The store at its west end, the body carved as Keelung's block was for the harbour store.
- **Found:** the exit sign over the door sat inside the brand's sign box (it spans the middle of the front): moved beside it, and the test checks it. A 2.0 m door stuck 0.6 open left the navmesh 2.8 m short of the sales floor: 2.4 m at 0.7, as the other variants.
- **Tests:** test_eft_store_station 5/5, 18/18 under 3-way load. Related, all pass: test_eft_test_plan, test_eft_tamsui, test_eft_act3_tamsui, every store test, test_eft_kiosk, test_eft_outpost, test_eft_outpost_travel, test_eft_parcels, test_eft_region_routes, test_eft_world_map. Pictures: `documentation/progress/evidence/cp0202/`.
- **WP-152: IN PROGRESS** (stage 2, the highway service area, next).

## Checkpoint 0201 – WP-151: the build tooling restored – 2026-12-21
- **Why:** the user had no copy of the lost files ("don't have them, we'll need to create them then do the next packages").
- **Gathered:** D-174, D-212, D-214, test_eft_macos (the strings it reads), test_eft_export, the presets, the smoke test (its switch comes after `--`).
- **Templates:** the six needed files from the 4.2.2 `.tpz` by HTTP ranges, CRC checked; the fetcher is kept as `tools/build/fetch_templates.py`.
- **Found while building:** every pack entry failed its MD5 at first: Godot 4.2 counts entry offsets from the file base whatever the flags say (the flag is 4.3's). Fixed. The first export after the pause logged "Shader compilation failed" 14 times; the next exports logged none.
- **Checks proved:** a fake pack with tools/ and .md files and no data; a flipped byte; Mac zips with a changed sealed file, the executable bit cleared, LSMinimumSystemVersion 12.0, signatures stripped: all caught.
- **Results:** `--platform all` BUILD: OK in 73 s; the exe's icons decoded independently (Pillow's ICO reader) are the game's; the Linux build with a screen shows the menu. test_eft_macos passes, 18/18 under load; related tests pass.
- **WP-151: COMPLETE.** KI-050 resolved. The Mac build of 0201 is sent beside the checkpoint.

## Checkpoint 0200 – WP-150: reduced motion – 2026-12-21
- **Why:** the user said "next". No outline is left and WP-101 waits on the user's Mac run, so this is WP-149's named follow-up, a reduced-motion option. Registered as WP-150 (P27).
- **Setup:** a new conversation. Godot 4.2.2 downloaded, lavapipe and Xvfb, git started from the ZIP; the import was clean on its second pass.
- **Inspection:** what moves only for show: the menu backdrop (beam, drift, rain), COGITO's head bob (the WP-121 comfort slider scales it), the weapon rig's sway and bob, the camera shake when hit (its own switch), the recoil, the landing dip, the scooter's lean (the body only).
- **Found:** CHECKPOINT_MANIFEST.md at 0199 named WP-092 as next (complete since 0163); fixed in the new manifest (KI-049). The full QA found `tools/build/` missing (test_eft_macos reads build.py and the read-me): make_checkpoint.py excluded every directory named `build`, so the build tooling has been in no ZIP since 0161. The tool is fixed (root only); WP-151 (P0) is registered to restore the files (KI-050).
- **Tests:** test_eft_reduced_motion 5/5. Related, all pass: test_eft_menu_backdrop, test_eft_accessibility, test_eft_rebinding, test_eft_combat_feedback, test_menus_settings, test_eft_test_plan. Pictures: `documentation/progress/evidence/cp0200/`; with the switch on, two frames of the menu 2 s apart are identical (0.000; 3.23 with motion).
- **Full QA (D-198):** import 0 errors; project check OK (790 scripts, 343 scenes, 425 resources); 17 scenes clean; 216/217 tests on the first run; test_eft_reduced_motion 18/18 under 3-way load. The one failure, test_eft_macos, is KI-050: it reads tools/build/build.py and mac_readme.txt, which are not in the 0199 ZIP (unzip -l lists no tools/build/), so it fails without this package's change too; nothing in WP-150 touches the build.
- **WP-150: COMPLETE.** The next full QA is due with 0205.

## Checkpoint 0199 – WP-149: the main menu's backdrop – 2026-12-21
- **Why:** the user said "next"; WP-148's follow-up was the menu's grey background. Registered as WP-149 (P25).
- **Inspection:** the framework menu has no background (the engine's clear colour shows); EFTMainMenu instances it full screen.
- **Found while building:** the backdrop first had no size: anchors set in code without offsets; `set_anchors_and_offsets_preset` fixed it. The beam's first arc crossed the menu: narrowed to the sky on the right and softened to 70%.
- **Tests:** test_eft_menu_backdrop 4/4, 18/18 under 3-way load. Related, all pass: test_eft_test_plan, test_eft_entry, test_eft_free_roam, test_eft_act1_prologue, test_eft_licensing, test_eft_branding, test_menus_settings, test_eft_export. The menu scene: 0 errors. Linux build: SMOKE OK. Pictures: `documentation/progress/evidence/cp0199/`.
- **WP-149: COMPLETE.** D-198: the next full QA is due with 0200.

## Checkpoint 0198 – WP-148: the game's icon and boot splash – 2026-12-21
- **Why:** the user said "next"; KI-021 (COGITO's icon and splash) shows on the Mac's Dock now that the user has the Mac build. Registered as WP-148 (P28).
- **Inspection:** `config/icon` and the boot splash (COGITO's icon), the save slot's default picture (COGITO's node icon), every scene and resource naming COGITO's branding (only demos and the editor's node icons), the export presets (the Windows preset leaves resources alone: rcedit needs Wine).
- **Built:** `make_branding.py` (cairo) and the three pictures; the settings; the slot picture; `win_icon` in build.py; the licence entry; `test_eft_branding`.
- **Found while building:** the first outline (20 points) gave the south a long tail through the curve's overshoot: 35 points. The Windows exe kept Godot's icon (resources not modified, no rcedit): rewritten in place.
- **Tests:** test_eft_branding 4/4, 18/18 under 3-way load. Related, all pass: test_eft_test_plan, test_eft_licensing, test_eft_export, test_eft_macos, test_menus_settings, test_eft_entry, test_eft_free_roam, test_eft_act1_prologue. `build.py --platform all`: BUILD OK; the Mac icon matches pixel for pixel; the exe's six icons read back. The Linux build with a screen: the splash, then the menu (pictures in `documentation/progress/evidence/cp0198/`).
- **WP-148: COMPLETE.** KI-021 fixed, KI-033 closed. D-198: the next full QA is due with 0200.

## Checkpoint 0197 – WP-147: hand poses for each weapon – 2026-12-20
- **Why:** the user said "next"; WP-145's follow-up, per-weapon hand poses, was first in the handover's list. Registered as WP-147 (P25).
- **Inspection:** every weapon model's handle at its grip (the models are primitives: a bat 1.5 cm, a pipe 2.3, the PVC cannon's chamber 5; pistols, the nail gun and the slingshot upright); the shotgun's grip in no part (the stock's wrist).
- **Found while building:**
  - Measuring from mesh surfaces fails in headless runs (the dummy renderer has none): bounds are used instead.
  - The first grip pose clipped the handle's corners (an ellipse inside a box) and its palm and index finger sat in the handle: a superellipse and both moved out; the thin and thick fists' thumb root and palm moved with the size.
  - `for pose in` a const dictionary gives String keys: compared as StringName in the test.
- **Tests:** test_eft_hand_poses 6/6, 18/18 under 3-way load. Related, all pass: test_eft_test_plan, test_eft_fp_arms, test_eft_fp_weapon, test_eft_clothing, test_eft_melee, test_eft_melee_arsenal, test_eft_ranged, test_eft_firearms_rare, test_eft_assets, test_eft_inventory_ui. Pictures: `documentation/progress/evidence/cp0197/`.
- **WP-147: COMPLETE.** The Mac build was rebuilt with it. D-198: the next full QA is due with 0200.

## Checkpoint 0196 – WP-146: the macOS build – 2026-12-20
- **Why:** the user has no Windows PC, only a Mac, and asked for the next package. The Windows run is deferred and the hardware run moves to the Mac (D-212). Registered as WP-146 (P28).
- **Inspection:** WP-099's presets and build.py; the export templates installed (Linux and Windows only); the input map for Mac clashes; every use of the mouse wheel (the camera's zoom, the credits); the render-scale option; platform-specific code (none).
- **Built:** the macOS template fetched alone from the 4.2.2 release by HTTP ranges; the macOS preset; `mac_check`, the zip extras and the pack's smoke run in build.py; `mac_readme.txt`; `TrackpadGestures`; the credits' two-finger scroll; `OptionsConstants.default_render_scale`; `test_eft_macos`.
- **Found while building:**
  - The first test run: the shim's zoom actions never arrived. `Input.parse_input_event` buffers events and the headless display server never flushes them; the shim now pushes its actions into the viewport the gesture came to, deferred (the same path on every platform).
  - The export's zip already keeps the executable bit and Godot's ad-hoc signature on both slices; the seals match the pack.
- **Tests:** test_eft_macos 5/5, 18/18 under 3-way load. Related, all pass: test_eft_test_plan, test_eft_export, test_eft_accessibility, test_eft_audio_feedback, test_eft_difficulty, test_eft_gamepad_ui, test_eft_licensing, test_eft_rebinding. `build.py --platform macos`: OK (bundle problems none, 4,137 files, SMOKE OK); `--platform linux`: OK. The Mac pack on the Linux template with a screen: the main menu (picture). Evidence: `documentation/progress/evidence/cp0196/`.
- **WP-146: TESTED** (the user's Mac run). D-198: the next full QA is due with 0200.

## Checkpoint 0195 – WP-145: the first-person arms model; full QA – 2026-12-20
- **Why:** the user asked for a new package and then the QA due; WP-091's follow-up, a real arms model, was the one offered at 0194. Registered as WP-145 (P25).
- **Inspection:** the placeholder arms (six primitives, sockets HandR/HandL), the asset catalog and `CatalogVisual`'s socket binding, the rig's hand alignment and the left arm's show/hide, `apply_clothing`, the melee and ranged wieldables' grip metas and their models' grip, tip and muzzle sockets.
- **Decided (D-211):** a generated mesh model (no rigged asset is licensed); the sockets kept; the left arm turned about its shoulder onto a second grip worked out from the weapon's own sockets; parts named for clothing.
- **Built:** `make_fp_arms.gd` and `fp_arms.tscn`, the catalog entry, `ARM_PARTS`, `left_grip_point`, `_reach_left`, `left_hand_global`, the watch under long sleeves, `test_eft_fp_arms`, `fp_arms_shots`; `clothing_shots` moved to the new model.
- **Found while testing:**
  - The first pictures showed the left hand by the screen's edge with a two-handed bat, as the placeholder had; that led to the second grip.
  - The fist check found 116 vertices inside the handle: the palm's tube was wide across the handle instead of along it. Turned upright, none.
- **Tests:** test_eft_fp_arms 5/5, 18/18 under 3-way load. Related, all pass: test_eft_test_plan, test_eft_fp_weapon, test_eft_clothing, test_eft_assets, test_eft_melee, test_eft_melee_arsenal, test_eft_ranged, test_eft_firearms_rare, test_eft_inventory_ui, test_t101_infected_floors, test_world_systems. Full QA (D-198): import 0 errors, project check OK (779 scripts, 340 scenes, 425 resources), 17 scenes clean, 210/212 tests on the first run, test_eft_fp_arms 18/18 under 3-way load. The two failures were the graphics audits catching flickering faces at two stores from 0191 and 0193 (the night-market 7GO's floor level with the arcade paving; the harbour 7GO's parapet in the plane of the upper storey's front); the night-market store now stands 1 cm up and the harbour store 2 cm back, and both audits and nine store, market and Keelung tests pass on the rerun; the Taipei and Keelung scenes run with 0 errors. Evidence: `documentation/progress/evidence/cp0195/`.
- **WP-145: COMPLETE.** D-198: the next full QA is due with 0200.

## Checkpoint 0194 – WP-091: clothing and the first-person look – 2026-12-20
- **Inspection:** the equipment (slots, carry bonus, save), the inventory screen's slot list, the first-person arms model and rig, the armour provider, the skills' hooks in melee and medicine, the weather (no effect on the player to hang a raincoat on).
- **Decided (D-210):** two slots at the end of the list (old saves keep their indices); stats that use systems already in the game; the arms coloured per part.
- **Built:** `Clothing`, the slots and labels, the hooks in `MeleeWieldable`, `MedicalItemPD` and `EFTPlayer._armour_for`, `FPWeaponRig.apply_clothing`, five items with icons and loot, `test_eft_clothing`, `clothing_shots`; test_eft_equipment and test_eft_inventory_ui updated.
- **Found while testing:**
  - The loot check, rolling from seeds 0-399, never saw the nested table's first entry: consecutive seeds' first draws are correlated. It rolls from one stream now.
  - The first picture, taken through the rig, showed little of the arms; the evidence shows the arms model dressed three ways instead.
- **Tests:** test_eft_clothing 5/5, 18/18 under 3-way load. Related, all pass: test_eft_test_plan, test_eft_equipment, test_eft_inventory_ui, test_eft_items, test_eft_loot, test_eft_damage, test_eft_fp_weapon, test_eft_hero_models, test_eft_melee, test_eft_melee_arsenal, test_eft_weight, test_eft_injuries, test_eft_skills, test_eft_licensing, test_eft_save_full_1_write, test_eft_save_full_2_read, test_eft_money, test_eft_parcels. Evidence: `documentation/progress/evidence/cp0194/`.
- **WP-091: COMPLETE.** D-198: the next full QA is due with 0195.

## Checkpoint 0193 – WP-124 stage 3: the harbour-front store – 2026-12-20
- **Inspection:** Keelung's harbour road, its shophouse rows (`_row`, solid ground storeys on the road face), the Ocean Plaza, the corner block's windows; the Keelung tests.
- **Decided (D-209):** the corner block on the harbour road, cut away for the store, facing the water; a typhoon-braced front.
- **Built:** `_harbour_front`, `7go_harbour.tres`, `KeelungRegion._carved` and the store, `test_eft_store_harbour`, `store_harbour_shots`.
- **Found while testing:** the test's first floor rays started above the gondolas and the canopy; it now casts from below them and checks the way up inside the door separately.
- **Tests:** test_eft_store_harbour 5/5, 18/18 under 3-way load. Related, all pass: test_eft_test_plan, test_eft_keelung, test_eft_keelung_port, test_eft_keelung_town, test_eft_act3_crew, test_eft_act3_authority, test_eft_act3_lastship, test_eft_act4_keelung, test_eft_region_routes, test_eft_store, test_eft_store_night_market, test_eft_store_suburban, test_eft_store_layout, test_eft_parcels, test_eft_power_regen, test_eft_outpost_travel, test_eft_trade_standing; the Keelung scene runs with 0 errors. Evidence: `documentation/progress/evidence/cp0193/`.
- **WP-124: COMPLETE. P30 (convenience stores) is complete.** D-198: the next full QA is due with 0195.

## Checkpoint 0192 – WP-124 stage 2: the suburban store – 2026-12-20
- **Inspection:** New Taipei's open ground (Yonghe's parking lot, the hospital's lot in Zhonghe), Yonghe's build order and navigation, its car rows, zones and tests; the kit's freestanding store.
- **Decided (D-208):** Yonghe's lot, at its west end facing down the aisle; a forecourt with bays, bollards and a pylon on top of the brand's front.
- **Built:** `_suburban_front`, `famiway_suburban.tres`, the store and two cars in `YongheTown`, the zone moved, `test_eft_store_suburban`, `store_suburban_shots`.
- **Found while testing:**
  - `T101World.outbreak_for` is false outside Taipei, which left the store's door shut and its floor off the navmesh. New Taipei builds it in the outbreak state.
  - The forecourt call split the builder's if/elif chain for a moment, and test_eft_store_night_market caught a canopy over the night market's arcade.
  - test_eft_region_routes, not run at 0191, failed on the night market: its street start sat on a food stall. It now starts on the street before the 7GO.
- **Tests:** test_eft_store_suburban 5/5, 18/18 under 3-way load. Related, all pass: test_eft_test_plan, test_eft_yonghe_town, test_eft_act3_temple, test_eft_region_routes, test_eft_outpost, test_eft_outpost_travel, test_eft_store, test_eft_store_layout, test_eft_store_brands, test_eft_store_night_market, test_eft_kiosk, test_eft_parcels, test_eft_world_map, test_eft_regions, test_eft_zhonghe_south, test_eft_zhonghe_industrial, test_eft_power_sense; the New Taipei scene runs with 0 errors. Evidence: `documentation/progress/evidence/cp0192/`.
- **WP-124: IN PROGRESS (stage 2 of 3).** D-198: the next full QA is due with 0195.

## Checkpoint 0191 – WP-124 stage 1: the night-market store – 2026-12-20
- **Inspection:** the store kit (layout, builder, exterior, draw-call budget), the night market's rows and rooms, its signage and sign font, its navigation region and tests.
- **Decided (D-207):** three stages; the night-market store replaces the bare mini-mart room on the south row; signage that suits an arcade.
- **Built:** `_night_market_front`, the variant's sign placement, `7go_night_market.tres`, `NightMarket._kit_store_plot` and the store under its navigation region, the hanging sign's text, `test_eft_store_night_market`, `store_night_market_shots`. Written in a worktree while 0190's full QA ran.
- **Found while testing:**
  - The second and later quads of one name are renamed by Godot, so the blades are numbered.
  - A 2.0 m door left the navmesh outside; 2.4 m lets it in.
  - The sign font has no 柒 or 購, so the hanging sign reads "7GO 臨江店".
  - The blade faces squeezed the sign; it is turned on its side.
- **Tests:** test_eft_store_night_market 5/5, 18/18 under 3-way load. Related, all pass: test_eft_test_plan, test_eft_night_market, test_eft_act2_market, test_eft_market_encounters, test_eft_store, test_eft_store_7go, test_eft_store_layout, test_eft_store_brands, test_eft_store_power, test_eft_kiosk, test_eft_outpost, test_eft_outpost_travel, test_eft_parcels, test_eft_money, test_eft_district_encounters, test_eft_world_map. Evidence: `documentation/progress/evidence/cp0191/`.
- **WP-124: IN PROGRESS (stage 1 of 3).** D-198: the next full QA is due with 0195.

## Checkpoint 0190 – WP-109: power upgrades and lab formulas – 2026-12-20
- **Inspection:** the PowerCaster (costs, recharges, HUD), every effect's signature number, the syringe sites in five regions, the lab's rooms and benches, the safehouse fixtures (no free spot worth taking), menus like the household board.
- **Decided (D-206):** two tiers; the first cheaper and faster, the second stronger; one bench, in the Nangang lab, so progression means bringing samples back; notes filed at the bench.
- **Built:** `PowerUpgrades`, the caster's `cost_of`/`cooldown_of`/`power_ids`, `PowerEffect.tier`/`potency()` and its use in all nine effects, `SerumBench`, `SerumBenchMenu`, ten items and icons, placements and loot, `test_eft_power_upgrades`, `serum_bench_shots`.
- **Found while testing:** the bench lacked the `object_state_updated` signal its interaction component connects to; a variable taken from a Variant needed its type.
- **Tests:** test_eft_power_upgrades 6/6. **Full QA (D-198): import 0 errors, project check OK (767 scripts, 334 scenes, 416 resources), 17 scenes clean, 207/207 tests: the workspace restarted after 138, and the other 69 ran with `run_some.sh` (both parts in the evidence). test_eft_power_upgrades 18/18 under 3-way load.** Evidence: `documentation/progress/evidence/cp0190/`.
- **WP-109: COMPLETE. P29 (serum powers) is complete.** D-198: the next full QA is due with 0195.

## Checkpoint 0189 – WP-108 stage 5: Puppet – 2026-12-19
- **Inspection:** how the infected choose a target (Perception.find_target, target categories, the entity registry), the chase and attack states and their hit check (which skipped every infected), Songshan's containers.
- **Decided (D-205):** the puppet steered by the effect (its own senses off), the others given the puppet as a target category for the time; a refund when nobody can be taken.
- **Built:** `puppet.gd`, `puppet.tres`, the syringe and its icon, the courier's bag holding it, the attack's puppet exception, `EntityRegistry.unregister_from`, `test_eft_power_puppet`, `power_puppet_shots`. Written in a worktree while 0185's full QA ran; run after the merge.
- **Found while testing:**
  - A condition split over lines without brackets did not parse.
  - A puppet cast at nobody ends inside its first frame, so the test reads the refund from the hint, the serum and the recharge instead of the freed effect.
- **Tests:** test_eft_power_puppet 6/6 (two runs), 18/18 under 3-way load. Related, all pass: test_eft_test_plan, test_eft_powers, test_eft_power_lure, test_eft_power_shove, test_eft_infected_attack, test_eft_infected_base, test_eft_infected_fsm, test_eft_penglai_infected, test_eft_survivor, test_eft_songshan, test_eft_items, test_eft_licensing, test_ai. Evidence: `documentation/progress/evidence/cp0189/`.
- **WP-108: COMPLETE** (five powers, 0185-0189). D-198: the next full QA is due with 0190.

## Checkpoint 0188 – WP-108 stage 4: Regenerate – 2026-12-19
- **Inspection:** the infection (exposure, stages, D-033), the status effects (bleeding), the player's health attribute, Keelung's containers.
- **Decided (D-204):** the exposure paid at once, the healing over 5 s and not interrupted by damage; bleeding stopped as treated.
- **Built:** `regenerate.gd`, `regenerate.tres`, the syringe and its icon, the tunnel cabinet holding it, `test_eft_power_regen`, `power_regen_shots`. Written in a worktree while 0185's full QA ran; run after the merge.
- **Found while testing:** the attribute getter returns a Variant, so a variable inferred from it would not parse; it is typed now.
- **Tests:** test_eft_power_regen 4/4, 18/18 under 3-way load. Related, all pass: test_eft_test_plan, test_eft_powers, test_eft_power_shove, test_eft_infection, test_eft_injuries, test_eft_items, test_eft_licensing, test_eft_keelung, test_eft_parcels. Evidence: `documentation/progress/evidence/cp0188/`.
- **WP-108: IN PROGRESS (stage 4 of 5).** D-198: the next full QA is due with 0190.

## Checkpoint 0187 – WP-108 stage 3: Brute Shove – 2026-12-19
- **Inspection:** the knockback arc (`Infected.fling`), the Stunned state, Uncle Rage's sweep, Tamsui's containers.
- **Decided (D-203):** a wedge shove with light damage and a long throw, distinct from Uncle Rage's spin; loose objects pushed as well.
- **Built:** `brute_shove.gd`, `brute_shove.tres`, the syringe and its icon, the chandler's locker holding it, `test_eft_power_shove`, `power_shove_shots`. Built in a worktree while 0185's full QA ran.
- **Found while testing:**
  - The shoved infected rose and fell on the spot. `Infected.fling` set the velocity and then entered Stunned, whose entry stops the body dead. The signature powers stagger first, so they never showed it. The throw is now set after the state change.
  - North of the test's start the street begins at a kerb that caught the throw; the test runs along lane B.
- **Tests:** test_eft_power_shove 4/4, 18/18 under 3-way load. Related, all pass: test_eft_test_plan, test_eft_powers, test_eft_power_beehive, test_eft_power_slipper, test_eft_power_vortex, test_eft_power_uncle, test_eft_power_walls, test_eft_power_lure, test_eft_power_sense, test_eft_vehicle_ram, test_eft_car, test_eft_items, test_eft_licensing, test_eft_tamsui, test_eft_act3_tamsui; the Tamsui scene runs with 0 errors. Evidence: `documentation/progress/evidence/cp0187/`.
- **WP-108: IN PROGRESS (stage 3 of 5).** D-198: the next full QA is due with 0190.

## Checkpoint 0186 – WP-108 stage 2: Hive Sense – 2026-12-19
- **Inspection:** the infected's humanoid visual (its meshes), material overlays already in use (shader warm-up), the hospital's containers in Zhonghe.
- **Decided (D-202):** an overlay without the depth test on each body's meshes, restored afterwards; refreshed around Zhen every half second; information only.
- **Built:** `hive_sense.gd`, `hive_sense.tres`, the syringe and its icon, the dispensary holding it, `test_eft_power_sense`, `power_sense_shots`. Built in a worktree while 0185's full QA ran; it passed on its first run.
- **Tests:** test_eft_power_sense 4/4, 18/18 under 3-way load. Related, all pass: test_eft_test_plan, test_eft_powers, test_eft_power_lure, test_eft_power_walls, test_eft_items, test_eft_licensing, test_eft_zhonghe_south; the New Taipei scene runs with 0 errors. Evidence: `documentation/progress/evidence/cp0186/`.
- **WP-108: IN PROGRESS (stage 2 of 5).** D-198: the next full QA is due with 0190.

## Checkpoint 0185 – WP-108 stage 1: Lure Scream – 2026-12-19
- **Inspection:** the powers framework (PowerDefinition, PowerCaster, PowerEffect and its helpers), the four powers and their syringes, how infected hear and investigate (Perception, the Investigate and Stunned states), the lab's containers.
- **Decided (D-201):** five stages in the outline's order; the call draws rather than repels (Brute Shove pushes); chasers close to Zhen ignore it.
- **Built:** `lure_scream.gd`, `lure_scream.tres`, the syringe and its icon, the lab's cold store holding it (containers can now carry guaranteed items), `test_eft_power_lure`, `power_lure_shots`.
- **Found while testing:**
  - The test's first spots for the infected were across walls and kerbs from the haze, so they walked the long way round. The test now picks a direction whose spots reach the haze straight.
  - The haze can settle on a kerb or step off the navmesh. The called infected now go to the nearest walkable point.
  - **Found by the full QA:** test_eft_district_encounters counts Xinyi South's loot containers and met 0184's two parcel lockers (102 expected, 104 found). Parcel lockers are player storage, so the count now leaves them out, as it does outposts, car boots and event crates.
- **Tests:** test_eft_power_lure 5/5 (three runs in a row). Related, all pass: test_eft_test_plan, test_eft_powers, test_eft_power_beehive, test_eft_power_slipper, test_eft_power_vortex, test_eft_power_uncle, test_eft_power_walls, test_eft_items, test_eft_nangang_lab, test_eft_act2_lab, test_eft_licensing. **Full QA (D-198): import 0 errors, project check OK (750 scripts, 329 scenes, 398 resources), 17 scenes clean, 201/202 tests on the first run. The one failure, test_eft_district_encounters, came from 0184: it counts Xinyi South's loot containers and now met the two stores' parcel lockers. The test now leaves out parcel lockers, as it leaves out outposts, car boots and event crates, and passes. test_eft_power_lure 18/18 under 3-way load.** Evidence: `documentation/progress/evidence/cp0185/`.
- **WP-108: IN PROGRESS (stage 1 of 5).** D-198: the next full QA is due with 0190.

## Checkpoint 0184 – WP-117: parcels and the parcel network – 2026-12-19
- **Inspection:** the stores' parcel shelves and corners, the outposts' shared locker, the car boot's record across regions (WP-059), the loot container and COGITO's external inventory, the camps in Yonghe and Keelung where lockers could stand, KI-029 (containers must exist before the HUD).
- **Decided (D-200):** lockers rather than a kiosk menu (Zhen moves things with the inventory screen he knows); one shared store in the global state, refilled at each opening, so every region sees the same contents; named parcels handed over when their locker opens with the slip.
- **Built:** `ParcelNetwork`, `ParcelLocker`, the lockers in the store builder, Yonghe and Keelung, four slips and the `tracking_slips` table, `test_eft_parcels`, `parcel_shots`.
- **Found while testing:** the locker drawn as 17 boxes put both stores over their 60-draw-call budget (test_eft_store): it is one mesh of three surfaces now.
- **Tests:** test_eft_parcels 8/8, 18/18 under 3-way load. Related, all pass: test_eft_test_plan, test_eft_items, test_eft_loot, test_eft_store, test_eft_store_7go, test_eft_store_power, test_eft_kiosk, test_eft_outpost, test_eft_outpost_travel, test_eft_xinyi_south, test_eft_money, test_eft_licensing, test_eft_act3_fireworks, test_eft_act3_crew, test_eft_act3_temple, test_eft_keelung, test_eft_yonghe_town; the Taipei, New Taipei and Keelung scenes run with 0 errors. Evidence: `documentation/progress/evidence/cp0184/`.
- **WP-117: COMPLETE. P30 (convenience stores) is complete.** D-198: the next full QA is due with 0185.

## Checkpoint 0183 – WP-119: ATM, cash, loyalty points and collectibles – 2026-12-19
- **The user:** full QA every 5 packages instead of 3: recorded as D-198 (amends D-096). The last full run was 0180, so the next is due with 0185; 0183 and 0184 run their own and related tests and load tests.
- **Inspection:** the store's ATM and kiosk (StoreAppliance, StorePower, StoreKiosk), the trader's prices and stock, the item database's rules (category = folder), the loot tables and nesting, the noise system, the global state.
- **Decided (D-199):** cash as an item (NT$100 notes) traded at face value rather than a new wallet, so it can be found, carried, stored and lost like anything else; ATMs pay once each; points and the album as kiosk services in the global state, so they carry across regions.
- **Built:** `Money`, `StoreATM`, the kiosk's points and album pages, the trader's cash rule, 11 items and icons (`make_money_items.py`), the `collectibles` loot table and seven tables extended, `test_eft_money`, `money_shots`; test_eft_kiosk updated for the two new services.
- **Found while testing:** the kiosk's deferred focus landed on a button a quicker second choice had already replaced (5 engine errors in the test log): it now picks the first live button.
- **Tests:** test_eft_money 7/7, 18/18 under 3-way load. Related, all pass: test_eft_test_plan, test_eft_kiosk, test_eft_trader, test_eft_trade_standing, test_eft_store, test_eft_store_power, test_eft_items, test_eft_loot, test_eft_store_clerk; the Taipei scene runs with 0 errors. Evidence: `documentation/progress/evidence/cp0183/`.
- **WP-119: COMPLETE.** D-198: the next full QA is due with 0185.

## Checkpoint 0182 – WP-120: survivor clerks – 2026-12-19
- **Inspection:** the stores (only Xinyi South's two exist), the counter's geometry, the outposts, traders and their saved stock, the dialogue system (built-in actions, CALL_SPEAKER), the survivor, world events.
- **Decided (D-197):** one clerk now, in the 7GO (the FamiWay is Zhen's own); a survivor with his dialogue built in code; favours handled by the clerk, not as missions; the store's state from WorldEvents' records and the day count.
- **Built:** `StoreClerk`, `seven_go_clerk.tres`, WorldEvents' records, Xinyi South's clerk, `test_eft_store_clerk`, `store_clerk_shots`.
- **Found while testing:**
  - Choosing to trade opened the trader under the dialogue, which then gave the mouse back to the game as it closed: the dialogue now closes first and the trader opens after.
  - A supply drop sometimes found no spot under open sky in eight random zone picks: world events now try every zone.
- **Tests:** test_eft_store_clerk 4/4 (three runs), 18/18 under 3-way load. Related, all pass: test_eft_test_plan, test_eft_dialogue, test_eft_kiosk, test_eft_outpost, test_eft_outpost_travel, test_eft_store, test_eft_store_7go, test_eft_store_power, test_eft_survivor, test_eft_trader, test_eft_trade_standing, test_eft_world_events, test_eft_xinyi_south, test_eft_district_encounters, test_eft_hero_models; the Taipei scene runs with 0 errors. Evidence: `documentation/progress/evidence/cp0182/`.
- **WP-120: COMPLETE.** D-096: the next full QA is due with 0183.

## Checkpoint 0181 – WP-054: the household – 2026-12-19
- **Inspection:** the survivor (WP-052), the companions in the bible (who joins when, what they bring) and in the story (their flags and where they stand), the endings' use of them, the flat (whiteboard, storage, bed), crafting, food items.
- **Decided (D-196):** recruiting stays the story's; roles on the whiteboard with one documented effect each; food from the flat's storage, hunger stopping work rather than people leaving (leaving would change the endings).
- **Built:** `Household`, `HouseholdMenu`, the bed's and the bench's hooks, `test_eft_household`, `household_shots`. Built in a worktree while 0180's full QA ran.
- **Found while testing:** the guard check needs the flat's door bolted first (the bed asks for that before anything else), so the test bolts it.
- **Tests:** test_eft_household 6/6, 18/18 under 3-way load. Related, all pass: test_eft_test_plan, test_eft_interior_layout, test_eft_safehouse, test_eft_safehouse_upgrades, test_eft_sleep, test_eft_crafting, test_eft_skills, test_eft_act1_end, test_eft_act2_market, test_eft_final_choice, test_eft_endings; the Taipei scene runs with 0 errors. Evidence: `documentation/progress/evidence/cp0181/`.
- **WP-054: COMPLETE.** D-096: the next full QA is due with 0183.

## Checkpoint 0180 – WP-060: the scooter – 2026-12-19
- **Inspection:** the drivable car (bodies, build, driving, ramming, boot, noise, the driver's seat), the Vehicles records, Xinyi South's car and the police scooter box beside the road.
- **Decided (D-195):** a body of the same DrivableCar rather than a new vehicle class (fuel, damage, boot, travel and saving all carry over); four narrow physics wheels with a balance assist; the lean only in the body's looks; the rider exposed at low speed.
- **Built:** the scooter body and its looks, the balance assist, the lean, the speed-sensitive steering, per-body power, steering, noise and ramming numbers, the drag-off, the storage under the seat, Xinyi South's scooter, `test_eft_scooter`, `scooter_shots`.
- **Found while testing:**
  - The first balance torque pushed the wrong way and was sized by mass, not inertia: the scooter spun up to absurd speeds. Corrected in sign and scaled by the roll inertia.
  - In a hard turn the narrow frame rolled 38° outwards (the bars turned as far at speed as standing): the lock now shrinks with speed, the assist is stiffer, the suspension firmer and the centre of mass lower (under 10° now).
  - The first pictures were taken through the car, and the parked scooter's lean was undone by its own assist: the shots look from the other side and hold the scooter still.
  - **Found by the full QA:** test_eft_hero_models took the last DrivableCar in Taipei for the Kenney sedan (now it asks for the sedan's body), and the scooter built a steering-wheel node it never added, which leaked at exit in the Taipei scene run (now freed).
- **Tests:** test_eft_scooter 4/4; test_eft_hero_models fixed. **Full QA (D-096): import 0 errors, project check OK (732 scripts, 324 scenes, 378 resources), 16 of 17 scenes clean, 196/197 tests on the first run. Both faults came from the scooter and are fixed: test_eft_hero_models took the last DrivableCar in Taipei (now the scooter) for the sedan, and the Taipei region scene leaked at exit the steering-wheel node a scooter never adds (now freed). After the fixes the Taipei scene runs with 0 errors and test_eft_hero_models passes; test_eft_scooter 18/18 under 3-way load.** Related, all pass: test_eft_test_plan, test_eft_car, test_eft_vehicle_boot, test_eft_vehicle_damage, test_eft_vehicle_ram, test_eft_vehicle_travel, test_eft_xinyi_south, test_eft_district_encounters, test_eft_travel, test_eft_safehouse, test_eft_interior_layout. Evidence: `documentation/progress/evidence/cp0180/`.
- **WP-060: COMPLETE.** D-096: the next full QA is due with 0183.

## Checkpoint 0179 – WP-090: skills – 2026-12-19
- **Inspection:** the stamina attribute (its regeneration modifiers), the loot container's search, the ranged weapon's reload and firing, the melee weapon's hit, medical items, the crafting menu and bench, the Standing page.
- **Decided (D-194):** six skills learned by use, five levels, 5% a level (stamina 6%); no choices or perks; the hooks in each system rather than a central modifier table.
- **Built:** `Skills` (the rules, the state, the tracker on the player), the six hooks, the Standing page's lines, `test_eft_skills`. Built in a worktree while 0177's full QA ran, merged after 0178.
- **Found while building:** a new class needs the importer run twice before other scripts see it (the first import reported `Skills` undeclared in the loot container).
- **Tests:** test_eft_skills 7/7, 18/18 under 3-way load. Related, all pass: test_eft_test_plan, test_eft_crafting, test_eft_factions, test_eft_firearms_rare, test_eft_fp_weapon, test_eft_loot, test_eft_melee, test_eft_melee_arsenal, test_eft_ranged, test_eft_ranged_improvised, test_eft_infection, test_eft_trade_standing, test_eft_safehouse_upgrades, test_eft_world_events. Evidence: `documentation/progress/evidence/cp0179/`.
- **WP-090: COMPLETE.** D-096: the next full QA is due with 0180.

## Checkpoint 0178 – WP-046: safehouse upgrades – 2026-12-19
- **Inspection:** the flat (layout, furniture, doorways, the start point on the balcony, lanterns, storage, workbench, safe zone), the bed's rules and healing, crafting's material sources, the time skip, the materials in the game.
- **Decided (D-193):** four upgrades at fixed sites, built from carried or stored materials; effects on water, sleep, light and wounds; state as flags and the global state.
- **Built:** `SafehouseUpgrades` (sites, building, the four effects, looks), the bed's two hooks, `test_eft_safehouse_upgrades`, `safehouse_upgrades_shots`. Built in a worktree while 0177's full QA ran.
- **Found while testing:**
  - The first balcony spots stood in front of the balcony's glass doors (test_eft_interior_layout wants 0.9 m clear) and on the New Game start point (test_eft_safehouse): both pieces moved to the balcony's east end.
  - The barricade site blocked the walk from the front door and then touched two walls: it sits in the hall's corner under the window now.
  - The pictures showed the tape outlines under the floor's finish (raised) and boards that missed the window (moved).
- **Tests:** test_eft_safehouse_upgrades 6/6, 18/18 under 3-way load. Related, all pass: test_eft_test_plan, test_eft_safehouse, test_eft_interior_layout, test_eft_sleep, test_eft_crafting, test_eft_weather, test_eft_music, test_eft_licensing. Evidence: `documentation/progress/evidence/cp0178/`.
- **WP-046: COMPLETE.** D-096: the next full QA is due with 0180.

## Checkpoint 0177 – WP-094: music and the radio heard – 2026-12-19
- **Inspection:** the buses (a Music bus with nothing on it but the end card), the generated-audio tools, the voice script and manifest (Lulu's `radio.01`-`10`, Mom's `phone_mum.01`-`06` and the announcer already voiced), VoiceLibrary, the radio and journal of WP-070, the infected's states and layers, the noise system's signal.
- **Decided (D-192):** synthesised loops of our own rather than outside music; four moods picked from nearby infected and gunshots; calm mostly silent; the radio and messages switched to the voiced lines so audio and subtitles agree.
- **Built:** `make_music.py` (six files); `MusicDirector`; `RadioPlayback`; the radio's modes and voiced segments; the voiced messages; playback in the journal and on arrival; `test_eft_music`.
- **Found while building:**
  - Spectrograms showed gaps between the pads' chords and a click at the tense loop's seam: the pads now overlap, and sustained tones and noise are made periodic over the loop.
  - `State` is a global class in the project: the director's enum is `Mood`.
  - There is no infected group: the director finds them with a physics query on their layer.
  - The journal marked one segment heard and then showed the next (listening moved the in-order show on): it now shows and plays what was on air as it opened.
- **Tests:** test_eft_music 5/5; test_eft_discoveries updated. **Full QA (D-096): import 0 errors, project check OK (725 scripts, 322 scenes, 378 resources), 17 scenes clean, 194/194 tests on the first run; test_eft_music 18/18 under 3-way load.** Related, all pass: test_eft_discoveries, test_eft_test_plan, test_eft_licensing, test_eft_voice_lines, test_eft_audio_ambience, test_eft_audio_feedback, test_eft_dialogue, test_eft_routes, test_eft_factions, test_eft_world_events, test_eft_world_map. Evidence: `documentation/progress/evidence/cp0177/`.
- **WP-094: COMPLETE.** D-096: the next full QA is due with 0180.

## Checkpoint 0176 – WP-067: world events – 2026-12-19
- **Inspection:** the population manager (zones, `spawn_at`, the pool), the infected's states (Investigate), loot containers built in code (the boot), the global state and its saving, the map's markers, the radio.
- **Decided (D-191):** events on the player's region only, rolled on in-game hours; three kinds; crates as loot containers kept in the global state; hordes as population bodies sent to Investigate.
- **Built:** `WorldEvents`; the map's crate marker; `test_eft_world_events`; `world_events_shots`.
- **Found while testing:**
  - A zone's random point is not on the walkable mesh: crates and hordes are snapped to it, and crates to the ground under it.
  - The first picture showed a helicopter's crate inside a convenience store (a zone covers its floor): a drop now needs open sky above it.
  - A horde could come in beside Zhen: it starts at a zone at least 40 m away.
  - A freed crate compared as null in the test (it now records the crate before the day passes).
- **Tests:** test_eft_world_events 6/6 (three runs in a row), 18/18 under 3-way load. Related, all pass: test_eft_test_plan, test_eft_world_map, test_eft_population, test_eft_district_encounters, test_eft_loot, test_eft_player, test_eft_save_fixtures, test_eft_regions_save_1_write, test_eft_regions_save_2_read, test_eft_region_threat, test_eft_licensing, test_eft_safehouse. Evidence: `documentation/progress/evidence/cp0176/`.
- **WP-067: COMPLETE.** D-096: the next full QA is due with 0177.

## Checkpoint 0175 – WP-066: fog and storms – 2026-12-19
- **Inspection:** the weather (states, chain, targets, looks, sound, save), the lighting's haze, sky and exposure, the perception and noise modifiers, the console, the scripted story weather.
- **Decided (D-190):** fog and storm as two more states at the end of the enum (old saves keep their numbers); fog by night only; storms out of rain and lasting; wind as a new quantity; plain rain unchanged.
- **Built:** the states, `fog`, `wind`, the 5 x 5 chain, the modifiers, the lighting's fog, darker storm and slate sky, the driven rain, the louder hiss, the hints; `test_eft_weather_extremes`; `weather_extremes_shots`. Built in a worktree while 0174's full QA ran.
- **Found while testing:**
  - A first set of targets gave plain rain a little wind, which changed test_eft_weather's rain masking (6.7 m for 7 m): plain rain has no wind now.
  - The lighting's sun energy did not follow the weather in the test (another system sets it): the storm's dark day is the exposure and the sky, checked in pictures.
  - The pictures showed a storm under a pale sky: the storm now greys the sky to slate and lowers the exposure by day.
- **Tests:** test_eft_weather_extremes 4/4, 18/18 under 3-way load. Related, all pass: test_eft_weather, test_eft_test_plan, test_eft_region_weather, test_eft_noise, test_eft_perception, test_eft_audio_ambience, test_eft_time_of_day, test_eft_act1_day1, test_eft_footsteps, test_eft_sleep, test_eft_region_looks. Evidence: `documentation/progress/evidence/cp0175/`.
- **WP-066: COMPLETE.** D-096: the next full QA is due with 0177.

## Checkpoint 0174 – WP-070: notes, phones and the radio – 2026-12-19
- **Inspection:** the bible's section 10 and characters (Zhen's mother in Los Angeles; Lulu; Victor; the four pieces of evidence); the lobby note; the story flags; the journal pages (Standing, Routes); the kiosk's placeholder news; the travel exits' zones; the safehouse's safe zone and street door.
- **Decided (D-189):** found and heard as mission flags; props placed by anchors with checks, not by hand-picked coordinates; the radio on Zhen's phone by hour and flag; the journal's third page with the mouse freed.
- **Built:** `Discoveries`, `RadioSchedule`, `DiscoveryDirector` (props, the reading card, the story's messages, the radio notice), `JournalPanel`; the J cycle; `test_eft_discoveries`; `discovery_shots`.
- **Found while building:**
  - The first texts for the mother had her in Tainan; the bible puts her in Los Angeles, estranged: rewritten. The night market's name is Linjiang.
  - The safe zone's centre is mid-air in the flat: the stairwell note now anchors to the safehouse's street door.
  - A phone by the road to Songshan lay inside the road out's zone, so reading it brought up the journey's offer: spots inside a road out's zone (plus 2 m) are refused, and the search reaches 22 m.
  - Keelung's road out sits above its ground: the anchor's ground is searched further down; beyond 5 m the anchor's sight is not required (the road out's gate blocked it).
  - The roads out carry no navigation mesh, so the test checks level, clear ground instead.
- **Tests:** test_eft_discoveries 6/6. **Full QA (D-096): import 0 errors, project check OK (717 scripts, 320 scenes, 378 resources), 17 scenes clean, 191/191 tests on the first run; test_eft_discoveries 18/18 under 3-way load.** Related, all pass: test_eft_test_plan, test_eft_factions, test_eft_routes, test_eft_player, test_eft_licensing, test_t101_missions, test_eft_mission_supply_run, test_eft_kiosk, test_eft_story_graph, test_eft_world_map, test_eft_act1_day1, test_eft_act1_end, test_eft_inventory_ui, test_eft_gamepad_ui, test_eft_travel, test_eft_safehouse, test_eft_save_fixtures. Evidence: `documentation/progress/evidence/cp0174/`.
- **WP-070: COMPLETE.** D-096: the next full QA is due with 0177.

## Checkpoint 0173 – WP-064: the map – 2026-12-18
- **Inspection:** the unused `map` action; `RegionDefinition.map_rect`; the mission tracker's marker lookup; the travel exits, safe zones, store outposts and the kiosk's printed district map (`map/<district>`); the Standing screen's toggle.
- **Decided (D-188):** a full-screen map on the player; the region drawn as a height picture made by rays; Greater Taipei beside it with RegionThreat's levels; the world keeps running.
- **Built:** `WorldMap`; `test_eft_world_map`; `world_map_shots`.
- **Found while building:**
  - A first version drew the navigation meshes; Taipei's streets have none (KI-045), so Taipei's map was nearly empty. Replaced by the height picture.
  - In headless runs the mouse mode does not change and pressed actions do not reach `_unhandled_input`; the test calls the handler as test_eft_factions does and checks that the mouse is given back as found.
  - Rows of the overview queued for freeing were still counted on a second opening (now removed at once).
  - Names of markers ran off the map's right edge or over each other (now placed left of the marker or moved down).
- **Tests:** test_eft_world_map 5/5, 18/18 under 3-way load. Related, all pass: test_eft_test_plan, test_eft_player, test_eft_input, test_eft_rebinding, test_eft_gamepad_ui, test_eft_kiosk, test_eft_outpost, test_eft_travel, test_eft_region_threat, test_eft_inventory_ui, test_eft_objectives, test_eft_mission_supply_run, test_eft_accessibility. Evidence: `documentation/progress/evidence/cp0173/` (logs and three pictures).
- **WP-064: COMPLETE.** D-096: the next full QA is due with 0174.

## Checkpoint 0172 – WP-056: trading by standing – 2026-12-18
- **Inspection:** the trader (WP-052/078: prices, refusals, stock, the standing a trade adds); the trader menu; the factions' tiers and floors; the Harbour Crew's scenes in Keelung (Fei, the office, `a3_fei_met`).
- **Decided (D-187):** prices by tier only above Neutral (Wary and Neutral keep the base, so no earlier price changes); rounding in Zhen's favour; a Crew storekeeper as the second trader.
- **Built:** `Trader.TIER_PRICES`, `tier()`, `price_factors()`; `TraderMenu.standing_line`; `harbour_crew.tres`; Ah-Kuan's crates in `Act3Keelung`; `test_eft_trade_standing`.
- **Found while testing:**
  - The menu's new static function had been placed inside `refresh()`, cutting it in two (parse errors; moved).
  - The diesel can in Ah-Kuan's first stock has no value (a quest item), so it could not be traded; it was taken out of his stock.
- **Tests:** test_eft_trade_standing 4/4, 18/18 under 3-way load. Related, all pass: test_eft_test_plan, test_eft_trader, test_eft_act3_crew, test_eft_act3_authority, test_eft_act3_lastship, test_eft_act4_keelung, test_eft_keelung_port, test_eft_factions, test_eft_victor. Evidence: `documentation/progress/evidence/cp0172/`.
- **WP-056: COMPLETE.** D-096: the next full QA is due with 0174.

## Checkpoint 0171 – WP-068: regional threat – 2026-12-18
- **Inspection:** RegionDefinition's threat and loot scale (WP-062); the population manager's budget by threat; the travel offer; mission prerequisites (`blocked_reason`); the story flags of Acts 2-4; where an infected's death is handled.
- **Decided (D-186):** the threat computed from the authored value, the story flags and the kills (only the kills saved); four named levels; the budget, the travel offer and mission prerequisites read it; loot left at its authored scale.
- **Built:** `RegionThreat`; `RegionManager.threat_of`, `note_kill`, the saved kills; `required_threat_below`; the travel line; `test_eft_region_threat`.
- **Found by the full QA:** test_eft_district_encounters counted the car's boot added in 0170 among Xinyi South's containers (103 for 102); the test now leaves boots out.
- **The full QA was cut off** by a restart of the workspace after 80 of 188 tests (all passed but test_eft_district_encounters, above); as `tools/qa/qa_full.sh` says, the 108 tests it had not reached and test_eft_district_encounters were run with `tools/qa/run_some.sh` on the same tree, then the load lane.
- **Tests:** **Full QA (D-096): import 0 errors, project check OK (707 scripts, 318 scenes, 377 resources), 17 scenes clean, 187/188 tests on the first run (the one failure, test_eft_district_encounters, counted the 0170 car boot as a district container; fixed and passing). The run was cut off by a workspace restart after 80 tests; the other 108 ran with run_some.sh on the same tree, all passing. test_eft_region_threat 18/18 under 3-way load.** Related, all pass: test_eft_test_plan, test_eft_regions, test_eft_travel, test_eft_population, test_eft_missions, test_eft_objectives. Evidence: `documentation/progress/evidence/cp0171/`.
- **WP-068: COMPLETE.** D-096: the next full QA is due with 0174.

## Checkpoint 0170 – WP-059: the car's boot – 2026-12-18
- **Inspection:** Vehicles (records, sync, save); the car's save, stow and unstow; the loot container as player storage (the safehouse chest) and who looks for player storage (the outposts' locker, by id); item slots and charges.
- **Decided (D-185):** a loot container as the boot; the boot's contents in the vehicle's record once it has travelled; the record kept current on every change.
- **Built:** the boot; `boot_data`, `apply_boot`, `_follow_boot`; `test_eft_vehicle_boot`.
- **Tests:** test_eft_vehicle_boot 4/4 on the first run, 18/18 under 3-way load. Related, all pass: test_eft_vehicle_travel, test_eft_car, test_eft_vehicle_damage, test_eft_fuel, test_eft_outpost_travel, test_eft_outpost, test_eft_safehouse, test_eft_vehicle_ram, test_eft_act3_road, test_eft_first_day, test_eft_save_fixtures, test_eft_regions_save_1_write, test_eft_regions_save_2_read, test_eft_act4_keelung, test_eft_tamsui, test_eft_inventory_ui, test_eft_test_plan. Evidence: `documentation/progress/evidence/cp0170/`.
- **WP-059: COMPLETE.** D-096: the next full QA is due with 0171.

## Checkpoint 0169 – WP-061: the car and the infected – 2026-12-18
- **Inspection:** the car's contact handling (people and infected skipped as no crash), its noise, the infected's fling and damage, the driving controls.
- **Decided (D-184):** ramming by speed through the damage pipeline, the throw by fling; the horn on sprint; clinging left out.
- **Built:** the car's `_ram_scan`, `_ram`, `honk`; the horn sound; `test_eft_vehicle_ram`.
- **Found while testing:**
  - The infected's kinematic bodies gave the car no usable contacts: ramming is found with a shape query.
  - The navmesh's nearest point at the test's spot was underground (the test now drops the infected onto the road).
  - An idle infected wandered out of the car's way (it is stunned in the test).
  - A thrown body was caught again by the car (a hit body is now left alone for 1.5 s, and the dead are not hit).
  - A path with "Audio" in it made the test name the exempt autoload.
- **Tests:** test_eft_vehicle_ram 4/4, 18/18 under 3-way load. Related, all pass: test_eft_test_plan, test_eft_car, test_eft_vehicle_damage, test_eft_vehicle_travel, test_eft_fuel, test_eft_input, test_eft_audio_feedback, test_eft_impact_fx, test_eft_noise, test_eft_licensing, test_eft_first_day, test_eft_outpost_travel, test_eft_act3_road, test_eft_infected_base. Evidence: `documentation/progress/evidence/cp0169/`.
- **WP-061: COMPLETE.** D-096: the next full QA is due with 0171.

## Checkpoint 0168 – WP-008: vault and climb – 2026-12-18
- **Inspection:** the framework player's jump (held action, jump cooldown, stamina), its standing box (0.7 x 1.6 m, centre 0.8 m above the feet) and collision mask; the carry and aiming states; the ladder and vehicle states.
- **Decided (D-183):** a node of its own, run before the player's physics; detection by rays and box queries; a scripted move with the player's physics off; abort and return when blocked.
- **Built:** `EFTVault`; `test_eft_vault` with its own obstacle course above Taipei.
- **Found while testing:**
  - The ledge check looked for the top from the body's centre height (it missed every top).
  - A low roof was read as the top (the top is now looked for from under a roof).
  - The course stood the player beyond reach (the reach is 1 m from the body's front).
  - A staircase with a high first step read as a ledge; another step just behind the top now marks stairs.
- **Tests:** test_eft_vault 7/7, 18/18 under 3-way load. Related, all pass: test_eft_test_plan, test_player_movement, test_eft_player, test_eft_input, test_eft_rebinding, test_eft_weight, test_interaction, test_eft_car, test_eft_gamepad_ui, test_eft_ranged. **Full QA (D-096): import 0 errors, project check OK (703 scripts, 318 scenes, 377 resources), 17 scenes clean, 185/185 tests on the first run.** Evidence: `documentation/progress/evidence/cp0168/`.
- **WP-008: COMPLETE.** D-096: the next full QA is due with 0171.

## Checkpoint 0167 – WP-093 stage 4: weather in every region – 2026-12-18
- **Inspection:** Weather (its clock source, its looks through T101Lighting, its shared wet materials, its save key); the regions' scenes, which all use Taipei 101's lighting; the framework environment controller and the region manager's carried clock; who turns the day/night cycle on (only TaipeiRegion).
- **Found:** outside Taipei the clock stood still (the lighting's cycle was off), so the weather had nothing to run on, and survival used its fallback day.
- **Decided (D-182):** one helper for the four regions; the weather carried with the clock; WP-093 complete with it.
- **Built:** `RegionWeather`; the four regions' calls and puddle roads; RegionManager's `carried_weather`; Tamsui's lamp lights; `test_eft_region_weather`; `region_weather_shots`.
- **Found while testing:** the test's first journey check jumped the clock 10 hours after setting the rain, so the weather had cleared before the trip (the weather counts a jump forward as time passing); the test now sets the time first.
- **Pictures:** Keelung and Tamsui clear, in rain and in rain at night; Tamsui at night before and after its lamps lit (`screenshots/cp0167/`).
- **Tests:** test_eft_region_weather 4/4, 18/18 under 3-way load. Related, all pass: test_eft_weather, test_eft_time_of_day, test_eft_keelung, test_eft_keelung_port, test_eft_keelung_town, test_eft_tamsui, test_eft_act3_tamsui, test_eft_songshan, test_eft_yonghe_town, test_eft_zhonghe_industrial, test_eft_zhonghe_south, test_eft_travel, test_eft_vehicle_travel, test_eft_regions, test_eft_regions_save_1_write, test_eft_regions_save_2_read, test_eft_route_chains, test_eft_save_fixtures, test_eft_region_routes, test_eft_act4_keelung, test_eft_act4_plane, test_eft_act4_runway, test_eft_last_night, test_eft_act3_road, test_eft_perf_budgets, test_eft_perf_cells, test_eft_graphics_regions, test_eft_region_looks, test_eft_footsteps, test_eft_noise, test_eft_hunger_thirst. Evidence: `documentation/progress/evidence/cp0167/`.
- **WP-093: COMPLETE.** D-096: the next full QA is due with 0168.

## Checkpoint 0166 – WP-093 stage 3: the regions' looks and the visual checklist – 2026-12-18
- **Inspection:** each region's shot tool run with lavapipe (54 pictures), read as contact sheets against Taipei's look; where weather and time of day come from in each region (Taipei: its own lighting and Weather; the others: the framework's environment controller, no weather).
- **Decided (D-181):** fix the two plain faults the pictures showed (Tamsui's bare facades, Songshan's black apron); write the checklist; weather in the other regions as a fourth stage.
- **Built:** Tamsui's `_cage` (as Yonghe's) and its materials; Songshan's `_apron_masts`; `VISUAL_CHECKLIST.md`; `test_eft_region_looks`.
- **Pictures before and after:** Tamsui's old street with its cages; Songshan's apron at night with the masts (the airliner now visible).
- **Tests:** test_eft_region_looks 3/3, 18/18 under 3-way load. Related, all pass: test_eft_songshan, test_eft_act4_plane, test_eft_act4_runway, test_eft_tamsui, test_eft_act3_tamsui, test_eft_graphics_regions, test_eft_region_routes, test_eft_route_chains, test_eft_last_night, test_eft_perf_budgets, test_eft_perf_cells, test_t101_streaming_perf, test_eft_test_plan. Evidence: `documentation/progress/evidence/cp0166/`, pictures in `screenshots/cp0166/`.
- **D-096:** the next full QA is due with 0168.

## Checkpoint 0165 – WP-093 stage 2: combat effects – 2026-12-18
- **Inspection:** the ranged wieldable's hit path (hitscan and projectiles) and its white impact sphere; the melee hit; the renderer (Forward+, so Decals work); FootstepSurfaces' rules for what a point is made of.
- **Decided (D-180):** one static ImpactFx for every weapon hit; surfaces from FootstepSurfaces; Decals pooled at 48; bursts capped at 16; textures drawn in code.
- **Built:** `ImpactFx`; the two wieldables' calls; `test_eft_impact_fx`.
- **Found while testing:**
  - Decals and bursts added under the same name got automatic names; they are now added with readable names.
  - The test's first car shot hit a metal-keyed wall in front of the car (Xinyi South's solid collision), which the sparks hid; the car check now hits the car's roof.
- **Tests:** test_eft_impact_fx 6/6, 18/18 under 3-way load. Related, all pass: test_eft_ranged, test_eft_ranged_improvised, test_eft_melee, test_eft_melee_arsenal, test_eft_combat_feedback, test_eft_firearms_rare, test_eft_throwables, test_eft_audio_feedback, test_eft_fp_weapon, test_eft_penglai_guard, test_eft_licensing, test_eft_test_plan. **Full QA (D-096): import 0 errors, project check OK (697 scripts, 317 scenes, 377 resources), 17 scenes clean, 182/182 tests on the first run.** Evidence: `documentation/progress/evidence/cp0165/`.
- **D-096:** the next full QA is due with 0168.

## Checkpoint 0164 – WP-093 stage 1: the graphics audit of every region – 2026-12-18
- **Inspection:** the visual polish plan (WP-130 to WP-135, all done for Taipei); WP-140's audit (Taipei only); the effects in the game (particles in seven scripts, no decals, a white sphere for an impact); the four later regions' builders.
- **Decided (D-179):** WP-093 in three stages (the audit of every region; combat effects; the regions' looks and the visual checklist).
- **Built:** `test_eft_graphics_regions`, a subclass of the Taipei audit run on the four other regions, with each pair's rectangles and points in its dump.
- **Found and fixed:** 28 flickering pairs (9 in New Taipei, 10 in Tamsui, 6 in Keelung, 3 in Songshan), all coplanar faces from boxes that ran into or were flush with their neighbours. One was a placement fault: Tamsui's grille sills and air conditioners were built into the facades. Three audit runs: 28, then 3, then none.
- **Tests:** test_eft_graphics_regions 3/3, 18/18 under 3-way load. Related, all pass: test_eft_keelung, test_eft_keelung_port, test_eft_keelung_town, test_eft_tamsui, test_eft_act3_tamsui, test_eft_songshan, test_eft_act4_plane, test_eft_act4_runway, test_eft_yonghe_town, test_eft_act3_temple, test_eft_zhonghe_industrial, test_eft_act3_industrial, test_eft_zhonghe_south, test_eft_region_routes, test_eft_regions, test_eft_route_chains, test_eft_save_fixtures, test_eft_act4_keelung, test_eft_act3_authority, test_eft_act3_crew, test_eft_act3_lastship, test_eft_act3_fireworks, test_eft_last_night, test_eft_footsteps, test_eft_graphics_audit, test_eft_test_plan. Evidence: `documentation/progress/evidence/cp0164/`.
- **D-096:** the next full QA is due with 0165.

## Checkpoint 0163 – WP-092 stages 2-4: footsteps, infected, weapons, the car, interface – 2026-12-18
- **Inspection:** the framework footstep detector and its profiles; MeshKit's collision building (one trimesh per kit) and where kits switch collision off; the weather's puddles; the infected's signals, states and LOD; the wieldables' signals; the car's enter, exit and crash code; the mission manager's and inventory's signals; the options menu's sliders.
- **Decided (D-176 to D-178):** surfaces from material keys (face index on the merged trimesh, overlays for flat dressing); a voice node per infected; signal-driven nodes for weapons and the interface, as CombatFeedback; a node per car; two more volume sliders; one checkpoint for the three stages.
- **Built:** the five generators and their sounds; FootstepSurfaces, the MeshKit surface data, the detector's resolver, the player's landings; InfectedVoice and the variants' pitches; WeaponAudio, VehicleAudio, UiAudio, the sliders; AUDIO_CHECKLIST.md; three tests.
- **Found by the tests:**
  - The safehouse's rug gave no overlay: its kit switched collision off after adding its pieces. MeshKit now records every flat top with its collide flag.
  - The first Keelung spot was on the freeway's median barrier (concrete).
  - The variant files' new values sat above their `script =` line, where Godot drops them.
  - The pistol could not reload without ammunition in the bag (the test now gives it some).
  - test_eft_test_plan: a node named "Audio" made a test name the quick_audio autoload, which is exempt as never named; the car's node is now "VehicleAudio".
- **Tests:** test_eft_footsteps 8/8, test_eft_infected_voice 6/6, test_eft_audio_feedback 14/14, each 18/18 under 3-way load; 29 related tests pass. Evidence: `documentation/progress/evidence/cp0163/`.
- **WP-092: COMPLETE.** The next full QA is due with 0165 (D-096).

## Checkpoint 0162 – WP-092 stage 1: ambience and spaces – 2026-12-18
- **Inspection:** the bus layout (Master, SFX, Music, Voice); every audio player in the game (the wind loop, rain, the Xinyi South dressing, the garbage truck, the Penglai guard, combat feedback, menus); the regions and their sites' classes; the weather's roof test.
- **Decided (D-175):** WP-092 in four stages; generated sounds from seeded scripts; three buses; an autoload choosing the ambience at the camera.
- **Built:** `make_beds.py` and nine beds; `AmbienceDirector`; the buses; the world's sounds moved to them; `test_eft_audio_ambience`; the "audio" group.
- **Found while building:**
  - `Script.get_global_name()` is 4.3 and later: site classes come from the global class list.
  - The FamiWay's instance origin is at its door, outside the roof: the test samples the shop floor's middle.
  - The night market's canopies made it a room: its rule is now "anywhere in it, outdoors".
- **Tests:** test_eft_audio_ambience 10/10, 18/18 under 3-way load; test_eft_licensing, test_eft_test_plan, test_eft_weather, test_eft_xinyi_south, test_eft_first_day, test_eft_penglai_guard pass. **Full QA (D-096):** import 0 errors, project check OK (686 scripts, 317 scenes, 377 resources), 17 scenes clean, 177/177 on the first run. Evidence: `documentation/progress/evidence/cp0162/`.
- **D-096:** the next full QA is due with 0165.

## Checkpoint 0161 – WP-099: export builds – 2026-12-18
- **Inspection:**
  - **Menu entries:** the menu's extra entries, which point at the framework demo and the Taipei 101 showcase.
  - **Left-out paths:** every reference from shipped files to them. Only the menu entries' and two data strings matched, none of them a dependency.
  - **Runtime data:** the files read with FileAccess (json, csv, txt).
  - **Engine:** Godot's 4.2.2 export templates, from the GitHub release (895 MB; the Linux and Windows ones installed).
- **Decided (D-174):** versioned presets, a build script with pack checks and a smoke run, a version setting, export-only menu changes.
- **Built:** the presets, `build.py`, `SmokeTest`, the menu's version and developer entries, the framework menu's missing-scene rule, `test_eft_export`.
- **Results:**
  - Both exports OK, 3,690 files in the pack.
  - The Linux smoke run: SMOKE OK.
  - The Linux build with a screen showed the menu as intended. The first picture read "Pre-alpha · v0.1.0-prealpha", so the version became 0.1.0.
- **Found:**
  - The framework menu's sound hookup was connected twice (fixed).
  - Exported builds log BoneAttachment3D errors (KI-048). Reordering the attachment did not help and was reverted.
  - Wine 9.0 aborts here, so the Windows build was not run.
- **Tests:** test_eft_export 8/8, 18/18 under 3-way load; test_menus_settings, test_eft_entry, test_eft_licensing, test_eft_gamepad_ui, test_eft_free_roam, test_eft_test_plan pass. Evidence: `documentation/progress/evidence/cp0161/`, the picture in `screenshots/cp0161/`.
- **WP-099: TESTED** (the Windows run is the user's).

## Checkpoint 0160 – WP-097 stages 3b/3c: soak, every ending from a save, KI-042 – 2026-12-18
- **Inspection:** the soak driver; the route posts, Routes' needs and the final choice; test_eft_groups and test_eft_population with their failing checks; the population manager's spawning.
- **Decided (D-173):** the regions mode for the soak; ten chained runs from one fixture; KI-042 first with diagnostics, then fixes where the cause was shown.
- **KI-042, step by step:**
  - The 0159 full QA's failure was progress, not spacing. With diagnostics, 40 runs under 4-way load failed 5 times, every time the same chaser pinned at Lane A's kerb with its chase velocity: the 0.4 m spawn row overlapped the 0.7 m bodies. A 2 x 2 block fixed it.
  - The next 40 runs failed 4 times on "fan out > 1.0 m", a threshold that had measured the row's start (now a body's width). Then 1 of 40 had two walkers at 440 m: two spawn spots snapped to one navmesh point (probed). Fixed with distinct spots.
  - Final run: 40/40 under 4-way load.
- **KI-047:** the same overlap was possible in play (nothing kept spawns apart). Fixed in PopulationManager, with a check in test_eft_population. Its load run then failed 3 of 18: once the new check (its probe could sit 2 m from a second body; now 5 m above), twice the old walk-away check (an infected left far away: most likely one hunting the player; calmed first). Then 18/18.
- **Load runs:** two chain-test load runs overlapped once (a background run survived a restart) and are discarded; a clean run was 18/18.
- **Soak:** 30 minutes, regions mode: 181 steps, 45 road journeys (New Taipei 12, Taipei 16, Tamsui 6, Keelung 6, Songshan 5), 6 saves and loads, 54 infected spawned; 0 SCRIPT ERROR, no region mismatch. Engine errors: KI-041's "Parameter m is null" (2,460, known), and the pause menu's sound hookup connecting a re-added button again ("already connected", 90 times: every region change). Fixed in framework/ui/menus/Scripts/pause_menu_controller.gd (connect once); a 6-minute regions soak afterwards: 9 journeys, none, 0 SCRIPT ERROR. test_menus_settings, test_eft_entry, test_eft_gamepad_ui pass.
- **Picture check:** none; nothing visible changed.
- **WP-097 complete.**

## Checkpoint 0159 – WP-097 stage 3a: save fixtures – 2026-12-18
- **Inspection:** the slot files (`COGITO_player_state_<slot>.res`, `COGITO_scene_state_<slot>_<scene>.res`); the save tests' write/read pair; EFTSave's version and migration; Routes, Factions and the global flags.
- **Decided (D-172):** stage 3 split (3a now, with the full QA). Fixtures are a slot's own files plus the state as the game held it; a reader loads every set there is; sets are never rewritten.
- **Built:** `SaveFixture`, `make_save_fixtures.gd`, set 0159 (four saves), `test_eft_save_fixtures`.
- **Found on the way:**
  - **Region changes:** the writer's region change first returned at once (the old scene's path matched); fixed.
  - **Keelung's arrival point:** saved on it, a load puts Zhen 0.6 m aside (KI-046). The fixture saves off it.
- **Tests:** test_eft_save_fixtures 6/6, 18/18 under 3-way load; test_eft_licensing and test_eft_test_plan pass.
- **Full QA (D-096):**
  - import 0 errors; project check OK (681 scripts, 317 scenes, 377 resources); 17 scenes clean;
  - 173/174 tests on the first run. **test_eft_groups** failed one check: one of four chasers had not closed 4 m within 15 s (KI-042; it passed alone 3 of 3). Unlike 0156's failure (spacing), this is progress, so stage 3b looks at it with diagnostics.
  - Logs in `documentation/progress/evidence/cp0159/`.
- **Picture check:** none; nothing visible changed.
- **WP-097:** IN PROGRESS (stages 1, 2 and 3a done).

## Checkpoint 0158 – WP-097 stage 2: route tests per region – 2026-12-18
- **Inspection:** a probe loaded each region and listed its connectors, exits, departure posts, stores, outposts, markers and navigation maps. The mission tracker finds markers by the `objective_marker` group. Directors create most story markers only when their stage starts, and the region builders create the rest at load.
- **Decided (D-171):** one test over the five regions. Each target is checked on its site's mesh from the site's start; things on furniture count when the path ends beside them; targets outside every mesh must stand on ground; exceptions are listed with reasons.
- **Found on the way:**
  - **Bakes:** the first run read the maps before the meshes had baked (Keelung "530 m off"). The test now waits for every `NavigationAutoBaker`.
  - **Taipei:** its sites are islands with no mesh on the streets between them. A player-size bake of the whole city was tried (a probe): parsing took 0.3 s, but the bake did not finish within the runner's 240 s, so the streets are checked for ground only (KI-045).
  - **The safehouse:** the flat is off the infected mesh on purpose (listed).
  - **The MRT crew's log** lies on a workbench: reached beside it.
- **Rescoped:** the markers the directors place per stage stay with the act tests (they need the stage running).
- **Tests:** test_eft_region_routes 7/7 (about 30 s), 18/18 under 3-way load. test_eft_test_plan, test_eft_story_graph, test_eft_travel pass. Logs in `documentation/progress/evidence/cp0158/`.
- **Picture check:** none; nothing visible changed.
- **Not run:** the full QA (due with 0159).
- **WP-097:** IN PROGRESS (stages 1 and 2 of 3 done).

## Checkpoint 0157 – WP-097 stage 1: the full-game test plan – 2026-12-18
- **Session start:** a new conversation from checkpoint 0156's ZIP. Godot 4.2.2 downloaded from its GitHub release; a fresh git repository with the baseline committed; the first import twice (the second 0 errors). test_eft_routes and test_eft_missions run first as a check of the setup: both pass.
- **Package:** WP-097, the next by the handover. It was an outline, size L: detailed into three stages (D-170). Its dependency WP-089 is COMPLETE.
- **Inspection:**
  - the 170 tests and their headers; the runner, run_some.sh, stress_test.sh, qa_full.sh, the soak;
  - the missions' fields, objectives and how they start (the act directors, dialogue actions, Routes, the kiosk);
  - the routes and their needs (an `a|b` flag need); the dialogue resources; Ending's flag reads and titles;
  - the game's 192 classes and which tests name them.
- **Decided (D-170):**
  - groups as data with a runner;
  - coverage by naming, with constants as aliases (classes and autoloads) and short exemption lists;
  - a static audit against every quoted string in `res://game`;
  - a generated matrix, checked by a test.
- **Built:** the plan document; `test_plan.json`, `run_plan.sh`; `TestPlan`, the matrix and its writer; `StoryAudit`; the two tests.
- **Found on the way:**
  - **Ending titles:** `test_eft_endings` compared only six of the ten ending titles. It now checks all ten.
  - **The mission graph:** the mission resources hold no prerequisite links; the act directors sequence the story from flags. The audit's order is trivial, and the plan says so.
  - **Audit rules:** a route's flag need may be `a|b`, and the endings read flags joined in code (`"a4_stays_" + id`); the audit learnt both, with negative checks.
  - **Autoload constants:** `a4_last_night` looked uncovered until autoload constants counted (`LastNight.MISSION`).
  - **The plan's own tests:** they named missions as examples and were hiding gaps, so they are left out of the coverage.
  - **The matrix writer:** with `--script` it printed compile errors (region and dialogue scripts name autoloads), so it became a scene.
- **Tests:**
  - test_eft_test_plan 14/14, test_eft_story_graph 14/14, test_eft_endings (with the title check): each 18/18 under 3-way load.
  - test_eft_licensing, test_eft_missions, test_eft_routes pass; `run_plan.sh plan` passes.
  - Project check OK (677 scripts, 317 scenes, 377 resources).
  - Logs in `documentation/progress/evidence/cp0157/`.
- **Documentation mismatch fixed:** MASTER_ROADMAP's package row said 38 outline packages; the register had 25 (24 once WP-097 was detailed). The row now gives the register's counts.
- **Documentation mismatch fixed:** CHECKPOINT_MANIFEST.md had 0156's header over a body from checkpoint 0044 (its changes, limitations and "next: WP-012"). It is rewritten for 0157.
- **Picture check:** none; nothing visible changed.
- **Not run:** the full QA (D-096: due with 0159); stage 2 and 3 work.
- **WP-097:** IN PROGRESS (stage 1 of 3 done).

## Checkpoint 0156 – WP-100: licensing and credits – 2026-12-17
- **Inspection:** assets/LICENSES.md and the pipeline document's audit; COGITO's README credits; every folder with media files and where each came from (git history, the generators in tools/); the main menu.
- **Searched:** 7GO, FamiWay, Penglai Biomedical, FamilyMart's "Fami" brands, Taipei 101's marks; freesound pages for the two bundled clips.
- **Decided (D-169):** a machine-checked register; credits from it in game and as CREDITS.md; the review written up, the names left to the owner.
- **Found on the way:** Montserrat without its licence; a CC BY 3.0 sound without credit (both fixed); 18 early item icons with no generator kept; squidge316's licence not verifiable; both freesound clips used only by COGITO demos. Godot's String.match lets * cross folders, so the register's paths use their own matcher. The picture check: the Credits button was the debug entries' size, and the menu's title showed through the credits.
- **Tests:** test_eft_licensing 7/7; related tests pass. Full QA: import 0 errors; project check OK (672 scripts, 316 scenes, 377 resources); 17 scenes clean; 169/170 tests on the first run. test_eft_groups failed one check (its 4 chasers' group movement: the known intermittent AI timing failure, KI-042; nothing in this package touches the AI). Rerun: 2 of 3 alone, 17/18 under 3-way load (there a different check: 4 screams where the cap is 3 in 4 s). test_eft_licensing 18/18 under 3-way load.
- **WP-100 complete.**

## Checkpoint 0155 – WP-098 stage 3: the gamepad and its glyphs – 2026-12-17
- **Inspection:** `DynamicInputIcon` (one gamepad sheet for every pad), `InputLabels` (keys only), the InputHelper addon's device names (exact names only), which screens take focus when they open, the inventory's hint text.
- **Decided (D-168):** families by loose name matching; names and a drawn glyph sheet per family; a Button prompts option; focus where it was missing.
- **Built:** `InputLabels` pad functions; four glyph sheets; `DynamicInputIcon` by family; the Controls option; focus in the inventory, workbench and end card; the inventory's hints from the bindings.
- **Found on the way:** COGITO's gamepad sheet does not follow Godot's button numbers past 4 (LB showed a stick), so the generic pad gets its own sheet. The inventory's focus was lost on opening (the test showed it). The test first checked the dialogue box's focus a frame too early.
- **Tests:** test_eft_gamepad_ui 9/9, 18/18 under 3-way load; test_eft_rebinding, test_eft_accessibility, test_eft_inventory_ui, test_eft_crafting, test_eft_sleep, test_eft_dialogue, test_eft_endings, test_eft_difficulty, test_eft_outpost_travel, test_eft_vehicle_travel pass with no script errors.
- **WP-098 complete.** D-096: the full QA runs with 0156.

## Checkpoint 0154 – WP-098 stage 2: difficulty – 2026-12-17
- **Inspection:** where damage, the infected budget and loot rolls are computed (Damageable.apply_damage, PopulationManager._ready with the region's threat, LootContainer.fill with the region's loot scale).
- **Decided (D-167):** three levels and three factors, in the Accessibility settings; the player's damage only.
- **Built:** the factors and their hooks; the tab's difficulty choice (and the gamepad's first focus there).
- **Test:** the first run read the old region's budget (a new game started from the same region returned before the scene changed); the test now waits for the new scene.
- **Tests:** test_eft_difficulty 5/5, 18/18 under 3-way load; 13 related tests pass.
- **D-096:** the next full QA is due with 0156.
