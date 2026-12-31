class_name T101InteriorZones
## Registers the zone fit-out builders used by [T101TowerFloor]. Each zone's fit-out lives in its own file.

static func register_all() -> void:
	var b := T101TowerFloor.zone_builders
	b[T101Spec.ZONE_LOBBY] = T101Lobby.build
	b[T101Spec.ZONE_MALL] = T101Mall.build_tower_level
	for extra in ["res://taipei101/interiors/t101_offices.gd", "res://taipei101/interiors/t101_upper_floors.gd"]:
		if ResourceLoader.exists(extra):
			load(extra).register(b)
