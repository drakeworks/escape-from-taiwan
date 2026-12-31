# Review findings

**Purpose:** traceability from expert reviews to work packages. Each actionable finding gets an RF id, a score and an outcome: a work package, a merge, an existing package, a decision or the backlog. When a later review arrives, compare its findings with this table first; update a package rather than open a duplicate. Decision D-232.

## Studio review 2 (checkpoint 0226; the doc `Escape from Taiwan: studio review 2`, D-247)

The same 19-person panel. Review 1's 31 findings: 12 done, 3 partly done, 8 waiting on the owner, 3 waiting on the
asset download, 5 backlog or decided (the doc's follow-up table). Audit average 5.4 to 5.7: stability, accessibility,
replayability, level design and bugs up one; presentation unchanged (frozen for Gate B). New findings:

| ID | Finding | Priority | Plan |
|---|---|---|---|
| R2-H1 | Saves hold item file paths (KI-011); the asset intake will add and move files | High | WP-180: Sprint 1: a test that fails if a save fixture's item path no longer exists |
| R2-M1 | Taipei's routes beyond 450 m of the tower are bare (RF-12's rest) | Medium | WP-181: Sprint 1: RouteDressing along the WP-159 routes |
| R2-M3 | A visual fault (lane cars across their lanes, WP-047 to 0224) was found by a picture, not a test | Medium | WP-182: Sprint 1: a look sweep (contact sheet of fixed views) in each full QA, read by the independent checker |
| R2-M6 | Dusk interiors (the FamiWay, the arcade) render nearly black on the software renderer | Medium | WP-185: The owner's real-GPU screenshots |
| R2-L1 | Evidence PNGs grow the archives (5.5 MB at 0224) | Low | WP-183: Sprint 1: JPEG evidence, at most 1 MB a checkpoint |
| R2-L2 | 639 headless null-mesh errors left, from test builds freed off-tree (RF-23's rest) | Low | WP-184: Sprint 1: the tests clear those meshes |
| R2-L3 | At GUI scale 1.5 the inventory shrinks back to about 1.08 | Low | WP-186: With the Gate B restyle |
| R2-A1 | The asset download lacked props, grime decals, interface sounds and ambience | High | Added to `tools/assets/fetch_open_assets.py` at 0227: Poly Haven street props, ambientCG stains, peeling paint, cardboard and fabric, Kenney Interface Sounds, Freesound CC0 ambience and infected voices |

**Roadmap:** Sprint 1 (now) then two lanes: your play (Gate A: fixes, tuning, horde, long roads) and the assets
(Gate B: intake, style sheet, characters, dressing materials, sounds), then the interface restyle and release.

## Studio review 1 (checkpoint 0210-0211; the doc `Escape from Taiwan: studio review 1`, tailored to AI creation only, D-231)

**Scores** (1-10): A player impact, B technical importance, C severity, D frequency and exposure, E strategic value, F effort (10 = most), G risk. **Priority value** = A×0.25 + C×0.20 + B×0.20 + D×0.15 + E×0.20. **Efficiency** = value / (F + 1). The board's class (P0 blocker to P5 backlog) is set by judgement with these as support; on the register it maps P0/P1 → P0, P2 → P1, P3 → P2, P4 → P3, and P5 stays off the register.

**Basis:** verified (seen in code, tests, logs or screenshots), inferred (follows from the code, not run), needs investigation.

| RF | Finding | Category | Source | Evidence | Basis | A/B/C/D/E/F/G | Value | Efficiency | Board | Outcome |
|---|---|---|---|---|---|---|---|---|---|---|
| RF-01 | Weapons of one kind shared one wear value; a bat found after one broke had 0 durability (KI-034) | Gameplay and mechanics | Lead Gameplay Programmer | Probe and test_eft_item_instances | verified | 9/8/9/8/8/5/4 | 8.45 | 1.41 | P0 | Done: WP-160 (0211) |
| RF-02 | Taipei's play-area walls never opened: Act 2 and every exit blocked (KI-051) | QA and bugs | Lead QA Engineer | test_eft_city_routes | verified | 10/8/10/10/9/2/2 | 9.40 | 3.13 | P0 | Done: WP-159 (0210) |
| RF-03 | No person has played a route through; feel, balance, mix and real-GPU look unknown (also KI-026 hand test, the listening pass, real-GPU screenshots) | QA and bugs | Lead QA, Gameplay QA, Executive Producer, Audio Director, UI/UX, Lighting | No playthrough recorded; WP-043 and WP-146 TESTED, waiting | verified | 10/8/10/10/10/3/1 | 9.60 | 2.40 | P0 | Existing: WP-043, WP-146 (the owner's run); notes per FULL_GAME_TEST_PLAN section 8 |
| RF-04 | No frame rate measured on a real GPU (KI-004); release builds have no frame-time display (DevTools is off in exports) | Performance | Performance Engineer | dev_tools.gd: off when escape_from_taiwan/debug/enabled is false | verified | 7/8/8/9/8/2/1 | 7.90 | 2.63 | P0 | WP-161 |
| RF-05 | No play measures: time per act, deaths per act, quit points, route finished | Player engagement | Senior Product Manager, Player Psychology, Gameplay QA | Section 8 asks for notes by hand; nothing is logged | verified | 6/6/5/8/8/4/2 | 6.50 | 1.30 | P2 | WP-162 |
| RF-06 | Other run-time state may be shared like weapon wear | Programming and architecture | Lead Gameplay Programmer, Technical Director | Same COGITO pattern as KI-034; not audited | inferred | 7/8/8/6/7/3/3 | 7.25 | 1.81 | P1 | WP-163 |
| RF-07 | HUD crash if an open container is freed; runtime containers not connected to the HUD (KI-029) | Stability | UI/UX Designer | KI-029 OPEN; inventory_player_hud.gd connects containers only on ready and after a load | verified | 6/7/7/4/5/3/3 | 5.90 | 1.48 | P2 | WP-164 |
| RF-08 | Blockers the owner's run finds | QA and bugs | Lead QA Engineer, Executive Producer | Expected from RF-03; none known yet | needs investigation | 10/8/10/9/9/6/5 | 9.25 | 1.32 | P0 | WP-165 (blocked on WP-043) |
| RF-09 | Balance set by design and tests, not play; first 30 minutes untimed; infected timing and hit reactions untuned; possible lost players after Act 1 | Game design | Lead Game Designer, Player Psychology, AI and Systems Designer, Level Designer | No play data | needs investigation | 9/4/6/10/8/6/4 | 7.35 | 1.05 | P1 | WP-166 (blocked on WP-043, WP-162); merges RF-09, RF-21, RF-22 |
| RF-10 | Blockout look; no deliberate style; cartoon characters contradict the grounded tone (KI-032) | Graphics and art | Creative Director, Art Director | Screenshots (Keelung sheet, store fronts, Zhen montage) | verified | 8/3/6/10/9/4/1 | 7.10 | 1.42 | P2 | WP-179 (open assets, D-233), WP-167 style sheet (Gate B), then WP-168 |
| RF-11 | Characters reworked in code: adult proportions, clothing, infected wear | Graphics and art | Creative Director, Environment and 3D Art | zhen_body.gd repaints atlas cells; bone scaling untried | inferred | 8/3/6/9/9/7/5 | 6.95 | 0.87 | P2 | WP-168 (blocked on WP-167, WP-179; open models first, D-233) |
| RF-12 | Outbreak dressing only in Taipei (450 m round the tower) and Xinyi South; little or none elsewhere | Level design | Environment Artist | taipei_outbreak_dressing.gd radius 450; no dressing code in songshan/ | verified | 7/3/5/9/8/6/4 | 6.30 | 0.90 | P2 | WP-169 (blocked on WP-167; open CC0 materials, D-233) |
| RF-13 | Long empty roads between objectives | Level design | Level Designer | Region screenshots; boredom untested | inferred | 6/1/4/8/6/7/4 | 4.90 | 0.61 | P3 | WP-170 (blocked on WP-043 notes) |
| RF-14 | Voices: direction per line (pace, pauses) for the leads | Narrative and content | Narrative Designer | voice_cast.csv already gives each character a voice, speed and filter; no per-line pace | verified | 6/2/4/7/7/4/2 | 5.15 | 1.03 | P3 | WP-171 |
| RF-15 | All sounds generated by scripts; impacts may sound thin | Audio | Audio Director | tools/audio/*.py; nobody has listened | inferred | 7/2/5/9/7/5/2 | 5.90 | 0.98 | P2 | WP-172 (open CC0 sound packs first, D-233) |
| RF-16 | No sprint toggle; GUI scale unchecked on game screens | Accessibility | Accessibility Specialist | input_bindings.gd TOGGLES: crouch, aim only | verified | 5/3/4/5/6/2/2 | 4.60 | 1.53 | P3 | WP-173 |
| RF-17 | 40 infected cost 6-9 ms of physics headless (KI-035) | Performance | AI and Systems Designer, Performance Engineer | KI-035 measurements | verified | 6/6/6/6/6/6/5 | 6.00 | 0.86 | P2 | WP-174 (blocked on WP-161 numbers) |
| RF-18 | About 600 engine errors per run in exported builds (KI-048) | Stability | Technical Director | Smoke run log: 759 engine errors at 0211 | verified | 2/6/4/8/5/3/3 | 4.70 | 1.18 | P3 | WP-175 |
| RF-19 | The same AI writes the game and its tests: blind spots repeat | Production and technical debt | Lead QA Engineer | KI-051 and KI-034 slipped past tests | verified | 3/7/5/9/7/2/1 | 5.90 | 1.97 | P2 | WP-176 |
| RF-20 | End card does not show routes not taken | Player engagement | Player Psychology | end_card.gd pages | verified | 4/1/2/3/5/2/1 | 3.05 | 1.02 | P4 | WP-177 |
| RF-21 | First 30 minutes may be slow | Player engagement | Player Psychology | Untimed | needs investigation | 7/1/5/10/7/4/3 | 5.85 | 1.17 | P1 | Merged into WP-166 |
| RF-22 | Players may get lost after Act 1 opens the city | Level design | Level Designer (debate) | D-228 | needs investigation | 5/1/4/6/5/3/2 | 4.15 | 1.04 | P3 | Merged into WP-166 (conditional) |
| RF-23 | Headless runs print thousands of engine errors (KI-041) | Production and technical debt | Lead QA Engineer | KI-041 | verified | 1/5/3/9/3/3/2 | 3.80 | 0.95 | P4 | WP-178 |
| RF-24 | Taipei 101 lifts and time of day not saved (KI-014) | Stability | Lead QA Engineer | KI-014 | verified | 3/2/2/3/3/3/3 | 2.60 | 0.65 | P4 | Done: KI-014 fixed at 0226 (D-246) |
| RF-25 | Godot 4.2.2 is several versions old | Programming and architecture | Technical Director | project.godot | verified | 3/7/3/5/6/9/9 | 4.70 | 0.47 | P5 | Backlog after 1.0 (D-230) |
| RF-26 | No Traditional Chinese interface or voices | Narrative and content | Market Analyst | 6 zh and 4 nan lines of 339 | verified | 6/2/2/5/8/9/4 | 4.65 | 0.47 | P5 | Backlog after 1.0 |
| RF-27 | A newer offline voice model | Audio | Narrative Designer | Kokoro via sherpa-onnx | inferred | 5/2/3/7/6/6/3 | 4.50 | 0.64 | P5 | Backlog |
| RF-28 | Commercial release or personal project; Steam AI disclosure | Production and technical debt | Market Analyst, Product Manager | Missing | needs investigation | - | - | - | - | Owner decision (outstanding question) |
| RF-29 | Feature freeze until 1.0, except accessibility, measurement and fixes | Production and technical debt | Executive Producer | Debate | verified | - | - | - | - | Decision D-230/D-232 |
| RF-30 | Stay on Godot 4.2.2 for 1.0 | Programming and architecture | Technical Director, Executive Producer | Debate | verified | - | - | - | - | Decision D-230 |
| RF-31 | Five route playthroughs and the release checklist | QA and bugs | Lead QA Engineer, Executive Producer | FULL_GAME_TEST_PLAN section 8 | verified | 9/7/8/8/9/4/2 | 8.25 | 1.65 | P1 | Existing: WP-101 (outline); deps updated |

**Merged:** RF-21 and RF-22 into WP-166 with RF-09. RF-03 also carries the inventory hand test (KI-026), the listening pass (AUDIO_CHECKLIST) and real-GPU screenshots (VISUAL_CHECKLIST, for the owner). **Conflict recorded:** staged versus all-at-once opening of Taipei after Act 1 (RF-22): kept all at once (D-228), signposting only if the play log shows players lost.

**D-233 (after the review):** the owner prefers free open-licence assets wherever they are better than AI-made ones. RF-10, RF-11, RF-12 and RF-15 now start from open candidates (WP-179). RF-14 (voices) has no open alternative for this script and stays AI-made.
