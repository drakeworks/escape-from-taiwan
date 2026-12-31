extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1500
## Who draws what (0249): at each view the frame's draw calls and triangles, then how many go away when one group of drawing nodes is hidden:
## a district's walls, its parts near and far, the city's rows, shops, people... and how much of it all is the sun's shadows.
##   WHO="x,y,z,lx,ly,lz;..." [WHO_REGION=res://...tscn] godot --path . --resolution 320x180 res://tools/qa/test_runner.tscn -- res://tools/qa/perf/who_draws.gd
const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"


func _cost() -> Vector2:
	var s := Vector2.ZERO
	for i in 4:
		await RenderingServer.frame_post_draw
		if i > 1:
			s += Vector2(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	return s / 2.0


## The group a drawing node is counted in: its district and what kind of thing it is.
func _group(n: Node, root: Node) -> String:
	var path := []
	var q := n
	while q and q != root:
		path.push_front(String(q.name))
		q = q.get_parent()
	var name_ := String(n.name)
	var re := RegEx.create_from_string("_-?[0-9]+_-?[0-9]+$")
	name_ = re.sub(name_, "")
	var top := "/".join(path.slice(0, mini(2, path.size() - 1)))
	if name_.contains("Street_") or name_.begins_with("Street"):
		if name_.ends_with("_far"):
			name_ = "parts far"
		elif name_.contains("Signs"):
			name_ = "signs"
		elif name_.contains("Walls"):
			name_ = "walls"
		else:
			name_ = "parts near"
	return "%s | %s" % [top, re.sub(name_, "").rstrip("0123456789")]


## What the camera itself draws (counted from the nodes in its view), by group.
func _list_seen(root: Node, cam: Camera3D) -> void:
	var planes := cam.get_frustum()
	var eye := cam.global_position
	var sums := {}
	for n : GeometryInstance3D in root.find_children("*", "GeometryInstance3D", true, false):
		var mesh : Mesh = n.mesh if n is MeshInstance3D else (n.multimesh.mesh if n is MultiMeshInstance3D and n.multimesh else null)
		if mesh == null or !n.is_visible_in_tree():
			continue
		var box := n.global_transform * n.get_aabb()
		var d := box.get_center().distance_to(eye)
		if n.visibility_range_end > 0.0 and d > n.visibility_range_end or d < n.visibility_range_begin:
			continue
		if planes.any(func(p: Plane) -> bool: return p.distance_to(box.get_support(-p.normal)) > 0.0):
			continue
		var tris := 0
		for k in mesh.get_surface_count():
			tris += (mesh.surface_get_array_index_len(k) if mesh is ArrayMesh and mesh.surface_get_array_index_len(k) > 0 else (mesh.surface_get_array_len(k) if mesh is ArrayMesh else 60)) / 3
		var copies : int = (n as MultiMeshInstance3D).multimesh.instance_count if n is MultiMeshInstance3D else 1
		var g := _group(n, root)
		if !sums.has(g):
			sums[g] = [0, 0.0]
		sums[g][0] += mesh.get_surface_count()
		sums[g][1] += tris * copies / 1e6
	var rows := []
	var total := Vector2.ZERO
	for g in sums:
		rows.append([sums[g][0], sums[g][1], g])
		total += Vector2(sums[g][0], sums[g][1])
	rows.sort_custom(func(a, b): return a[0] + a[1] * 1000.0 > b[0] + b[1] * 1000.0)
	print("WHO seen: %d draws, %.2f M in all" % [total.x, total.y])
	for r in rows.slice(0, 70):
		print("WHO seen: %4d draws %5.2f M  %s" % r)


## What throws a shadow near enough to be drawn for the sun (no measuring: counted from the nodes), by group, nearest first in bands.
func _list_shadows(root: Node, eye: Vector3) -> void:
	var sums := {}
	for n : GeometryInstance3D in root.find_children("*", "GeometryInstance3D", true, false):
		if !n.is_visible_in_tree() or n.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			continue
		var mesh : Mesh = n.mesh if n is MeshInstance3D else (n.multimesh.mesh if n is MultiMeshInstance3D and n.multimesh else null)
		if mesh == null:
			continue
		var box := n.global_transform * n.get_aabb()
		var d := box.get_center().distance_to(eye)
		var near := (eye.clamp(box.position, box.end) - eye).length()
		if near > 500.0 or n.visibility_range_end > 0.0 and d > n.visibility_range_end or d < n.visibility_range_begin:
			continue
		var tris := 0
		for k in mesh.get_surface_count():
			tris += (mesh.surface_get_array_index_len(k) if mesh is ArrayMesh and mesh.surface_get_array_index_len(k) > 0 else (mesh.surface_get_array_len(k) if mesh is ArrayMesh else 60)) / 3
		var copies : int = (n as MultiMeshInstance3D).multimesh.instance_count if n is MultiMeshInstance3D else 1
		var g := _group(n, root)
		if !sums.has(g):
			sums[g] = [0, 0.0, 0, 0.0]
		var far := near > 60.0
		sums[g][2 if far else 0] += mesh.get_surface_count()
		sums[g][3 if far else 1] += tris * copies / 1e6
	var rows := []
	for g in sums:
		rows.append([sums[g][0], sums[g][1], sums[g][2], sums[g][3], g])
	rows.sort_custom(func(a, b): return a[0] + a[2] + (a[1] + a[3]) * 500.0 > b[0] + b[2] + (b[1] + b[3]) * 500.0)
	for r in rows.slice(0, 30):
		print("WHO shadow: within 60 m %4d draws %5.2f M, to 500 m %4d draws %5.2f M  %s" % r)


func run() -> void:
	var scene_path := OS.get_environment("WHO_REGION") if OS.get_environment("WHO_REGION") != "" else TAIPEI
	CogitoSceneManager.saving_enabled = false
	CogitoSceneManager.start_new_game(scene_path)
	await wait_until(func(): return get_tree().current_scene != null and get_tree().current_scene.scene_file_path == scene_path, 300.0)
	await seconds(4.0)
	var root := get_tree().current_scene
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	if env:
		env.set_time_of_day(14.0)
	var p := find_player()
	p.set_physics_process(false)
	for spec in OS.get_environment("WHO").split(";"):
		var v := spec.split_floats(",")
		p.global_position = Vector3(v[0], v[1], v[2])
		p.look_at(Vector3(v[3], v[1], v[5]), Vector3.UP)
		await seconds(3.0)
		var all := await _cost()
		print("WHO at %s: %d draw calls, %.2f M triangles" % [spec, all.x, all.y / 1e6])
		var suns := get_tree().root.find_children("*", "DirectionalLight3D", true, false).filter(func(l): return l.visible and l.shadow_enabled)
		for s in suns:
			s.shadow_enabled = false
		var no_sun := await _cost()
		for s in suns:
			s.shadow_enabled = true
		print("WHO   the sun's shadows: %d draw calls, %.2f M" % [all.x - no_sun.x, (all.y - no_sun.y) / 1e6])
		var groups := {}
		for n in root.find_children("*", "GeometryInstance3D", true, false):
			if n.is_visible_in_tree():
				var g := _group(n, root)
				if !groups.has(g):
					groups[g] = []
				groups[g].append(n)
		_list_shadows(root, Vector3(v[0], v[1], v[2]))
		_list_seen(root, get_viewport().get_camera_3d())
		if OS.get_environment("WHO_KINDS") != "":   # by kind, each hidden for a moment: people, shadow-only shapes, trees, the tower...
			for k in [["people", func(n): return n is MeshInstance3D and n.skin != null], ["near shades", func(n): return String(n.name).contains("_shade")], ["one shadows", func(n): return n.name == &"OneShadow"],
					["trees", func(n): return String(n.name).begins_with("Trees") or String(n.name).contains("PlazaTrees")], ["Taipei 101", func(n): return String(root.get_path_to(n)).begins_with("Exterior") or String(root.get_path_to(n)).begins_with("Interiors")],
					["Surroundings", func(n): return String(root.get_path_to(n)).begins_with("Surroundings")], ["CityFabric", func(n): return String(root.get_path_to(n)).contains("CityFabric")],
					["vehicles", func(n): return ["Car", "Vehicle", "Parked", "Abandoned", "cooter", "Truck"].any(func(w): return String(root.get_path_to(n)).contains(w))],
					["street parts", func(n): return _group(n, root).ends_with("parts near") or _group(n, root).ends_with("parts far")], ["the MRT", func(n): return String(root.get_path_to(n)).contains("Mrt")],
					["the hospital", func(n): return String(root.get_path_to(n)).contains("Hospital")], ["stores", func(n): return String(root.get_path_to(n)).contains("Store")],
					["flats and offices", func(n): return String(root.get_path_to(n)).contains("Interior") and !String(root.get_path_to(n)).begins_with("Interiors")]]:
				var these := root.find_children("*", "GeometryInstance3D", true, false).filter(func(n): return n.visible and k[1].call(n))
				for n in these:
					n.visible = false
				var c := await _cost()
				for n in these:
					n.visible = true
				print("WHO kind: %5d draws %5.2f M  %s" % [all.x - c.x, (all.y - c.y) / 1e6, k[0]])
		if OS.get_environment("WHO_ALL") == "":
			continue
		var rows := []
		for g in groups:
			for n in groups[g]:
				n.visible = false
			var c := await _cost()
			for n in groups[g]:
				n.visible = true
			rows.append([all.x - c.x, (all.y - c.y) / 1e6, groups[g].size(), g])
		rows.sort_custom(func(a, b): return a[0] + a[1] * 1000.0 > b[0] + b[1] * 1000.0)
		for r in rows.slice(0, 70):
			print("WHO %6d draws %6.2f M  %5d nodes  %s" % r)
	check(true, "measured")
