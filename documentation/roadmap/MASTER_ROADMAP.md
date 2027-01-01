# Master roadmap

**Purpose:** the whole journey from today's project to a released game, in one place. Details: [DEVELOPMENT_PHASES.md](DEVELOPMENT_PHASES.md), [WORK_PACKAGE_REGISTER.md](WORK_PACKAGE_REGISTER.md), [DEPENDENCY_MAP.md](DEPENDENCY_MAP.md), [RELEASE_MILESTONES.md](RELEASE_MILESTONES.md).

## Overall progress

| Measure | Value (checkpoint 0161) |
|---|---|
| Work packages | 266 total (5 CANCELLED: WP-083-087, D-104) – **229 COMPLETE** (WP-000, WP-103, WP-001, WP-112, WP-104, WP-102, WP-002, WP-005, WP-009, WP-047, WP-032, WP-011, WP-012, WP-013, WP-014, WP-015, WP-113, WP-033, WP-034, WP-035, WP-016, WP-017, WP-004, WP-006, WP-021, WP-022, WP-023, WP-024, WP-007, WP-018, WP-025, WP-028, WP-029, WP-038, WP-039, WP-036, WP-040, WP-041, WP-042, WP-019, WP-003, WP-031, WP-030, WP-020, WP-026, WP-027, WP-010, WP-037, WP-114, WP-115, WP-116, WP-044, WP-045, WP-111, WP-110, WP-122, WP-123, WP-051, WP-048, WP-125, WP-049, WP-050, WP-052, WP-053, WP-105, WP-106, WP-107, WP-127, WP-128, WP-057, WP-130, WP-131, WP-133, WP-132, WP-134, WP-135, WP-136, WP-137, WP-138, WP-139, WP-140, WP-141, WP-126, WP-069, WP-062, WP-142, WP-143, WP-071, WP-072, WP-073, WP-074, WP-075, WP-144, WP-076, WP-063, WP-077, WP-078, WP-079, WP-080, WP-055, WP-081, WP-088, WP-082, WP-089, WP-121, WP-065, WP-058, WP-118, WP-095, WP-096, WP-098, WP-100, WP-097, WP-092, WP-093, WP-008, WP-061, WP-059, WP-068, WP-056, WP-064, WP-070, WP-066, WP-067, WP-094, WP-046, WP-090, WP-060, WP-054, WP-120, WP-119, WP-117, WP-108, WP-109, WP-124, WP-091, WP-145, WP-147, WP-148, WP-149, WP-150, WP-151, WP-152, WP-153, WP-154, WP-155, WP-156, WP-157, WP-158, WP-159, WP-160, WP-161, WP-163, WP-162, WP-176, WP-177, WP-173, WP-175, WP-178, WP-164, WP-195, WP-196, WP-197, WP-179, WP-168, WP-198, WP-199, WP-202, WP-207, WP-200, WP-167, WP-208, WP-201, WP-205, WP-169, WP-203, WP-206, WP-204, WP-211, WP-210, WP-209, WP-212, WP-213, WP-172, WP-186, WP-214, WP-217, WP-231, WP-232, WP-233, WP-234, WP-235, WP-236, WP-237, WP-238, WP-239, WP-240, WP-241, WP-242, WP-185), 4 TESTED (WP-043; WP-099, the Windows run deferred, D-212; WP-146, the user's Mac run open; WP-171, the owner's listening), 0 IN PROGRESS, 22 not started (WP-256 to WP-276 and WP-278, the critical review's fixes, D-330) and 5 BLOCKED (WP-170, WP-174, WP-166, WP-165, all on the owner's playthrough; WP-277 on people to record), 1 outline (WP-101; counted from the register on 2027-01-01) |
| Phases | 31 (P0-P30) – 19 complete, 10 in progress (P10: WP-043, the user's playthrough; P28: release preparation; P25, P26, P27: the studio review 1 plan, D-232, D-233; P6, P7, P17, P23, P29: the critical review's fixes, D-330), 2 cancelled (P21, P22; D-104); checked against the register by test_eft_records (D-223) |
| Milestones | M0 reached; M1 (MVP) candidate at checkpoint 0044; **M2 (vertical slice) reached at checkpoint 0088** (signed off by the user, D-103); the user's M1 checklist still open |
| Blocked | WP-165 and WP-170 (the owner's playthrough notes), WP-166 (WP-162, WP-165), WP-174 (the Mac horde number, WP-161), WP-101 (the release, after them) |
| Plan revisions | 1 (WP-103): first person, free roam, CC0 swappable assets, single player, improvised weapons and rare firearms, serum powers, first level in Xinyi South. 2 (WP-112): convenience stores, 7GO and FamiWay |
| Next recommended | [The polish before the first playthrough](../design/FIRST_PLAYTHROUGH_PLAN.md), then [the critical review's fixes](../design/REVIEW_FIX_PLAN.md) in their order; the owner's playthrough on his Mac (WP-165, WP-166 and WP-174 wait for it). |

Update this table at the end of every session.

## M2 order (plan revision, checkpoint 0045, D-059)

Every M2 package has a detailed file. Suggested order (dependencies in each file):

1. **Combat and AI depth (no user input needed):** ~~WP-020 combat feedback~~ (done, 0048), ~~WP-026 infected variants~~ (done, 0049), ~~WP-027 group alerting~~ (done, 0050), ~~WP-030 fatigue~~ (done, 0047), ~~WP-031 infection~~ (done, 0046), ~~WP-010 doors~~ (done, 0051). Step 1 complete.
2. **District:** ~~WP-037 dressing~~ (done, 0052; KI-039 closed), ~~WP-114 7GO store~~ (done, 0053), ~~WP-115 store power~~ (done, 0054), ~~WP-116 kiosk~~ (done, 0055). Step 2 complete.
3. **Safehouse:** ~~WP-044 sleep~~ (done, 0056), ~~WP-045 crafting~~ (done, 0057). Step 3 complete.
4. **Arsenal:** ~~WP-111 throwables~~ (done, 0058), ~~WP-110 melee~~ (done, 0059), ~~WP-122 improvised ranged~~ (done, 0060), ~~WP-123 rare firearms~~ (done, 0061). Step 4 complete.
5. **Taipei 101:** ~~WP-051 streaming performance~~ (done, 0062; KI-003 closed), ~~WP-048 infected on floors~~ (done, 0063; KI-040), ~~WP-125 mall and parking~~ (done, 0064), ~~WP-049 power and access~~ (done, 0065), ~~WP-050 loot and missions~~ (done, 0066). Step 5 complete.
6. **Powers (the user's signature powers, D-083):** ~~WP-105 framework~~ (done, 0069), ~~WP-106 Beehive Blast~~ (done, 0070), ~~WP-107 Divine Slipper~~ (done, 0071), ~~WP-127 Tapioca Vortex~~ (done, 0072), ~~WP-128 Uncle Rage~~ (done, 0073). Step 6 complete.
7. **People and vehicles:** ~~WP-052 survivor~~ (done, 0067), ~~WP-053 dialogue~~ (done, 0068), ~~WP-057 car~~ (done, 0074). Step 7 complete.
8. ~~**WP-126 M2 playthrough and sign-off**~~: automated evidence (0075); the user's PC check found the Taipei 101 stutter (fixed, 0087); signed off at 0088 (D-103).
9. **Visual polish (D-091, the user, before M3):** ~~WP-130 time of day and lighting~~ (done, 0076), ~~WP-131 wet streets and rain~~ (done, 0077), ~~WP-132 materials~~ (done, 0079), ~~WP-133 street-detail kit~~ (done, 0078), ~~WP-134 "just happened" dressing~~ (done, 0080), ~~WP-135 hero models~~ (done, 0081). Step 9 complete. ~~WP-136 interior layout fixes~~ (done, 0082; the user's report). ~~WP-137 store interiors: room to move~~ (done, 0083; the user's report). ~~WP-138 Taipei 101: only the story storeys~~ (done, 0084; the user's report). ~~WP-139 smoothness~~ (done, 0085; the user's report). ~~WP-140 graphics audit~~ (done, 0086; the user's request). ~~WP-141 Taipei 101 stutter~~ (done, 0087; the user's report). Plan: `documentation/design/VISUAL_POLISH_PLAN.md`.


## Starting point (from the audit)

- **Usable foundations, already tested:**
  - first-person player controller (plus third-person/orbit cameras, kept for free roam)
  - COGITO first-person wieldables (the base for game weapons)
  - interaction framework and COGITO objects
  - attributes; generic inventory with containers; generic quests
  - save/load, scene management and world streaming
  - generic AI navigation agent with a state machine
  - environment/day-night and UI
  - a headless test harness (19 suites)
- **A finished showcase level:** Taipei 101 and Xinyi at real scale, depicting a normal city.
- **Missing:** every Escape from Taiwan gameplay system, character, arms and weapon assets, and game content. Only Taipei 101 can be entered; all other buildings are solid shells.

## Phases and milestones at a glance

```
M0  P0  Audit + management system ..................................... DONE
M1  P1  Foundation, free roam     P2  First-person player      P3  Interaction (EFT player)
    P4  Items, inventory, loot    P5  Improvised combat        P6  Infected AI
    P7  Survival                  P8  Xinyi South (T101 map)   P9  Missions
    P10 MVP integration & sign-off  ............................ MINIMUM VIABLE PROTOTYPE
M2  P11 Safehouse & crafting (part)   P12 Taipei 101 gameplay  P13 Survivors (first)
    P14 Vehicles (first car)          P29 Serum powers (first)
    P30 Convenience stores: 7GO store, power, appliances, kiosk
    + expanded arsenal, throwables, M2-tagged polish  .......... VERTICAL SLICE
M3  P13-P17 complete, P18 Taipei, P19 New Taipei, P26 perf tooling ...... ALPHA
M4  P20 Keelung (harbour, finale), P23 Endgame, P24 Progression ........ BETA
    (P21 Hualien and P22 Kaohsiung cancelled: Greater Taipei only, D-104)
M5  P25 Polish, P26 Optimisation, P27 Testing & accessibility ......... RELEASE CANDIDATE
M6  P28 Release preparation ........................................... RELEASE
```

## Phase summary

| Phase | Objective | Depends on | Key deliverables | Exit criteria |
|---|---|---|---|---|
| P0 | Audit, docs, roadmap, checkpoints | - | documentation/, checkpoint tool | Done |
| P1 | Identity, controls, dev tools, free roam, reliable tests | P0 | EFT menu, `game/`, Taipei region scene, CONTROLS.md, debug tools, free-roam mode | New Game and Free Roam work; tests stable |
| P2 | First-person player and assets | P1 | CC0 asset catalog, EFT first-person player, arms + ADS, NPC humanoid | Swappable assets; arms, ADS, aim ray |
| P3 | Interaction with the EFT player | P2 | interaction tests, survival doors | All interactions with the EFT player |
| P4 | Items, inventory, loot | P1, P2 | item DB, weight, equipment, UI, loot tables | Data-driven items and loot persist |
| P5 | Combat foundation | P2, P4 | damage, noise, improvised melee/ranged, rare firearms, throwables | Reliable hits, ammo, durability, noise |
| P6 | Infected AI | P5 | infected, perception, FSM, attacks, population | Tested behaviours, budgets |
| P7 | Survival | P4, P5, P6 | hunger/thirst, injuries, fatigue, infection | Forgiving, persistent needs |
| P8 | Xinyi South district | P1, P2, P4, P6 | outbreak state, district on the T101 map, store brand kit, FamiWay store, interiors, safehouse, encounters | Walkable, lootable, dangerous |
| P9 | Missions | P4, P8 | mission framework, objectives, Supply Run | Mission completable |
| P10 | MVP integration | P1-P9 | save coverage, death flow, playthrough | **M1** |
| P11 | Safehouse & crafting | M1 | sleep, crafting, upgrades | Persisted effects |
| P12 | Taipei 101 gameplay | M1, P6 | outbreak state, AI on floors, access, missions, perf | Playable tower |
| P13 | Survivors & factions | P6, P9 | NPCs, dialogue, recruitment, factions, trade | Recruitable survivors |
| P14 | Vehicles | P2 | car, fuel/damage, storage, scooter | Reliable driving |
| P15 | Regions & travel | M1 | region manager, travel, map, persistence | Two connected regions |
| P16 | World simulation | P15 | weather, events, threat | Dynamic regions |
| P17 | Story systems | WP-069 approved | narrative bible, discoveries, Act 1 | Act 1 playable |
| P18-P20 | Regions | P15, P17 | Taipei, New Taipei, Keelung (D-104; P21-P22 cancelled) | Each region complete |
| P23 | Endgame | P17, P20 | escape routes off the island from Greater Taipei, endings | All endings reachable |
| P24 | Progression | P5, P7, P11 | skills, customisation | Noticeable, light RPG layer |
| P25 | Polish | content | audio, visuals, music | Checklists |
| P26 | Performance | P15 | budgets, optimisation | Budgets met on target hardware |
| P27 | Testing & accessibility | M4 | test plan, accessibility | Plan executed |
| P28 | Release | M5 | builds, licences, RC | **M6** |
| P29 | Serum powers | P5, P7 | powers framework, Neural Shock, serum/infection coupling, more powers, upgrades | Powers tested; M2 has one power |
| P30 | Convenience stores | P8 (WP-033) | 7GO store, variants, power and appliances, kiosk, parcels, outposts, ATM/points, clerks | Stores are a service network (CONVENIENCE_STORES.md) |

## Release plan from studio review 1 (D-232)

Findings, scores and traceability: `documentation/progress/REVIEW_FINDINGS.md`. Feature freeze until 1.0, except accessibility, measurement and fixes (D-230). AI-made content, with free open-licence assets first wherever they are better (D-231, D-233); the owner downloads them with `tools/assets/fetch_open_assets.py`. Gates: **A** one route finished on the Mac with frame times (WP-043, WP-146, WP-161); **B** the owner approves the style sheet (WP-167); **RC** five routes finished and the full QA green (WP-101).

| Group | Package | Priority | Status | Depends on | Size | Expected outcome |
|---|---|---|---|---|---|---|
| 1. Immediate blockers | WP-161 Frame-time display and five capture spots | P0 | COMPLETE (0213) | WP-095, WP-146 | S | First real-GPU numbers (KI-004) |
| 1. Immediate blockers | WP-043 / WP-146 The owner's Mac playthrough | P0 | TESTED (waiting) | a build with WP-161 | owner | One route finished, notes and log |
| 1. Immediate blockers | WP-165 Fix round from the playthrough | P0 | BLOCKED | WP-043, WP-146 | M | Every blocker fixed with a test |
| 2. Critical improvements | WP-163 Shared run-time state audit | P0 | COMPLETE (0214) | WP-160 | M | No other KI-034-style sharing |
| 2. Critical improvements | WP-166 Tuning pass from the log and notes | P0 | BLOCKED | WP-162, WP-165 | M | Targets per act met |
| 3. Core game improvements | WP-162 Play log | P1 | COMPLETE (0215) | WP-038, WP-089 | S | Measured play, not memory |
| 3. Core game improvements | WP-164 Runtime containers and the HUD (KI-029) | P1 | COMPLETE (0221) | WP-014 | S | No crash; runtime containers open |
| 3. Core game improvements | WP-173 Sprint toggle and GUI scale | P2 | COMPLETE (0218) | WP-121, WP-098 | S | More players can finish |
| 3. Core game improvements | WP-177 End card: routes not taken | P3 | COMPLETE (0217) | WP-089 | S | A reason to replay |
| 4. Technical improvements | WP-176 Independent check in the session protocol | P1 | COMPLETE (0216) | WP-000 | S | One AI's blind spot is checked by another |
| 4. Technical improvements | WP-175 Export-build engine errors (KI-048) | P2 | COMPLETE (0219) | WP-099 | S | Clean smoke runs |
| 4. Technical improvements | WP-178 Headless error noise (KI-041) | P3 | COMPLETE (0220) | WP-102 | S | Readable QA logs |
| 5. Content | WP-170 Points of interest along long roads | P2 | BLOCKED | WP-043 notes | M | Only if travel is dull |
| 6. Visual and audio polish | WP-179 Open-licence asset intake | P1 | COMPLETE (0248) | WP-004; the owner's upload | M | CC0 characters, animations, materials and sounds in, licences recorded |
| 6. Visual and audio polish | WP-167 Style sheet (Gate B) | P1 | COMPLETE (0249) | WP-093, WP-153, WP-179 | M | One approved look |
| 6. Visual and audio polish | WP-168 Characters: open models where better, else code (KI-032) | P1 | COMPLETE (0249) | WP-179 | L | Adult, grim characters |
| 6. Visual and audio polish | WP-169 Outbreak dressing on every main route | P1 | COMPLETE (stage 1 at 0224, stage 2 at 0249) | WP-167, WP-161 | L | Streets that show the outbreak |
| 6. Visual and audio polish | WP-172 Sounds: open packs first, then synthesis | P1 | COMPLETE (0255) | WP-092, WP-179 | M | Weightier combat |
| 6. Visual and audio polish | WP-171 Voice direction for the four leads | P2 | TESTED (0222; the owner's listening) | WP-142 | S | Directed key scenes |
| 7. Optimisation | WP-174 Infected physics cost (KI-035) | P1 | BLOCKED (stage 1 at 0223: the profile; the owner's number) | WP-161 | M | Hordes at the target (closed if already met) |
| 8. Backlog (after 1.0, not on the register) | Godot upgrade; Traditional Chinese interface and voices; a newer offline voice model; Taipei 101 runtime state saved (KI-014) | - | - | 1.0 | - | RF-24 to RF-27 |

**Execution order:** WP-161 → a new Mac build → the owner's run (Gate A) and the owner's asset download (WP-179) while WP-163, WP-162, WP-164 and WP-176 proceed in parallel → WP-165 → WP-166; WP-179 → WP-167 → Gate B → WP-168, WP-169, WP-172; WP-171 → WP-174 (if needed), WP-173, WP-175, WP-177, WP-178 → the other four routes → WP-101 (RC).

## Release plan additions from studio review 2 (D-247, D-248)

Findings: `documentation/progress/REVIEW_FINDINGS.md` (R2-*). Sprint 1 needs nothing from the owner; then two lanes, the owner's play (Gate A) and the asset download (Gate B).

| Group | Package | Priority | Status | Depends on | Size | Expected outcome |
|---|---|---|---|---|---|---|
| Sprint 1 (now) | WP-180 Save-path guard (KI-011) | P1 | COMPLETE (0229) | WP-014, WP-111 | S | The asset intake cannot silently break saves |
| Sprint 1 (now) | WP-181 Taipei's outer routes dressed (WP-169 stage 1b) | P2 | COMPLETE (0232) | WP-169, WP-159 | M | Taipei's first streets look abandoned |
| Sprint 1 (now) | WP-182 Look sweep in every full QA | P2 | COMPLETE (0233) | WP-102, WP-176 | S | Visual faults seen every five checkpoints |
| Sprint 1 (now) | WP-183 Lighter evidence (JPEG) | P3 | COMPLETE (0230) | WP-103 | S | Smaller archives |
| Sprint 1 (now) | WP-184 Fewer headless null-mesh errors | P3 | COMPLETE (0231) | WP-178 | S | Under 50 per full QA |
| Gate A (the owner's play) | WP-185 Real-GPU shots of the dusk interiors | P2 | COMPLETE (0269) | WP-043, WP-146 | S | Exposure settled before the style sheet |
| Gate B (the assets) | WP-186 Larger-text inventory and journal | P3 | COMPLETE (0255) | WP-173, WP-167 | M | Large GUI keeps large text |

**Execution order:** WP-180 → WP-183 → WP-184 → WP-181 → WP-182, then the full QA (with the first look sweep). The owner's play and the asset download proceed in parallel.

## Polish before new detail (D-254)

From the doc `Escape from Taiwan: detail brainstorm`: the owner put polish of what exists before new detail. Every item's evidence was measured at 0233.

| Order | Package | Priority | Status | Depends on | Size | Expected outcome |
|---|---|---|---|---|---|---|
| 1 | WP-187 First-hour fixes (kiosk news, hit sounds, wording, clean exit) | P1 | COMPLETE (0235) | WP-116, WP-020, WP-069 | M | Nothing in the first hour reads as unfinished |
| 2 | WP-188 Sound mix (loudness targets and a check) | P2 | COMPLETE (0236) | WP-092, WP-142 | M | Even levels, nothing clips |
| 3 | WP-189 Motion and streets (foot sliding, kerb cars, trees) | P2 | COMPLETE (0237) | WP-021, WP-169, WP-182 | M | Planted feet; streets left in a hurry; the same trees each visit |
| 4 | WP-190 Smoothness (hitches, pop-in, snags) | P2 | COMPLETE (0238) | WP-095, WP-161 | L | No stutter, no popping, no snags on any route |
| 5 | WP-191 Painted skylines | P3 | COMPLETE (0239) | WP-169, WP-182 | M | A city beyond every road's end |
| 6 | WP-192 The deep bug hunt (D-260) | P2 | COMPLETE (0240) | WP-187 to WP-191 | M | Leaks, save drift, odd input and log errors found and fixed |
| 7 | WP-193 The visual audit (D-261) | P2 | COMPLETE (0241) | WP-182, WP-192 | L | Graphics faults found by tools and review across the whole game |
| 8 | WP-194 The coverage map (D-262) | P2 | COMPLETE (0242) | WP-193 | M | What a player can meet, and which checks cover it |
| 9 | WP-195 The interaction sweep | P2 | COMPLETE (0243) | WP-194 | L | Every interactable and screen used once, its result checked |
| 10 | WP-196 The movement sweep | P2 | COMPLETE (0246) | WP-194 | L | Doors, stairs, gaps, the camera, the infected, the roads |
| 11 | WP-197 The mission bots | P2 | COMPLETE (0247) | WP-194, WP-195 | L | Every mission played by script, saved and reloaded at each step |
| 12 | WP-198 The dense visual sweep | P2 | COMPLETE (0249) | WP-194, WP-193 | M | Every interior and mission location pictured and compared |
| 13 | WP-199 Findings into tests; the check schedule | P2 | COMPLETE (0249) | WP-195 to WP-198 | M | Regression tests and three QA tiers |

**After the polish:** the doc's new details, registered in its order (D-254). The next full QA is due after WP-189 (five packages after 0233's).

## The asset plan, after the polish (D-264)

The owner's upload (2026-12-24) was checked: `documentation/progress/evidence/assets_1224/ASSET_CHECK.md`. The owner's order: these start once WP-196 to WP-199 are done.

| Order | Package | Priority | Status | Depends on | Size | Expected outcome |
|---|---|---|---|---|---|---|
| 1 | WP-179 Asset intake: licences, import, animation bone maps | P1 | COMPLETE (0248) | WP-004 | M | The packs in the project, nothing wired yet |
| 2 | WP-202 Wheeled cars instead of box cars | P2 | COMPLETE (0249) | WP-004 | S | No two-box cars in any region |
| 3 | WP-200 Real firearms, tools and items; rendered icons | P2 | COMPLETE (0249) | WP-179 | L | Things look like what they are; icons in the inventory |
| 4 | WP-203 Two-handed holds and attack poses | P3 | COMPLETE (0249) | WP-179, WP-200 | M | Guards hold rifles with both hands |
| 5 | WP-167 Style sheet (Gate B: the owner approves the look) | P1 | COMPLETE (0249) | WP-179 | M | One approved look |
| 6 | WP-201 Building faces, beach, ground, grime | P2 | COMPLETE (0249) | WP-167, WP-179 | L | No flat-colour city |
| 7 | WP-169 stage 2 Route dressing in the new materials | P1 | COMPLETE (0249) | WP-167 | M | Grime along every main route |
| 8 | WP-168 The new people for every character (approved, D-267); can go right after WP-179 | P1 | COMPLETE (0249) | WP-179 | L | Adult, grim characters |
| 9 | WP-172 Weightier sounds | P1 | COMPLETE (0255) | WP-179 | M | Weightier combat; the sounds are here |
| 10 | WP-206 Effects and dread | P2 | COMPLETE (0250) | WP-179 | M | Flash, smoke, blood, night music; can move earlier |
| 11 | WP-204 Rooms that look lived in (the street layer went with WP-208, COMPLETE 0249) | P2 | COMPLETE (0250) | WP-167, WP-179 | L | Lanes and rooms that look lived in |
| 12 | WP-205 Buses, boats, ships and Amy's plane | P3 | COMPLETE (0249) | WP-179, WP-202 | M | No box vehicles in the story |
| 13 | WP-186 Larger-text inventory and journal | P3 | COMPLETE (0255) | WP-167 | M | Large GUI keeps large text |

## The story plan (D-281)

The owner's word (2026-12-26): review the story and the missions and improve them as was done with the graphics; the story may change; he reads the storyline and adjusts it before it is built. This goes ahead of the packages left above.

| Order | Package | Priority | Status | Depends on | Size | Expected outcome |
|---|---|---|---|---|---|---|
| 1 | WP-209 Story review: every mission scored, and the new storyline | P1 | COMPLETE (0252) | WP-089 | M | A ranked list; a storyline the owner has read |
| 2 | WP-211 Every recorded line is heard; Songshan with voices | P1 | COMPLETE (0251) | WP-071, WP-094 | M | Nothing recorded stays silent |
| 3 | WP-210 Story sample: Captain Chen and the Golden Harvest | P1 | COMPLETE (0252) | WP-209 | M | One mission before and after |
| 4 | WP-212 Acts 3 and 4 and the endings | P1 | COMPLETE (0254) | WP-209, WP-210 | L | People, turns and payoffs instead of errands |
| 5 | WP-214 People who act, talk to each other and remember | P1 | COMPLETE (0256) | WP-209 | L | Nobody stands still while speaking |
| 6 | WP-213 Acts 1 and 2 polished | P2 | COMPLETE (0255) | WP-209, WP-210 | L | The set-ups the later acts pay off |
| 7 | WP-215 Side stories | P2 | COMPLETE (0258) | WP-209 | L | Eight to ten small ones |
| 8 | WP-216 Small local things, six easy quests, five Easter eggs | P2 | COMPLETE (0259) | WP-213, WP-215 | L | The owner's parts D and E |
| 9 | WP-217 The Taiwan sounds in their places | P2 | COMPLETE (0256) | WP-172 | M | What a street sounds like close by |
| 10 | WP-172 The owner's sounds | P2 | COMPLETE (0255) | WP-092 | L | 205 files, each heard and approved |
| 11 | WP-186 Larger text in the inventory and the journal | P2 | COMPLETE (0255) | WP-150 | S | Large text is large |

## Critical path

**To the release candidate (D-232):** WP-161 → WP-043/WP-146 (the owner's run) → WP-165 → WP-166 → WP-101; the presentation chain WP-167 → WP-168 / WP-169 runs beside it from Gate B.

To the MVP (longest dependency chain, from DEPENDENCY_MAP.md):

**WP-000 → WP-001 → WP-011 → WP-012 → WP-013 → WP-014 → WP-015 → WP-033 → WP-034 → WP-035 → WP-036 → WP-040 → WP-043**

Parallel chains that must also finish before WP-043:
- WP-001 → WP-104 (free roam) and WP-047 (outbreak state) → WP-032 (district)
- WP-005 → WP-007 → WP-018 → WP-019 (combat)
- WP-016/017 → WP-021 → WP-025 (infected)
- WP-028 → WP-029 (survival)
- WP-038 → WP-039 (missions)
- WP-004 → WP-006 (CC0 assets; downloads may need the user to upload packs)

Inside M2 the longest chain is WP-047 → WP-051 → WP-048 → WP-125 / WP-049 → WP-050 → WP-126 (Taipei 101).

After M2 (M3) the critical path runs through:
- **region architecture** (WP-062), which every region depends on;
- **the narrative bible** (WP-069), which all story content depends on.

## High-risk systems

| Risk | Why | Mitigation |
|---|---|---|
| Assets (WP-004/006/007) | No humanoid, arms or weapon models; CC0 quality and network access for downloads | CC0 decided (D-010); asset catalog makes later replacement cheap; the user can upload packs |
| Infected AI at scale (WP-022-025, WP-048) | Perception raycasts, navigation and avoidance cost; streamed Taipei 101 floors need navmeshes | Budgets, AI LOD tiers, staggered updates, tests with 40+ agents |
| First-person combat feel with improvised weapons (WP-018/019) | Hard to judge without human play; melee in first person needs strong feedback | Early user play-test after WP-019; data-driven tuning |
| Convenience-store scope (P30) | Many services; risk of a feature list instead of a survival loop | Each service mapped to a survival function; services arrive in M2/M3 after the MVP store works |
| Serum powers balance (WP-105-109) | Powers can trivialise combat and survival | Serum cost + infection coupling; powers enter in M2 after core combat is tuned |
| Vehicles (WP-057) | Godot VehicleBody3D handling, streaming at speed | One car first; restrict speed in dense areas |
| Region streaming and persistence (WP-062-065) | Many regions and interiors; save size | Region manager with per-region state; store changes only |
| Taipei 101 performance (WP-051) | Main-thread floor builds 10-70 ms; up to ~2,100 draw calls; no GPU measurement | Incremental/threaded builds; batching; real-hardware capture |
| Scope of three regions (Greater Taipei, D-104) | Content volume still above system work | EPIC packages split per area; prioritise Taipei; regions can be reduced in size; scope already cut from five regions |

## Major technical uncertainties

- Real-GPU performance of the existing Taipei 101 level and of future regions (nothing measured on target hardware).
- Navigation baking for procedurally generated and streamed interiors (runtime bake cost).
- Godot 4.2 limits, and whether an engine upgrade will be needed (e.g. for physics or navigation fixes).
- How much of the COGITO inventory UI can be reused for gamepad-friendly play.
- Quality of CC0 first-person arms (few exist; a humanoid-derived arm may be needed).
- Save-format longevity while systems keep changing (versioning rules in DEVELOPMENT_RULES.md).

## Postponable and optional features

- **Postponable past M1:**
  - vault/climb (WP-008), survival doors (WP-010), combat feedback polish (WP-020)
  - infected variants and groups (WP-026/027)
  - fatigue and infection (WP-030/031)
  - district dressing (WP-037)
- **Postponable past M3:** scooter (WP-060), safehouse upgrades (WP-046), trading (WP-056), weather and world events (WP-066/067).
- **Optional (P3):** character customisation (WP-091, less relevant in first person). Permadeath and extra vehicle types are not in the roadmap; co-op is excluded (single-player, D-015).

## Potential performance bottlenecks

- Draw calls from many unique meshes and Label3D signs (Taipei 101: 800-2,100 in busy views).
- Main-thread procedural generation (floor streaming).
- AI perception raycasts and navigation path queries with many infected.
- Shadows from many casters (mitigated in Taipei 101: 2-split sun shadows, shadowless props beyond 220 m).
- MultiMesh updates for crowds and traffic (traffic culled beyond 480 m; 30 Hz updates).
- Save size with many containers and regions.
- CJK fonts and textures increasing memory.
