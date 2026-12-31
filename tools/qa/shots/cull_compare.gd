extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 3000
## Is anything missing because the engine thinks a wall hides it (KI-078)? From places all over a region the same picture is taken with the
## occlusion culling, without it, and without it again (what differs between those two moves by itself); what is only gone with it is
## counted. Rendered, so not in the headless plan:
##   CULL_REGION=<scene> CULL_OUT=<dir> CULL_N=30 [CULL_AT=x,y,z,yaw,pitch;...] godot --path . --resolution 480x270 res://tools/qa/test_runner.tscn -- res://tools/qa/shots/cull_compare.gd
## Prints "CULL <place>: <share of the picture> lost" for each and a check on the worst; the pairs of the worst are saved.

const EYE := 1.62
const NOTICE := 0.10      # how much a pixel must differ
const ALLOWED := 0.0008   # of the picture


func run() -> void:
	var path := OS.get_environment("CULL_REGION")
	if path == "":
		path = "res://game/world/regions/taipei/taipei_region.tscn"
	var out := OS.get_environment("CULL_OUT") if OS.get_environment("CULL_OUT") != "" else "/tmp/cull"
	DirAccess.make_dir_recursive_absolute(out)
	var n := int(OS.get_environment("CULL_N")) if OS.get_environment("CULL_N") != "" else 30
	CogitoSceneManager.saving_enabled = false
	CogitoSceneManager.start_new_game(path)
	await wait_until(func(): return get_tree().current_scene != null and get_tree().current_scene.scene_file_path == path, 300.0)
	await seconds(4.0)
	var root := get_tree().current_scene
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	if env:
		env.set_time_of_day(14.0)
	await seconds(1.0)
	var cam := Camera3D.new()
	cam.far = 4000.0
	cam.fov = 75.0
	cam.process_mode = Node.PROCESS_MODE_ALWAYS
	root.add_child(cam)
	cam.make_current()
	for ui in get_tree().root.find_children("*", "CanvasLayer", true, false):
		(ui as CanvasLayer).visible = false
	var rng := RandomNumberGenerator.new()
	rng.seed = int(OS.get_environment("CULL_SEED")) if OS.get_environment("CULL_SEED") != "" else 7
	var map : RID = (root as Node3D).get_world_3d().navigation_map
	var spots := _spots(root, map, n, rng)
	for spec in OS.get_environment("CULL_AT").split(";", false):   # these first: x,y,z,yaw,pitch
		var v := spec.split_floats(",")
		spots.push_front([Vector3(v[0], v[1], v[2]), deg_to_rad(v[3]), deg_to_rad(v[4])])
	get_tree().paused = true
	var view := get_viewport()
	var worst := 0.0
	var bad := 0
	for i in spots.size():
		cam.global_position = spots[i][0]
		cam.rotation = Vector3(spots[i][2], spots[i][1], 0.0)
		view.use_occlusion_culling = true
		var with := await _picture(6)
		view.use_occlusion_culling = false
		var one := await _picture(3)
		var two := await _picture(2)
		var lost := _lost(with, one, two)
		var p : Vector3 = spots[i][0]
		var say := "%.1f,%.1f,%.1f,%d,%.1f" % [p.x, p.y, p.z, roundi(rad_to_deg(spots[i][1])), rad_to_deg(spots[i][2])]
		print("CULL %s: %.3f %% lost" % [say, lost * 100.0])
		if lost > ALLOWED:
			bad += 1
			with.save_png("%s/%02d_with.png" % [out, i])
			one.save_png("%s/%02d_without.png" % [out, i])
		worst = maxf(worst, lost)
	get_tree().paused = false
	check(spots.size() >= n / 2, "%d places looked from" % spots.size())
	check(bad == 0, "nothing is missing at %d places (%d with a loss, the worst %.2f %%)" % [spots.size(), bad, worst * 100.0])


## Places on the walkable ground, each with a way to look.
func _spots(root: Node, map: RID, n: int, rng: RandomNumberGenerator) -> Array:
	var out := []
	var regions := root.find_children("*", "NavigationRegion3D", true, false)
	var pts := PackedVector3Array()
	for r : NavigationRegion3D in regions:
		if r.navigation_mesh:
			for v in r.navigation_mesh.get_vertices():
				pts.append(r.global_transform * v)
	if pts.is_empty():
		return out
	var solid := _solid_boxes(root)
	var tries := 0
	while out.size() < n and tries < n * 20:
		tries += 1
		var a := pts[rng.randi() % pts.size()]
		var p := NavigationServer3D.map_get_closest_point(map, a + Vector3(rng.randf_range(-3, 3), 0.2, rng.randf_range(-3, 3)))
		var eye := p + Vector3(0, EYE, 0)
		var stuck := false
		for b : Array in solid:
			stuck = stuck or _in(b, eye)
		if stuck:
			continue   # the walkable mesh has islands inside solid blocks, where nobody can stand
		out.append([eye, rng.randf() * TAU, rng.randf_range(-0.12, 0.10)])
	return out


## The boxes the occluders are made of (MeshKit): [corner, along x, along y, along z] of each.
func _solid_boxes(root: Node) -> Array:
	var out := []
	for o : OccluderInstance3D in root.find_children("*", "OccluderInstance3D", true, false):
		if o.occluder is ArrayOccluder3D:
			var v := (o.occluder as ArrayOccluder3D).vertices
			var t := o.global_transform
			for i in range(0, v.size(), 8):
				out.append([t * v[i], t * v[i + 1] - t * v[i], t * v[i + 2] - t * v[i], t * v[i + 4] - t * v[i]])
	return out


func _in(b: Array, p: Vector3) -> bool:
	for a in 3:
		var e : Vector3 = b[a + 1]
		var d := (p - (b[0] as Vector3)).dot(e) / e.length_squared()
		if d < 0.0 or d > 1.0:
			return false
	return true


func _picture(frames: int) -> Image:
	for i in frames:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	return get_viewport().get_texture().get_image()


## The share of the picture that differs with the culling and does not move by itself: patches only, not a leaf's edge.
func _lost(with: Image, one: Image, two: Image) -> float:
	var w := with.get_width() / 2
	var h := with.get_height() / 2
	var gone := PackedByteArray()
	gone.resize(w * h)
	for y in h:
		for x in w:
			var a := with.get_pixel(x * 2, y * 2)
			var b := one.get_pixel(x * 2, y * 2)
			if absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) > NOTICE * 3.0:
				var c := two.get_pixel(x * 2, y * 2)
				gone[y * w + x] = 1 if absf(c.r - b.r) + absf(c.g - b.g) + absf(c.b - b.b) < NOTICE else 0
	var n := 0
	for y in h - 1:
		for x in w - 1:
			n += gone[y * w + x] & gone[y * w + x + 1] & gone[y * w + w + x] & gone[y * w + w + x + 1]
	return float(n) / (w * h)
