# Development phases

**Purpose:** the logical phases of the project, what each must achieve, and how to know it is done. Work packages for each phase are listed in [WORK_PACKAGE_REGISTER.md](WORK_PACKAGE_REGISTER.md); dependencies in [DEPENDENCY_MAP.md](DEPENDENCY_MAP.md).

The suggested list in the management brief was adapted after the audit:

- **Merged:**
  - "Framework validation and architecture" into P0/P1, because the framework is already tested.
  - "Loot and scavenging" into P4 "Items, inventory and loot".
- **Added:**
  - P12 "Taipei 101 gameplay integration", because a large showcase level already exists and needs converting.
  - P16 "World simulation" (weather, events, threat).
  - P24 "Progression and customisation".
- **Reordered:** survival (P7) before the district (P8), because the MVP needs both and survival is independent of level content.
- **Plan revision 1 (WP-103, 2026-12-05):**
  - P2/P3 changed from third person to first person (D-021).
  - P8 became Xinyi South on the Taipei 101 map (D-023), and the outbreak-state package WP-047 moved into P8 for the MVP.
  - Added P29 "Serum powers" (D-025). It is numbered last but scheduled after P5/P7, with milestone tags M2/M3.
  - Added WP-104 (free roam) to P1 and WP-110/111 (arsenal, throwables) to P5.
- **Plan revision 2 (WP-112, 2026-12-05):** added P30 "Convenience stores" (D-027). WP-113 (brand kit) and the rewritten WP-033 (store kit + FamiWay store) are in P8 for the MVP.

Phases are not strictly sequential: a phase can start once the packages it depends on are complete.

**Phase status:** NOT STARTED · IN PROGRESS · COMPLETE (all its work packages COMPLETE or formally moved).

| Phase | Name | Status | Packages | Milestone |
|---|---|---|---|---|
| P0 | Project audit and management system | COMPLETE (WP-176 at 0216 completed the studio review 1 addition, D-232) | WP-000, WP-176 | M0 |
| P1 | Project foundation, tooling and free roam | COMPLETE (WP-121 rebinding the last, 0144; corrected at 0205, D-223; WP-178, the studio review 1 addition, at 0220) | WP-001, WP-002, WP-003, WP-102, WP-104, WP-121, WP-178 | M1 |
| P2 | First-person player and assets | COMPLETE (WP-179 the last, 0248, D-270) | WP-004 to WP-008, WP-179 | M1 (WP-008: M3) |
| P3 | Interaction with the EFT player | COMPLETE (corrected at 0205, D-223) | WP-009, WP-010 | M1 / M2 |
| P4 | Items, inventory and loot | COMPLETE (corrected at 0205, D-223; WP-164, the studio review 1 addition, at 0221) | WP-011 to WP-015, WP-164 | M1 |
| P5 | Combat foundation (improvised weapons) | COMPLETE (corrected at 0205, D-223) | WP-016 to WP-020, WP-110, WP-111 | M1 (WP-020/110/111: M2) |
| P6 | Infected AI | IN PROGRESS (the review fix plan adds WP-261, WP-280, D-330; before it: COMPLETE (corrected at 0205, D-223)) | WP-021 to WP-027, WP-261, WP-280 | M1 (WP-026/027: M2) |
| P7 | Survival systems | IN PROGRESS (the review fix plan adds WP-260, WP-263, D-330; before it: COMPLETE (corrected at 0205, D-223)) | WP-028 to WP-031, WP-260, WP-263 | M1 (WP-030/031: M2) |
| P8 | Xinyi South district (Taipei 101 map) | COMPLETE (corrected at 0205, D-223) | WP-047, WP-113, WP-032 to WP-037 | M1 (WP-037: M2) |
| P9 | Mission framework | COMPLETE (corrected at 0205, D-223) | WP-038 to WP-040 | M1 |
| P10 | MVP integration and sign-off | IN PROGRESS (WP-041 and WP-042 complete; WP-043 TESTED: the MVP sign-off waits on the user's playthrough; corrected at 0205, D-223) | WP-041 to WP-043 | M1 |
| P11 | Safehouse and crafting | COMPLETE (WP-044 sleep, 0056; WP-045 crafting, 0057; WP-046 upgrades, 0178) | WP-044 to WP-046 | M2/M3 |
| P12 | Taipei 101 gameplay integration | COMPLETE (corrected at 0205, D-223) | WP-048 to WP-051 | M2 |
| P13 | Survivors and factions | COMPLETE (WP-052, WP-053, WP-055, WP-056; WP-054 the household, 0181; WP-144 human enemies stage 1) | WP-052 to WP-056, WP-144 | M2/M3 |
| P14 | Vehicles | COMPLETE (WP-057; WP-058, 0147-0148; WP-061, 0169; WP-059, 0170; WP-060 the scooter, 0180) | WP-057 to WP-061 | M2/M3 |
| P15 | Regional structure and travel | COMPLETE (WP-062, 0093; WP-063, 0115; WP-065, 0145-0146; WP-064 map, 0173; corrected at 0205, D-223) | WP-062 to WP-065 | M3 |
| P16 | World simulation | COMPLETE (WP-068 regional threat, 0171; WP-066 fog and storms, 0175; WP-067 world events, 0176) | WP-066 to WP-068 | M3 |
| P17 | Story and narrative systems | IN PROGRESS (WP-258 COMPLETE at 0286; the review fix plan adds WP-256 to WP-258, WP-262, WP-264, WP-265, WP-271, WP-272, WP-279, D-330; before it: COMPLETE (WP-069 bible, WP-071 Act 1, WP-070 notes, phones and the radio at 0174; the story plan, WP-209 to WP-217, 0251 to 0259)) | WP-069 to WP-071, WP-209 to WP-215, WP-256 to WP-258, WP-262, WP-264, WP-265, WP-271, WP-272, WP-279 | M3 |
| P18 | Taipei region completion | COMPLETE (WP-072 to WP-076) | WP-072 to WP-076 | M3 |
| P19 | New Taipei region | COMPLETE (WP-077, 0116-0118; WP-078, 0119-0121; WP-079 with Tamsui, 0122-0124) | WP-077 to WP-079 | M3 |
| P20 | Keelung region (harbour, port factions, finale) | COMPLETE (WP-080, 0125-0127; WP-081, 0129-0130; WP-082, 0133-0140; corrected at 0205, D-223) | WP-080 to WP-082 | M4 |
| P21 | ~~Hualien region~~ | CANCELLED (D-104) | WP-083 to WP-085 (cancelled) | - |
| P22 | ~~Kaohsiung region~~ | CANCELLED (D-104) | WP-086, WP-087 (cancelled) | - |
| P23 | Endgame and escape | IN PROGRESS (the review fix plan adds WP-266 to WP-270, WP-273 to WP-276, D-330; before it: COMPLETE (WP-088, 0131-0132; WP-089, 0141-0143; corrected at 0205, D-223; WP-177, the studio review 1 addition, at 0217)) | WP-088, WP-089, WP-177, WP-266 to WP-270, WP-273 to WP-276 | M4 |
| P24 | Progression and customisation | COMPLETE (WP-090 skills complete, 0179; WP-091 clothing and appearance complete, 0194; WP-153 the third-person body, 0204) | WP-090, WP-091, WP-153 | M4 |
| P25 | Audio and visual polish | IN PROGRESS (WP-255 COMPLETE at 0285; WP-254 COMPLETE at 0284; WP-253 COMPLETE at 0283; WP-252 COMPLETE at 0282; WP-251 COMPLETE at 0281; WP-250 COMPLETE at 0280; WP-249 COMPLETE at 0279; WP-248 COMPLETE at 0278; WP-247 COMPLETE at 0277; WP-246 COMPLETE at 0276; WP-245 COMPLETE at 0275; WP-244 COMPLETE at 0274; WP-243 COMPLETE at 0273; WP-242 COMPLETE at 0272; WP-241 COMPLETE at 0271; WP-240 COMPLETE at 0270; WP-239 and WP-185 COMPLETE at 0269; WP-238 COMPLETE at 0268; WP-237 COMPLETE at 0267; WP-234 to WP-236 COMPLETE at 0266, D-303 to D-306; the asset plan adds WP-200 to WP-206 and WP-208, D-264, D-265, D-277; the polish plan adds WP-187, WP-188, WP-189, WP-191, D-254; the deep bug hunt WP-192, D-260; studio review 1 plan adds WP-167 to WP-172; studio review 2 adds WP-181, WP-185, D-248; review 1: WP-167, WP-168, WP-169, WP-170, WP-171, WP-172, D-232; before it: COMPLETE (WP-092, 0163, D-175 to D-178; WP-093, 0164-0167, D-179 to D-182; WP-094, 0177, D-192; WP-145 the first-person arms model, 0195, D-211; WP-147 hand poses, 0197, D-213; WP-149 the menu backdrop, 0199, D-215)) | WP-092 to WP-094, WP-145, WP-147, WP-149, WP-167, WP-168, WP-169, WP-170, WP-171, WP-172, WP-181, WP-185, WP-187, WP-188, WP-189, WP-191 | M5 |
| P26 | Optimisation and performance | IN PROGRESS (the polish plan adds WP-190, D-254; studio review 1 plan adds WP-161, WP-174, D-232; before it: COMPLETE (WP-095, 0151; WP-096, 0152)) | WP-095, WP-096, WP-161, WP-174, WP-190 | M3 (WP-095) / M5 |
| P27 | Full-game testing and accessibility | IN PROGRESS (the review fix plan adds WP-278, D-330; the menus and settings WP-207, D-276; studio review 1 plan adds WP-162, WP-163, WP-166, WP-173; studio review 2 adds WP-180, WP-182, WP-183, WP-184, WP-186, D-248; review 1: WP-162, WP-163, WP-166, WP-173, D-232; before it: COMPLETE (WP-098 complete, 0153-0155; WP-097 complete, 0157-0160, D-170 to D-173; WP-150 reduced motion, 0200, D-216)) | WP-097, WP-098, WP-150, WP-162, WP-163, WP-166, WP-173, WP-278 | M5 |
| P28 | Release preparation | IN PROGRESS (WP-100 complete, 0156; WP-099 TESTED, 0161, D-174, the Windows run deferred; WP-146 the macOS build TESTED, 0196, D-212; WP-148 the icon and boot splash, 0198, D-214; WP-151 the build tooling restored, 0201, D-217; studio review 1 plan adds WP-165, WP-175, D-232) | WP-099 to WP-101, WP-146, WP-148, WP-151, WP-165, WP-175 | M6 |
| P29 | Serum powers | IN PROGRESS (the review fix plan adds WP-259, D-330; before it: COMPLETE (WP-105, WP-106, WP-107, WP-127, WP-128 complete; WP-108 complete, 0185-0189; WP-109 complete, 0190; WP-218, the four signature powers rebuilt, 0260)) | WP-105 to WP-109, WP-127, WP-128, WP-218, WP-259 | M2 (WP-105-107) / M3 |
| P30 | Convenience stores | COMPLETE (WP-114, WP-115, WP-116 complete; WP-118 complete, 0149-0150; WP-120 complete, 0182; WP-119 complete, 0183; WP-117 complete, 0184; WP-124 store variants complete, 0191-0193; WP-152 more variants complete, 0202-0203) | WP-114 to WP-120, WP-124, WP-152 | M2 (WP-114 part, 115, 116) / M3 |

---

## P0 – Project audit and management system
- **Objective:** know the real state of the project; establish the documentation, roadmap, protocol and checkpoints.
- **Depends on:** nothing.
- **Deliverables:**
  - `documentation/`
  - `tools/checkpoint/make_checkpoint.py`
  - checkpoint 0001
- **Exit criteria:** WP-000 acceptance criteria met (done).

## P1 – Project foundation, tooling and free roam
- **Objective:** give the project its Escape from Taiwan identity and entry point (the Taipei region scene); settle the control scheme; add developer tools and the free-roam debug mode; make the test gate reliable.
- **Depends on:** P0.
- **Deliverables:**
  - project name and EFT menu, and the `game/` root
  - Taipei region scene with the Xinyi South start marker
  - Story / Free Roam game modes (free roam: no enemies, noclip, teleports)
  - control scheme (`CONTROLS.md`)
  - debug overlay and dev console
  - stable `test_interaction`
- **Exit criteria:**
  - New Game reaches the Taipei region at the Xinyi South marker; Free Roam explores without enemies.
  - Every planned action is bound.
  - The full QA suite passes 3 times in a row.

## P2 – First-person player and assets
- **Objective:** a grounded first-person player built on COGITO (inventory + wieldables), with arms, aim down sights, and swappable CC0 assets for arms, NPC humanoids and weapons.
- **Depends on:** P1. CC0 files must be downloadable or uploaded by the user (WP-004).
- **Deliverables:**
  - asset catalog and wrapper scenes; CC0 imports with licences
  - EFT player scene with movement settings
  - first-person arms, ADS, sway, aim-ray API
  - NPC humanoid with AnimationTree
  - vault/climb (later)
- **Exit criteria:**
  - Swapping a catalog entry changes the model without code changes.
  - ADS and the aim ray work.
  - The NPC humanoid animates for movement, attack, hit and death.

## P3 – Interaction with the EFT player
- **Objective:** every COGITO interaction works with the EFT player composition (inventory + wieldables) in the Taipei region; survival doors.
- **Depends on:** P2 (WP-005); WP-017 for noisy doors.
- **Deliverables:**
  - `test_eft_interaction.gd`
  - survival door subclass
- **Exit criteria:** interaction tests pass with and without a wielded item; door states persist.

## P4 – Items, inventory and loot
- **Objective:** data-driven items with weight, equipment and quick slots, a usable inventory screen, and loot tables in containers.
- **Depends on:** P1 (WP-011); WP-005 for encumbrance.
- **Deliverables:**
  - item schema and database
  - weight system, equipment and quick slots
  - inventory/container UI
  - loot tables and containers
- **Exit criteria:** items are added only as resources; loot is rolled once and persists; mouse and gamepad UI both work.

## P5 – Combat foundation
- **Objective:** one damage pipeline; noise events; fun improvised melee and ranged weapons with a Taiwanese flavour; rare real firearms (D-016); throwables; readable first-person feedback.
- **Depends on:** P1, P2 (aim), P4 (equipment).
- **Deliverables:**
  - `DamageInfo`, Damageable and hit zones
  - NoiseSystem
  - weapon framework, melee and firearms
  - feedback
- **Exit criteria:** dummies take correct damage from every weapon type; ammunition and reloading work; noise is emitted.

## P6 – Infected AI
- **Objective:** infected that perceive, investigate, chase, attack and are population-controlled; variants and groups.
- **Depends on:** P5 (damage, noise); the framework AI.
- **Deliverables:**
  - infected scene and settings
  - perception
  - state machine
  - attacks
  - population/spawn manager with AI LOD
  - variants and group alerting
- **Exit criteria:**
  - Every behaviour transition is tested.
  - Budgets are never exceeded.
  - 40 active infected keep the AI tick under 2 ms on the test machine.

## P7 – Survival systems
- **Objective:** forgiving hunger/thirst, injuries and treatment, fatigue, and infection exposure.
- **Depends on:** P4 (consumables), P5 (damage), P6 (bites for infection).
- **Deliverables:**
  - survival attributes
  - status-effect framework
  - medical items
  - infection system
- **Exit criteria:** values decay, apply penalties, can be treated and persist.

## P8 – Xinyi South district (on the Taipei 101 map)
- **Objective:** the MVP neighbourhood in the residential lanes south of Xinyi Rd, opposite Taipei 101: street, parking, safehouse (start point), convenience store, apartment and commercial building, with loot and infected; the Taipei region in its outbreak state.
- **Depends on:** P1 (region scene), P2 (player), P4 (loot), P6 (spawns).
- **Deliverables:**
  - outbreak state for the region (WP-047; tower barricaded in story mode)
  - store brand kit (WP-113) and the FamiWay store (WP-033)
  - `PLAN.md`
  - blockout and interiors
  - safehouse
  - encounters
  - atmosphere
- **Exit criteria:**
  - The district is walkable, bounded and navigable.
  - Every building is enterable.
  - Encounters and loot follow the plan.

## P9 – Mission framework
- **Objective:** data-driven missions with objectives, prerequisites, rewards and failure, plus the first mission.
- **Depends on:** P4 (items); P8 for the first mission.
- **Deliverables:**
  - MissionDefinition and MissionManager
  - objective types
  - HUD tracker
  - "Supply Run"
- **Exit criteria:** the mission can be completed by a scripted test and by a player.

## P10 – MVP integration and sign-off
- **Objective:** everything persists; death and respawn; end-to-end playthrough; milestone M1.
- **Depends on:** P1-P9 MVP packages.
- **Deliverables:**
  - full save coverage
  - death flow
  - playthrough test
  - performance capture
  - milestone report
- **Exit criteria:** all M1 criteria in RELEASE_MILESTONES.md are met with evidence.

## P11 – Safehouse and crafting
- **Objective:** sleep and time skip, crafting, upgrades.
- **Depends on:** M1.
- **Exit criteria:** recipes and upgrades persist and apply effects.

## P12 – Taipei 101 gameplay integration
- **Objective:** turn the showcase into an outbreak gameplay location with infected, loot, access puzzles and missions, without hitches.
- **Depends on:** M1, P6. (The outbreak state, WP-047, is already done in P8.)
- **Exit criteria:**
  - Taipei 101 is playable with infected on streamed floors.
  - Missions can be completed.
  - No main-thread floor build over 16 ms.

## P13 – Survivors and factions
- **Objective:** survivor NPCs, dialogue, recruitment, roles, factions, trading.
- **Depends on:** P6 (AI), P9 (missions).
- **Exit criteria:** a survivor can be met, talked to, recruited and assigned a role.

## P14 – Vehicles
- **Objective:** one reliable car first, then fuel, damage, storage, scooter and interaction with the infected.
- **Depends on:** P2.
- **Exit criteria:** the car drives reliably in the district and Xinyi; its state persists.

## P15 – Regional structure and travel
- **Objective:** regions as streamed scenes with data (threat, loot), travel between them, a map and persistence across regions.
- **Depends on:** M1, WP-041.
- **Exit criteria:** two regions with travel both ways and state preserved.

## P16 – World simulation
- **Objective:** weather affecting perception; world events; regional threat.
- **Depends on:** P15.

## P17 – Story and narrative systems
- **Objective:** an approved narrative bible; notes/radio/phone discoveries; Act 1.
- **Depends on:** user approval of WP-069.

## P18-P20 – Regions (Greater Taipei, D-104)
- **Objective:** content for Taipei (completion), New Taipei and Keelung, each with points of interest, encounters and missions. P21 (Hualien) and P22 (Kaohsiung) are cancelled.
- **Depends on:** P15; P17 for story content.
- **Note:** region packages are EPICs and must be split before starting.

## P23 – Endgame and escape
- **Objective:** escape routes off the island from Greater Taipei, with requirement chains; endings and epilogues.
- **Depends on:** P17, P20.

## P24 – Progression and customisation
- **Objective:** a small skill system; character appearance and clothing.
- **Depends on:** P5, P7, P11.

## P25 – Audio and visual polish
- **Objective:** ambience, footsteps, infected and weapons audio; lighting, materials and VFX; music and radio.
- **Progress:** the audio pass (WP-092) is complete (0162-0163): ambience and spaces, footsteps per surface, the infected's voices, weapons, the car, interface cues and the audio checklist (`documentation/development/AUDIO_CHECKLIST.md`). The visual pass (WP-093): the graphics audit of every region (0164), combat effects (0165), the regions' looks and `documentation/development/VISUAL_CHECKLIST.md` (0166); weather in every region (0167). WP-093 is complete. The first-person arms model (WP-145, 0195, D-211): sleeves, forearms and fists closed round the grip, the left hand on a two-handed weapon's second grip, clothing on the named parts. Hand poses for each weapon's handle (WP-147, 0197, D-213). The main menu's backdrop (WP-149, 0199, D-215).

## P26 – Optimisation and performance
- **Objective:** budgets measured automatically (WP-095, early, M3); an optimisation pass before release (WP-096).
- **Exit criteria:** all regions within budget on the target hardware (D-017).

## P27 – Full-game testing and accessibility
- **Objective:** a full test plan, automated playthroughs, save-compatibility tests, accessibility and controller support.

## P28 – Release preparation
- **Objective:** export pipelines, licensing and credits, a release candidate and the launch checklist.
- **Platforms (D-212):** Linux, Windows and macOS builds by one script; the hardware run on the user's Mac (WP-146), Windows deferred.
- **Exit criteria:** M6.

## P29 – Serum powers
- **Objective:** BioShock-style powers from the lab serum (D-025, GDD section 7a). They are cast with the left hand, fuelled by a serum meter and coupled to infection exposure.
- **Depends on:** P5 (combat, aim), P7 (infection, WP-031). It is numbered last but scheduled for the Vertical Slice.
- **Deliverables:**
  - powers framework, with HUD and selection
  - Neural Shock
  - serum/infection coupling
  - further powers and upgrades (M3)
- **Exit criteria:**
  - Powers are data-driven, tested, persist in saves and respect free roam.
  - M2 includes at least Neural Shock.

## P30 – Convenience stores
- **Objective:** make 7GO and FamiWay stores a service network across the game (D-027, `documentation/project/CONVENIENCE_STORES.md`).
- **Depends on:** WP-033 (kit and the first store); WP-017 noise and WP-028 survival for appliances; WP-044/WP-063 for outposts; WP-052/WP-056 for clerks and trading.
- **Deliverables:**
  - 7GO downtown store and variants
  - power and appliances
  - kiosk services
  - parcels and the parcel network
  - outposts
  - ATM, points and collectibles
  - survivor clerks
- **Exit criteria:** every service listed in CONVENIENCE_STORES.md section 3 works, persists and is tested.

