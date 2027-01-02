# Dependency map

Generated from the work package register at checkpoint 0002; keep it in sync when dependencies change (the register is authoritative).

## MVP critical path (longest dependency chain to WP-043)

WP-000 -> WP-001 -> WP-011 -> WP-012 -> WP-013 -> WP-014 -> WP-015 -> WP-033 -> WP-034 -> WP-035 -> WP-036 -> WP-040 -> WP-043

Every package on this chain delays the MVP if it slips. The asset chain WP-004 (CC0 assets; downloads may need the user to upload files) -> WP-006 -> WP-021 is the earliest schedule risk.

## Dependency graph (Mermaid)

Renders on GitHub and in most Markdown viewers. MVP (M1) packages only; later packages are listed below as text.

```mermaid
graph LR
  WP000[WP-000] --> WP001[WP-001]
  WP001[WP-001] --> WP002[WP-002]
  WP001[WP-001] --> WP003[WP-003]
  WP000[WP-000] --> WP004[WP-004]
  WP001[WP-001] --> WP005[WP-005]
  WP004[WP-004] --> WP006[WP-006]
  WP005[WP-005] --> WP007[WP-007]
  WP002[WP-002] --> WP007[WP-007]
  WP004[WP-004] --> WP007[WP-007]
  WP005[WP-005] --> WP009[WP-009]
  WP001[WP-001] --> WP011[WP-011]
  WP011[WP-011] --> WP012[WP-012]
  WP005[WP-005] --> WP012[WP-012]
  WP012[WP-012] --> WP013[WP-013]
  WP013[WP-013] --> WP014[WP-014]
  WP011[WP-011] --> WP015[WP-015]
  WP014[WP-014] --> WP015[WP-015]
  WP001[WP-001] --> WP016[WP-016]
  WP001[WP-001] --> WP017[WP-017]
  WP013[WP-013] --> WP018[WP-018]
  WP016[WP-016] --> WP018[WP-018]
  WP007[WP-007] --> WP018[WP-018]
  WP018[WP-018] --> WP019[WP-019]
  WP017[WP-017] --> WP019[WP-019]
  WP016[WP-016] --> WP021[WP-021]
  WP006[WP-006] --> WP021[WP-021]
  WP021[WP-021] --> WP022[WP-022]
  WP017[WP-017] --> WP022[WP-022]
  WP022[WP-022] --> WP023[WP-023]
  WP023[WP-023] --> WP024[WP-024]
  WP023[WP-023] --> WP025[WP-025]
  WP104[WP-104] --> WP025[WP-025]
  WP011[WP-011] --> WP028[WP-028]
  WP005[WP-005] --> WP028[WP-028]
  WP104[WP-104] --> WP028[WP-028]
  WP016[WP-016] --> WP029[WP-029]
  WP028[WP-028] --> WP029[WP-029]
  WP104[WP-104] --> WP029[WP-029]
  WP005[WP-005] --> WP032[WP-032]
  WP047[WP-047] --> WP032[WP-032]
  WP032[WP-032] --> WP033[WP-033]
  WP015[WP-015] --> WP033[WP-033]
  WP113[WP-113] --> WP033[WP-033]
  WP033[WP-033] --> WP034[WP-034]
  WP034[WP-034] --> WP035[WP-035]
  WP015[WP-015] --> WP035[WP-035]
  WP025[WP-025] --> WP036[WP-036]
  WP035[WP-035] --> WP036[WP-036]
  WP011[WP-011] --> WP038[WP-038]
  WP038[WP-038] --> WP039[WP-039]
  WP039[WP-039] --> WP040[WP-040]
  WP036[WP-036] --> WP040[WP-040]
  WP015[WP-015] --> WP041[WP-041]
  WP029[WP-029] --> WP041[WP-041]
  WP025[WP-025] --> WP041[WP-041]
  WP038[WP-038] --> WP041[WP-041]
  WP041[WP-041] --> WP042[WP-042]
  WP035[WP-035] --> WP042[WP-042]
  WP040[WP-040] --> WP043[WP-043]
  WP042[WP-042] --> WP043[WP-043]
  WP006[WP-006] --> WP043[WP-043]
  WP009[WP-009] --> WP043[WP-043]
  WP019[WP-019] --> WP043[WP-043]
  WP024[WP-024] --> WP043[WP-043]
  WP028[WP-028] --> WP043[WP-043]
  WP047[WP-047] --> WP043[WP-043]
  WP104[WP-104] --> WP043[WP-043]
  WP113[WP-113] --> WP043[WP-043]
  WP001[WP-001] --> WP047[WP-047]
  WP000[WP-000] --> WP102[WP-102]
  WP000[WP-000] --> WP103[WP-103]
  WP001[WP-001] --> WP104[WP-104]
  WP103[WP-103] --> WP112[WP-112]
  WP001[WP-001] --> WP113[WP-113]
```

## Full dependency list

| Work package | Depends on | Required by |
|---|---|---|
| WP-000 Project audit and AI development management system | - | WP-001, WP-004, WP-069, WP-102, WP-103, WP-176 |
| WP-001 Project identity and game entry scaffold | WP-000 | WP-002, WP-003, WP-005, WP-011, WP-016, WP-017, WP-047, WP-104, WP-113 |
| WP-002 Input map for first-person survival action | WP-001 | WP-007, WP-098, WP-121 |
| WP-003 Developer tools: debug overlay and dev commands | WP-001 | WP-095, WP-233 |
| WP-004 CC0 asset sourcing and swappable asset catalog | WP-000 | WP-006, WP-007, WP-100, WP-153, WP-179, WP-202 |
| WP-005 First-person player scene and movement feel | WP-001 | WP-007, WP-008, WP-009, WP-012, WP-028, WP-032, WP-057 |
| WP-006 Humanoid NPC visual and animation (infected and survivors) | WP-004 | WP-021, WP-043, WP-091, WP-144 |
| WP-007 First-person weapon handling: arms, aim down sights and sway | WP-005, WP-002, WP-004 | WP-018, WP-105, WP-145 |
| WP-008 Vault and climb low obstacles | WP-005 | - |
| WP-009 First-person interaction with the EFT player | WP-005 | WP-010, WP-043 |
| WP-010 Survival doors: locked, barricaded and breakable | WP-009, WP-017 | WP-126 |
| WP-011 Item definition schema and item database | WP-001 | WP-012, WP-015, WP-028, WP-038, WP-045, WP-058 |
| WP-012 Inventory capacity, weight and encumbrance | WP-011, WP-005 | WP-013, WP-030 |
| WP-013 Equipment and quick-use slots | WP-012 | WP-014, WP-018, WP-091 |
| WP-014 Inventory and container UI | WP-013 | WP-015, WP-045, WP-056, WP-164, WP-180 |
| WP-015 Loot tables and lootable containers | WP-011, WP-014 | WP-033, WP-035, WP-041, WP-050, WP-068 |
| WP-016 Damage model and damageable component | WP-001 | WP-018, WP-021, WP-029, WP-052, WP-105, WP-144 |
| WP-017 Noise event system | WP-001 | WP-010, WP-019, WP-022, WP-111, WP-115 |
| WP-018 Weapon framework on COGITO wieldables and improvised melee | WP-013, WP-016, WP-007 | WP-019, WP-030, WP-090, WP-111, WP-160 |
| WP-019 Improvised ranged weapons and rare firearms | WP-018, WP-017 | WP-020, WP-043, WP-110, WP-122, WP-123, WP-160 |
| WP-020 Combat feedback and hit reactions | WP-019, WP-021 | WP-126, WP-187 |
| WP-021 Infected base character | WP-016, WP-006 | WP-020, WP-022, WP-189 |
| WP-022 Infected perception: sight and hearing | WP-021, WP-017 | WP-023, WP-144, WP-155 |
| WP-023 Infected behaviour state machine | WP-022 | WP-024, WP-025, WP-027, WP-052 |
| WP-024 Infected melee attacks on the player | WP-023 | WP-026, WP-031, WP-043, WP-061 |
| WP-025 Infected population and spawn manager | WP-023, WP-104 | WP-036, WP-041, WP-048, WP-068, WP-155 |
| WP-026 Infected variants: runner, brute, crawler | WP-024 | WP-126 |
| WP-027 Group alerting and horde behaviour | WP-023 | WP-126 |
| WP-028 Hunger and thirst | WP-011, WP-005, WP-104 | WP-029, WP-043, WP-115 |
| WP-029 Injuries, bleeding and medical items | WP-016, WP-028, WP-104 | WP-031, WP-041, WP-090 |
| WP-030 Stamina and fatigue integration | WP-012, WP-018 | WP-044, WP-126 |
| WP-031 Infection exposure and treatment | WP-024, WP-029, WP-104 | WP-105, WP-126 |
| WP-032 Xinyi South district layout and blockout | WP-005, WP-047 | WP-033, WP-037, WP-159 |
| WP-033 Modular convenience-store kit and the FamiWay Xinyi South store | WP-032, WP-015, WP-113 | WP-034, WP-114, WP-115, WP-117, WP-137 |
| WP-034 Apartment and small commercial building interiors | WP-033 | WP-035, WP-136 |
| WP-035 Starting safehouse in Xinyi South | WP-034, WP-015 | WP-036, WP-042, WP-044, WP-136 |
| WP-036 Encounter and loot placement in the district | WP-025, WP-035 | WP-040 |
| WP-037 District atmosphere and dressing | WP-032 | WP-126 |
| WP-038 Mission framework | WP-011 | WP-039, WP-041, WP-049, WP-053, WP-067, WP-070, WP-088, WP-116, WP-162 |
| WP-039 Objective types and mission HUD | WP-038 | WP-040, WP-050 |
| WP-040 First mission: Supply Run | WP-039, WP-036 | WP-043, WP-071 |
| WP-041 Save and load for game systems | WP-015, WP-029, WP-025, WP-038 | WP-042, WP-044, WP-059, WP-062, WP-065, WP-160 |
| WP-042 Death, respawn and game-over flow | WP-041, WP-035 | WP-043 |
| WP-043 MVP playthrough, bug-fix and performance pass; milestone sign-off | WP-040, WP-042, WP-006, WP-009, WP-019, WP-024, WP-028, WP-047, WP-104, WP-113 | WP-165, WP-170, WP-185 |
| WP-044 Safehouse rest and sleep time skip | WP-035, WP-030, WP-041 | WP-054, WP-118, WP-126 |
| WP-045 Crafting system and workbench | WP-011, WP-014 | WP-046, WP-090, WP-126 |
| WP-046 Safehouse upgrades | WP-045 | - |
| WP-047 Outbreak state for Xinyi and Taipei 101 | WP-001 | WP-032, WP-043, WP-048, WP-049, WP-051 |
| WP-048 Infected on Taipei 101 office and sky floors | WP-025, WP-047, WP-051 | WP-125, WP-158 |
| WP-049 Taipei 101 power and access gameplay | WP-047, WP-038 | WP-050, WP-138 |
| WP-050 Taipei 101 loot and missions | WP-049, WP-015, WP-039 | WP-126, WP-138 |
| WP-051 Taipei 101 streaming performance | WP-047 | WP-048, WP-138 |
| WP-052 Survivor NPC base | WP-023, WP-016 | WP-054, WP-120 |
| WP-053 Dialogue system | WP-038 | WP-054, WP-055, WP-071, WP-126, WP-142 |
| WP-054 Survivor recruitment and safehouse roles | WP-052, WP-053, WP-044 | WP-078 |
| WP-055 Factions and reputation | WP-053 | WP-056, WP-081, WP-089, WP-157 |
| WP-056 Trading | WP-055, WP-014 | WP-119, WP-120 |
| WP-057 Drivable car | WP-005 | WP-058, WP-059, WP-060, WP-061, WP-063, WP-126 |
| WP-058 Vehicle fuel, damage and repair | WP-057, WP-011 | - |
| WP-059 Vehicle storage and persistence | WP-057, WP-041 | - |
| WP-060 Scooter and motorcycle | WP-057 | - |
| WP-061 Vehicle and infected interaction | WP-057, WP-024 | - |
| WP-062 Region architecture and region manager | WP-041 | WP-063, WP-064, WP-065, WP-066, WP-067, WP-068, WP-072, WP-073, WP-074, WP-075, WP-077, WP-080, WP-088, WP-092, WP-093, WP-156 |
| WP-063 Travel between regions | WP-062, WP-057 | WP-077, WP-079, WP-080, WP-118 |
| WP-064 World map UI | WP-062 | - |
| WP-065 Cross-region persistence | WP-062, WP-041 | - |
| WP-066 Weather system | WP-062 | - |
| WP-067 World events | WP-062, WP-038 | - |
| WP-068 Regional threat levels | WP-062, WP-025, WP-015 | - |
| WP-069 Narrative bible and story outline | WP-000 | WP-071, WP-109, WP-142, WP-143, WP-187 |
| WP-070 Notes, radio and phone discovery system | WP-038 | WP-094 |
| WP-071 Act 1 story missions | WP-069, WP-040, WP-053, WP-143 | WP-076, WP-211 |
| WP-072 MRT station and underground passages | WP-062 | WP-076 |
| WP-073 Night market | WP-062 | WP-076 |
| WP-074 Hospital | WP-062 | WP-076 |
| WP-075 Residential district | WP-062 | WP-076 |
| WP-076 Taipei region missions and completion | WP-071, WP-072, WP-073, WP-074, WP-075 | - |
| WP-077 New Taipei: blockout and points of interest | WP-062, WP-063 | WP-078 |
| WP-078 New Taipei: survivor community | WP-077, WP-054 | WP-079 |
| WP-079 New Taipei: missions | WP-078, WP-063 | - |
| WP-080 Keelung: harbour, port and hillside town | WP-062, WP-063 | WP-081, WP-156 |
| WP-081 Keelung: factions at the port | WP-080, WP-055 | WP-082 |
| WP-082 Keelung: final missions | WP-081, WP-088 | - |
| WP-083 Hualien: terrain, mountain roads and tunnels | - | - |
| WP-084 Hualien: villages and wilderness survival | - | - |
| WP-085 Hualien: missions | - | - |
| WP-086 Kaohsiung: harbour and industrial region | - | - |
| WP-087 Kaohsiung: final missions | - | - |
| WP-088 Escape route system | WP-038, WP-062 | WP-082, WP-089 |
| WP-089 Endings and epilogues | WP-088, WP-055 | WP-097, WP-162, WP-177, WP-209 |
| WP-090 Skills and character progression | WP-018, WP-029, WP-045 | - |
| WP-091 Character appearance and clothing customisation | WP-006, WP-013 | WP-145, WP-153 |
| WP-092 Audio pass | WP-062 | WP-172, WP-188 |
| WP-093 Visual pass | WP-062 | WP-167 |
| WP-094 Music and radio content | WP-070, WP-142 | WP-211 |
| WP-095 Profiling tools and performance budgets | WP-003 | WP-096, WP-161, WP-190 |
| WP-096 Optimisation pass | WP-095 | WP-099 |
| WP-097 Full-game test plan and automated playthroughs | WP-089 | WP-101, WP-159 |
| WP-098 Accessibility, settings and controller support | WP-002, WP-121 | WP-150, WP-173 |
| WP-099 Export pipelines and platform builds | WP-096 | WP-101, WP-146, WP-148, WP-151, WP-175 |
| WP-100 Licensing and credits compliance | WP-004 | WP-101 |
| WP-101 Release candidate and launch checklist | WP-097, WP-099, WP-100, WP-146, WP-151, WP-161, WP-163, WP-165, WP-166 | - |
| WP-102 Stabilise intermittent tests (test_interaction, test_ai) | WP-000 | WP-178, WP-182 |
| WP-103 Plan revision 1: first person, free roam, CC0 assets, improvised weapons, serum powers, Xinyi South start | WP-000 | WP-112, WP-183 |
| WP-104 Game modes and free-roam debug mode | WP-001 | WP-025, WP-028, WP-029, WP-031, WP-043 |
| WP-105 Serum powers framework (BioShock-style, one power equipped) | WP-007, WP-016, WP-031 | WP-106, WP-107, WP-127, WP-128 |
| WP-106 Power: Beehive Blast (蜂炮) | WP-105 | WP-108, WP-126, WP-218 |
| WP-107 Power: Divine Slipper (阿公的拖鞋) | WP-105 | WP-108, WP-126, WP-218 |
| WP-108 Additional powers | WP-106, WP-107 | WP-109 |
| WP-109 Power upgrades and lab formulas | WP-108, WP-069 | - |
| WP-110 Expanded improvised melee | WP-019 | - |
| WP-111 Throwables and distractions | WP-017, WP-018 | WP-122, WP-126, WP-180 |
| WP-112 Plan revision 2: convenience stores (7GO and FamiWay) | WP-103 | - |
| WP-113 Store brand kit: 7GO and FamiWay identity as data | WP-001 | WP-033, WP-043 |
| WP-114 7GO downtown store on Xinyi Rd | WP-033 | WP-124, WP-137, WP-158 |
| WP-115 Store power and appliances | WP-033, WP-017, WP-028 | WP-116, WP-118 |
| WP-116 Store kiosk services | WP-115, WP-038 | WP-119, WP-126, WP-187 |
| WP-117 Parcels and the parcel network | WP-033, WP-118 | - |
| WP-118 Store outposts | WP-115, WP-044, WP-063 | WP-117, WP-120 |
| WP-119 ATM, cash, loyalty points and collectibles | WP-116, WP-056 | - |
| WP-120 Survivor clerks: store traders | WP-052, WP-056, WP-118 | - |
| WP-121 Input rebinding screen and control options | WP-002 | WP-098, WP-157, WP-173 |
| WP-122 Improvised ranged weapons | WP-019, WP-111 | - |
| WP-123 Rare firearms | WP-019 | - |
| WP-124 Store variants: night market, suburban, harbour | WP-114 | WP-152 |
| WP-125 Infected in the Taipei 101 mall and parking | WP-048 | WP-141 |
| WP-126 M2 vertical-slice playthrough and sign-off | WP-010, WP-020, WP-026, WP-027, WP-030, WP-031, WP-037, WP-044, WP-045, WP-050, WP-057, WP-106, WP-107, WP-127, WP-128, WP-111, WP-116, WP-053 | WP-130 |
| WP-127 Power: Tapioca Vortex (珍珠黑洞) | WP-105 | WP-126, WP-218 |
| WP-128 Power: Uncle Rage (阿伯發飆) | WP-105 | WP-126, WP-218 |
| WP-130 Visual polish: time of day and lighting | WP-126 | WP-131, WP-132, WP-133, WP-135 |
| WP-131 Visual polish: wet streets and rain | WP-130 | WP-139 |
| WP-132 Visual polish: Taiwanese materials | WP-130 | - |
| WP-133 Visual polish: Taiwanese street-detail kit | WP-130 | WP-134 |
| WP-134 Visual polish: 'just happened' dressing | WP-133 | - |
| WP-135 Visual polish: hero models | WP-130 | - |
| WP-136 Interior layout fixes: furniture clear of doors and walls | WP-035, WP-034 | - |
| WP-137 Store interiors: room to move | WP-033, WP-114 | - |
| WP-138 Taipei 101: only the story storeys | WP-049, WP-050, WP-051 | WP-139, WP-141, WP-157 |
| WP-139 Smoothness: shader warm-up, rain under roofs, overlays apart | WP-131, WP-138 | WP-140 |
| WP-140 Graphics audit: flicker, mipmaps, pop-in | WP-139 | - |
| WP-141 Taipei 101 stutter: baked navmeshes, no edge connections | WP-138, WP-125 | - |
| WP-142 Voice script and placeholder voices | WP-053, WP-069 | WP-094, WP-143, WP-171, WP-188 |
| WP-143 All voice lines: the script v1 and placeholder voices | WP-142, WP-069 | WP-071 |
| WP-144 Human enemies: Penglai Security | WP-022, WP-016, WP-006 | - |
| WP-145 The first-person arms model | WP-007, WP-091 | WP-147, WP-218 |
| WP-146 The macOS build | WP-099 | WP-101, WP-148, WP-151, WP-161, WP-165, WP-185 |
| WP-147 Hand poses for each weapon | WP-145 | - |
| WP-148 The game's icon and boot splash | WP-099, WP-146 | WP-149, WP-151 |
| WP-149 The main menu's backdrop | WP-148 | WP-150 |
| WP-150 Reduced motion | WP-098, WP-149 | - |
| WP-151 Restore the build tooling | WP-099, WP-146, WP-148 | WP-101 |
| WP-152 Store variants: station store, highway service area | WP-124 | - |
| WP-153 Clothing on the third-person body | WP-091, WP-004 | WP-167 |
| WP-154 Records cleanup: the phase table and stale known issues | - | - |
| WP-155 Avoidance round a stopped agent (KI-022) | WP-022, WP-025 | - |
| WP-156 Arrivals clear of geometry; Keelung's off the median (KI-046) | WP-062, WP-080 | - |
| WP-157 Small fixes: door keys, Taipei 101's lights, the marker and journal on a gamepad (KI-024, 025, 036, 037) | WP-121, WP-138, WP-055 | - |
| WP-158 Reachability: Taipei 101's office floors and the Xinyi South containers (KI-038, KI-040) | WP-048, WP-114 | - |
| WP-159 Taipei's street routes (KI-045) and the play area opening after Act 1 (KI-051) | WP-097, WP-032 | WP-181 |
| WP-160 Per-item weapons: each weapon wears and holds rounds on its own (KI-034) | WP-018, WP-019, WP-041 | WP-163 |
| WP-161 Frame-time display in release builds, and five capture spots | WP-095, WP-146 | WP-101, WP-169, WP-174, WP-190, WP-239 |
| WP-162 Play log: time per act, deaths, quit points and routes | WP-038, WP-089 | WP-166 |
| WP-163 Audit run-time state shared between copies (after KI-034) | WP-160 | WP-101 |
| WP-164 Containers created at run time and the inventory HUD (KI-029) | WP-014 | - |
| WP-165 Fix round from the owner's first playthrough | WP-043, WP-146 | WP-101, WP-166 |
| WP-166 Tuning pass from the play log and notes: balance, the opening, the infected | WP-162, WP-165 | WP-101 |
| WP-167 Style sheet: one grim, stylised look from open assets and code (Gate B) | WP-093, WP-153, WP-179 | WP-169, WP-186, WP-201, WP-204 |
| WP-168 Characters to the approved look: open-licence models where better, else reworked in code (KI-032) | WP-179 | WP-220 |
| WP-169 Outbreak dressing along the main routes of every region | WP-167, WP-161 | WP-181, WP-189, WP-191 |
| WP-170 Points of interest along long roads | WP-043 | - |
| WP-171 Voice direction pass for the four leads | WP-142 | - |
| WP-172 Weightier sounds: open-licence packs first, richer synthesis for the rest | WP-092, WP-179 | WP-217 |
| WP-173 Accessibility: a sprint toggle, and the GUI scale on every game screen | WP-121, WP-098 | WP-186 |
| WP-174 Infected physics cost (KI-035) | WP-161 | - |
| WP-175 Engine errors in exported builds (KI-048) | WP-099 | - |
| WP-176 An independent check in the session protocol | WP-000 | WP-182 |
| WP-177 End card: the routes not taken | WP-089 | - |
| WP-178 Engine error noise in headless runs (KI-041) | WP-102 | WP-184 |
| WP-179 Open-licence asset intake: download, licence check, import | WP-004 | WP-167, WP-168, WP-172, WP-200, WP-201, WP-203, WP-204, WP-205, WP-206, WP-208 |
| WP-180 Save-path guard: saves keep their items when item files move (KI-011) | WP-014, WP-111 | - |
| WP-181 Outbreak dressing along Taipei's routes beyond 450 m (WP-169 stage 1b) | WP-169, WP-159 | - |
| WP-182 Look sweep: a contact sheet of fixed views in every full QA | WP-102, WP-176 | WP-189, WP-191, WP-193 |
| WP-183 Lighter evidence: JPEG images, at most 1 MB a checkpoint | WP-103 | - |
| WP-184 Fewer headless null-mesh errors: tests free their off-tree builds cleanly (KI-041 rest) | WP-178 | - |
| WP-185 Real-GPU screenshots of the dusk interiors (the FamiWay, the arcade) | WP-043, WP-146 | - |
| WP-186 A larger-text inventory and journal at large GUI scales | WP-173, WP-167 | - |
| WP-187 Polish 1: first-hour fixes (kiosk news, hit sounds, wording, clean exit) | WP-116, WP-020, WP-069 | WP-192 |
| WP-188 Polish 2: sound mix (loudness targets and a guard) | WP-092, WP-142 | WP-192 |
| WP-189 Polish 3: motion and streets (foot sliding, cars left in a hurry, trees that stay put) | WP-021, WP-169, WP-182 | WP-192 |
| WP-190 Polish 4: smoothness (hitches, pop-in, snags) | WP-095, WP-161 | WP-192 |
| WP-191 Polish 5: painted skylines where roads end | WP-169, WP-182 | WP-192, WP-219 |
| WP-192 The deep bug hunt: below what the suite checks | WP-187, WP-188, WP-189, WP-190, WP-191 | WP-193 |
| WP-193 The visual audit: graphics faults found by tools and review, not by chance | WP-182, WP-192 | WP-194, WP-198, WP-219, WP-221 |
| WP-194 The coverage map: what a player can meet, and which checks cover it | WP-193 | WP-195, WP-196, WP-197, WP-198 |
| WP-195 The interaction sweep: every interactable and every screen used once, its result checked | WP-194 | WP-197, WP-199, WP-207 |
| WP-196 The movement sweep: doors, stairs, gaps, jumps, the camera, the infected and the roads | WP-194 | WP-199 |
| WP-197 The mission bots: every mission played from start to end, saved and reloaded at each step | WP-194, WP-195 | WP-199 |
| WP-198 The dense visual sweep: every interior and mission location, compared with the last run | WP-194, WP-193 | WP-199 |
| WP-199 Findings into tests, and the check schedule | WP-195, WP-196, WP-197, WP-198 | - |
| WP-200 Real models for the firearms, tools and items; inventory icons rendered from them (KI-070) | WP-179 | WP-203 |
| WP-201 Building faces, beach, ground and grime from the open materials (KI-068) | WP-167, WP-179 | - |
| WP-202 Wheeled cars instead of the box cars (KI-070) | WP-004 | WP-205, WP-208 |
| WP-203 Two-handed holds and attack poses (KI-072) | WP-179, WP-200 | WP-220 |
| WP-204 Rooms that look lived in: real furniture and props where boxes stand (the street layer went with WP-208) | WP-167, WP-179 | - |
| WP-205 Buses, boats, ships and Amy's plane as real models | WP-179, WP-202 | - |
| WP-206 Effects and dread: muzzle flash, smoke, blood, splatter decals, hurt overlay, night music | WP-179 | - |
| WP-207 Menus and settings that do what they say: options, Continue, starting over, safe saving | WP-195 | - |
| WP-208 Real Taiwanese streets: every region rebuilt from the owner's photographs | WP-179, WP-202 | WP-219, WP-221 |
| WP-209 Story review: every mission scored, and the new storyline for the owner to adjust | WP-089 | WP-210, WP-212, WP-213, WP-214, WP-215 |
| WP-210 Story sample: Captain Chen and the Golden Harvest, before and after | WP-209 | WP-212, WP-213 |
| WP-211 Every recorded line is heard: remarks, calls, companions, and Songshan with voices | WP-071, WP-094 | - |
| WP-212 Acts 3 and 4 and the endings: people, turns and payoffs instead of errands | WP-209, WP-210 | - |
| WP-213 Acts 1 and 2: polish what works, deepen what is thin | WP-209, WP-210 | WP-216 |
| WP-214 People who act while they talk, talk to each other, and remember | WP-209 | WP-220 |
| WP-215 Side stories: eight to ten small, very Taiwanese ones | WP-209 | - |
| WP-216 Small local things, six easy quests and five Easter eggs | WP-213 | - |
| WP-217 The Taiwan sounds in their places | WP-172 | - |
| WP-218 The four signature powers, rebuilt: hands, models, effects, sounds | WP-106, WP-107, WP-127, WP-128, WP-145 | WP-220, WP-223 |
| WP-219 Small faults: mist indoors, mirrors, the world's edges, trees, misplaced things | WP-191, WP-208, WP-193 | WP-221 |
| WP-220 People rebuilt from real bodies, and hands that hold | WP-168, WP-203, WP-214, WP-218 | WP-222 |
| WP-221 The bare places: quays, halls, back lanes, shops from outside | WP-193, WP-208, WP-219 | - |
| WP-222 Heads that bear a close look: scanned shapes, grown hair, painted skin, cloth that falls | WP-220 | WP-223, WP-224 |
| WP-223 The powers looked at as closely as the people: smoke with a shape, air that bends, light under the skin | WP-218, WP-222 | WP-224 |
| WP-224 The sweep of checkpoint 0263 and the faults it found | WP-222, WP-223 | WP-225, WP-226, WP-227, WP-228, WP-229, WP-230, WP-231, WP-232 |
| WP-225 Trees, hedges, pot plants, vines and hillsides with real leaves | WP-224 | - |
| WP-226 Every trade its own shelves | WP-224 | - |
| WP-227 What things are made of, and round things round | WP-224 | - |
| WP-228 Cars one sees into, with straight seams, and real box bodies | WP-224 | - |
| WP-229 Rooms, plazas and quays with something in them; roads with worn paint | WP-224 | - |
| WP-230 The interface as a lit exit sign | WP-224 | - |
| WP-231 How things move | WP-224 | WP-234, WP-235, WP-236, WP-237 |
| WP-232 Taipei 101's upper floors, and the city as its top sees it | WP-224 | - |
| WP-233 The test menu | WP-003 | - |
| WP-234 Lips that move with the words | WP-231 | - |
| WP-235 Cloth and hair that swing | WP-231 | WP-237 |
| WP-236 Out of reach mid-sweep, and ledges too low to stand on (KI-074, KI-075) | WP-231 | - |
| WP-237 Small leftovers of 0266: falls among scooters, the null meshes (KI-099) | WP-231, WP-235 | WP-238 |
| WP-238 Everything that can be put right without the owner's playthrough | WP-237 | WP-239, WP-240 |
| WP-239 Speed on a real Mac: measured, four graphics levels; real fire; rain near the eye | WP-238, WP-161 | WP-240 |
| WP-240 Everything that moves filmed, halts while playing, every menu at the owner's screen size | WP-238, WP-239 | WP-241 |
| WP-241 A long session, and saving at awkward moments | WP-240 | WP-242 |
| WP-242 Mishaps: what goes wrong for a player, not for a tester | WP-241 | WP-243 |
| WP-243 Measuring honestly: the game's own clock | WP-242 | WP-244, WP-261, WP-262 |
| WP-244 Fighting hand to hand feels right | WP-243 | WP-245 |
| WP-245 A shove, and bare hands | WP-244 | WP-246 |
| WP-246 A torch | WP-245 | WP-247 |
| WP-247 The first ten minutes | WP-246 | WP-248 |
| WP-248 A clear view | WP-247 | WP-249 |
| WP-249 Sound that does not hurt | WP-248 | WP-250 |
| WP-250 Danger with a rhythm | WP-249 | WP-251 |
| WP-251 Things worth searching for | WP-250 | WP-252 |
| WP-252 A second look round | WP-251 | WP-253 |
| WP-253 Something to walk to | WP-252 | WP-254 |
| WP-254 Settings | WP-253 | WP-255 |
| WP-255 The full test before the first playthrough | WP-254 | - |
| WP-256 The cure, the 340 and the ten-day rule: lines put right | D-330 | WP-264, WP-265, WP-276, WP-278 |
| WP-257 Act 1: one trip to the shops instead of three | D-330 | WP-262, WP-278 |
| WP-258 The last shift: work to do while they talk | D-330, FIRST_PLAYTHROUGH_PLAN.md package 5 | WP-278 |
| WP-259 Serum that comes back | D-330 | WP-260, WP-263, WP-278 |
| WP-260 The infection can hurt: a dose falls due | WP-259, D-330 | WP-263, WP-267, WP-273, WP-276, WP-278 |
| WP-261 The market and the temple: two fights that are not the same | WP-243, D-330, FIRST_PLAYTHROUGH_PLAN.md packages 2 and 8 | WP-263, WP-272, WP-273, WP-274, WP-276, WP-278, WP-280 |
| WP-262 The Raid with Penglai in it | WP-243, WP-257, D-330 | WP-278 |
| WP-263 Meals worth eating, and a difficulty one can feel | WP-259, WP-260, WP-261, D-330, FIRST_PLAYTHROUGH_PLAN.md package 9 | WP-278 |
| WP-264 Ten days that count | WP-256, D-330 | WP-270, WP-278 |
| WP-265 Why Victor waits | WP-256, D-330 | WP-268, WP-278 |
| WP-266 One place too few, and it costs something | D-330 | WP-267, WP-268, WP-269, WP-270, WP-278 |
| WP-267 The gangway: should Zhen board? | WP-260, WP-266, D-330 | WP-270, WP-278 |
| WP-268 Dr. Lin in the car | WP-265, WP-266, D-330 | WP-270, WP-278 |
| WP-269 Choices that are remembered | WP-266, D-330 | WP-270, WP-278 |
| WP-270 Endings decided by what the player chose | WP-264, WP-266, WP-267, WP-268, WP-269, D-330 | WP-278 |
| WP-271 Act 2: Commander Ko calls on the way home | D-330 | WP-278 |
| WP-272 One truck, and two friends of A-Ming's | WP-261, D-330 | WP-278 |
| WP-273 The boat: one dawn on the beach | WP-260, WP-261, D-330 | WP-278 |
| WP-274 The plane: one night at Songshan | WP-261, D-330 | WP-278 |
| WP-275 The freighter's light and Lulu's papers | D-330 | WP-278 |
| WP-276 Staying for the cure: a night at the lab | WP-256, WP-260, WP-261, D-330 | WP-278 |
| WP-278 The story played through again after the review's fixes | WP-256, WP-257, WP-258, WP-259, WP-260, WP-261, WP-262, WP-263, WP-264, WP-265, WP-266, WP-267, WP-268, WP-269, WP-270, WP-271, WP-272, WP-273, WP-274, WP-275, WP-276, WP-279, WP-280, D-330 | - |
| WP-279 The review's other lines | D-331 | WP-278 |
| WP-280 Other infected beyond Taipei | WP-261, D-331 | WP-278 |

## Parallel work

After WP-001, these chains are independent and can be done in any order (one package per session):
- Player: WP-104 (free roam), WP-005 -> WP-007 -> WP-009; assets WP-004 -> WP-006.
- Items: WP-011 -> WP-012 -> WP-013 -> WP-014 -> WP-015.
- Combat/AI foundations: WP-016, WP-017, then WP-021 -> WP-022 -> WP-023.
- World: WP-047 -> WP-032 -> WP-033 -> WP-034.
- Missions: WP-038 -> WP-039.
