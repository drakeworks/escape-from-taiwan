# Escape from Taiwan – game design document

**Purpose:** the master design reference. Work packages implement what is written here; changes to design go through PROJECT_DECISIONS.md.

**Source:** the user's design brief "Escape from Taiwan – Game Design Document and Development Roadmap" (supplied 2026-12-05), the user's plan changes of 2026-12-05 (first person, free roam, CC0 assets, single player, improvised weapons, serum powers, Taipei 101 start; WP-103) and earlier project work (Taipei 101). Nothing here has been play-tested.

**Labels used in this document**
- **[DIRECTION]** – stated in the user's design brief; treat as the agreed direction.
- **[PROPOSED]** – a suggestion by the development team (AI) to make the direction implementable; needs user confirmation or play-testing before it is treated as final.
- **[OPEN]** – an unresolved decision; listed again in section 19 and in PROJECT_DECISIONS.md.

---

## 1. Concept

**[DIRECTION]** A first-person zombie survival-action game set in a fictionalised Greater Taipei (Taipei, New Taipei and Keelung; D-104) during an outbreak that is overrunning all of Taiwan. The player is an ordinary person caught in the collapse. The ultimate objective is to escape the island. Reaching an airport, harbour or evacuation point is only part of the challenge: the player must gather supplies, secure transport, discover viable routes, cross dangerous districts and decide which survivors to help.

- **Genre:** first-person survival-action horror (changed from third person on 2026-12-05 because the COGITO foundation is built for first person; D-021).
- **Players:** single-player only (D-015).
- **World:** semi-open, separate interconnected regions.
- **Feel:** vulnerable but not powerless; grounded survival with accessible action, plus serum powers (section 7a).

## 2. Story premise

**[DIRECTION]**
- A fictional infectious outbreak spreads across Taiwan. Isolated incidents become overwhelmed hospitals, suspended transport and inconsistent emergency broadcasts. The game stays in Greater Taipei (D-104); the rest of the island is heard about, not visited: radio reports, refugees and rumours of which ports and airfields are still open.
- The player is separated from their plans and must find somewhere safe.
- Information comes gradually through radio broadcasts, abandoned phones, notes, environmental clues and survivors; the game does not explain everything at once.

**Narrative structure [DIRECTION]**

| Act | Title | Content |
|---|---|---|
| 1 | The Collapse | Controls; surviving the first outbreak; a temporary safehouse; scavenging and combat basics; first contact with survivors |
| 2 | The Search for Safety | Exploring the region; transport and better equipment; scale of the outbreak; survivor groups with different aims; evacuation rumours |
| 3 | Across the Basin | Travel between Taipei, New Taipei and Keelung; essential supplies; tougher infected; conflicts between groups; state of the escape facilities (Keelung harbour, the north-coast fishing ports, Songshan airport) |
| 4 | Escape | Choose an escape strategy; preparations; reach the destination; decisions decide the ending |

- **[DIRECTION]** Multiple endings based on decisions, resources, relationships and completed objectives.
- **[DIRECTION]** The outbreak came from a science experiment gone wrong; the serum that gives the player powers comes from the same lab (section 7a).
- **[PROPOSED] Origin lore:**
  - **The company:** *Penglai Biomedical* (invented name; Penglai is a mythical island and an old poetic name for Taiwan), a regenerative-medicine company. Its corporate offices are on a high-zone office floor of Taipei 101; its research lab is in Nangang, Taipei's biotech and software park area.
  - **The infection:** an experimental healing gene therapy, *PB-7*, escapes during a trial. People exposed to it become the infected.
  - **The serum:** the lab's unfinished stabiliser, *PB-7S*. It keeps a partly infected person human, and wakes abilities borrowed from the infected.
  - **The hook:** the player is bitten early in Act 1. A Penglai scientist hiding in the same Xinyi South building injects them with PB-7S. The serum's origin, and the lab sites in Greater Taipei, drive the story.
- **[PROPOSED] The narrative bible** ([NARRATIVE_BIBLE.md](../design/NARRATIVE_BIBLE.md), D-105, awaiting approval) settles the rest:
  - **The player:** Su Zhen-wen ("Zhen"), 26, a night-shift FamiWay clerk.
  - **Companions:** Ah-Hui, Uncle Kao, Maya and Captain Chen.
  - **Allies:** Dr. Lin Yu-ting and DJ Lulu.
  - **The antagonist:** Penglai's CEO, Victor Tsai.
  - **Factions:** the Temple Watch, Penglai Security, the Keelung Port Authority and the Harbour Crew.
  - **Acts:** mapped to Xinyi, Taipei, then New Taipei to Keelung.
  - **The end:** four escape routes plus a stay-for-the-cure choice; endings by route and outcome, with a final choice of who leaves.
  - **One change to the lore above:** Penglai's offices move to 33F, the playable office floor.

## 3. Gameplay pillars [DIRECTION]

1. **Exploration** – detailed environments, interiors, hidden places, environmental storytelling.
2. **Survival** – resources matter; mechanics support play and do not become chores.
3. **Combat** – responsive first-person combat, meaningful weapon choices (mostly improvised – firearms are rare in Taiwan), serum powers, dangerous enemies.
4. **World immersion** – Taiwanese architecture, streets, signage, vehicles, shops and landscapes.
5. **Progression** – better equipment and access to new regions over time.
6. **Meaningful decisions** – missions, survivors and resources influence the journey.
7. **Escape** – every major activity contributes to the final objective.

## 4. Core gameplay loop [DIRECTION]

Prepare at a safehouse → choose destination/mission → equip → travel → explore → scavenge → fight, avoid or distract infected → complete objectives → return → store and upgrade → unlock locations and story.

Risk versus reward is constant: a rich location attracts more infected; a quieter route takes longer but saves ammunition and health.

## 5. Player systems

### 5.1 Character controller
**[DIRECTION]** Walk, run, sprint, crouch, jump, climb/vault where appropriate, basic traversal interactions, smooth camera, weapon aiming, melee, firing and reloading, interaction feedback. Responsive and grounded; avoid complicated movement early.

- **[DIRECTION]** First-person camera in gameplay (D-021). It uses the COGITO controller, its first-person weapon system (wieldables) and its interaction model as they were designed.
- **[DIRECTION]** Third-person and orbit cameras stay available in free-roam debug mode only (section 13a).
- **[PROPOSED]** First-person arms hold the weapon in the right hand. The left hand casts serum powers (section 7a), as in BioShock.
- **[PROPOSED]** Aim down sights for ranged weapons; weapon sway and bob, with an option to reduce headbob for comfort.
- **[PROPOSED]** Slide and bunny-hop from the COGITO controller are disabled for the game (not grounded).
- **Current implementation:** first-person movement and camera exist and are tested. There are no arms; COGITO weapon models float in view (see CURRENT_PROJECT_STATE.md).

### 5.2 Character
- **[DIRECTION]** Ordinary civilian; no innate superpowers. The only abilities come from the lab serum (section 7a). Customisable appearance, clothing and equipment.
- **[PROPOSED]** In first person, customisation mainly shows on the arms, gloves and sleeves, and through clothing stats (WP-091, optional). The MVP uses one default character.

### 5.3 Progression
- **[DIRECTION]** Equipment plus a small skill system: endurance, scavenging, weapon handling, melee effectiveness, crafting, medical knowledge. No excessive RPG statistics; enemies must not become damage sponges.
- **[OPEN]** How skills are earned (use-based, points from missions, or survivor training).

## 6. Survival mechanics [DIRECTION]

| Need | Direction | [PROPOSED] first implementation |
|---|---|---|
| Health | Injury states, treatment, bleeding or temporary movement penalties, recovery through supplies | Status-effect system: bleeding (sharp/bite damage), limp (heavy leg/fall damage), painkillers suppress limp |
| Hunger and thirst | Food/water of different quality; limited penalties; safehouse storage; forgiving | Decay per in-game hour; below 25 %: slower stamina recovery; at 0 %: slow health loss to a floor (no death from hunger alone) |
| Stamina and fatigue | Sprint, combat and movement cost stamina; rest restores; weight affects movement | Stamina (exists) + a 'Rest' bar drained by hours awake and stamina spent; tired/exhausted lower max stamina (x0.75/x0.5); sleep and coffee restore; weight thresholds reduce speed (D-061) |
| Infection | Exposure through some attacks; indicator, symptoms, treatments, rare preventatives, story events; **not an unavoidable timer** | Exposure 0-100 from bites and from using serum powers; staged symptoms (cough noise, vision pulses, stamina loss); serum doses and rare antivirals lower it; rest helps at low stages; no automatic game over |

**[DECIDED for now, D-060]** No death by infection: it weakens and exposes the player (coughs, blur, stamina) but never costs health. Revisit after play-testing.

## 7. Combat

**[DIRECTION]**
- **Firearms are rare in Taiwan** (strict civilian gun laws). Most weapons are fun, improvised melee and ranged weapons made from what a Taiwanese city offers (D-016).
- **Where real firearms come from:**
  - police stations and police boxes;
  - gang hideouts, for example in a KTV club or bar;
  - later, possibly military checkpoints or coast guard posts.
- **Limited, balanced arsenal:** every weapon has a distinct role; no hundreds of near-identical guns.
- **Features:**
  - aiming and reloading; ammunition management;
  - melee light and heavy attacks (combos later); staggering and enemy reactions;
  - hit detection; durability for improvised weapons;
  - contextual takedowns;
  - sound propagation.
- **Stealth, avoidance and escape** should often beat fighting.

**Arsenal – [PROPOSED] list (to be confirmed through play-testing; MVP items marked ★)**

| Category | Weapon | Where found | Role / twist |
|---|---|---|---|
| Melee | ★ Baseball bat (nail variant via crafting) | Homes, schools, sports shops | Reliable blunt; Taiwan's baseball culture |
| Melee | ★ Chef's cleaver | Kitchens, night markets | Fast, sharp, causes bleeding |
| Melee | ★ Scooter steering-wheel lock | Scooter parking (everywhere) | Heavy blunt, slow, big stagger |
| Melee | ★ Steel pipe / rebar | Construction sites | Durable all-rounder |
| Melee | Wok | Restaurants, night markets | Bash plus block (improvised shield) |
| Melee | Bamboo spear (knife lashed to bamboo) | Crafted | Reach; keeps infected at distance |
| Melee | MRT emergency hammer | MRT stations, buses | Fast, armour/glass breaker |
| Melee | Fire extinguisher | Every building | Bash, or spray to blind and stagger a group |
| Melee | Golf umbrella | Offices, convenience stores | Weak but parries; comic relief |
| Melee | Guandao replica (temple display halberd) | Temples (rare) | Heavy sweeping arcs; legendary find |
| Ranged | ★ Nail gun | Construction sites | Short range, semi-auto, scavenged nails |
| Ranged | ★ Slingshot (steel balls, marbles) | Toy shops, crafted | Silent; distraction and weak spots |
| Ranged | Beehive firework launcher | Temple festival stores, crafted | Rack of bottle rockets inspired by the Yanshui beehive festival: spread, fire, very loud (doubles as a lure) |
| Ranged | Speargun | Coastal dive shops (Keelung, the north coast) | Silent, retrievable spears |
| Ranged | Flare gun | Boats, emergency kits | Fire damage, lights areas, signals |
| Ranged | PVC air cannon | Crafted (gas cylinder + pipe) | Fires rebar spikes; slow reload, heavy hit |
| Firearm (rare) | ★ Police service pistol | Police boxes and stations | Reliable, loud, scarce 9 mm |
| Firearm (rare) | Police pump shotgun | Police stations (locked armoury) | Close-range crowd control |
| Firearm (rare) | Gang pistols (smuggled, worn) | KTV/club and bar hideouts | Unreliable; can jam |
| Throwable | Firecracker string | Temples, festival shops | Lures infected away (stealth tool) |
| Throwable | Butane canister (hot-pot burner fuel) | Restaurants, convenience stores | Explodes when shot or lit |
| Throwable | Kaoliang cocktail | Liquor shelves (58 % sorghum liquor) | Fire bomb |
| Throwable | Bottles, bricks, mahjong tiles | Everywhere | Noise distraction |

**[PROPOSED] implementation choices**
- Weapons are built on COGITO wieldables (D-022): weapon data as resources, models from the swappable asset catalog.
- Melee hits are detected by sweeps during an active window.
- Ranged weapons fire hitscan or simple projectiles from the aim ray.
- Every weapon has a noise radius used by AI hearing.
- Improvised weapons degrade and break; crafting adds mods (nails, tape, electrified pipe).

## 7a. Serum powers

**[DIRECTION]**
- BioShock-style powers, framed as an experimental serum.
- The serum comes from the same lab whose experiment caused the outbreak (lore in section 2).

**[PROPOSED] design**
- **Resource:** a *serum meter* (PB-7S stabiliser).
  - Refilled by serum vials found at lab caches, in medical facilities and on rare mutated infected.
  - Powers cost serum and have cooldowns.
- **Risk and reward with infection (section 6):**
  - Every use raises infection exposure; a serum dose lowers it.
  - High exposure makes powers stronger but worsens symptoms.
  - It never becomes a forced game-over timer.
- **Controls:**
  - left hand casts (`power_use`); `power_cycle` or a selection wheel switches powers;
  - two or three powers equipped at a time.
- **Powers draw on infected traits** and give tactical choices rather than raw damage:

| Power | Effect | Infected link | Interactions |
|---|---|---|---|
| Neural Shock (first power) | Bioelectric burst that stuns | Nerve-hyperactivity of the infected | Chains through water and puddles; Taiwan's rain and typhoons make it stronger. Short-circuits lifts, alarms and electronic doors |
| Lure Scream | Pheromone call that draws infected to a point, or repels them | Screaming infected | Combine with firecrackers and fire traps |
| Hive Sense | Briefly see infected through walls | Infected swarm awareness | Scouting dark interiors and Taipei 101 floors |
| Brute Shove | Heavy knockback | Brutes | Push infected off ledges or through barricades |
| Regenerate | Heal over time | The healing therapy PB-7 was meant to be | High exposure cost |
| Puppet | Briefly turns an infected against others | Hive behaviour | Crowd control in large fights |

- **Progression:** upgrade tiers bought with rare serum samples; research formulas are found at Penglai lab sites in each region (WP-109). This ties powers to exploration.
- **Free roam:** powers are free to use, with no exposure cost.
- **[OPEN]** Whether powers are in the first playable prototype (current plan: Vertical Slice M2, after core combat works), and the final power list.

## 8. Infected AI

**[DIRECTION]**

| Type | Traits |
|---|---|
| Standard | Slow, basic detection, pursuit, melee, group behaviour |
| Runner | Fast, aggressive, dangerous in open spaces |
| Brute | Slow, resistant, strong attacks, controls narrow spaces |
| Crawler | Low profile, hard to see, dangerous in confined interiors |

- **Perception:** sight, sound, nearby movement, player actions, other infected, environmental disturbances.
- **States:** idle, patrol, investigate, alert, chase, attack, search, return, stunned, dead – configurable, not separate unrelated scripts.
- **Population:** controlled by a population and spawning system; never unlimited spawning.

**[PROPOSED]** awareness meter rather than instant detection; crouching and darkness slow detection; noise events (gunshots, sprinting, breaking doors) attract investigation; distance-based AI update tiers; variants share one behaviour system with data differences.

## 9. Inventory and loot

**[DIRECTION]**
- **Item categories:** food, water, medical, weapons, ammunition, crafting materials, clothing, tools, quest items, vehicle components.
- **Containers:** cabinets, drawers, shelves, lockers, bags, vehicles, storage boxes, shop displays.
- **Inventory:** stacking, weights, equipment slots, quick-use slots, inspection, consumption, transfer, container storage, drag-and-drop where practical.
- **Data-driven item definitions;** new items without changing core scripts.

**[PROPOSED]** reuse the COGITO inventory (slots, stacking, containers) and extend it with item IDs, categories, weight limits with movement penalties, equipment slots (melee, long gun, sidearm, backpack, armour, light) and loot tables rolled once per container and remembered.

## 9a. Convenience stores

**[DIRECTION]**
- Convenience stores are a core location type in every region and play a large part in the game. The player stocks up there and gets things done there, as you can in real Taiwan.
- There are two fictional chains:
  - **7GO:** urban; green/orange/red; hot food and noodles; dense shelves.
  - **FamiWay:** neighbourhood; blue/green/white; desserts and fresh meals; more seating; a prominent kiosk.

**[PROPOSED] How the services work in the outbreak:**
- scavenging with chain-specific loot;
- power restored at the store breaker;
- microwave (better food, risky beep) and coffee;
- spoilage when the fridges are off;
- automatic doors whose chime attracts infected;
- kiosk: maps, broadcasts, a request board, printed tickets for escape routes;
- parcels and a parcel network (shared storage);
- stores claimed as outposts: save, rest, fast travel;
- ATM cash for traders, loyalty points and collectibles;
- survivor clerks running stores as traders.

**Full design:** brand identity, layouts, the modular kit, items, variants and work packages are in [CONVENIENCE_STORES.md](CONVENIENCE_STORES.md) (D-027).

## 10. Safehouses and crafting

**[DIRECTION]** Main base of operations: item and weapon storage, crafting stations, medical supplies, resting, survivor interactions, basic upgrades, mission preparation.

**[PROPOSED]**
- **MVP safehouse:** storage, a bed that saves, and a safe zone where infected do not spawn.
- **Later:** sleep/time skip, workbench recipes and upgrades (rain collector, generator lights, reinforced door, medical station).
- **[OPEN]** One safehouse per region or a network with shared storage. **[PROPOSED]** Convenience-store outposts and the parcel network (section 9a) provide the network; the main safehouse keeps crafting and survivors.

## 11. Survivors and factions

**[DIRECTION]** Survivors can provide medical treatment, crafting, scavenging, vehicle maintenance, information and trading. Recruitment is often optional; some survivors have competing objectives or need help first.

**[PROPOSED]** data-driven dialogue; survivor roles give passive safehouse benefits; factions have reputation affecting hostility, trading and missions. **[OPEN]** faction list and whether hostile human enemies (armed survivors) are part of combat – this affects AI scope.

## 12. Vehicles

**[DIRECTION]** Scooters, motorcycles, passenger cars, utility vehicles, vans. Features: fuel, damage, repair, storage, access, basic driving physics, enter/exit. Start with **one** functional vehicle; expand only after the driving system is stable.

**[PROPOSED]** first vehicle: a common passenger car (VehicleBody3D); scooter second (iconic for Taiwan but harder to make feel good).

## 13. World simulation

**[DIRECTION]**
- **Time and weather:** day/night, rain, fog, storms, lighting and visibility changes.
- **World events:** distress calls, supply discoveries, infected migrations, temporary safe routes, radio transmissions, abandoned vehicles.
- **Regional threat level:** affects infected population, loot, encounter difficulty and mission conditions.
- **Dynamic, but no expensive simulation of every object;** detailed simulation only near the player.

**[PROPOSED]** typhoon-season storms as high-risk weather; weather changes AI perception (rain masks noise, fog limits sight); rain and puddles strengthen Neural Shock.

## 13a. Free-roam debug mode

**[DIRECTION]** A free-roam mode to explore the map without enemies, for testing and debugging (D-024).

**[PROPOSED]**
- Reached from the main menu.
- No infected spawns, no survival decay, invulnerability on.
- Noclip/fly; a teleport list of points of interest (Xinyi South safehouse, Taipei 101 lobby, mall, 89F, 91F deck, Skyline 460, parking…); time-of-day control.
- All camera modes, including third person; barricades and locked doors open; powers cost nothing.
- Never saves into story slots.
- Every system that creates danger or pressure must respect this mode.

## 14. Regions

**[DIRECTION]** Greater Taipei only (D-104, 2026-12-11; it replaced five regions across Taiwan). Fictionalised and compressed; not at real scale except the Taipei 101 centrepiece. Each region has a central exploration area, smaller points of interest, optional interiors and routes to the other regions.

| Region | Key locations | Gameplay purpose |
|---|---|---|
| Taipei | Taipei 101 and Xinyi, malls and underground retail, apartments, MRT stations and passages, convenience stores, supermarkets, offices, hospitals/clinics, parking garages, night markets, rooftops, service corridors | Introduce exploration, scavenging, the outbreak, the first safehouse, early combat, major characters. Taipei 101 is a substantial explorable location |
| New Taipei | Residential neighbourhoods, schools, warehouses and industrial zones, small hospitals, hillside settlements, road tunnels, the Tamsui riverside and the north-coast fishing ports | More scavenging, survivor communities, vehicle missions, complex encounters; the industrial zones and depots that were to be Taichung's (higher-value resources, equipment) |
| Keelung | Harbour basin, container terminal and ferry pier, Miaokou night-market lanes, hillside stair streets, the harbour-front fort, the expressway tunnel from Taipei | Faction conflict over the last ships, high-risk gathering, final story missions, maritime escape routes, endgame encounters |

**[DIRECTION]** What the dropped regions brought is kept where it fits: Taichung's industry and faction conflict go to New Taipei's industrial zones and Keelung's port factions; Kaohsiung's harbour finale goes to Keelung; Hualien's quiet roads and wilderness are reduced to the hillside settlements and the north coast.

**Existing asset:** a real-scale Taipei 101 and Xinyi district (`taipei101/`). It is kept at real scale as the Taipei centrepiece; the surrounding playable Taipei region is compressed around it (D-009).

**[DIRECTION]** The first level is in Taipei, on the Taipei 101 map, and the starting safehouse is on that map (D-023).
- **[PROPOSED]** Location: *Xinyi South*, the residential lanes across Xinyi Road from Taipei 101 (towards Elephant Mountain). Typical walk-up apartments, qilou arcades, scooter parking and a convenience store, with the tower looming over the neighbourhood. The safehouse window or balcony looks at Taipei 101.
- **[PROPOSED] MVP play area:**
  - Xinyi South plus the Taipei 101 plaza and streets; the tower and mall entrances are barricaded.
  - Taipei 101 interiors open as a gameplay location in the Vertical Slice (P12), with infected, power puzzles, loot and the Penglai offices.

## 15. Missions

**[DIRECTION]** Reusable, data-driven framework. Types: scavenge supplies, rescue survivors, clear locations, repair equipment, locate transportation, retrieve information, establish safe routes, defend a location, story objectives. Missions support objectives, prerequisites, rewards, dialogue, completion and failure conditions.

**[PROPOSED]** first mission "Supply Run" in Xinyi South, starting from the safehouse (WP-040).

## 16. Endgame and escape

**[DIRECTION]** Choose an escape strategy, complete the preparations, reach the destination; decisions, resources, relationships and objectives decide the ending. Every route leaves the island from Greater Taipei (D-104).

**[PROPOSED] Candidate routes (to settle in the narrative bible, WP-069):**
- a ship from Keelung harbour (the main route; held by competing groups);
- a fishing boat from a north-coast port (Tamsui or Yehliu; needs fuel, a skipper and a way through);
- a light aircraft or helicopter from Songshan airport, inside Taipei (needs a pilot and fuel);
- a military evacuation (needs trust or papers; may not be what it promises).

**[OPEN]** The list of escape routes (e.g. harbour ship, fishing boat, airfield, military evacuation), their requirement chains, and the endings (WP-069, WP-088, WP-089).

## 17. Visual and audio direction

**[DIRECTION]**
- **Visuals:** realistic but performance-conscious; detailed architecture, strong lighting, convincing materials, atmospheric weather, environmental storytelling, readable silhouettes, consistent scale, distinct interiors and exteriors; modular buildings and reusable props; original fictional signage and branding informed by real Taiwanese references.
- **Audio:** ambience, distant infected, footsteps per surface, interior/exterior differences, weapons, weather, radio, survivor dialogue, music that supports tension without overwhelming.

**[PROPOSED]** signage in Traditional Chinese with English; a CJK font with an open licence (for example Noto Sans TC, OFL) for in-world text.

## 18. Prototype target and definition of success (MVP)

**[DIRECTION]** One compact Taipei-inspired neighbourhood with:
- one safehouse, one convenience store (a residential FamiWay, built with the modular store kit), one apartment building, one small commercial building;
- one accessible street and one small parking area;
- a limited number of infected and lootable containers;
- a basic mission, a working inventory and a working first-person controller (originally third person; changed by D-021).

It must be playable from beginning to end. The neighbourhood is Xinyi South on the Taipei 101 map (D-023).

The MVP succeeds when:
1. The player moves naturally through the environment.
2. The camera behaves correctly.
3. Buildings have accessible interiors.
4. Doors and containers can be used.
5. Loot can be collected and stored.
6. Items can be equipped and consumed.
7. Infected detect, pursue and attack the player.
8. Combat works reliably.
9. A mission can be completed.
10. The player can return to the safehouse.
11. Progress can be saved and loaded.
12. The game runs consistently without major errors.

Only after this milestone should more regions and major systems be added. These criteria are milestone M1 in RELEASE_MILESTONES.md.

## 19. Open design questions

| # | Question | Needed by | Decision record |
|---|---|---|---|
| 1 | ~~Character/animation asset source~~ – decided: CC0, swappable | – | D-010 (ACCEPTED) |
| 2 | ~~Single-player only?~~ – decided: yes | – | D-015 (ACCEPTED) |
| 3 | ~~Firearm availability~~ – decided: rare; improvised weapons dominate. Final arsenal list still to confirm | WP-019, WP-110 | D-016 (ACCEPTED) |
| 3a | Exact safehouse spot in Xinyi South (proposal in section 14) | WP-032 | D-023 |
| 3b | Final power list and whether powers enter the MVP | WP-105 | D-025 |
| 3c | Serum/lab lore (proposal in section 2) | WP-069 | D-025 |
| 3d | Protagonist as a night-shift FamiWay clerk (prologue tutorial)? | WP-069 | CONVENIENCE_STORES.md section 7 |
| 3e | Final logos and whether the chain names stay as they are after the legal review | WP-100 | D-027 |
| 4 | Protagonist, outbreak cause, characters, factions | WP-069 | - |
| 5 | Escape routes and endings | WP-088 | - |
| 6 | Infection fatality | WP-031 | D-060 (no fatality for now) |
| 7 | Hostile human enemies | WP-081 (Keelung port factions; AI scope) | - |
| 8 | Safehouse network vs one per region | WP-044 | - |
| 9 | Skill progression model | WP-090 | - |
| 10 | Target platforms beyond PC; release model | WP-099 | - |
