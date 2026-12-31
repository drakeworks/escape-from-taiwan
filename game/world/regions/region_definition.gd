class_name RegionDefinition
extends Resource
## Data of one playable region of Greater Taipei (WP-062, D-106): Taipei, New Taipei, Keelung.
## One file per region, `game/world/regions/<folder>/region.tres`; RegionManager finds them all.

## Stable id used in saves and code (taipei, new_taipei, keelung). Never renamed once shipped.
@export var id : StringName
@export var title := ""
## The region's scene (a WorldRoot).
@export_file("*.tscn") var scene_path := ""
## Connector nodes in the scene where the player can arrive (Marker3D names) -> what they are.
@export var connectors : Dictionary = {}
## Connector used when no other is given (a new game, a travel without a named arrival).
@export var default_connector : StringName
## Regions reachable from here by travel (WP-063 adds the exits and the journey).
@export var neighbours : Array[StringName] = []
@export_group("Danger and loot")
## Scales the infected budget of the region's PopulationManager (1 = as authored).
@export_range(0.0, 3.0, 0.05) var threat := 1.0
## Scales the random picks of every loot container in the region (1 = as authored).
@export_range(0.0, 3.0, 0.05) var loot_scale := 1.0
@export_group("Map")
## The region's playable area in its own scene coordinates (x, z), for the world map (WP-064).
@export var map_rect := Rect2()


func has_connector(connector: StringName) -> bool:
	return connectors.has(String(connector)) or connectors.has(connector)
