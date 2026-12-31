extends "res://tools/qa/test_case.gd"
## WP-208 (was WP-133, D-093): the street kit and its first district, Xinyi South.
## - Every part of assets/street loads, is light enough near and lighter far, keeps its second UV within 0..1; every sign the kit can hang is on
##   its sheets, within them; the scooters stand on the ground.
## - Xinyi South: fronts, cages, named signs, glass and steel shop fronts; closed ground floors, poles, the shrine, the post boxes and the
##   walk-up's roof sheds are solid and in the navmesh; no part of a front hangs lower than a head; doors stay free.
## - Windows, lanterns and light boxes burn after dark only.
## - Wires from the poles to the houses end on a wall, or are not hung (WP-219).

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const G := XinyiSouthBuilder.GROUND


func run() -> void:
	_parts()
	_signs()
	await _wires()
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	var region := get_tree().current_scene
	var kit := region.find_child("StreetKit", true, false) as XinyiSouthStreetKit
	check(kit != null, "the street kit is built in Xinyi South")
	if kit == null:
		return
	var st := kit.street
	var verticals := st.used.keys().filter(func(id: String) -> bool: return id.begins_with("xinyi:")).size()
	check(kit.fronts >= 30 and st.cages >= 120 and st.used.size() >= 40 and verticals >= 11 and (st.parts["ac_split"] as Array).size() >= 60,
		"%d house fronts, %d iron cages, %d different signs (%d of the story's), %d air conditioners" % [kit.fronts, st.cages, st.used.size(), verticals, (st.parts["ac_split"] as Array).size()])
	check(kit.get_parent() is NavigationAutoBaker, "the kit's solids are under the navigation region, so the navmesh routes round them")

	# Nothing of the fronts at head height over the lanes and the pavement: signs, cages, canopies hang above 2.4 m there.
	var low := []
	for sg : Array in st.signs:
		var xf : Transform3D = sg[0]
		var o := xf.origin
		var out_over : bool = o.x > -43.0 and o.x < -35.4 and o.z > 104.0 and o.z < 189.0
		if out_over and o.y - xf.basis.y.length() * 0.5 < G + 2.4:
			low.append(o.snapped(Vector3.ONE * 0.1))
	check(low.is_empty(), "no sign hangs at head height over Lane A %s" % [low])

	# Solids where they should be: rays down onto the shrine's plinth, a post box, the roof's shed; a ray at a closed shop front; through a door.
	var space := (kit as Node3D).get_world_3d().direct_space_state
	var hits := []
	for at : Vector3 in [XinyiSouthStreetKit.SHRINE + Vector3(0.3, 0, 0), XinyiSouthStreetKit.MAILBOXES, Vector3(-56.0, 0.0, 177.0)]:
		var top := G + 1.7 if at.z > 180.0 else (G + 3.0 if at.z < 100.0 else 40.0)   # under the shrine's roof and the arcade's overhang
		var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(at.x, top, at.z), Vector3(at.x, 0.0, at.z), 1))
		hits.append(snappedf(h.position.y, 0.01) if h else -1.0)
	var roof := G + 5 * 3.0 + 0.3
	check(absf(hits[0] - G - 0.7) < 0.05 and hits[1] > G + 0.9 and hits[2] > roof + 2.0,
		"the shrine's plinth (top %.2f), the post box (%.2f) and the walk-up's roof shed (%.2f) are solid" % hits)
	var wall := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(-72.0, G + 1.2, 150.0), Vector3(-72.0, G + 1.2, 156.0), 1))
	var door_free := true
	for x : float in [-90.0, -62.0]:
		var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, G + 1.2, 150.0), Vector3(x, G + 1.2, 154.7), 1))
		door_free = door_free and h.is_empty()
	check(wall and absf(wall.position.z - 154.8) < 0.03 and door_free, "the closed ground floors stand 0.2 m before the wall (z %.2f); the walk-up's two street doors stay free" % (wall.position.z if wall else -1.0))
	var poles := (st.parts["pole_side"] as Array).size()
	check(poles >= 10 and (st.parts["lamp"] as Array).size() >= XinyiSouthDressing.LAMPS.size(), "%d power poles carry the lanes' lamps (%d)" % [poles, (st.parts["lamp"] as Array).size()])

	# Dark by day, burning from sunset with the street lamps.
	var lighting := get_tree().get_first_node_in_group(&"t101_lighting")
	var lamps := (kit.find_child("StreetLights", true, false) as StreetLights)
	lighting.set_time_of_day(11.0)
	await frames(3)
	var day := float(StreetKit.part_material().get_shader_parameter("lit"))
	var day_light := lamps.lamps.any(func(l: OmniLight3D) -> bool: return l.visible)
	lighting.set_time_of_day(21.5)
	await frames(3)
	var night := float(StreetKit.part_material().get_shader_parameter("lit"))
	var night_light := lamps.lamps.filter(func(l: OmniLight3D) -> bool: return l.visible and l.light_energy > 0.2).size()
	var burning := (st.parts["lantern"] as Array).filter(func(p: Array) -> bool: return (p[1] as Color).a > 1.5).size()
	lighting.set_time_of_day(11.0)
	await frames(2)
	check(day < 0.05 and !day_light and night > 0.9 and night_light >= 20 and burning >= 6, "windows, %d lanterns and %d lamps at signs burn at night, none by day" % [burning, night_light])


func _parts() -> void:
	var bad := []
	var n := 0
	for f in DirAccess.get_files_at(StreetKit.DIR):
		if !f.ends_with(".gltf"):
			continue
		n += 1
		var name := f.get_basename()
		var m := StreetKit.part_mesh(name) as ArrayMesh
		var tris := m.surface_get_array_index_len(0) / 3
		var landmark : int = {"temple_roof": 34000, "earth_god": 23000, "squid_boat": 17500, "ship_cutter": 17000, "ship_freighter": 15000, "airliner": 19000, "shrine_lane": 14500}.get(name.trim_suffix("_far"), 0)
		var once := landmark > 0 or name.trim_suffix("_far") in StreetKit.MARKET or name.begins_with("banyan")   # stalls, temples, trees: a few to a street
		if tris > (maxi(landmark, 13000) if !name.ends_with("_far") else (7200 if once else 2500)):
			bad.append("%s %d" % [name, tris])
		var uv2 : PackedVector2Array = m.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV2]
		for v in uv2:
			if v.x < -0.001 or v.x > 1.001 or v.y < -0.001 or v.y > 1.001:
				bad.append(name + " uv2")
				break
	check(n > 150 and bad.is_empty(), "%d parts load, light enough near and far %s" % [n, bad])
	_ceiling()
	var up := []
	for k in ["scooter", "scooter_far"]:
		var m := VehicleModels.mesh(k)
		var foot := m.get_aabb().position.y + 0.33
		if absf(foot) > 0.04:
			up.append("%s %.2f" % [k, foot])
	check(up.is_empty(), "the scooters' wheels touch the ground they are placed over %s" % [up])


## WP-238: under a temple's roof one sees its ceiling, boards that face down, nowhere the tiles' ribs (they came through the one sheet there was).
func _ceiling() -> void:
	for k in ["temple_roof", "temple_roof_far"]:
		var a := (StreetKit.part_mesh(k) as ArrayMesh).surface_get_arrays(0)
		var at : PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var out : PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		var of : PackedInt32Array = a[Mesh.ARRAY_INDEX]
		var bare := 0
		var looked := 0
		for ix in 23:
			for iz in 9:
				var p := Vector2(-4.4 + ix * 0.4 + 0.013, -2.2 + iz * 0.55 + 0.017)
				var low := INF
				var down := false
				for t in range(0, of.size(), 3):
					var q := [at[of[t]], at[of[t + 1]], at[of[t + 2]]]
					if maxf(maxf(q[0].x, q[1].x), q[2].x) < p.x or minf(minf(q[0].x, q[1].x), q[2].x) > p.x or maxf(maxf(q[0].z, q[1].z), q[2].z) < p.y or minf(minf(q[0].z, q[1].z), q[2].z) > p.y:
						continue
					var h = Geometry3D.ray_intersects_triangle(Vector3(p.x, -5.0, p.y), Vector3.UP, q[0], q[1], q[2])
					if h != null and h.y < low:
						low = h.y
						down = out[of[t]].y < -0.3
				looked += 1
				if !down:
					bare += 1
		check(looked == 207 and bare == 0, "%s: from below one sees its ceiling at all of %d points (%d without)" % [k, looked, bare])


func _signs() -> void:
	var sheet : Dictionary = JSON.parse_string(FileAccess.get_file_as_string(StreetKit.DIR + "signs.json"))
	var ids := {}
	var bad := []
	for s : Dictionary in sheet.signs:
		var r : Array = s.rect
		if ids.has(s.id) or r[0] < 0.0 or r[1] < 0.0 or r[0] + r[2] > 1.0001 or r[1] + r[3] > 1.0001 or float(s.w) <= 0.0 or float(s.h) <= 0.0:
			bad.append(s.id)
		ids[s.id] = true
	check(ids.size() >= 180 and bad.is_empty(), "%d signs, each once and within its sheet %s" % [ids.size(), bad])


## Four poles, a house behind two of them only, three and a half metres back.
func _wires() -> void:
	var place := Node3D.new()
	get_tree().root.add_child(place)
	var solid := MeshKit.new()
	var st := StreetKit.new(solid, 5)
	solid.box("concrete", Vector3(10.0, 5.0, 8.0), Vector3(32.0, 10.0, 8.0))
	st.side_line([Vector3(0, 0, 0.5), Vector3(20, 0, 0.5), Vector3(60, 0, 0.5), Vector3(80, 0, 0.5)], Vector3(0, 0, -1), true, 0.0)
	solid.build_into(place, "House", true, 1)
	st.build_into(place, "Wires")
	await wait_until(func(): return st.hung + st.loose > 0, 10.0)
	var drops := place.get_node_or_null(^"WiresDrops") as MeshInstance3D
	var box := drops.get_aabb() if drops else AABB()
	check(st.hung == 6 and st.loose == 6 and absf(box.end.z - 4.0) < 0.1 and box.end.x < 30.0, "%d wires end on the house (z %.2f), %d have none to go to and are not hung" % [st.hung, box.end.z, st.loose])
	place.queue_free()
