# Cogito Framework

> **This repository is now the development project for _Escape from Taiwan_** – a third-person survival-action game built on this framework.
> Project documentation, roadmap and the AI development protocol live in [`documentation/`](documentation/README.md); AI agents start with [`AGENTS.md`](AGENTS.md).
> The sections below describe the underlying framework.

A genre-neutral foundation for 3D games in **Godot 4.2**, built from the open-source
[COGITO](https://github.com/Phazorknight/Cogito) immersive-sim template (via the
[Witoldinio/godot-Cogito](https://github.com/Witoldinio/godot-Cogito) mirror, commit `600c7ba`).

COGITO's useful technology (player controller, interaction system, attributes, save/load, scene
management, menus, footsteps) is kept and decoupled from its game-specific systems. Those systems
(inventory, wieldables, quests, stealth/sanity, the original demo) remain available as optional modules.
On top, the framework adds the foundations for larger explorable worlds: world streaming, terrain,
navigation and AI, a third-person camera, object pooling, LOD, environment management and a generic
state machine.

It contains **no game concept**: no genre, story, setting, economy or missions. The demo uses
placeholder geometry only.

## What's in the box

| Area | What you get |
|---|---|
| Player | Walk, sprint, crouch, slide, jump, gravity, stairs, ladders, headbob, footsteps, fall damage. Tunable per instance or with a reusable `PlayerMovementSettings` resource; feature toggles; movement-state signals |
| Camera | First person (COGITO rig) + third person (spring arm, wall collision), zoom (FOV / arm length), body render layer |
| Interaction | Ray-based detection, configurable distance, prompts, hints, feedback signal, focus hook; Basic / Hold / Dual / Custom / Carryable / Readable components; doors, switches, buttons, turn-wheels |
| World | `WorldRoot`, streamable `WorldSection`s with per-section saved state, `WorldStreamer`, `HeightmapTerrain`, `EnvironmentController` (day/night, presets, zones), `ObjectPool`, `LodGroup`, `DistanceActivator`, runtime `NavigationAutoBaker` |
| AI | `AIAgent` (NavigationAgent3D body), `AIBehaviourSettings`, generic Idle / Wander / Follow states, `EntityRegistry` |
| Core | Generic `StateMachine` / `State`, `EntityRegistry` autoload, `RegisteredEntity` component, `PhysicsLayers` |
| Save/load | Slots, versioned format (v2), player + attributes + global state + per-scene object state, **save providers** so modules add their own data, temp state between scenes, slot listing/deletion |
| UI | Main menu with save slots, pause menu (save/load/options), options (graphics, audio, invert Y, mouse sensitivity, key rebinding), genre-neutral HUD |
| Optional modules | `inventory`, `wieldables`, `quests`, `immersive_sim`, `cogito_kit` (the original COGITO demos, still working) |

## Quick start

1. Install **Godot 4.2.x** (tested with 4.2.2-stable). See [INSTALLATION.md](INSTALLATION.md).
2. Open `project.godot`. The first import takes a minute.
3. Press **F5**. The main menu starts the neutral demo (`demo/demo_world.tscn`).

Controls: WASD move · Shift sprint · Ctrl crouch (sprint + crouch slides) · Space jump · F interact ·
E carry · V first/third person · mouse wheel zoom · Esc pause menu.

The original COGITO demo is at `modules/cogito_kit/demo_scenes/COGITO_MainMenu.tscn`.

## Taipei 101

`taipei101/` is a full-scale, explorable recreation of Taipei 101 built on this framework. It includes:

- the tower, mall, basements and Xinyi District
- the lift system with real zoning
- the tuned mass damper
- day/night lighting, pedestrians and traffic

Start it from **Taipei 101** in the main menu. See [taipei101/README.md](taipei101/README.md) and
[taipei101/docs/REFERENCE.md](taipei101/docs/REFERENCE.md) (verified vs estimated data).

## Documentation

| File | Contents |
|---|---|
| [ARCHITECTURE.md](ARCHITECTURE.md) | Layout, layers, dependency rules, how systems communicate |
| [SYSTEMS.md](SYSTEMS.md) | Reference for every system: what it does, key nodes, signals and API |
| [DEVELOPMENT_GUIDE.md](DEVELOPMENT_GUIDE.md) | How to create scenes, objects, AI, save data, extend the player, add gameplay modules, run the tests |
| [INSTALLATION.md](INSTALLATION.md) | Requirements, opening the project, removing modules, running QA headless |
| [CHANGELOG.md](CHANGELOG.md) | Every change made to COGITO, including save-format changes and bug fixes |
| [docs/ASSESSMENT.md](docs/ASSESSMENT.md) | Technical assessment of COGITO written before any change |
| [docs/PROGRESS.md](docs/PROGRESS.md) | Phase-by-phase status, test results, known limitations, next steps |
| [docs/cogito_original/](docs/cogito_original/) | COGITO's original README and documentation |

## Testing

`tools/qa/run_checks.sh <godot>` imports the project headless, parses every script, loads and instances every
scene and resource, runs every scene, and runs 12 scripted functional test files (player, camera, interaction,
save/load, restart, scene transitions, streaming, AI, world systems, menus/settings, module regression).
`tools/qa/check_core_only.sh <godot>` deletes `modules/` from a copy of the project and runs the same suite,
proving the framework does not depend on any module. Results are recorded in [docs/PROGRESS.md](docs/PROGRESS.md).

## Licence and credits

MIT, as COGITO (see [LICENSE](LICENSE)). COGITO is made by Philip Drobar and contributors; it builds on
Like475's FPC Advanced, SavoVuksan's EasyMenus, Nathan Hoad's InputHelper, Bryce Dixon's QuickAudio,
elvisish's GodotStairs and shomykohai's quest system. Assets: Kenney (CC0), freesound (CC0/MIT, one
CC-BY 3.0 sound noted in COGITO's README), Poly Haven HDRI (CC0). Full original credits:
[docs/cogito_original/README_COGITO.md](docs/cogito_original/README_COGITO.md).
