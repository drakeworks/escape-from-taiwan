extends "res://tools/qa/test_case.gd"
## Taipei 101's top floors (KI-089 to KI-093): what the stranded visitors left stands in nothing else and in no way, one can walk from the lifts to the stairs and
## to the guard's radio, the glass is clear, the ball's lamps are soft, signs without a font of their own can write Chinese.

const WAYS := {
	88: [Vector2(-1.7, 13.0), Vector2(-18.8, 5.0), Vector2(4.0, 9.4), Vector2(0.0, -13.0), Vector2(13.0, 0.0), Vector2(-15.6, 13.4), Vector2(14.6, 14.6)],
	89: [Vector2(1.7, 13.2), Vector2(12.0, 13.4), Vector2(-18.8, -5.0), Vector2(0.0, -13.0), Vector2(-14.0, -10.0), Vector2(-13.2, 14.6), Vector2(14.2, -15.2)],
	101: [Vector2(-7.8, -7.4), Vector2(1.95, 4.6), Vector2(-1.2, 5.4), Vector2(7.0, 7.4), Vector2(6.8, -6.9)],
}


func _footprint(t: Array) -> PackedVector2Array:
	var box := T101Stranded.box_of(t[0]).grow(-0.02)
	var b := Basis(Vector3.UP, deg_to_rad(t[3]))
	var out := PackedVector2Array()
	for c : Vector2 in [Vector2(box.position.x, box.position.z), Vector2(box.end.x, box.position.z), Vector2(box.end.x, box.end.z), Vector2(box.position.x, box.end.z)]:
		var p := b * Vector3(c.x, 0, c.y)
		out.append(Vector2(t[1] + p.x, t[2] + p.z))
	return out


func run() -> void:
	T101UpperFloors.register(T101TowerFloor.zone_builders)
	var world := Node3D.new()
	get_tree().root.add_child(world)
	for f : int in T101Stranded.THINGS:
		T101Stranded.register(false)
		var bare := T101TowerFloor.build(f)
		world.add_child(bare)
		await get_tree().physics_frame
		await get_tree().physics_frame
		var y := T101Spec.elevation(f)
		var edge := T101Plan.outline(T101Spec.floor_half_width(f), T101TowerFloor.FACADE_INSET)
		var solid := []
		var wrong := []
		for t : Array in T101Stranded.THINGS[f]:
			var foot := _footprint(t)
			for c in foot:
				if !Geometry2D.is_point_in_polygon(c, edge):
					wrong.append("%s (%.1f, %.1f) out of the floor" % [t[0], t[1], t[2]])
					break
			if !t[4]:
				continue
			for k : Rect2 in T101Stranded.KEEP[f]:
				if !Geometry2D.intersect_polygons(foot, PackedVector2Array([k.position, Vector2(k.end.x, k.position.y), k.end, Vector2(k.position.x, k.end.y)])).is_empty():
					wrong.append("%s (%.1f, %.1f) in the way %s" % [t[0], t[1], t[2], k])
			for s : Array in solid:
				if !Geometry2D.intersect_polygons(foot, s[1]).is_empty():
					wrong.append("%s (%.1f, %.1f) in %s" % [t[0], t[1], t[2], s[0]])
			solid.append([t[0], foot])
			var box := T101Stranded.box_of(t[0]).grow(-0.03)
			var q := PhysicsShapeQueryParameters3D.new()
			var sh := BoxShape3D.new()
			var high := maxf(box.end.y, 0.2)
			sh.size = Vector3(box.size.x, high - 0.08, box.size.z)
			q.shape = sh
			var b := Basis(Vector3.UP, deg_to_rad(t[3]))
			q.transform = Transform3D(b, Vector3(t[1], y + 0.06 + high * 0.5, t[2]) + b * Vector3(box.get_center().x, 0, box.get_center().z))
			q.collision_mask = 0xFFFFFFFF
			if !world.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty():
				wrong.append("%s (%.1f, %.1f) stands in the building's own" % [t[0], t[1], t[2]])
		check(wrong.is_empty(), "%dF: %d things, none in another, in the building or in a way %s" % [f, T101Stranded.THINGS[f].size(), wrong])
		bare.queue_free()
		await frames(2)

		T101Stranded.register()
		var full := T101TowerFloor.build(f)
		world.add_child(full)
		await get_tree().physics_frame
		T101FloorNav.use_cache = false
		var nav := T101FloorNav.attach(full, f)
		await wait_until(func() -> bool: return nav.is_baked, 40.0)
		for i in 6:
			await get_tree().physics_frame
		var map := world.get_world_3d().navigation_map
		var stuck := []
		var from : Vector2 = WAYS[f][0]
		for to : Vector2 in WAYS[f]:
			var path := NavigationServer3D.map_get_path(map, Vector3(from.x, y + 0.2, from.y), Vector3(to.x, y + 0.2, to.y), true)
			var end := path[path.size() - 1] if !path.is_empty() else Vector3.INF
			if Vector2(end.x - to.x, end.z - to.y).length() > 0.6:
				stuck.append([to, end])
		check(nav.is_baked and stuck.is_empty(), "%dF: one can walk from the lift to every place on it %s" % [f, stuck])
		T101FloorNav.use_cache = true
		full.queue_free()
		await frames(2)
	T101Stranded.register(false)

	var glass := T101Materials.get_material("glass_clear") as ShaderMaterial
	check(glass != null and glass.shader.resource_path.ends_with("t101_glass_clear.gdshader"), "clear glass is the clear glass (not a pale body)")
	var pane := MeshInstance3D.new()
	var both := ArrayMesh.new()
	for m : Material in [T101Materials.get_material("concrete"), glass]:
		both.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, BoxMesh.new().get_mesh_arrays())
		both.surface_set_material(both.get_surface_count() - 1, m)
	pane.mesh = both
	world.add_child(pane)
	var shade := DrawReach._one_shadow(pane)
	check(shade != null and (shade.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() == 36, "clear glass casts no shadow in a building's one shadow")
	if shade:
		shade.free()
	var damper := T101Damper.new()
	world.add_child(damper)
	var spots := damper.find_children("*", "SpotLight3D", true, false)
	check(spots.size() == 8 and spots.all(func(s: SpotLight3D) -> bool: return s.light_specular <= 0.2 and s.spot_angle >= 30.0), "the ball's %d lamps are wide and draw no stripes" % spots.size())
	var own := ThemeDB.get_default_theme().default_font
	check(own.fallbacks.any(func(x: Font) -> bool: return x.resource_path.ends_with("NotoSansTC-Bold-signage.otf")), "a sign without a font of its own has the game's Chinese characters")
	world.queue_free()
	await frames(2)
