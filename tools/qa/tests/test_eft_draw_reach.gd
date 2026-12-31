extends "res://tools/qa/test_case.gd"
## KI-078 (checkpoint 0249): what is not worth drawing is not drawn.
## - DrawReach: a low thing throws the sun's shadow only near by, a tall one from farther; what is indoors or under the ground throws
##   none and has an end to its distance; a thing of many materials throws one shape's shadow; people are never culled as hidden.
## - MeshKit.hides: large opaque boxes become occluders a little smaller than they are drawn, no glass, nothing small, and never more
##   corners in one than the engine can move without its worker threads (more locked the game up while loading).
## - StreetKit: a part's drawings (full, simple, joined with its cell's) follow on from each other without a gap or an overlap.


func _box(parent: Node, at: Vector3, size: Vector3, materials := 1) -> MeshInstance3D:
	var mesh := ArrayMesh.new()
	for i in materials:
		var b := BoxMesh.new()
		b.size = size
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b.get_mesh_arrays())
		mesh.surface_set_material(i, StandardMaterial3D.new())
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	parent.add_child(mi)
	mi.global_position = at
	return mi


func run() -> void:
	const OFF := GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	const ON := GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var root := Node3D.new()
	get_tree().root.add_child(root)
	var inside := Node3D.new()
	inside.name = "Interiors"
	root.add_child(inside)
	var tin := _box(root, Vector3(100, 0.5, 0), Vector3.ONE)
	var near_tin := _box(root, Vector3(20, 0.5, 0), Vector3.ONE)
	var house := _box(root, Vector3(0, 5, 150), Vector3(10, 10, 10))
	var bed := _box(inside, Vector3(5, 0.5, 5), Vector3.ONE)
	var cellar := _box(root, Vector3(0, -4, 0), Vector3(4, 2, 4))
	var ornate := _box(root, Vector3(0, 5, -20), Vector3(10, 10, 10), 6)
	var person := _box(root, Vector3(3, 1, 3), Vector3(0.5, 1.8, 0.5))
	person.skin = Skin.new()
	var reach := DrawReach.attach(root)
	reach.look(Vector3.ZERO, 100)
	check(tin.cast_shadow == OFF and near_tin.cast_shadow == ON and house.cast_shadow == ON, "a tin throws a shadow at 20 m and none at 100 m, a house at 150 m")
	reach.look(Vector3(100, 0, 20), 100)
	check(tin.cast_shadow == ON and near_tin.cast_shadow == OFF, "and the other way round once one has walked there")
	check(bed.cast_shadow == OFF and bed.visibility_range_end > 100.0 and cellar.cast_shadow == OFF and cellar.visibility_range_end > 100.0, "indoors and under the ground: no sun, an end to the distance")
	var one := ornate.get_node_or_null("OneShadow") as MeshInstance3D
	check(ornate.cast_shadow == OFF and one != null and one.mesh.get_surface_count() == 1 and one.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY, "six materials, one shape for the shadow")
	check(person.ignore_occlusion_culling and !house.ignore_occlusion_culling, "a person is drawn even at a wall's very edge")
	var late := _box(root, Vector3(300, 0.5, 0), Vector3.ONE)
	await frames(3)
	reach.look(Vector3.ZERO, 100)
	check(late.cast_shadow == OFF, "what is added later is looked after too")
	root.free()

	# What walls hide.
	var kit := MeshKit.new()
	kit.hides = true
	kit.set_material("stone", StandardMaterial3D.new())
	var glass := StandardMaterial3D.new()
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	kit.set_material("glass", glass)
	for i in 230:
		kit.box("stone", Vector3(i * 10.0, 5, 0), Vector3(8, 10, 0.3))
	kit.box("glass", Vector3(0, 5, 50), Vector3(8, 10, 0.3))
	kit.box("stone", Vector3(0, 0.5, 80), Vector3(1, 1, 1))
	var place := Node3D.new()
	get_tree().root.add_child(place)
	var mi := kit.build_into(place, "Walls", false)
	var occ := mi.find_children("*", "OccluderInstance3D", true, false)
	var corners := 0
	var most := 0
	var fits := true
	for o : OccluderInstance3D in occ:
		var v := (o.occluder as ArrayOccluder3D).vertices
		corners += v.size()
		most = maxi(most, v.size())
		for p in v:
			fits = fits and p.z > -0.15 and p.z < 0.15 and p.y > 0.0 and p.y < 10.0
	check(corners == 230 * 8 and fits, "230 walls hide what is behind them, each a little smaller than drawn; the glass and the small box hide nothing")
	check(occ.size() == 3 and most <= 1024, "in %d pieces of at most %d corners" % [occ.size(), most])
	place.free()

	# One part's drawings, from near to far.
	var street := StreetKit.new()
	for i in 6:
		street.part("cart_fruit", Transform3D(Basis.IDENTITY, Vector3(i * 9.0, 0, 0)))
		street.part("ac_split", Transform3D(Basis.IDENTITY, Vector3(i * 9.0, 4, 0)))
	var lane := Node3D.new()
	get_tree().root.add_child(lane)
	street.build_into(lane, "T")
	var joins := true
	var said := PackedStringArray()
	for name : String in ["cart_fruit", "ac_split"]:
		var bands := []
		for n in lane.get_children():
			var id := String(n.name)
			if n is MultiMeshInstance3D and !id.contains("_shade") and (id.begins_with("T_%s_" % name) or id.begins_with("T_Joined")) and id.ends_with("_0_0"):
				bands.append([n.visibility_range_begin, n.visibility_range_end, n.custom_aabb])
		bands.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		joins = joins and bands.size() >= 2 and bands[0][0] == 0.0
		for i in range(1, bands.size()):
			joins = joins and bands[i][0] == bands[i - 1][1] and bands[i][2] == bands[0][2]
		said.append("%s %s" % [name, " ".join(bands.map(func(b: Array) -> String: return "%d-%d m" % [b[0], b[1]]))])
	check(joins, "its drawings follow on, measured from one middle: " + ", ".join(said))
	lane.free()
