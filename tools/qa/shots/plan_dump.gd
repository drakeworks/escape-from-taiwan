extends "res://tools/qa/test_case.gd"
## Scratch: every solid of a region that stands on the ground, seen from above, to a file (PLAN_REGION, PLAN_OUT), for drawing a plan.


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	var path := OS.get_environment("PLAN_REGION")
	CogitoSceneManager.start_new_game(path)
	var region : Node = null
	for i in 3000:
		await frames(1)
		region = get_tree().current_scene
		if region != null and region.scene_file_path == path:
			break
	await frames(60)
	var out := []
	for cs in region.find_children("*", "CollisionShape3D", true, false):
		var c := cs as CollisionShape3D
		if c.shape == null or c.shape is ConcavePolygonShape3D:
			continue
		var bb : AABB = c.global_transform * c.shape.get_debug_mesh().get_aabb()
		if bb.end.y < 0.4 or bb.position.y > 4.0:
			continue
		out.append([String(region.get_path_to(c.get_parent())), bb.position.x, bb.position.z, bb.end.x, bb.end.z, bb.position.y, bb.end.y])
	var marks := []
	for m in region.find_children("*", "Marker3D", true, false):
		marks.append([String(m.name), (m as Marker3D).global_position.x, (m as Marker3D).global_position.y, (m as Marker3D).global_position.z])
	var meshes := []
	for m in region.find_children("*", "GeometryInstance3D", true, false):
		var g := m as GeometryInstance3D
		var bb : AABB = g.global_transform * g.get_aabb()
		if bb.size.x < 60.0 and bb.size.z < 60.0 and bb.position.y < 5.0:
			meshes.append([String(region.get_path_to(g)), bb.position.x, bb.position.z, bb.end.x, bb.end.z, bb.position.y, bb.end.y])
	var nb := region.find_child("Neighbours", true, false)
	var gen := []
	if nb:
		for s in nb.generic_solids:
			gen.append([s[0].x, s[0].y, s[0].z, s[1].x, s[1].y, s[1].z])
	var f := FileAccess.open(OS.get_environment("PLAN_OUT"), FileAccess.WRITE)
	f.store_string(JSON.stringify({"solids": out, "marks": marks, "meshes": meshes, "generic": gen}))
	f.close()
	check(true, "%d solids, %d marks, %d meshes" % [out.size(), marks.size(), meshes.size()])
