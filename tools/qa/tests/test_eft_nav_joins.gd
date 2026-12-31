extends "res://tools/qa/test_case.gd"
## KI-055: the walking surface joins as it should. No more than two polygons share an edge in any region (a third is a
## sliver, or a flight of stairs glued to the one below it), and the old houses' stair in New Taipei leads up.
## QA_TIMEOUT: 900

const REGIONS := {
	"taipei": "res://game/world/regions/taipei/taipei_region.tscn",
	"new_taipei": "res://game/world/regions/new_taipei/new_taipei_landing.tscn",
	"tamsui": "res://game/world/regions/tamsui/tamsui_region.tscn",
	"keelung": "res://game/world/regions/keelung/keelung_region.tscn",
	"songshan": "res://game/world/regions/songshan/songshan_region.tscn",
}


var early := {}


## (Each frame: a baker that has polygons and says it is not done has let the server see them untidied.)
func _process(_delta: float) -> void:
	var scene := get_tree().current_scene
	for b in (scene.find_children("*", "NavigationAutoBaker", true, false) if scene else []):
		if !b.is_baked and b.navigation_mesh and b.navigation_mesh.get_polygon_count() > 0:
			early[str(b.name)] = b.navigation_mesh.get_polygon_count()


func run() -> void:
	for name in REGIONS:
		var before := _scene_id()
		CogitoSceneManager.start_new_game(REGIONS[name])
		await wait_until(func(): return _scene_id() != before and find_player() != null, 150.0)
		var scene := get_tree().current_scene
		early.clear()
		var baked := func(): return scene.find_children("*", "NavigationAutoBaker", true, false).all(func(b): return b.is_baked)
		check(await wait_until(baked, 60.0), "%s: the walking surface is baked" % name)
		await seconds(1.0)
		check(early.is_empty(), "%s: no region shows a surface that is not finished (KI-101: %s)" % [name, early.keys()])
		var crowded := _crowded(scene)
		check(crowded.is_empty(), "%s: no edge is shared by more than two polygons (%d; %s)" % [name, crowded.size(), crowded.slice(0, 3)])
		if name == "new_taipei":
			# Up the second flight: from the storey at 3.5 m to the one at 6.5 m.
			var map := get_viewport().find_world_3d().navigation_map
			var goal := Vector3(-316.8, 6.5, 39.0)
			var way := NavigationServer3D.map_get_path(map, Vector3(-316.8, 3.5, 39.0), goal, true)
			check(way.size() > 2 and way[-1].distance_to(goal) < 1.0, "the old houses' stair leads from the first to the second floor (%s)" % [way])
			var steep := 0
			for i in range(1, way.size()):
				var d := way[i] - way[i - 1]
				if absf(d.y) > 1.0 and absf(d.y) > Vector2(d.x, d.z).length() * 1.2:
					steep += 1
			check(steep == 0, "the way up follows the stair, not a wall")


func _scene_id() -> int:
	var s := get_tree().current_scene
	return s.get_instance_id() if s else 0


## The edges more than two polygons share, by the cells of the navigation map, as the server joins them.
func _crowded(scene: Node) -> Array:
	var map := get_viewport().find_world_3d().navigation_map
	var cell := NavigationServer3D.map_get_cell_size(map)
	var tall := NavigationServer3D.map_get_cell_height(map)
	var edges := {}
	for r in scene.find_children("*", "NavigationRegion3D", true, false):
		var nm : NavigationMesh = r.navigation_mesh
		if nm == null or !r.enabled:
			continue
		var at := []
		for v in nm.get_vertices():
			var g : Vector3 = r.global_transform * v
			at.append(Vector3i(floori(g.x / cell), floori(g.y / tall), floori(g.z / cell)))
		for i in nm.get_polygon_count():
			var p := nm.get_polygon(i)
			for j in p.size():
				var a : Vector3i = at[p[j]]
				var b : Vector3i = at[p[(j + 1) % p.size()]]
				var k := [a, b] if a < b else [b, a]
				edges[k] = int(edges.get(k, 0)) + 1
	return edges.keys().filter(func(k): return edges[k] > 2)
