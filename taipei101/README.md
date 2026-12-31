# Taipei 101 – explorable 3D recreation

A modular level built on the Cogito framework in this repository (Godot 4.2). It contains the full
tower, the mall, the basements and the surrounding Xinyi District, with working lifts, escalators and
stairs, a swinging tuned mass damper, day and night lighting, pedestrians and traffic.

Everything is generated from data at load time: dimensions live in `core/t101_spec.gd`. There are no
image planes or imported models, and the procedural materials can be replaced.
`docs/REFERENCE.md` lists which values are verified and which are estimated.

## Playing

Start the project, then choose **Taipei 101** in the main menu. You start on the east plaza.

| Key | Action |
|---|---|
| WASD, mouse, Shift, Space, C | move, look, sprint, jump, crouch (framework defaults) |
| F | interact (lift buttons, call buttons, doors, wind simulator) |
| F5 | camera: first person → free orbit → over the shoulder |
| F6 | next time of day (dawn, day, dusk, night) |
| F7 | toggle the continuous day/night cycle |
| F8 | fast-forward the lift ride you are on (the cab still travels the whole shaft) |

These keys moved from V/T/Y/X to the F-row in Escape from Taiwan WP-002 (the letters are gameplay keys now); see `documentation/project/CONTROLS.md`.
| Esc | pause menu |

### Suggested walk

1. From the east plaza, enter the **1F lobby**.
2. West of the lobby is the **mall**: atrium, escalators, shops, and the B1 food court.
3. Take lift P1/P2 or the escalators to **5F** and buy a ticket. Ride **O1** to 89F at 1,010 m/min.
4. On **89F**, look at the view and the damper, then go down the stairs to **88F**. Press the wind
   simulator and watch the **damper** swing.
5. From 89F, take **U1** to the **91F outdoor deck**, then to **101F**. Climb the stairs to the
   **Skyline 460** terrace.
6. Back on 1F, ride the shuttles to the **sky lobbies** (35F, 59F) and change to the local lifts
   for the office floors (20F, 45F and 70F are the detailed ones).
7. Go down to the **B2–B5** car park.
8. Press T for night: the tower is floodlit and the crown shows the colour of the day.

## Structure

```
taipei101/
  core/        T101Spec (dimensions), MeshKit (procedural meshes), plan, materials, site layout,
               T101Lighting (extends the framework EnvironmentController), rect helpers
  exterior/    tower and podium shells (with far LOD and occluders)
  site/        streets, named neighbours, hills/far city, street life (traffic, pedestrians)
  interiors/   floor streamer, tower floor generator, lobby, mall, parking, offices,
               sky lobbies, conference, restaurants, observatories, damper, stairs, escalators
  elevators/   lift plan (all shafts and stops), lift cabs, landings
  data/        office_floors.json (layout per office floor)
  materials/   generated .tres materials and shaders (facade glass, city facades)
  scenes/      taipei101.tscn (main level) and parts/*.tscn (each part loads on its own)
  tools/       scene and material generators, screenshot tool, preview
  docs/        REFERENCE.md
```

Each part scene (`scenes/parts/`) can be opened or instanced on its own: lighting, tower exterior,
podium, site, neighbours, backdrop, interiors, elevators, damper and life.

## How it works

- **Floor streaming** (`T101FloorStreamer`): only the storeys around you exist. That means your
  floor ±1 in the tower, every mall level in the mall, and the neighbouring levels in the basements.
  During a lift ride only the destination is built. Floors are built nearest-first, one per frame.
  On this machine a build takes 10–70 ms.
- **Lifts** (`T101LiftPlan`, `T101Elevator`): cabs move through their shafts with acceleration
  limits and real top speeds. Passengers are carried with the cab.
  - There is collective call handling.
  - Doors reopen if someone is in the doorway.
  - Floor indicators run in the cab and at each landing.
- **Office floors** come from `data/office_floors.json`:
  - Weights decide how often each layout appears (open plan, cellular, trading, vacant).
  - The file also holds the tenant list.
  - Individual floors can be overridden, for example to give one floor `"detail": true`.
- **Lighting** (`T101Lighting`): presets plus an optional cycle drive the sun, moon, sky, fog,
  exposure, window lights, the facade floodlight wash and the colour of the day. That colour follows
  the system date by default; set `weekday` or `colour_mode` to override it.
- **Performance**:
  - Occlusion culling, with box occluders in the tower that switch off when the camera is inside it.
  - A far-LOD tower mesh.
  - MultiMesh props in 240 m chunks with distance ranges.
  - Shadows only from nearby props.
  - Traffic drawn only within 480 m.

## Regenerating

```
godot --headless --path . res://taipei101/tools/build_materials.tscn -- overwrite
godot --headless --path . res://taipei101/tools/build_scenes.tscn
python3 tools/demo/clean_instance_overrides.py taipei101/scenes
```

## Tests

`tools/qa/run_checks.sh <godot>` runs everything. The Taipei 101 tests are in `tools/qa/tests/test_t101_*.gd`:

- level loading and the menu entry
- lifts and the zoned trips
- mall, escalators and parking
- office configuration
- stairs, the damper, the outdoor deck and Skyline 460
- traffic, signals, LOD and occluders

## Limits and known simplifications

- One representative shaft per lift bank, and single-deck shuttles (see REFERENCE.md).
- Interiors are generated (layouts estimated); shop, restaurant and tenant names are invented.
- Pedestrians walk fixed loops and pause for the player; traffic wraps round at the edge of the
  1.4 km site.
- Rendering was checked with Godot's Forward+ renderer on a software Vulkan driver.
  - Typical views draw 0.3–1.4 M triangles and 800–2,100 draw calls.
  - Frame rate was not measured on GPU hardware.
