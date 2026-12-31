extends "res://tools/qa/visual/scene_audit.gd"
## WP-224: outdoor parts (vines, window cages, awnings, roof tanks, air conditioners' outer halves, drainpipes, poles, plants of the street) that come
## into a room. From every place under a roof (places.json and the eyes of a shot_grid manifest, if given) it looks at the outdoor parts near it: one is
## in the room when a point of it is seen from there, has a ceiling over it and walls all round.
##   VK_ICD_FILENAMES=... xvfb-run -a -s "-screen 0 320x240x24" godot --path . --resolution 320x240 \
##     res://tools/qa/visual/outdoor_inside.tscn -- <out_dir> --only <region>
## Prints "INSIDE <region> <part> <x,y,z> <the place> <node>" for each, and the total.

const OUTDOOR := ["vine", "cage_bars", "cage_arch", "cage_diamond", "cage_flat", "cage_deep", "cage_balcony_bars", "cage_balcony_arch", "cage_balcony_diamond",
	"awn_green", "awn_canvas", "tin_canopy", "shed_tin", "roof_frame", "roof_plant", "tank", "ac_split", "ac_stack", "ac_ground", "pipe", "pipe_branch",
	"antenna", "pots_sill", "weeds", "tree_roof", "tree_camphor", "tree_slim", "bush", "hedge", "pole", "pole_old", "drain", "sign_arm", "rail_balcony", "win_old", "gable_window", "banyan", "palm"]
const NEAR := 14.0


func _hit(a: Vector3, d: Vector3) -> float:
	var q := PhysicsRayQueryParameters3D.create(a, a + d, 1)
	q.hit_from_inside = false
	q.hit_back_faces = true
	var r := _space.intersect_ray(q)
	return a.distance_to(r.position) if !r.is_empty() else INF


func _under_roof(p: Vector3, walls: int) -> bool:
	if _hit(p, Vector3.UP * 9.0) == INF:
		return false
	var n := 0
	for k in 8:
		n += 1 if _hit(p, Vector3.FORWARD.rotated(Vector3.UP, TAU * k / 8.0) * 30.0) < INF else 0
	return n >= walls


## Every outdoor part that is there now: [name, where, its box, its node].
func _outdoor(scene: Node) -> Array:
	var parts := []
	for mmi : MultiMeshInstance3D in scene.find_children("*", "MultiMeshInstance3D", true, false):
		if !mmi.multimesh or !mmi.multimesh.mesh or !mmi.is_visible_in_tree():
			continue
		var what := mmi.multimesh.mesh.resource_path.get_file().get_basename()
		if what == "":
			for k in OUTDOOR:
				if String(mmi.name).contains("_" + k + "_") and !String(mmi.name).contains("_shade") and !String(mmi.name).contains("_far"):
					what = k if k.length() > what.length() else what
		if what in OUTDOOR:
			for i in mmi.multimesh.instance_count:
				parts.append([what, mmi.global_transform * mmi.multimesh.get_instance_transform(i), mmi.multimesh.mesh.get_aabb(), mmi])
	return parts


func _audit(scene: Node, region: String) -> Dictionary:
	_scene = scene
	_space = (scene as Node3D).get_world_3d().direct_space_state
	var eyes := []
	for r in (JSON.parse_string(FileAccess.get_file_as_string("res://tools/qa/visual/places.json")) as Dictionary).get(region, []):
		eyes.append([String(r[0]), Vector3(r[1], r[2], r[3])])
	var man := OS.get_environment("INSIDE_MANIFEST")   # <dir>/<region>/manifest.json of shot_grid.gd: its eyes stand free
	if man != "":
		var m = JSON.parse_string(FileAccess.get_file_as_string("%s/%s/manifest.json" % [man, region]))
		if m is Dictionary:
			m = m.get("images", m.get("records", []))
		for x in m:
			if x.condition == "noon" and x.kind != "grid":
				eyes.append([x.view, Vector3(x.eye[0], x.eye[1], x.eye[2])])
	var seen := {}
	var rooms := 0
	var fabric := scene.get_tree().root.find_children("CityFabric", "", true, false)
	var parts := _outdoor(scene)
	var last := Vector3.INF
	if !fabric.is_empty():   # the city is built round the player: go from place to place
		eyes.sort_custom(func(a, b): return int(a[1].x / 60.0) * 100 + int(a[1].z / 60.0) < int(b[1].x / 60.0) * 100 + int(b[1].z / 60.0))
	for e in eyes:
		if !fabric.is_empty() and last.distance_to(e[1]) > 45.0:
			last = e[1]
			for f in fabric:
				f.settle(last)
			parts = _outdoor(scene)
		var eye : Vector3 = e[1]
		if e[0].begins_with("p_") == false and e[0].begins_with("i_") == false:
			eye.y += 1.4
		if !_under_roof(eye, 8):
			continue
		rooms += 1
		for p in parts:
			var c : Vector3 = p[1] * p[2].get_center()
			if c.distance_to(eye) > NEAR + p[2].size.length() * 0.5:
				continue
			var key := "%s %.1f,%.1f,%.1f" % [p[0], c.x, c.y, c.z]
			if seen.has(key):
				continue
			var b : AABB = p[2].grow(-0.03)
			for k in 63:   # 3 x 7 x 3 points of its box
				var q : Vector3 = p[1] * (b.position + b.size * Vector3((k % 3) * 0.5, (k / 9) / 6.0, ((k / 3) % 3) * 0.5))
				if q.distance_to(eye) < NEAR and _hit(eye, q - eye) == INF and _under_roof(q, 7):
					seen[key] = true
					print("INSIDE %s %s at %s  %s" % [region, key, e[0], _path(p[3])])
					break
	print("INSIDE TOTAL %s: %d outdoor parts, %d places under a roof, %d parts in a room" % [region, parts.size(), rooms, seen.size()])
	return {"region": region, "scene": scene.scene_file_path, "renderer": DisplayServer.get_name(), "multimesh_readable": mm_readable,
		"counts": {}, "per_category": {}, "timings_ms": {}, "findings": [], "allowed": [], "notes": []}
