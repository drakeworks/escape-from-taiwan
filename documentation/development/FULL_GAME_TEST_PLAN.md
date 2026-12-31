# Full-game test plan

**Purpose:** how the whole game is tested before a release candidate: what there is to test, which tests cover it, how they are run and grouped, what the release gate requires, and what is still to be built. Written for WP-097 (D-170) at checkpoint 0157. [TESTING_STRATEGY.md](TESTING_STRATEGY.md) covers how to write tests and what counts as evidence. This plan covers what the suite must cover and how it is run as a whole.

**Status:** complete (WP-097, stages 1 to 3c, 0157-0160): this plan, the groups, the coverage matrix, the story wiring audit, the route test of every region, save fixtures, every ending from a save, the all-region soak, KI-042.

## 1. What "the full game" is

| Content | Count (0157) | Where it is defined |
|---|---|---|
| Story acts | 4 (Act 1: Xinyi South; Act 2: Taipei; Act 3: New Taipei, Tamsui, Keelung; Act 4: the routes) | `documentation/design/NARRATIVE_BIBLE.md`; the directors in `game/story/` |
| Missions | 38 (33 story missions `a1_`..`a4_`, the Supply Run, three Taipei 101 missions, the kiosk board's) | `game/missions/**/*.tres` |
| Regions | 5 (Taipei, New Taipei, Tamsui, Keelung, Songshan Airport) | `game/world/regions/*/region.tres` |
| Region and site classes | 29 (Xinyi South, the MRT, Anhe, Xinyi General, the night market, the Nangang lab, Yonghe, Zhonghe, Taipei 101's parts, ...) | `class_name` under `game/world/regions/` |
| Escape routes | 5 (the last ship, the freighter, the fishing boat, the plane, staying for the cure) | `game/routes/*.tres` |
| Endings | 10 (each route good and bitter) | `Ending.TITLES` (`game/systems/endings/ending.gd`) |
| Autoloads | 21 | `project.godot` |
| Game classes | 192 `class_name` scripts | `game/` |
| Functional tests | 216 in the suite, in 17 groups | `tools/qa/tests/`, `tools/qa/test_plan.json` |

## 2. Test layers

| Layer | What it proves | Tool | When |
|---|---|---|---|
| Import | Every asset and script imports; 0 errors on the second pass | `godot --headless --editor --path . --quit-after 3000` | Every session; inside `run_checks.sh` and `make_checkpoint.py` |
| Project check | Every script parses, every scene and resource loads | `tools/qa/check_project.tscn` | Full QA; every checkpoint |
| Scene runs | 17 scenes run 600 frames without an error | `tools/qa/scenes_to_run.txt` | Full QA |
| Functional tests | The features, each in a live tree, headless | `tools/qa/tests/test_*.gd` (172) | Each package runs its own and the related groups; the full QA runs all |
| Plan checks | Every test grouped; every mission, region, site, route, ending and autoload named by a test; the story wired | `test_eft_test_plan`, `test_eft_story_graph` (group `plan`) | Every full QA; after adding a test, mission, route, region or autoload |
| Load test | A test is stable under 3-way parallel load (18 runs) | `tools/qa/stress_test.sh godot <test> 6 3` | Each new or changed test with physics, AI or timing |
| Soak | No script error in a long session with saves and loads | `tools/qa/soak/soak_runner.tscn` | Milestones (WP-043: 20 minutes; WP-126: 30 minutes) |
| Performance | The budgets at every region's views | `tools/qa/perf/perf_regions.tscn` (WP-095) | After content changes; on target hardware before release |
| Pictures | The change looks right | `tools/qa/shots/*.tscn` with lavapipe | Each package with visible changes |
| Manual playthroughs | Feel, balance, pacing, anything a script cannot judge | A person, with section 8's checklist | Milestones; the release candidate |

## 3. The groups

Every test the suite runs (`tools/qa/tests/test_*.gd`) belongs to exactly one group in `tools/qa/test_plan.json`. `test_eft_test_plan` fails when a test is in no group or in two. The groups follow the game's structure, so a change to one area runs that area's group and the groups that use it.

| Group | Tests | Covers | Run it when you change |
|---|---|---|---|
| `plan` | 2 | The plan's own checks and the story wiring audit | Tests, missions, routes, regions, autoloads, dialogues, the endings |
| `framework` | 13 | The genre-neutral framework: player controller, camera, interaction, menus, saves, transitions, streaming, AI, world systems, the optional modules | `framework/`, `modules/` |
| `core` | 19 | Entry and game modes, the EFT player, vaulting and climbing, controls and rebinding, the gamepad, accessibility, difficulty, developer tools, assets and licences, the builds (exports, macOS), the game's icon, splash and menu backdrop | `game/core`, `game/player`, `game/ui`, `game/systems/input`, settings, assets |
| `survival` | 16 | Items, weight, equipment, clothing and the first-person look, the inventory screen, loot, crafting, hunger, thirst, fatigue, injuries, infection, sleep, damage, death, skills | `game/items`, `game/systems/inventory`, `survival`, `status`, `combat` (damage), `skills` |
| `combat` | 24 | First-person weapons, arms and hand poses, melee and ranged arsenals, throwables, feedback, impact effects, noise, the powers | `game/weapons`, `game/player/fp_arms`, `game/systems/powers`, `noise` |
| `ai` | 11 | Humanoids, the infected (perception, behaviour, attacks, variants, groups, population), the survivor, Penglai Security | `game/characters` |
| `audio` | 5 | The audio pass (WP-092): ambience per place, the buses and the spaces' reverb; footsteps per surface; the infected's voices and steps; weapons, the car and the interface cues, the music and the radio heard aloud | `game/systems/audio`, `assets/Audio`, `default_bus_layout.tres` |
| `taipei` | 36 | Taipei in its outbreak state: Xinyi South and its buildings, safehouse, its upgrades and household, stores (and the night market's 7GO) and the 7GO's clerk, kiosks, ATMs, cash, loyalty points and collectibles, parcels and the parcel network, and outposts; the MRT, Anhe, Xinyi General, the night market, the Nangang lab; time of day, weather, the graphics audit | `game/world/regions/taipei`, `game/world/stores`, `safehouse` |
| `t101` | 13 | Taipei 101: the level, lifts, mall and parking, streaming, the navmesh cache, infected floors, access, loot and missions | `taipei101/`, `game/world/regions/taipei/t101_*` |
| `regions` | 27 | Regions, their threat and travel, the map, world events, the scooter; the route test of every region; New Taipei (and its suburban store), Keelung's harbour store, Tamsui, Keelung, Songshan, their graphics audit, looks and weather; the car, fuel, damage, ramming and the horn, its boot, vehicles across regions; the trader | `game/world/regions` (not Taipei), `game/vehicles`, `game/systems/travel`, `vehicles` |
| `missions` | 7 | The mission framework and objective types, the first mission, dialogue, factions, the voice script, notes, phones and the radio | `game/systems/missions`, `dialogue`, `factions`, `game/audio/voice`, `game/systems/discovery` |
| `act1` | 3 | The prologue and fever night, the first day, the end of Act 1 | `game/story/act1_*`, `prologue/`, `game/missions/act1` |
| `act2` | 11 | Act 2 from the tunnels to Dr. Lin's three fates; the small scenes at home, the evening collection | `game/story/act2_*`, `game/missions/act2` |
| `side` | 3 | The owner's side stories, each from its start to what it leaves behind, with every choice; the talks at home; the small local things (WP-214 to WP-216) | `game/story/side`, `game/story/small_scenes.gd`, `home_things.gd`, `game/missions/side` |
| `act3` | 9 | Act 3 from the Temple Watch to the last ship, trading by standing | `game/story/act3_*`, `game/missions/act3` (`a3_`) |
| `act4` | 12 | The routes, their departure points and needs, the last night, Victor, the broadcast, the final choice, the ten endings | `game/systems/routes`, `endings`, `game/story/act4_*`, `last_night`, `final_choice`, `broadcast` |
| `saves` | 6 | Saves across processes, the save version, every region's state (writers before readers) | `game/systems/save`, `framework/scene_management`, any save provider |
| `playthroughs` | 4 | The M1 and M2 playthroughs; the performance budgets and Taipei's cells | Anything on the MVP or vertical-slice path; performance |

**Run:**

- `tools/qa/run_plan.sh act4` runs one group; `tools/qa/run_plan.sh act1 act2 act3` runs several.
- `tools/qa/run_plan.sh all` runs every group in the order above (the release regression run, about two hours on 2 cores).
- `--list <group>` prints a group's tests; `--groups` prints the group names.
- Results go to `/tmp/some.log` and `/tmp/t_<test>.log`, as `run_some.sh` writes them.
- The full QA (`tools/qa/qa_full.sh`, D-096, every fifth package since D-198) runs the import, the project check, the scene runs and every test.

**Adding a test:** put it in the group of the area it covers, in `tools/qa/test_plan.json`. Then regenerate the matrix: `godot --headless --path . res://tools/qa/plan/write_test_matrix.tscn`.

## 4. The coverage matrix

[TEST_MATRIX.md](TEST_MATRIX.md) is generated from `test_plan.json` and the tests' sources by `tools/qa/plan/write_test_matrix.tscn`. It lists, for every mission, region, region or site class, route, ending and autoload, the tests that **name** it:

- a mission by its id as a string, or by a game constant holding it (`Act4Songshan.RUNWAY_MISSION`);
- a region by its scene path or its root class;
- a site by its class;
- a route by `&"<id>"` with the word route nearby;
- an ending by its title;
- an autoload by its name.

The plan's own two tests name missions and routes only as examples, so they are left out of the coverage. A constant of an autoload counts like a class's (`LastNight.MISSION`).

A test that names something is where to look; it is not proof that every branch is exercised. `test_eft_test_plan` fails when any subject has no test (apart from a short list of exemptions with reasons, each naming the test that covers it indirectly), or when the matrix file is out of date.

The matrix also lists, for information, the game classes no test names (39 at 0157). They are mostly settings and data resources, objective and state subclasses, and HUD parts, exercised through the systems that use them.

**Gap found and closed at 0157:** four ending titles were never checked. `test_eft_endings` reached all ten endings but compared only six titles: the Orient Star, Burial at Sea, Over Taipei 101 and The Quiet City were unchecked. It now checks each route's good and bitter titles.

## 5. The story wiring audit

`StoryAudit` (`tools/qa/plan/story_audit.gd`, run by `test_eft_story_graph`) reads every mission, route and dialogue resource and the endings, and checks them against the game's sources and data (`res://game`: `.gd`, `.tres`, `.tscn`, `.json`, `.csv`).

| Category | Checks |
|---|---|
| missions | Ids unique and present; titles; at least one objective; objective ids unique |
| prerequisites | Required missions exist; no cycle; no mission needs a later act's mission |
| flags | Every flag a mission needs, fails on or waits for is set somewhere: a reward, or game code or data outside the readers. This includes format strings (`"a4_wreck_%d"`) and prefixes joined in code (`"a4_stays_" + id`, with the id named in the same file) |
| starters | Every mission's id appears outside `game/missions`: a director, a dialogue, a route or a board starts it |
| markers | Every `marker_id`, interact `target_id` and area `area_id` is placed somewhere |
| items | Required, rewarded, collected, route-needed and dialogue items exist; collect categories are used by some item |
| factions | Every faction in standings is known |
| routes | Known flags, needs (each of an `a|b` either-or), the route mission, the region and the faction all resolve |
| dialogues | Start and next nodes exist; started missions, items, factions and flags resolve |
| endings | Every flag `Ending` reads is set somewhere; every route has its good and bitter titles and texts |

**Not vacuous:** the test adds a broken set on top of the real one and expects 17 kinds of problem to be caught. The set includes a flag typo, an unknown prerequisite, a cycle, a later act's prerequisite, an unknown item, category and faction, an unplaced marker, a mission nothing starts, a broken route, an either-or need with one typo, and a prefix-built flag with a typo.

**At 0157 the story is clean:**

- 36 missions, 5 routes, 2 dialogue resources and 28 ending flags, checked against 519 game files, 89 items and 4 factions;
- no problems in any category.

**Limits:**

- "Set somewhere" is static: it does not prove the code that sets a flag runs. The act tests prove that.
- The mission resources declare almost no prerequisites. The act directors sequence the story from flags, so the prerequisite order is trivial. The sequence is tested by the `act1`..`act4` groups and, in stage 3, by chained playthroughs.
- Dialogues built in code (directors, travel, routes) are not read as resources. Their flags and missions are still checked when missions and routes read them.
- The test log lists, for information, reward flags nothing names outside the missions. Some are read through a pattern (Routes' `<mission>_done`); others are kept for later content.

## 5b. Route tests per region (stage 2)

`test_eft_region_routes` loads each of the five regions in story mode. It waits for their navigation meshes to bake, opens and unlocks every door, and then checks that every target can be reached:

- **Targets:** the arrivals (connectors), road exits, departure posts, stores, outpost logbooks, and the objective markers the region builds as it loads. At 0158 that is 54 targets.
- **Inside a site's navigation mesh:** the target is walked to from the site's start. Outside Taipei, the start is an arrival in the same mesh. For Taipei's sites it is the site's street (from its own constants: a spawn zone or the entrance). A thing on furniture counts as reached when the path ends beside it, within the player's reach.
- **Outside every mesh** (Taipei's streets between its sites carry none): the target must stand on solid ground.
- **Exceptions with a reason:** the only one is the safehouse flat, which is kept off the infected's mesh on purpose. The test fails if an exception is no longer needed.

**Limits:**

- Markers the story directors place as a stage begins are covered by the act tests, not here.
- Taipei's streets between sites are only checked for ground at the arrivals and exits (KI-045). A player-size bake of the whole city did not finish within the runner's four minutes: 2.4 M triangles of source geometry.
- The meshes are the infected's, not the player's capsule's. `test_eft_district_encounters` bakes a player-size mesh for Xinyi South.

## 5c. Save compatibility (stage 3a)

Players keep their saves from one build to the next, so every build must load the saves older builds wrote.

- **The fixtures:** `tools/qa/fixtures/saves/<checkpoint>/<slot>/` holds a slot's files as the game wrote them, with `expect.json`: the state the game held when it saved.
- **Set 0159:** four saves, one per act, from Xinyi South to Keelung, with two regions' states in the later ones. They are written by `make_save_fixtures.gd`:
  `FIXTURE_SET=<checkpoint> godot --headless --path . res://tools/qa/test_runner.tscn -- res://tools/qa/fixtures/saves/make_save_fixtures.gd`.
- **The check:** `test_eft_save_fixtures` loads every set from the main menu and compares the state that comes back.
- **Never rewrite a set.** If it fails, the change broke old saves: add a migration (EFTSave). A checkpoint that changes the save format writes a new set beside the old ones.

## 5d. Every ending from a save (stage 3c)

`test_eft_route_chains` loads the Act 4 fixture (Keelung, Act 3 over, every route known) ten times, twice per route. Each time it takes the road to the route's region and uses the post: it chooses the route, is held back, meets the needs and leaves, taking the final choice's first offer. The end card shows the ending.

- **As saved** (little kept), every route gives its bitter ending.
- **With the people kept and the evidence with Lulu,** every route gives its good ending.
- **The one step a player cannot make:** the fixture's choice (the freighter) is set back to none first.

**Voice changes (0225):** voiced lines set how long scenes take. After any change to voice lines or their speed
(`game/audio/voice/`, WP-171), also run `test_eft_route_chains`, `test_eft_endings`, `test_eft_dialogue` and the act
test of each changed line's scene. At 0222 the directed lines took the good departures to 20.5 s against a 20 s
wait, and only the full QA saw it.

## 5e. The all-region soak (stage 3b)

`godot --headless --path . res://tools/qa/soak/soak_runner.tscn -- 30 regions` runs a road tour: Taipei, New Taipei, Tamsui, back, Keelung, back, Songshan, back. It travels every 4 steps, with the usual actions and a save and load every 5 minutes. Count `SCRIPT ERROR` lines; the driver also reports scene mismatches after travel. A release candidate needs a clean 30-minute run.

## 5f. The look sweep (WP-182, D-253)

Tests cannot see a car standing across its lane or a black interior (Taipei's lane cars stood across their lanes from WP-047 to 0224). Each full QA renders `tools/qa/shots/look_sweep.tscn`: fixed views across every region at 11:00 (Taipei's streets, the FamiWay, Xinyi Road to the tower, the east plaza, Keelung Road beyond 450 m; each other region's first arrival and first dressed road), as one contact sheet, `look_sweep.jpg`, with `look_sweep.txt` naming each cell. `qa_full.sh` writes it to `/tmp/look_<checkpoint>/` (skipped, and said so, if there is no virtual display), and it is kept in the checkpoint's evidence. Not a pixel diff: the checker who did not make the changes (WP-176) compares it with the last sheet and writes in DEVELOPMENT_LOG.md what changed and anything that looks wrong; a fault becomes a KI.

## 5g. Smoothness checks (WP-190, D-258)

- **Taipei's performance capture:** each full QA runs `perf_regions.tscn --only taipei` at 640x360 (counts against `budgets.json`: draw calls, primitives, objects, nodes, memory); the line "TAIPEI PERF: PASS" goes into the stress log. The other regions are captured at release (WP-101). The synthetic `test_eft_perf_budgets` alone let Taipei's draw calls pass 2000 (KI-054).
- **The snag sweep:** `test_eft_snag_sweep` walks the player's own body (forward and sprint, turning at the path's corners, a hop and a side-step when held) from each region's start to its stores, outposts, departures and markers; a hold of 4 s or a fall is a snag. Road exits are not walked into (their offer stops the player).
- **Hitches:** the soak (`soak_runner.tscn -- <minutes> m2`) prints the slowest 1% and the ten slowest frames of play and of loading, each with what the soak was doing and the frame's physics time, process time and node change ("HITCH" lines). Run it after a change to streaming, navigation or population; at 0238 the worst play frame was 105 ms (a teleport into the tower), from 407 ms.

## 5h. Deeper checks (D-260)

- **The log tally:** a passing test can still log engine errors. After a full QA, tally every `ERROR`/`WARNING` line in the latest log of each test (`.qa_logs/test_*.log`) with the test names it appears in; a new line is a finding (fix it or open a KI). At 0240 this found the old scene alive during a region change, a source read out of the tree, the nav baker's warnings and about 30 tests whose wait lambdas captured freed nodes.
- **The leak watch:** `test_eft_leak_watch` (the test yard and Keelung, six round trips) and `test_eft_leak_watch_taipei` (five): objects, nodes, orphan nodes, resources, every autoload's signal connections, group members, timers and audio players must stay flat after two warm-up trips. On a failure it prints which counts grew and the orphans.
- **The save round trip:** `test_eft_save_roundtrip`: each region (played a little: items, a container emptied, a standing and a flag moved) and each act fixture saved, loaded and saved again; the two saves compared field by field (only the clock may move). The fixtures are also compared with their first save here (fields added since 0159 allowed).
- **The monkey:** `test_eft_monkey`: three minutes each in Taipei (infected spawning) and Keelung of seeded random play through the game's own actions, menus opened and poked at; every half second the player must be in the world with values in range, and any screen must close with Start or Escape. The seed is 1234 in the QA; `MONKEY_SEED=<n> tools/qa/run_some.sh test_eft_monkey` plays another.
- Each of the four failed on a planted fault before it joined the suite.

## 5i. The visual audit (WP-193, D-261)

Tools in `tools/qa/visual/` (how to run each: `scene_audit.md`, `image_checks.md`, `stage3.md`):
- **Scene audit** (every full QA, about 3 minutes): every region in 3D, without drawing: props floating, buried or inside each other, flicker-prone coplanar faces, faces drawn inside out, stretched textures, invisible collision, surfaces with no material. Counts go to the stress log ("SCENE AUDIT:"); a rise against the last checkpoint is a finding. Allowed cases, each with its reason: `scene_audit_allow.json`.
- **Shot grid and image checks** (before a release, after a visual change; about an hour): fixed views on a grid over each region, its interiors, noon, night and rain; detectors for magenta, black, washed out, flat patches, sparkle, holes below the horizon and change against a previous run (`--previous`).
- **Clips** (pop-in, flicker, frozen frames), **turntables** (every character, weapon and vehicle) and **UI sizes** (every screen at seven sizes, text overflow measured).
- **The review:** the flagged sheets, a random sample of unflagged ones and every turntable and UI sheet are reviewed by someone who did not make the change. At 0241 the detectors caught few of the serious faults the review found; the review is the check, the detectors only point.
- **Real GPU:** `bash tools/qa/visual/mac_capture.sh` on the owner's Mac (see `mac_capture.md`) zips the look sweep, a quick grid and the turntables for the same review.

## 5j. The coverage map (WP-194, D-262)

- `documentation/development/COVERAGE_MAP.md` (and `coverage.tsv`, one row per thing) lists what a player can meet in every region (interactables by kind, stores, interiors, districts), the missions and objectives, the items, the catalog models and the screens, and which tests and visual runs cover each. The full QA regenerates it (`/tmp/census_<checkpoint>/`; totals in the stress log).
- Its ranked gaps are the work list of the interaction sweep (WP-195), the movement sweep (WP-196), the mission bots (WP-197) and the dense visual sweep (WP-198). A new kind of thing, region or screen must show up in the census; if it does not, extend `census.gd`.

## 5k. The interaction and screen sweeps (WP-195, D-263)

- `test_eft_interaction_sweep` (about 40 minutes, in the playthroughs group) uses every interactable in every region the way a player does: it stands the player about a metre off on an open side, aims the player's own interaction ray, waits for the prompt, presses each action through the input, checks that something happened (a screen, the inventory, the object's or its owner's state, a hint) and that Escape gives the game back. Each failure is named by path; the report is `/tmp/interaction_sweep/<region>.json`. `SWEEP_REGIONS`, `SWEEP_ONLY` and `SWEEP_DEBUG` narrow a rerun.
- Objects on no physics layer, not shown yet, moved by an earlier action, or with every action off here are set aside and listed, not failed. An object on a layer the ray cannot see fails.
- Its self-check (`SWEEP_PLANT=1`, run by the full QA on Songshan) breaks three objects first: no interaction, the AI layer, sealed in a box. They must be its only failures.
- `test_eft_screen_sweep` clicks every button on 13 in-game screens with the mouse at its centre (a covered or off-screen button fails; the report names what took the click), follows rows a screen rebuilds, and checks Escape closes each screen. Buttons that leave the game (quit, main menu, load) are listed, not clicked.
- A new interactable or screen is covered by these sweeps as soon as it exists; one they set aside or cannot reach needs its own test.

## 5l. The movement and world sweeps (WP-196, D-268)

- `test_eft_movement_sweep` (about 35 minutes, in the playthroughs group) lets the player's own body loose in every region and on Taipei 101's 15 playable storeys: from places a player legitimately stands it turns some way, sprints, jumps, vaults and climbs, and every spot it lands on becomes a new start. It reports a fall out of the world, standing in the floor, leaving the region, a pocket or an area with no way out, the camera's near plane in something solid, a doorway not walkable both ways, and walkable ground outside the region's walls. Each finding names the start, the heading and the action; the report is `/tmp/movement_sweep/<region>.json`. `SWEEP_REGIONS`, `MOVE_SECONDS`, `MOVE_SEED` and `MOVE_AT` narrow or lengthen a run; another seed walks other ways, so a longer run with a new seed is worth its time before a release.
- `test_eft_world_sweep` (about 30 minutes at `--fixed-fps 60`) sends 20 infected about every region (held, lost, off the walkable ground) and drives the real car down every road from end to end.
- Self-checks, in the full QA: `MOVE_PLANT=1` (six faults) and `WORLD_PLANT=1` (three); each must be found.
- `tools/qa/shots/probe_solid.gd` and `look_at.gd` show what is solid at a spot and what it looks like.
- Engine arguments: a test may declare `## QA_ARGS: --fixed-fps 60`; it then waits for loads by the clock, not in game seconds.
- Tests run at the same time need a data folder each (`XDG_DATA_HOME`): they share the temporary save slot, and one's new game clears another's journey.

## 5m. The mission bots (WP-197, D-269)

- `tools/qa/bots/campaign.sh [out dir] [ways out...]` plays the whole story as a player would: New Game, every objective of every mission, to the end card by each of the five ways off the island (about 50 minutes on one core at `--fixed-fps 60`). It looks at a thing and presses its key, answers conversations by their numbers, drives between the regions, and walks only where the movement sweep has (between spots it is moved).
- After every objective it saves, loads and compares (missions, flags, items, standing, powers, people, markers); in the middle of scenes it loads too; and once in every mission it plays an objective, goes back to the save from before it, and plays it again.
- It reports an objective that is never offered, cannot be finished, has no marker or one that points nowhere, something that cannot be aimed at, a save that comes back different, and a moment with no mission in the journal.
- `BOT_FROM=<mission>` plays on from the save an earlier run made as that mission began; `BOT_LIN` gives Commander Ko another answer; `BOT_ROUTE` picks the way out for `act_4.gd` (each with another of Victor's fates and another last choice).
- Self-check: `BOT_IN_PLACE=1` puts back the old way of loading, and the bot must stop at the first mission it goes back in.
- `tools/qa/bots/stills.gd` draws pictures from those saves for a reviewer: what the player sees as each mission begins, and the place its marker points to.
- Held in the suite: `test_eft_load_from_play`, `test_eft_campaign_finds`, `test_eft_story_flags` (every flag the game asks about is set somewhere in the game, not only in the tests).
- The test runner applies loads in place (`CogitoSceneManager.reload_on_load = false`): tests of what a save holds want the state at once. A test of the story across a load turns it on.

## 5n. The dense visual sweep and the check schedule (WP-198, WP-199, D-272, D-273)

- **The dense sweep:** `shot_grid.tscn -- <out> --only-places --only <region>` pictures every store, interior and mission place of the coverage map from inside and at its door, at noon and, for a sample, at night and in rain (about 900 stills). `--part 0/3` splits Taipei. A viewpoint must stand on walkable ground and see the thing it names.
- **What the light needs:** after a change of hour the tool draws 20 cheap frames so that the sky's light has caught up. Pictures from before 0249 were lit at noon by the previous night's sky: do not judge darkness by them.
- **Rules held by tests:** `test_eft_look_rules` (the sun's bias, even sheen on ceilings and terrazzo, the plaster's shine, shop floors clear of the ground, scooters on their stands, signs for the ways out that read from both sides, the tool's light) and `test_eft_first_launch` (a new player's options: no 2x smoothing, every volume up, look the right way up, v-sync on; and an options file already spoiled by the old fault is repaired once).
- **Three tiers,** `tools/qa/qa.sh`:

| Tier | When | What | Time here |
|---|---|---|---|
| `quick [test...]` | Every checkpoint | The import, every script and scene, the listed scenes, the loudness check, the rules that hold whatever changed (records, plan, story graph, wording, licences, assets, first launch, look rules, people, story flags, frozen saves, the prologue) and the tests named: those of what changed | 15 to 30 minutes |
| `periodic <cp> <test>` | Every fifth package, or after a wide change | The full QA (`qa_full.sh`): every test, one under load, the look sweep, Taipei's performance, the scene audit, the coverage map, the sweeps' self-checks | About 2.5 hours |
| `release <cp> <test>` | Before a release (section 6) | Periodic, then the mission bots by all five ways out, every place pictured with the picture checks, and every region's performance | About 7 hours |

- `run_checks.sh` runs tests in lanes, each with its own data folder (`LANES`, two by default; `TESTS="a b"` picks some). A test that fails beside another is run again alone, and only that second result counts; the first failure is printed, for section 7.
- **A fixed finding gets a rule** in the cheapest tier that can see it: a number read from a scene or a material before a picture, a picture before a person.

## 6. The release regression run (entry to WP-101)

`tools/qa/qa.sh release <checkpoint> <test>` runs what a machine can of this list (section 5n).


A release candidate (M5, then WP-101) needs all of the following, recorded in DEVELOPMENT_LOG.md with the logs kept:

1. **Import and project check:** 0 errors on the second import; the project check OK; the 17 scenes clean.
2. **Every group passes:** `tools/qa/run_plan.sh all`, or the full QA. A failure on the first run is either fixed, or matches a known intermittent issue in KNOWN_ISSUES.md and passes 3 of 3 alone and 18 of 18 under load (the flaky-test rule, section 7).
3. **The plan checks pass:** no subject without a test; the story wiring clean; the matrix current.
4. **Saves:** the `saves` group passes, including every frozen fixture set (`test_eft_save_fixtures`).
5. **Soak:** the 30-minute all-region soak (section 5e) with 0 script errors and no region mismatch.
6. **Performance:** `perf_regions` passes every view on the target hardware (D-017: GTX 1660 / RX 580, 1080p, 60 fps). This needs the user's machine (KI-004).
7. **Manual playthroughs:** section 8, by a person, with the findings logged.
8. **Known issues:** no open issue of severity High; each Medium issue accepted by the user or fixed.

## 7. Flaky tests

A test that fails once and then passes is not "fixed" by rerunning it.

1. Record the failure (the check, the log) in KNOWN_ISSUES.md under the test's issue, or open one.
2. Rerun it alone 3 times and under 3-way load (18 runs), and record the pass rates.
3. Find whether the test or the game is at fault before changing a threshold.

**KI-042 (fixed at 0160)** is the worked example. Diagnostics on 40 runs under 4-way load showed three causes, all in the tests' set-ups, and one real game bug behind them (KI-047): infected spawned into each other. The thresholds were changed only where the diagnostics showed they measured the wrong thing.

## 8. Manual playthroughs (for the user)

No script judges pacing, difficulty or whether a scene reads well. Before the release candidate, a person plays:

**Where (D-212):** on the user's Mac with the macOS build (`EscapeFromTaiwan-macOS.zip`, made by `tools/build/build.py --platform macos`; its `READ ME FIRST - Mac.txt` says how to open it the first time). Before the first run, the smoke command in the read-me should print `SMOKE OK`. Note the Mac (model, chip, macOS version), the graphics preset and render scale used, and whether it ran smoothly. The Windows run is deferred until a Windows PC is available.

| Run | Route | Aim |
|---|---|---|
| 1 | The last ship (Keelung, the Port Authority) | Good ending: keep everyone, expose Penglai |
| 2 | The freighter (Keelung, the Harbour Crew) | Bitter ending: take Victor's deal |
| 3 | The fishing boat (Tamsui, Captain Chen) | Good, then reload the final choice for bitter |
| 4 | The plane (Songshan Airport) | Let the runway fall (bitter) |
| 5 | Staying for the cure (the Nangang lab) | Good with the evidence to Lulu |

Each run starts from **New Game** in story mode at the default difficulty. Note, per act:

- where the next step was unclear;
- any death that felt unfair;
- the time played (the clock in the pause menu or a stopwatch);
- any stuck spot, falling through the world, or missing sound or line;
- saves and loads made, and whether they restored everything.

**Frame times (WP-161, D-234; KI-004).** Turn on *Options → Accessibility → Show frame rate and frame times*; the readout sits in the top-right corner (frames per second, the average and the worst frame of the last second). Note the worst you see over about ten seconds at each place, in run 1:

| Place | When you get there | fps | Avg ms | Worst ms |
|---|---|---|---|---|
| Xinyi Rd outside the 7GO, facing Taipei 101 | Act 1, the first walk out of the safehouse | | | |
| Taipei 101's lobby | Act 1, when the story takes you into the tower | | | |
| The night market among the stalls | Act 2, "Under the Tarps" | | | |
| A horde fight | Act 2, the night market raid | | | |
| Outside at night in the rain | The first rainy night (any region) | | | |

Also note: the Mac's model and chip, the window size or resolution, and the Graphics preset in Options.

**The play log (WP-162, D-236).** Each new game writes a small log on your computer (Options → Accessibility → Open the play-log folder; on a Mac, `~/Library/Application Support/Godot/app_userdata/Escape from Taiwan/playlogs/`): play time at each act's end, every death (where and from what), saves, loads, the ending and where you quit. Nothing leaves the computer. Send the run's `.jsonl` file with your notes. The target to judge against is the owner's (for example 60 fps at 1080p).

The open M1 checklist (`documentation/progress/M1_MANUAL_CHECKLIST.md`) and the M2 checklist (`M2_MANUAL_CHECKLIST.md`) still apply to the first hour.

## 9. Stages

| Stage | Content | Status |
|---|---|---|
| 1 (0157, D-170) | This plan; the groups (`test_plan.json`) and `run_plan.sh`; the coverage matrix and `test_eft_test_plan`; the story wiring audit and `test_eft_story_graph`; the ending titles gap closed | Done |
| 2 (0158, D-171) | Route tests per region: `test_eft_region_routes` (section 5b) | Done |
| 3a (0159, D-172) | Save compatibility: fixture saves (set 0159, one per act) in `tools/qa/fixtures/saves/`, loaded by every later build (`test_eft_save_fixtures`, section 5c) | Done |
| 3b/3c (0160, D-173) | `test_eft_route_chains` (section 5d); the all-region soak (section 5e); KI-042 found and fixed (section 7); KI-047 fixed | Done |

## 10. Results log

| Checkpoint | What ran | Result |
|---|---|---|
| 0160 (stages 3b/3c) | test_eft_route_chains; test_eft_groups 40 runs under 4-way load (before and after); test_eft_population; spawn-related tests; the 30-minute all-region soak | All pass (see DEVELOPMENT_LOG 0160); soak: 0 script errors in 30 minutes (45 road journeys through all five regions, 6 saves and loads, no region mismatch); its log showed the pause menu's "already connected" engine error 90 times, fixed (a 6-minute rerun: none) |
| 0159 (stage 3a) | make_save_fixtures (set 0159); test_eft_save_fixtures alone and 18 times under load; the full QA | 6/6; 18/18 under load. Full QA: import 0 errors, project check OK, 17 scenes clean, 173/174 tests on the first run (test_eft_groups, KI-042; 3/3 alone). Logs: `documentation/progress/evidence/cp0159/` |
| 0158 (stage 2) | test_eft_region_routes alone and 18 times under 3-way load; test_eft_test_plan, test_eft_story_graph, test_eft_travel | All pass: 7/7; 18/18 under load. Logs: `documentation/progress/evidence/cp0158/` |
| 0157 (stage 1) | `run_plan.sh plan`; test_eft_test_plan, test_eft_story_graph and test_eft_endings alone and 18 times each under 3-way load; test_eft_licensing, test_eft_missions, test_eft_routes; the project check | All pass: 14/14, 14/14, 9/9; 18/18 each under load; project check OK (677 scripts, 317 scenes, 377 resources). No full QA (due with 0159). Logs: `documentation/progress/evidence/cp0157/` |
