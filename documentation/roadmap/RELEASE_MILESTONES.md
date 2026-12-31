# Release milestones

**Purpose:** what each milestone contains and how it is accepted. No calendar dates: progress is measured by completed work packages (decision in the management brief).

| Milestone | Name | Status | Required packages |
|---|---|---|---|
| M0 | Management baseline | COMPLETE (checkpoint 0001) | WP-000 |
| M1 | Minimum viable prototype | CANDIDATE (checkpoint 0044): all packages complete, automated evidence for every criterion; manual checklist pending (user) | All packages tagged M1 (WP-001-007, 009, 011-019, 021-025, 028-029, 032-036, 038-043, 102) |
| M2 | Vertical slice | **REACHED** (signed off by the user at checkpoint 0088, D-103). Was CANDIDATE (checkpoint 0075; visual polish WP-130-135 complete at 0081, D-091): all feature packages complete, automated evidence for every criterion; the user's 15-minute PC check (D-096, `M2_PC_CHECK.md`) and sign-off pending | M1 + packages tagged M2 |
| M3 | Alpha | NOT STARTED | M2 + packages tagged M3 |
| M4 | Beta | NOT STARTED | M3 + packages tagged M4 |
| M5 | Release candidate | NOT STARTED | M4 + packages tagged M5 |
| M6 | Full release | NOT STARTED | M5 + packages tagged M6 |

The milestone tag of every package is in the [register](WORK_PACKAGE_REGISTER.md). A milestone may only be declared reached by a work package whose job is sign-off (for M1: WP-043), with evidence in DEVELOPMENT_LOG.md. The user may waive individual criteria; waivers are recorded in PROJECT_DECISIONS.md.

---

## M0 – Management baseline
- **Features:** documentation system, roadmap, protocol, checkpoint tool, audit.
- **Exit:** checkpoint 0001 exists and verifies. **Reached 2026-12-05.**

## M1 – Minimum viable prototype

**Features:**
- the EFT identity and entry flow, the Taipei region scene, and free-roam debug mode
- a first-person player with arms and aim down sights (COGITO-based)
- interaction with the EFT player
- items with weight, equipment and quick slots; inventory UI; loot tables and containers
- improvised melee (bat, cleaver, scooter lock, pipe) and ranged weapons (nail gun, slingshot) plus a rare police pistol, with one damage pipeline; noise events
- infected with perception, state machine, attacks and population control
- hunger/thirst, injuries and medical items
- the Taipei region in its outbreak state, and Xinyi South on the Taipei 101 map (street, parking, safehouse start point, a FamiWay convenience store from the modular store kit, apartment, commercial building) with encounters
- the mission framework and the "Supply Run" mission
- full save/load
- death and respawn

**Dependencies:** CC0 assets (D-010) must be imported early (WP-004); the user may need to upload packs if downloads are blocked.

**Acceptance criteria (design brief section 18)** – each needs automated evidence and, where marked (M), a manual check by a person:
1. The player moves naturally through the environment (automated movement tests + (M) feel check).
2. The camera behaves correctly (no clipping test + (M)).
3. Buildings have accessible interiors (navigation tests).
4. Doors and containers can be interacted with.
5. Loot can be collected and stored (including safehouse storage).
6. Items can be equipped and consumed.
7. The infected detect, pursue and attack the player.
8. Combat works reliably.
9. The player can complete a mission.
10. The player can return to the safehouse.
11. Progress can be saved and loaded (cross-process test).
12. The game runs without major errors (full QA suite; no SCRIPT ERROR in a 20-minute soak run).

**Testing requirements:**
- full QA suite
- `test_eft_mvp_playthrough.gd`
- `test_eft_free_roam.gd` (free roam has no enemies or survival pressure)
- a performance capture in the district (draw calls, primitives, frame time; on real hardware if available)
- the manual checklist from WP-043

**Exit criteria:** WP-043 complete; milestone report in DEVELOPMENT_LOG.md; checkpoint labelled "M1".

**State (checkpoint 0044):** candidate. Milestone report in DEVELOPMENT_LOG.md ("M1 milestone report"). Waiting for the manual checklist (`documentation/progress/M1_MANUAL_CHECKLIST.md`); WP-043 is TESTED until then.

## M2 – Vertical slice

**Features:**
- M1, plus:
  - survival doors
  - combat feedback
  - infected variants and group alerting
  - fatigue and infection
  - district atmosphere
  - safehouse rest and crafting
  - four serum powers (Beehive Blast, Divine Slipper, Tapioca Vortex, Uncle Rage) on a serum meter with cooldowns (D-083 replaced the first plan of one power, Neural Shock, with serum/infection coupling)
  - expanded improvised arsenal and throwables (WP-110/111)
  - a 7GO downtown store; store power and appliances; kiosk services (WP-114, 115, 116)
- Taipei 101 as an outbreak location with infected, power/access gameplay, loot and missions, and streaming without hitches
- the first survivor NPC and the dialogue system
- one drivable car

**Acceptance:**
- A 45-60 minute session covering the district and Taipei 101 is completable.
- Quality is close to the intended final experience for that slice (lighting, audio placeholders replaced where possible).
- Performance is within budget.

**Testing:** a playthrough test for the slice; performance captures for the district and Taipei 101; a manual play-test report from the user.

**Exit:** user sign-off on the slice.

## M3 – Alpha

**Features:**
- every core system in place:
  - survivors and factions (core)
  - vehicles (car + fuel/damage)
  - region architecture, travel and map
  - weather and world events
  - narrative bible approved; notes/radio; Act 1
  - convenience-store parcels, outposts, ATM/points and survivor clerks (WP-117-120)
- Taipei region complete
- New Taipei region
- performance tooling

**Acceptance:**
- Acts 1-2 playable across two regions.
- Saves survive region travel.
- No blocker bugs open.

**Testing:** automated route tests per region; save compatibility across checkpoints; performance budgets measured.

**Exit:** feature-complete for core systems; content for two regions.

## M4 – Beta

**Features:**
- M3, plus:
  - Keelung region (harbour, port factions, final missions; D-104 replaced Taichung, Hualien and Kaohsiung)
  - escape routes and endings
  - skills and customisation
- content complete

**Acceptance:**
- Every ending is reachable.
- Every region has been played through.
- Known issues are triaged.

**Testing:** full-game playthroughs (automated and manual); save migration tests.

**Exit:** content complete; only polish and fixes remain.

## M5 – Release candidate

**Features:** M4, plus the audio and visual passes, music and radio, the optimisation pass, the full test plan, and accessibility, settings and controller support.

**Acceptance:**
- Performance budgets are met on the target hardware.
- No known crash or blocker.
- The accessibility checklist is met.

**Exit:** an RC build passes the regression suite.

## M6 – Full release

**Features:** export builds, licensing and credits compliance, the launch checklist.

**Acceptance:**
- Builds run on clean machines.
- Every third-party asset licence is recorded.
- The user signs off.
