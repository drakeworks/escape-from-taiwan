# Testing strategy

**Purpose:** how the project is tested, what counts as evidence, and the performance budgets.

## 1. Test layers

| Layer | Tool | When |
|---|---|---|
| Import | `godot --headless --editor --path . --quit-after N` (inside `run_checks.sh`) | Every session |
| Static check | `res://tools/qa/check_project.tscn`: parses every GDScript, loads every scene/resource, checks dependencies, instantiates scenes | Every session |
| Scene smoke runs | Scenes in `tools/qa/scenes_to_run.txt` run for 600 frames; any `ERROR` fails | Every session |
| Functional tests | `tools/qa/tests/test_*.gd` via `res://tools/qa/test_runner.tscn` | Every session; new tests per package |
| Visual checks | `taipei101/tools/shoot.tscn` (camera positions → PNG, with draw-call stats) | When visuals change; needs a renderer |
| Manual play | A person playing the build | Milestones; feel and balance |

The schedule is three tiers, `tools/qa/qa.sh quick|periodic|release` (WP-199; FULL_GAME_TEST_PLAN.md section 5n). After a package: the quick tier with the tests of what changed and of what uses it. Everything only when the owner asks (D-307), with `tools/qa/run_checks.sh /path/to/godot`. It ends with `ALL CHECKS PASSED` or `SOME CHECKS FAILED`, and logs go to `.qa_logs/`. Expect about 100 minutes for the whole suite on two cores (two lanes); the quick tier takes 15 to 30.

## 2. Writing tests

- Extend `res://tools/qa/test_case.gd` and implement `run()`.
- Use the helpers:
  - `open_scene(path)`, `find_player()`
  - `place_player(p, pos, look_at)`
  - `frames(n)`, `seconds(t)`, `wait_until(callable, timeout)`
  - `press/release/tap(action)`, `send(event)`
  - `check(condition, message)`
- Name game tests `tools/qa/tests/test_eft_<area>.gd`, with a header comment listing what is covered.
- Test the acceptance criteria, not the implementation details.
- Prefer `wait_until` over fixed frame counts after teleports or physics changes.
- `frames(n)` waits n physics ticks **and then one complete process frame**. Under load Godot runs several physics ticks per process frame, so state updated in `_process` (interaction prompts, HUD) can lag physics. That was the cause of KI-001.
- **Scene changes:** tests may trigger real scene changes, such as New Game through `CogitoSceneManager`. The runner hosts itself on a node outside the current scene (`QARunnerHost`), so a scene change cannot free it.
  - **Before the fix:** such a test passed every check but never printed a result or quit, and the watchdog died with the runner (found in WP-005).
  - **Output buffering:** Godot buffers stdout when it goes to a file. If a run hangs, write marker files to find where, rather than relying on prints.
- **Script errors:** a script error aborts a test silently, and the runner still prints TEST PASS. `run_checks.sh` and `stress_test.sh` therefore treat any `SCRIPT ERROR` in a test log as a failure (found in WP-047). When running a test by hand, check the log for it.
- **Reloading the same scene:** `wait_for_scene(name)` can return the old instance that is about to be freed. Wait until the old node is invalid.
- **Cold import:** to reproduce a fresh checkout, delete the whole `.godot/` folder, not just `global_script_class_cache.cfg`. Deleting only the cache leaves Godot's file index thinking nothing changed, so the class list is never rebuilt and every script reports unknown class names. On a true cold import, the first pass reports parse errors for autoloads (expected); the second pass must be clean (`make_checkpoint.py` checks this).
- **Isolate actors.** AI agents don't avoid each other (KI-022). Park or pause agents that are not under test when they could stand on another agent's path. That was the cause of KI-020.
- **Random behaviour** (wander targets): wait for the outcome with a generous `wait_until` instead of a fixed time.
- **New or changed tests that involve physics, AI or timing:** prove they are stable with `tools/qa/stress_test.sh <godot> <test> 10 4` (40 runs, 4 instances in parallel). Record the pass rate in the log.
- Cross-process persistence: write in one test and read in a second test run as a separate process (pattern: `test_save_restart_1_write.gd` / `_2_read.gd`).
- Run a single test:
  `godot --headless --path . res://tools/qa/test_runner.tscn -- res://tools/qa/tests/test_eft_x.gd`
- Tests run headless (dummy renderer): do not assert on rendering output. `MultiMesh.get_instance_transform` returns zero headless, so compute positions from the system's own state.

## 3. Visual verification without a GPU

```
sudo apt-get install -y mesa-vulkan-drivers xvfb   # once
VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json \
xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --rendering-driver vulkan \
  res://taipei101/tools/shoot.tscn -- <scene.tscn> <out_dir> <shots.json>
```

`shots.json` is a list of `{name, pos, look, fov, hour, frames, load[], lift[], set[], rel}`; see `taipei101/tools/shoot.gd`. The software renderer is slow and not representative of GPU performance.

## 4. Evidence rules

- A test counts as evidence only if it was run in this session and its output was seen.
- Record in DEVELOPMENT_LOG.md: the commands, pass/fail counts, failures with reasons, and what was not tested.
- Manual checks need a display and a person; without them, write "not tested (needs manual check)".

## 5. Performance budgets (target: D-017, GTX 1660 / RX 580, 1080p, 60 fps)

These are proposed budgets until measured on target hardware. Since WP-095 (D-164) they are data in
`tools/qa/perf/budgets.json`, checked per view by `tools/qa/perf/perf_regions.tscn` (section 8).

| Metric | Budget (typical view) | Current reference |
|---|---|---|
| Frame time | ≤ 16.6 ms | Not measured on hardware (WP-043 capture is software-rendered) |
| Draw calls (incl. shadow passes) | ≤ 2,000 | Taipei 101: 800-2,100; Xinyi South: 699-1,252 with the dressing (WP-037; was up to 2,233). Attribute with `tools/qa/shots/drawcall_attribution.tscn -- <view>` |
| Rendered primitives | ≤ 2 M | Taipei 1.10-1.73 M at 0152 (was 4.4-6.9 M at 0151: KI-043, fixed by WP-096); New Taipei 0.36-0.47 M; Tamsui, Keelung, Songshan 0.04-0.13 M (perf_0151) |
| Main-thread procedural build per frame | ≤ 8 ms (hard limit 16 ms) | Taipei 101 floors: at most 8.6 ms on the main thread since WP-051 (threaded builds; 16-51 ms if synchronous) |
| AI tick (all infected) | ≤ 2 ms for 40 active | Not implemented |
| Traffic + pedestrians update | ≤ 1.5 ms | Taipei 101: 1.44 ms on the test VM |
| Level load | ≤ 5 s to playable (target hardware); ≤ 30 s on the VM | VM at 0151: Taipei 13.1 s, New Taipei 9.8 s, Tamsui 5.0 s, Keelung 4.6 s, Songshan 4.7 s |
| AI share of physics | ≤ 2 ms (hardware) | VM at 0151: 0-1.9 ms with up to 12 infected |

## 6. Regression scope per change

| Change touches | Also run / check |
|---|---|
| `framework/player`, camera | test_player_movement, test_camera, test_camera_orbit, Taipei 101 suites |
| `framework/interaction`, objects | test_interaction, test_cogito_kit |
| Save/scene management | test_save_load, test_save_restart_1/2, test_scene_transition, test_menus_settings |
| `modules/inventory` | test_cogito_kit, inventory/save tests |
| `taipei101/` | all `test_t101_*` + screenshots |

(The full suite runs them all anyway; this table is for focused debugging.)

## 7. Developer tools (from WP-003)

Autoload `DevTools` (`game/debug/dev_tools.gd`, D-058). Off when the project setting
`escape_from_taiwan/debug/enabled` is false (set it false for release exports).

- **F3 – overlay:** FPS, frame and physics time, draw calls, objects, primitives, player position,
  movement state, scene, Taipei 101 floor (when a streamer reports one), game mode. Refreshes 4 times a
  second while shown; nothing runs while hidden.
- **F1 – console:** movement and survival timers pause while it is open; Esc or F1 closes it (Esc never
  reaches the pause menu while the console is open); Up / Down browse the history.

| Command | Effect |
|---|---|
| `help` | List the commands (also those registered by other systems) |
| `tp <x> <y> <z>` / `tp <poi>` / `tp list` | Teleport to coordinates or a TaipeiPOIs point (streams Taipei 101 floors first) |
| `god` | Toggle `Damageable.god_mode` (same as F10) |
| `noclip` | Fly through walls (WASD, jump up, crouch down, sprint fast); in free roam it uses the free-roam controller |
| `time <hour>` | Set the time of day |
| `give <item_id> [n]` | Put items in the inventory (ItemDatabase ids) |
| `spawn infected [n]` | Spawn infected 6 m in front of the player through the population manager |
| `kill_all` | Kill every infected of the population |
| `mode story\|free_roam` | Switch game mode (full effect after the next region load) |

**Adding a command** (any script, e.g. in `_ready`):
`DevTools.register("name", func(args: PackedStringArray) -> String: return "text", "usage – help")`.
Return the text to print; start it with `error:` for a failure. `DevTools.run("line")` runs a line from code
(tests use it).

## 8. Soak run and performance capture (WP-043)
- **Soak:** `godot --headless --path . res://tools/qa/soak/soak_runner.tscn -- <minutes>` (default 20). Story mode,
  population on, the player moved along the district route every 8 s doing something (swings, shots,
  searches, bandages, console spawns), a save and load every 5 minutes. Count `SCRIPT ERROR` lines in the
  output; the milestone needs 0.
- **Every region (WP-095, D-164):** `godot --path . --resolution 640x360 res://tools/qa/perf/perf_regions.tscn -- <dir>`
  (add `--hardware` on the target GPU to check the ms budgets too). Writes `perf.md`, `perf.json` and a screenshot per
  view; prints `PERF: PASS` / `PERF: FAIL n of m views` and exits 0/1. Keep each run's report in
  `documentation/progress/perf/perf_<checkpoint>.md`. To find what costs primitives at a view:
  `tools/qa/perf/primitive_attribution.tscn`.
- **Performance capture:** `godot --path . --resolution 1920x1080 res://tools/qa/shots/perf_capture.tscn -- <dir>`
  writes `perf_xinyi_south.md` (frame times, draw calls, objects, primitives, physics time at 7 views).
  Headless VMs render in software: only draw calls and primitives are meaningful there.

## 9. The full-game test plan (WP-097)
What the suite must cover, and how it runs as a whole: [FULL_GAME_TEST_PLAN.md](FULL_GAME_TEST_PLAN.md) (D-170).
- **Groups:** every test belongs to one group in `tools/qa/test_plan.json`. `tools/qa/run_plan.sh <group>` runs a group; `all` runs every group (the release regression run).
- **Coverage:** [TEST_MATRIX.md](TEST_MATRIX.md) lists the tests that name each mission, region, site, route, ending and autoload. Regenerate it with `godot --headless --path . res://tools/qa/plan/write_test_matrix.tscn` after adding a test, a mission, a route, a region or an autoload.
- **Checks:** `test_eft_test_plan` (grouping, coverage, the matrix current) and `test_eft_story_graph` (the story's wiring) fail when either falls behind.
