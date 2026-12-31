# Escape from Taiwan – project overview

**Purpose of this document:** a one-page orientation for anyone (human or AI) starting work on the project. Details live in the documents linked at the end.

## What the game is

Escape from Taiwan is a **single-player, first-person survival-action zombie game** set in a fictionalised Greater Taipei during a catastrophic outbreak across Taiwan (D-104). The player is an ordinary civilian who must scavenge, fight or avoid the infected, find safety, and ultimately find a way off the island.

- **Genre:** first-person survival-action horror (D-021); single-player only (D-015).
- **Controls:** [CONTROLS.md](CONTROLS.md) (D-028).
- **Convenience stores:** two fictional chains, 7GO and FamiWay, are everywhere. They are where the player stocks up and gets things done: kiosk, parcels, power, outposts (D-027, [CONVENIENCE_STORES.md](CONVENIENCE_STORES.md)).
- **Combat:** mostly improvised Taiwanese weapons, because firearms are rare in Taiwan (D-016), plus BioShock-style powers from an experimental serum made by the lab that caused the outbreak (D-025).
- **Structure:** semi-open world of separate, connected regions (not one continuous island map).
- **Tone:** grounded, realistic and atmospheric; the player should feel vulnerable but not powerless.
- **Core loop:** prepare at a safehouse → choose a destination or mission → travel → explore and scavenge → fight, avoid or distract the infected → complete objectives → return → store and upgrade → unlock new areas and story.

## Target experience

Tense exploration of believable Taiwanese places (streets, arcades, convenience stores, apartments, malls, MRT stations, Taipei 101), constant risk-versus-reward choices, responsive combat that rewards caution, and decisions about which survivors to help and which escape route to attempt. Survival mechanics support play rather than becoming chores.

## Intended world

Three regions of Greater Taipei, fictionalised and compressed for play (D-104, 2026-12-11; the plan had five regions across Taiwan):
1. **Taipei** – Xinyi and Taipei 101, malls, MRT, night market, hospital, residential lanes; the first safehouse.
2. **New Taipei** – suburbs, schools, industrial zones and warehouses, hillside settlements, road tunnels, the Tamsui riverside and north-coast fishing ports.
3. **Keelung** – harbour, container terminal, night-market lanes, hillside stair streets; the factions holding the last ships and the final escape.

## Technical foundation

- **Engine:** Godot 4.2.2 (Forward+ renderer).
- **Framework:** a genre-neutral framework derived from COGITO (Phazorknight/Cogito, commit `600c7ba`, beta 202403.24) in `framework/`, with optional COGITO modules in `modules/` (inventory, wieldables, quests, immersive_sim, cogito_kit). It adds world streaming, terrain, AI agents, state machines, pooling, LOD, environment control, save providers and third-person/orbit cameras (used only in the free-roam debug mode; gameplay is first person).
- **Existing content:** a full-scale, explorable Taipei 101 and Xinyi district level in `taipei101/` (procedurally generated from verified dimensions, with lifts, mall, offices, observatories, damper, day/night and street life).
- **Game code:** goes in `game/` (created by WP-001); the framework stays genre-neutral (decision D-003).
- **Tests:** headless QA harness in `tools/qa/` (project check, scene smoke runs, 19 functional test suites).
- **Development model:** small work packages, one per AI session, with documentation updated and a ZIP checkpoint produced after every session.

## Current development status (checkpoint 0002, 2026-12-05)

- **Escape from Taiwan gameplay: not started.** No infected, game weapons, powers, survival needs, missions, vehicles or game regions exist yet. The plan was revised before development (WP-103: first person, free-roam debug mode, CC0 swappable assets, improvised weapons, serum powers, first level on the Taipei 101 map).
- **Foundation:** framework systems implemented and covered by automated tests (player, camera, interaction, attributes, save/load, scene management, streaming, AI navigation, environment).
- **Taipei 101:** implemented and tested as a standalone showcase level depicting a normal, functioning city (civilians, traffic, lit offices). It is not yet integrated with gameplay or the outbreak setting.
- **Enterable buildings:** only Taipei 101 (tower floors, podium mall, B2-B5 parking). Every other building on the map is a solid shell.
- **Main asset gap:** no humanoid models (for infected and survivors), no first-person arms and no improvised weapon models; CC0 sources chosen (D-010), imported through a swappable catalog in WP-004.
- Full details: [CURRENT_PROJECT_STATE.md](CURRENT_PROJECT_STATE.md).

## Overall objectives

1. **MVP prototype (M1):** one compact Taipei neighbourhood playable start to finish – in Xinyi South on the Taipei 101 map – first-person controller, inventory, loot, infected, improvised combat, a mission, safehouse, save/load, free-roam debug mode (GDD sections 17-18).
2. **Vertical slice (M2):** MVP plus serum powers, more improvised weapons, crafting, Taipei 101 as an infected gameplay location, one vehicle, survivors, infected variants and polish.
3. **Alpha → Beta → Release candidate → Release (M3-M6):** all systems, the three regions, story, endings, polish, performance and release preparation.

See [MASTER_ROADMAP.md](../roadmap/MASTER_ROADMAP.md) and [RELEASE_MILESTONES.md](../roadmap/RELEASE_MILESTONES.md).

## Document map

| Need | Document |
|---|---|
| What the game should become | [GAME_DESIGN_DOCUMENT.md](GAME_DESIGN_DOCUMENT.md) |
| How the code is built | [TECHNICAL_ARCHITECTURE.md](TECHNICAL_ARCHITECTURE.md) |
| What exists and works today | [CURRENT_PROJECT_STATE.md](CURRENT_PROJECT_STATE.md) |
| Decisions made and open | [PROJECT_DECISIONS.md](PROJECT_DECISIONS.md) |
| Plan, phases, packages | [roadmap/](../roadmap/) |
| How to work (rules, protocol, tests) | [development/](../development/) |
| What happened and what's next | [progress/](../progress/) – start with [NEXT_SESSION_HANDOVER.md](../progress/NEXT_SESSION_HANDOVER.md) |
| Framework reference (existing) | `README.md`, `ARCHITECTURE.md`, `SYSTEMS.md`, `DEVELOPMENT_GUIDE.md`, `taipei101/README.md`, `taipei101/docs/REFERENCE.md` |
