extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 900
## WP-253 (D-320): the large groups on the widest, barest grounds.
## - Nothing of them stands where the story, a guard's round, a vehicle's way or a door needs the room (SceneGroups.KEEP); no two solid things stand in each
##   other; nothing floats or is buried unless it is meant to; every letter on the boards is in the sign font.
## - In the four regions: every group is there and can be walked to; what looks solid is solid; by day no lamp of theirs burns, at night each one does, with
##   its ring of light; their fires are fires to look at: they hurt nobody.

const REGIONS := {&"keelung": [&"keelung"], &"songshan": [&"songshan"], &"tamsui": [&"tamsui"], &"taipei": [&"taipei_tower", &"hospital_yard", &"lab_yard"]}
## Where one walks from, if not from where one arrives: of Taipei's streets only what lies near the player is on the map, and its sites meet at written-down
## places (StreetNav), so there he stands on the street or in the lane beside the group.
const FROM := {"missing": Vector3(20.0, 1.2, 75.0), "tour_group_14": Vector3(62.0, 1.2, -60.0), "no_more_room": Vector3(-172.0, 1.2, 267.0), "volunteers": Vector3(352.0, 1.2, -27.0)}
## Things that stand on, in or against another of their group.
const TOGETHER := ["offering_table", "heap", "fire", "pole"]


func _corners(s: Array) -> Array:
	var xf : Transform3D = s[0]
	var half : Vector3 = (s[1] as Vector3) * 0.5
	var out := []
	for x : float in [-1.0, 0.0, 1.0]:
		for z : float in [-1.0, 0.0, 1.0]:
			out.append(xf * Vector3(half.x * x, 0, half.z * z))
	return out


func _lowest(part: String, xf: Transform3D) -> float:
	var m := StreetKit.part_mesh(part)
	var low := 1e9
	for s in m.get_surface_count():
		for v : Vector3 in m.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
			low = minf(low, (xf * v).y)
	return low


func _plan() -> void:
	var in_the_way := []
	var inside := []
	var hang := []
	var letters := []
	var groups := 0
	for id : StringName in SceneGroups.GROUPS:
		for g : Dictionary in SceneGroups.GROUPS[id]:
			groups += 1
			var solid := SceneGroups.solids(g)
			for c : Array in g.get("cars", []):
				var long := 5.6 if c[0] in ["bus", "lorry_army"] else 2.4
				solid.append([Transform3D(Basis(Vector3.UP, deg_to_rad(float(g.turn) + c[3])), SceneGroups.spot(g, c[1], c[2])), Vector3(1.9, 1.5, long * 2.0), "car " + c[0]])
			for s : Array in solid:
				for k : Array in SceneGroups.KEEP.get(id, []):
					if _corners(s).any(func(p): return (k[0] as Rect2).has_point(Vector2(p.x, p.z))):
						in_the_way.append("%s/%s %s: %s" % [id, g.id, s[2], k[1]])
			for i in solid.size():
				for j in range(i + 1, solid.size()):
					if solid[i][2] in TOGETHER or solid[j][2] in TOGETHER:
						continue
					var at : Vector3 = (solid[i][0] as Transform3D).affine_inverse() * (solid[j][0] as Transform3D).origin
					var half : Vector3 = (solid[i][1] as Vector3) * 0.5
					if absf(at.x) < half.x and absf(at.y) < half.y and absf(at.z) < half.z:
						inside.append("%s/%s %s in %s" % [id, g.id, solid[j][2], solid[i][2]])
			for t : Array in g.get("things", []):
				var meant : bool = t.size() > 6 and absf((t[6] as Dictionary).get("y", 0.0)) > 0.2
				var low := _lowest(t[0], SceneGroups.place_of(g, t))
				if !meant and (low > 0.08 or low < -0.22):
					hang.append("%s/%s %s %.2f" % [id, g.id, t[0], low])
			for b : Array in g.get("boards", []):
				for c in (b[3] as String).replace("\n", ""):
					if !StreetKit.LETTERS.has_char(c.unicode_at(0)) and !letters.has(c):
						letters.append(c)
	check(groups >= 20, "the widest grounds have their groups (%d)" % groups)
	check(in_the_way.is_empty(), "nothing of them stands where room is needed %s" % str(in_the_way))
	check(inside.is_empty(), "no two solid things of a group stand in each other %s" % str(inside))
	check(hang.is_empty(), "nothing floats, nothing is buried %s" % str(hang))
	check(letters.is_empty(), "every letter on the boards is in the sign font %s" % str(letters))


func _there(id: StringName) -> void:
	CogitoSceneManager.start_new_game(RegionManager.get_definition(id).scene_path)
	await wait_until(func(): return get_tree().current_scene != null and RegionManager.current_id == id and find_player() != null and !CogitoSceneManager.is_loading, 120.0)
	await wait_until(func(): return get_tree().current_scene.find_children("*", "NavigationAutoBaker", true, false).all(func(b): return b.is_baked), 90.0)
	await seconds(2.0)
	var p := find_player()
	var roots := get_tree().root.find_children("SceneGroups", "", true, false)
	check(roots.size() == (REGIONS[id] as Array).size(), "%s: its groups are built (%d)" % [id, roots.size()])
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	var lamps := []
	var fires := []
	var rings := []
	for r : Node in roots:
		lamps += r.find_children("*", "Light3D", true, false).filter(func(l): return l.is_in_group(&"dusk_light"))
		fires += r.find_children("*", "WatchFire", true, false) + r.get_children().filter(func(c): return c is WatchFire)
		rings += r.get_children().filter(func(c): return c is MeshInstance3D and (c as MeshInstance3D).mesh is QuadMesh)
	env.set_time_of_day(12.0)
	await seconds(1.5)
	check(!lamps.is_empty() and lamps.all(func(l): return !l.visible), "%s: by day none of their %d lamps burns" % [id, lamps.size()])
	env.set_time_of_day(23.0)
	await seconds(1.5)
	check(lamps.all(func(l): return l.visible and l.light_energy > 1.0), "%s: at night every one of them does" % id)
	check(rings.size() >= lamps.size() and rings.all(func(m): return float(((m as MeshInstance3D).mesh.surface_get_material(0) as ShaderMaterial).get_shader_parameter("power")) > 0.9), "%s: each with its ring of light (%d)" % [id, rings.size()])
	check(fires.all(func(f): return (f as Node).find_children("*", "Area3D", true, false).is_empty() and !(f is FireArea)), "%s: their fires (%d) hurt nobody" % [id, fires.size()])
	for part : StringName in REGIONS[id]:
		if (SceneGroups.GROUPS[part] as Array).any(func(g): return g.has("paint")):
			var bars := 0
			for r : Node in roots:
				for mm in r.find_children("Groups_Paint*", "MultiMeshInstance3D", true, false):
					bars += (mm as MultiMeshInstance3D).multimesh.instance_count
			check(bars >= 15, "%s: the letters on the ground are there (%d strokes)" % [id, bars])
	var map := p.get_world_3d().navigation_map
	var space := p.get_world_3d().direct_space_state
	var from := p.global_position
	var far := []
	var hollow := []
	for part : StringName in REGIONS[id]:
		for g : Dictionary in SceneGroups.GROUPS[part]:
			if FROM.has(g.id):
				from = FROM[g.id]
				place_player(p, from, Vector3(g.at[0], 1.2, g.at[1]))
				await seconds(1.5)
			var best := 999.0
			var goal := Vector3(g.at[0], 0.3, g.at[1])
			for k in 9:      # the group's middle, or the ground round it
				var at := goal + (Vector3(cos(k * TAU / 8.0), 0, sin(k * TAU / 8.0)) * 5.0 if k > 0 else Vector3.ZERO)
				var way := NavigationServer3D.map_get_path(map, from, at, true)
				if !way.is_empty():
					best = minf(best, Vector2(way[way.size() - 1].x - goal.x, way[way.size() - 1].z - goal.z).length())
			if best > 8.0:
				far.append("%s %.0f m" % [g.id, best])
			for s : Array in SceneGroups.solids(g):
				if (s[1] as Vector3).y < 0.9:
					continue
				var mid : Vector3 = (s[0] as Transform3D).origin
				mid += (s[0] as Transform3D).basis.orthonormalized() * Vector3(0.05, 0, 0.03)      # not along the seam between a top's two triangles
				var ray := PhysicsRayQueryParameters3D.create(Vector3(mid.x, 9.0, mid.z), Vector3(mid.x, -6.0, mid.z), 1, [(p as CollisionObject3D).get_rid()])
				var hit := space.intersect_ray(ray)
				if hit.is_empty() or hit.position.y < 0.3 + (-2.5 if id == &"tamsui" else 0.0):
					hollow.append("%s %s" % [g.id, s[2]])
	check(far.is_empty(), "%s: one can walk to every group %s" % [id, str(far)])
	check(hollow.is_empty(), "%s: what looks solid is solid %s" % [id, str(hollow)])


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	EFTSave.autosave_on_region_change = false
	PopulationManager.default_auto_spawn = false
	StreetDirector.auto_run = false
	_plan()
	for id : StringName in REGIONS:
		await _there(id)
