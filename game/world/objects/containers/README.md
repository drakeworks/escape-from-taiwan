# Loot containers (WP-015)

Containers to search. Each is a `LootContainer` (`game/systems/loot/loot_container.gd`) with a modelled body
(WP-208: `look` names the part, `s_*` in `assets/street`; the side to search from is +Z) and a default loot table.
A car's boot (`car_boot.tscn`) has no body of its own: it stands at the back of a car (`VehicleModels.spot`).

| Scene | Name | Default table | Slots | Search (s) | Noise radius (m) |
|---|---|---|---|---|---|
| `cabinet.tscn` | Medicine Cabinet | `medicine_cabinet` | 6 | 1.5 | - |
| `drawer_unit.tscn` | Drawers | `office_desk` | 8 | 2.5 | - |
| `shelf.tscn` | Shelf | `convenience_shelf` | 10 | 3.0 | - |
| `fridge.tscn` | Fridge | `kitchen` | 8 | 2.0 | 4.0 |
| `locker.tscn` | Locker | `office_desk` | 6 | 2.0 | 6.0 |
| `bag.tscn` | Bag | `car_boot` | 6 | 1.5 | - |
| `car_boot.tscn` | Car Boot | `car_boot` | 12 | 3.5 | 8.0 |

Place them in levels and override `loot_table`, `container_id` (for a stable seed when the node path may
change), `search_time` and `noise_radius` per instance. The body's colour follows from `container_id`.
