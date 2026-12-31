# Handover archive (as it stood at checkpoint 0111)

**Purpose:** the next-session handover as it had grown by checkpoint 0111, kept unchanged for its history (per-package test evidence for WP-000 to WP-043, the M2 and M3 progress paragraph). The current handover is [NEXT_SESSION_HANDOVER.md](NEXT_SESSION_HANDOVER.md), rewritten at 0111 (D-123).

---

# Next session handover

## Project
- **Name:** Escape from Taiwan
- **Checkpoint:** 0044 (`EscapeFromTaiwan_Checkpoint_0044.zip`) – **M1 candidate** · **Date:** 2026-12-07
- **Engine:** Godot 4.2.2-stable · **Branch:** `escape-from-taiwan` (commit "WP-043: MVP playthrough and M1 candidate (checkpoint 0044)")
- **Current phase:** P1 – Project foundation, tooling and free roam (in progress) · **Next milestone:** M1 Minimum viable prototype

## Status
- **Last completed work package:** WP-003 (COMPLETE); WP-043 is TESTED (M1 candidate; manual checklist pending).
- **Completed packages:** WP-000, WP-103, WP-001, WP-112, WP-104, WP-102, WP-002, WP-005, WP-009, WP-047, WP-032, WP-011, WP-012, WP-013, WP-014, WP-015, WP-113, WP-033, WP-034, WP-035, WP-016, WP-017, WP-004, WP-006, WP-021, WP-022, WP-023, WP-024, WP-007, WP-018, WP-025, WP-028, WP-029, WP-038, WP-039, WP-036, WP-040, WP-041, WP-042, WP-019, WP-003.
- **In progress:** none.
- **Blocked:** none. WP-004 is unblocked (CC0, swappable – D-010), but the session may need the user to upload asset packs if downloads are blocked (KI-019).

**Direction since checkpoint 0001 (WP-103):**
- first-person gameplay on COGITO (D-021, D-022);
- free-roam debug mode (D-024, WP-104);
- CC0 swappable assets (D-010); single player (D-015);
- improvised weapons with rare firearms (D-016);
- serum powers (D-025, P29);
- first level and safehouse in Xinyi South on the Taipei 101 map (D-023, D-026).

## What exists (one paragraph)

There is no Escape from Taiwan gameplay yet. The project opens on the EFT menu; New Game drops the EFT first-person player (inventory, wieldables, civilian movement) on the balcony of the starting safehouse in Xinyi South (`game/world/regions/taipei/taipei_region.tscn`, start connector `XinyiSouthSafehouse`, WP-035), facing Taipei 101. The Free Roam entry opens it in free-roam mode: no saving, invulnerable, every camera, N for noclip, F2 for the teleport panel (10 POIs). See CURRENT_PROJECT_STATE section 1a. What else the project has:

- A tested, genre-neutral Cogito-derived framework (`framework/`, `modules/`): player movement, first-person/shoulder/orbit cameras, interaction, attributes, a COGITO slot inventory with containers, quests, save/load, scene management, world streaming, an AI navigation agent with a state machine, environment/day-night and menus.
- A full-scale Taipei 101 + Xinyi showcase level (`taipei101/`), tested and showing a normal, functioning city. Only Taipei 101 can be entered; every other building is a solid shell (KI-018).
- A headless QA harness (`tools/qa/`, 19 suites, 351 checks).

Details: `documentation/project/CURRENT_PROJECT_STATE.md`.

## Known issues that matter now
- **KI-001** – `test_interaction.gd` failed 2 checks once in the audit run (passed 6 re-runs). Before trusting a failure in that suite, re-run it; WP-102 fixes it.
- **KI-022** – AI agents don't avoid each other; it matters for infected crowds (WP-022/025).
- **KI-025** – interiors keep normal lighting in the outbreak state (WP-048).

## Important decisions
- D-003 game code in `res://game/`; D-005 checkpoints via `tools/checkpoint/make_checkpoint.py`; D-006 branch `escape-from-taiwan`; D-007 every package adds `test_eft_*.gd` tests.
- D-027 convenience stores (7GO, FamiWay) as a core location and service network – design in `documentation/project/CONVENIENCE_STORES.md`.
- D-021 first person; D-022 weapons on wieldables; D-023 Xinyi South start; D-024 Story/Free Roam modes; D-026 Taipei region scene composes the Taipei 101 parts (confirm in WP-001).
- **Waiting for the user (non-blocking):** the exact safehouse spot (D-023), the power list and lore (D-025), the arsenal list (GDD section 7). D-012 (mission framework) was decided in WP-038.

## Files changed in the last session
- WP-043: `tools/qa/tests/test_eft_mvp_playthrough.gd` (new), `tools/qa/soak/` (new), `tools/qa/shots/perf_capture.*` (new), `documentation/progress/M1_MANUAL_CHECKLIST.md` (new), evidence, docs; no game code. Details in CHANGELOG.md.
- (previous) WP-003: `game/debug/dev_tools.gd` (new), `project.godot`, `game/core/controls.gd`, `documentation/project/CONTROLS.md`, `documentation/development/TESTING_STRATEGY.md`, `tools/qa/tests/test_eft_debug.gd` (new), `tools/qa/shots/debug_shots.*`, evidence, docs. Details in CHANGELOG.md.
- (previous) WP-019: `game/items/weapons/ranged_wieldable.gd` (new), `game/items/types/ranged_weapon_item_pd.gd` (new), `game/items/weapons/melee_wieldable.gd`, `game/systems/combat/weapon_definition.gd`, `aim.gd`, `game/items/definitions/weapon/*`, `ammo/*`, `game/items/weapons/definitions/*`, `game/items/loot_tables/*` (police_locker new), icons, `game/assets/models/weapons/*`, `asset_catalog.tres`, `game/player/eft_player.tscn`, `xinyi_south.gd`, tools scripts, `tools/qa/tests/test_eft_ranged.gd` (new), `test_eft_district_encounters.gd`, `tools/qa/shots/ranged_shots.*`, evidence, docs. Details in CHANGELOG.md.

## Tests
- **WP-043:** `test_eft_mvp_playthrough` 12/12 (18/18 under 3-way load); 20-minute soak 0 SCRIPT ERROR; performance capture (software rendering); full QA 59/59 ALL CHECKS PASSED. Evidence in `documentation/progress/evidence/cp0044/`.
- **WP-003:** `test_eft_debug` 13/13 (18/18 under 3-way load); `test_eft_input` re-run PASS; full QA 58/58 ALL CHECKS PASSED. Screenshots in `documentation/progress/evidence/cp0043/`.
- **WP-019:** `test_eft_ranged` 10/10 (18/18 under 3-way load); `test_eft_melee`, `test_eft_district_encounters` re-run PASS; full QA 57/57 ALL CHECKS PASSED. Screenshots in `documentation/progress/evidence/cp0042/`.
- **WP-042:** `test_eft_death` 10/10 (18/18 under 3-way load); full QA 56/56 ALL CHECKS PASSED. Screenshot in `documentation/progress/evidence/cp0041/`.
- **WP-041:** `test_eft_save_full_1_write` 2/2 + `_2_read` 16/16 (two processes), `test_eft_save_version` 6/6 (18/18 under 3-way load; the round-trip pair repeated 3/3 in sequence); full QA 55/55 ALL CHECKS PASSED. Logs in `documentation/progress/evidence/cp0040/`.
- **WP-040:** `test_eft_mission_supply_run` 9/9 (18/18 under 3-way load); full QA 52/52 ALL CHECKS PASSED. Screenshot in `documentation/progress/evidence/cp0039/`. No human playthrough.
- **WP-036:** `test_eft_district_encounters` 9/9 (18/18 under 3-way load); `test_eft_population` updated and PASS; full QA 51/51 ALL CHECKS PASSED. Logs in `documentation/progress/evidence/cp0038/`.
- **WP-039:** `test_eft_objectives` 9/9 (18/18 under 3-way load); `test_eft_missions` re-run PASS; full QA 50/50 ALL CHECKS PASSED. Screenshot and log in `documentation/progress/evidence/cp0037/`.
- **WP-038:** `test_eft_missions` 13/13 (18/18 under 3-way load); full QA 49/49 ALL CHECKS PASSED. Log in `documentation/progress/evidence/cp0036/`.
- **WP-029:** `test_eft_injuries` 11/11 (18/18 under 3-way load); full QA 48/48 ALL CHECKS PASSED. Screenshot and log in `documentation/progress/evidence/cp0035/`.
- **WP-028:** `test_eft_hunger_thirst` 12/12 (18/18 under 3-way load); full QA 47/47 ALL CHECKS PASSED. Screenshot and log in `documentation/progress/evidence/cp0034/`.
- **WP-025:** `test_eft_population` 11/11 (18/18 under 3-way load); full QA 46/46 ALL CHECKS PASSED. Log in `documentation/progress/evidence/cp0033/`. Perf: manager tick mean 0.08 ms; 40 full-LOD infected +6–9 ms physics per frame (KI-035).
- **WP-018:** `test_eft_melee` 10/10 (18/18 under load); full QA 45/45 PASS. Screenshots in `documentation/progress/evidence/cp0032/`.
- **WP-007:** `test_eft_fp_weapon` 8/8 (18/18 under load); full QA 44/44 PASS. Screenshots in `documentation/progress/evidence/cp0031/`.
- **WP-024:** `test_eft_infected_attack` 7/7 (18/18 under load); full QA 43/43 PASS. Output in `documentation/progress/evidence/cp0030/`.
- **WP-023:** `test_eft_infected_fsm` 10/10 (18/18 under load); full QA 42/42 PASS. Output in `documentation/progress/evidence/cp0029/`.
- **WP-022:** `test_eft_perception` 8/8 (18/18 under load); full QA 41/41 PASS. Evidence in `documentation/progress/evidence/cp0028/`.
- **WP-021:** `test_eft_infected_base` 10/10 (18/18 under load); full QA 40/40 PASS. Output in `documentation/progress/evidence/cp0027/`.
- **WP-006:** `test_eft_humanoid` 9/9 (18/18 under load); full QA 39/39 PASS. Screenshots in `documentation/progress/evidence/cp0026/`.
- **WP-004:** `test_eft_assets` 9/9 (18/18 under load); full QA 38/38 PASS. Screenshots in `documentation/progress/evidence/cp0025/`.
- **WP-017:** `test_eft_noise` 9/9 (18/18 under load); full QA 37/37 PASS. Output in `documentation/progress/evidence/cp0024/`.
- **WP-016:** `test_eft_damage` 13/13 (18/18 under load); full QA 36/36 PASS. Output in `documentation/progress/evidence/cp0023/`.
- **WP-035:** `test_eft_safehouse` 17/17 (18/18 under load); full QA 35/35 PASS. Screenshots in `documentation/progress/evidence/cp0022/`.
- **WP-034b:** `test_eft_buildings` 16/16 (18/18 under load); full QA 34/34 PASS. Screenshots in `documentation/progress/evidence/cp0021/`.
- **WP-034a:** `test_eft_buildings` 11/11 (18/18 under load); full QA 34/34 PASS. Screenshots in `documentation/progress/evidence/cp0020/`.
- **WP-033b:** `test_eft_store` 40/40 (18/18 under load); full QA 33/33 PASS. Screenshots in `documentation/progress/evidence/cp0019/`.
- **WP-033a:** `test_eft_store` 26/26 (18/18 under load); full QA 33/33 PASS. Screenshots in `documentation/progress/evidence/cp0018/`.
- **WP-113:** `test_eft_store_brands` 16/16 (18/18 under load); full QA 32/32 PASS. Screenshots in `documentation/progress/evidence/cp0017/`.
- **WP-015:** `test_eft_loot` 23/23 (18/18 under load); full QA 31/31 PASS.
- **WP-014:** `test_eft_inventory_ui` 28/28 (18/18 under load); full QA 30/30 PASS. Screenshot in `documentation/progress/evidence/cp0015/`.
- **WP-013:** `test_eft_equipment` 23/23 (18/18 under load); full QA 29/29 PASS.
- **WP-012:** `test_eft_weight` 21/21 (18/18 under load); full QA 28/28 PASS.
- **WP-011:** `test_eft_items` 15/15; full QA 27/27 PASS; true cold import clean.
- **WP-032:** `test_eft_xinyi_south` 13/13 (12/12 under load); full QA 26/26 PASS.
- **WP-047:** `test_eft_outbreak_state` 27/27 (12/12 under load); full QA 25/25 PASS.
- **WP-009:** `test_eft_interaction` 34/34 (20/20 under load); full QA 24/24 PASS.
- **WP-005:** `test_eft_player` 20/20 (20/20 runs under load); full QA 23/23 PASS.
- **WP-002:** `test_eft_input` 13/13; full QA 22/22 PASS.
- **WP-102:** stress runs under 4-way load – `test_interaction` 50/50, `test_ai` 60/60; full QA 21/21 PASS. Use `tools/qa/stress_test.sh` for timing-sensitive tests.
- **WP-104:** full QA suite – 0 errors in import, check and 12 scenes; 21/21 suites PASS (`test_eft_free_roam` 31 checks).
- **WP-001:** full QA suite – import 0 errors, project check 0 failures, 12 scenes 0 errors, 19/20 suites (`test_ai` flaky, KI-020; 4/4 re-runs passed); `test_eft_entry` 23/23.
- **WP-103:** checkpoint tool verification only (no code changed).
- **Performed (WP-000):**
  - full QA suite: import 0 errors; project check 0 failures; 10 scenes 0 errors; 18/19 suites passed, `test_interaction` intermittent (KI-001);
  - `test_interaction` re-run 6 times: all passed;
  - checkpoint tool verification of the archive (see DEVELOPMENT_LOG.md).
- **Still needed:** nothing for WP-000. For future sessions: real-GPU performance measurement (KI-004) whenever hardware is available.

## Next recommended work package
**First: the user's M1 manual checklist** (`documentation/progress/M1_MANUAL_CHECKLIST.md`). M1 is a candidate; it becomes COMPLETE (and WP-043 COMPLETE) when the user signs the checklist off or records a waiver. Failures found there become bug-fix work first.
- **M2 is planned (checkpoint 0045, D-059):** every M2 package has a detailed file. WP-031 (infection, 0046), WP-030 (fatigue, 0047) WP-020 (combat feedback, 0048) WP-026 (infected variants, 0049) WP-027 (group alerting, 0050) and WP-010 (survival doors, 0051) are done: step 1 of the M2 order is complete. WP-037 (district dressing, 0052) is done and KI-039 closed. WP-114 (7GO store, 0053), WP-115 (store power, 0054) and WP-116 (kiosk, 0055) are done: step 2 of the M2 order is complete. WP-044 (sleep, 0056) and WP-045 (crafting, 0057) are done: steps 2 and 3 of the M2 order are complete. WP-111 (throwables, 0058), WP-110 (melee, 0059) and WP-122 (improvised ranged, 0060) are done. WP-123 (rare firearms, 0061) is done: step 4 of the M2 order is complete. WP-051 (threaded floor streaming, 0062) is done and KI-003 closed. WP-048 (0063), WP-125 (0064) and WP-049 (power and access, 0065) are done. WP-050 (loot and missions, 0066) is done: step 5 is complete. Next: step 6 (powers) needs the user's serum power list (D-025); until then step 7: WP-052 (survivor, 0067) is done; WP-053 (dialogue, 0068) is done. The user's power list arrived (D-083): WP-105 (powers framework, 0069) is done; all four powers are done (WP-106 0070, WP-107 0071, WP-127 0072, WP-128 0073) and the car (WP-057, 0074); every M2 feature package is complete, and WP-126 (0075) has the automated M2 evidence (playthrough, soak, captures, checklist): M2 is a candidate. Then the user asked for visual polish before M3 (D-091, `documentation/design/VISUAL_POLISH_PLAN.md`). WP-130 (0076, the story clock, looks, night lights, graphics quality) and WP-131 (0077, weather and wet streets) and WP-133 (0078, street-detail kit) are done. WP-132 (0079, photo textures from the user's CC0 pack and generated 二丁掛 tiles) and WP-134 (0080, the first-day dressing and the garbage truck playing Für Elise) are done too. WP-135 (0081, hero models from the user's packs) is done: the visual polish is complete. WP-136 (0082) fixed the furniture layout the user reported (doors blocked, walls clipped) and added an audit test; WP-137 (0083) made the convenience stores walkable (back rooms and counters were unreachable); WP-138 (0084) trimmed Taipei 101 to its story storeys, removed the ambient people and made the power step a tracked mission (full QA ran: 99/99 after a test fix). WP-139 (0085) added the shader warm-up, hid the rain under roofs and moved flickering overlays apart (screenshots of the "exploding textures" asked for). WP-140 (0086) added the graphics audit test and fixed what it found (full QA ran: 100/101, one timing flake that passes on rerun). WP-141 (0087) removed the navmesh stalls behind the stutter round Taipei 101 (re-bake with tools/navmesh/bake_t101_navmeshes.gd after changing a tower floor). **M2 signed off at 0088 (D-103).** **Scope: Greater Taipei (D-104, 0089).** The narrative bible is approved (`documentation/design/NARRATIVE_BIBLE.md`, D-105, v1.2: the lead is Su Zhen-wen, "Zhen", mother in Los Angeles; Grandpa's slipper; Master Wang). WP-062 (0093) added regions (D-106): `region.tres` per region, the RegionManager autoload, per-region population saves (save version 2), and scene loads that take the old scene out first. Full QA ran at 0093 (102/103 first run, 103/103 after a fix; test_eft_regions 18/18 under 3-way load). WP-142 (0094) added the voice script (D-107): every spoken line is a row in `game/audio/voice/voice_lines.csv`; run `tools/voice/generate_voice.py` after adding or changing lines (placeholder voices, offline; the Kokoro model lives outside the repo, see the script's header). Next: WP-071 Act 1 (refine its detailed file from bible section 7, including the FamiWay prologue; its lines go in the voice script), then WP-063 travel. WP-143 (0095) wrote and voiced the whole game's script (D-108): 306 lines in `voice_lines.csv` (readable: `documentation/design/VOICE_SCRIPT.md`); story packages wire them in by id and revise their text (run the generator with --verify after edits). The generator needs the Kokoro v1.0 and v1.1 models and SenseVoice (GitHub downloads, see its header). WP-071 stage 1 (0096, D-109): New Game starts in the FamiWay prologue scene (`game/story/prologue/`); Act1Director runs the story in Taipei from mission flags; voiced scenes use StorySequence. Stage 2 (0097): Uncle Kao (lobby, painkillers, Uncle Rage), Ah-Hui (FamiWay stockroom, then the kitchen). Stage 3 (0098): Dr. Lin's doses (33F cold room, the payment record), DJ Lulu on 89F, the raid and the escape west along Xinyi Road, End of Act 1. **WP-071 COMPLETE.** WP-072 stage 1 (0100, D-110; 0099 failed verification): Songshou MRT station under Xinyi Road (`MrtStation`), dark below ground (`T101Lighting.underground`); Act 1's escape ends at its entrance. WP-072 stage 2 (0101, D-111): the west tunnel to the shut flood gates (marker `MrtWestGate`, the way on for WP-076), cross-passages, the maintenance room and the crew's log, the walkable train. **WP-072 COMPLETE.** Openings that agents pass need 2.25 m tops and 1.6 m width (navmesh rounding; DEVELOPMENT_RULES). WP-073 stage 1 (0102, D-112): Linjiang night market west of Keelung Road (`NightMarket`): street, stalls, five open shops, lane, car park, the survivors' camp (safe zone, lights at night; people with WP-076). WP-073 stage 2 (0103, D-113): three ambushes and the night raid on the camp (`MarketRaid`, signals for WP-076). **WP-073 COMPLETE.** WP-074 stage 1 (0104, D-114): Xinyi General Hospital south of Xinyi South (`XinyiHospital`): 1F and 8F open, the rest sealed; the pharmacy key in the ER; doses in the pharmacy and the trial lab; evidence 2 (flag `a2_evidence_2`); its navigation bakes with Layers (multi-storey stair, DEVELOPMENT_RULES). WP-074 stage 2 (0105, D-115): dark inside (`T101Lighting.indoor_dim`), trial patients with PB-7 regrowth, two ambush doors, Jun's hooks (`place_jun`, `open_xray`, `jun_badge`). **WP-074 COMPLETE.** WP-075 stage 1 (0106, D-116): the Anhe lanes in Daan (`AnheLanes`): Lane 78, alleys, walk-ups, four shops, the park and shrine, Xinyi Anhe exit 2, the garage site. WP-075 stage 2 (0107, D-117): the parking garage (four decks, ramps, the lost camp on 3F) and Lane 78 No. 9 (a walk-up to climb). **WP-075 COMPLETE.** WP-076 stage 1 (0108, D-118): Act 2 planned in six stages (`Act2Director`); through the tunnels: Lulu's broadcast, the flood gates' winch (handle in the maintenance cabinet), the tunnel beyond, the escape stair up into Xinyi Anhe's exit 2 (shutter from inside, a navigation link), Dr. Lin following, Lane 78 No. 9. WP-076 stage 2 (0109, D-119): Lulu's studio on No. 9's top floor; 'Midnight Taipei'; Dr. Lin stays there; the lead to the night market (`a2_market_lead`). WP-076 stage 3 (0110, D-120): the night market: Maya, nightfall, Ah-Hui's milk tea and Tapioca Vortex, the raid, Maya joins (she and Ah-Hui in the safehouse flat). WP-076 stage 4 (0111, D-122): Xinyi General: Ah-Hui, Jun alive or his badge by game hours, evidence 2, Penglai's team on 1F. WP-144 stage 1 (0111, D-121, the user's choice): Penglai Security guards (`PenglaiGuard`). D-123: the tools travel with the project; read `documentation/development/NEW_SESSION_SETUP.md` first in a new conversation. Next: WP-076 stage 5, the Nangang lab, with WP-144 stage 2 (guards and infected, cover, saved kills, the lab's placements, Commander Ko). WP-063 before Act 3. Full QA ran at 0109 (import 0 errors, project check OK (520 scripts), 13 scenes 0 errors, 115/116 tests on the first run; test_t101_infected_floors failed one check under the suite's load (one infected landed 0.72 m up on 33F of Taipei 101, which this package does not touch) and passed 3/3 alone; stress: test_eft_act2_studio 18/18 under 3-way load); next after one more package or when the user asks. **Rhythm (D-096):** full QA every 3 packages or when the user asks.
- **Waiting for the user before starting:** WP-105-107 (serum power list); WP-052/053 may start with placeholder identity and lines.

## Exact instructions for the next session
1. Extract the newest `EscapeFromTaiwan_Checkpoint_NNNN.zip`; the project root is the `EscapeFromTaiwan/` folder.
2. Follow `documentation/development/NEW_SESSION_SETUP.md`:
   - Godot 4.2.2 on the PATH (or `$GODOT`), then the first import;
   - Python with pillow, numpy and fonttools;
   - lavapipe and Xvfb for pictures;
   - the voice models only to change spoken lines.
3. Start a git repository (`git init && git add -A && git commit -m "Checkpoint NNNN"`): the history is not in the ZIP.
4. Read this file, `documentation/project/CURRENT_PROJECT_STATE.md` and the next package's file in `documentation/work_packages/`. Then build it, following the way of working in NEW_SESSION_SETUP section 4.
5. **Free roam:** every new system that spawns enemies or applies pressure must check `GameMode.is_free_roam()` and needs a test for it.
6. Finish with the next free checkpoint number (`python3 tools/checkpoint/make_checkpoint.py --number N --godot $GODOT`). Update `CHECKPOINT_MANIFEST.md` first.

## Warnings and constraints
- Do not reorganise `framework/` or `modules/`; do not edit `modules/cogito_kit`.
- After regenerating Taipei 101 or demo scenes, run `tools/demo/clean_instance_overrides.py <dir>`.
- Any new `static var` caching meshes/materials/Callables must be cleared on scene exit (KI-012).
- The full QA (`tools/qa/qa_full.sh`) takes about 110 minutes on 2 cores: run it in the background and poll; every third package (D-096) or when the user asks.
- Checkpoints are never overwritten; the tool refuses existing numbers.

## Copyable prompt for a new AI chat
> You are continuing development of **Escape from Taiwan**, a single-player, first-person survival-action zombie game in Godot 4.2.2 built on a Cogito-derived framework. The attached ZIP is the latest checkpoint.
>
> 1. Extract it and treat `EscapeFromTaiwan/` as the project root.
> 2. Set up the machine and learn the commands and the way of working from `documentation/development/NEW_SESSION_SETUP.md`.
> 3. Read `documentation/progress/NEXT_SESSION_HANDOVER.md` for where things stand and what is next.
> 4. When I say "next", build the next work package or stage. Each package:
>    - inspect first;
>    - implement and test;
>    - do a picture check;
>    - update the documentation and the work package generator (`tools/wpgen/`);
>    - commit;
>    - build and verify the next checkpoint with `tools/checkpoint/make_checkpoint.py`;
>    - send me the ZIP, the pictures and a short report.
> 5. Never claim something is tested or complete without evidence.

