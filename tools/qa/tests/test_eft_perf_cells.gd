extends "res://tools/qa/test_case.gd"
## WP-096 stage 1 (D-165): Taipei's copied props drawn in cells.
## - ChunkedMultiMesh.build_fields (synthetic): copies split into cells; each key's full mesh to the near range;
##   every key of a cell in ONE far MultiMesh of the tinted box, with per-copy colours (seen in the pictures:
##   the headless renderer keeps no instance colours); no copy lost or doubled.
## - The far car takes the copy's colour on its paint (WP-202).
## - In Taipei (outbreak): Life's parked cars and the dressing's abandoned cars in cells (near 90 m, far 300 m),
##   every car of the old fields still there; the site's trees in cells, full only near by (T101SiteBuilder.PROP_CHUNK, PROP_NEAR).

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"


func _count(nodes: Array) -> int:
	var n := 0
	for m in nodes:
		n += (m as MultiMeshInstance3D).multimesh.instance_count
	return n


func run() -> void:
	# Synthetic.
	var root := Node3D.new()
	get_tree().root.add_child(root)
	var fields := {"car_paint_red": [], "car_paint_blue": []}
	for i in 40:
		fields["car_paint_red" if i % 2 == 0 else "car_paint_blue"].append(Transform3D(Basis.IDENTITY, Vector3(i * 7.0, 0, (i % 5) * 20.0)))
	ChunkedMultiMesh.build_fields(root, "T", fields, T101Parking.car_mesh, T101Parking.tinted_box_car_mesh(), T101Parking.paint_colour)
	var near := root.get_children().filter(func(n): return !String(n.name).begins_with("T_far"))
	var far := root.get_children().filter(func(n): return String(n.name).begins_with("T_far"))
	var cells := {}
	for i in 40:
		cells[Vector2i(floori(i * 7.0 / 60.0), floori((i % 5) * 20.0 / 60.0))] = true
	var colours_ok := true
	for f in far:
		var mm := (f as MultiMeshInstance3D).multimesh
		colours_ok = colours_ok and mm.use_colors and f.visibility_range_begin == 90.0 and f.visibility_range_end == 300.0
		# (Instance colours are not kept by the headless dummy renderer: the picture check shows them.)
	check(far.size() == cells.size() and _count(near) == 40 and _count(far) == 40 and colours_ok and near.all(func(n): return n.visibility_range_end == 90.0),
		"40 copies in %d cells: %d near instances (one per colour a cell), %d far (one a cell, coloured per copy), none lost" % [cells.size(), near.size(), far.size()])
	root.free()

	var tb := T101Parking.tinted_box_car_mesh()   # WP-202: the far sedan, one draw, painted by its shader with each copy's colour
	var paint := tb.surface_get_material(0) as ShaderMaterial
	check(tb.get_surface_count() == 1 and paint != null and bool(paint.get_shader_parameter("by_copy")), "the far car: one draw, its paint takes the copy's colour")

	# Taipei.
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(TAIPEI)
	var region := await wait_for_scene("TaipeiRegion", 90.0)
	await frames(20)
	var life := region.find_child("Life", true, false)
	var dress := region.find_child("OutbreakDressing", true, false) as TaipeiOutbreakDressing
	var p_near := life.get_children().filter(func(n): return n is MultiMeshInstance3D and String(n.name).begins_with("Parked_") and !String(n.name).begins_with("Parked_far"))
	var p_far := life.get_children().filter(func(n): return n is MultiMeshInstance3D and String(n.name).begins_with("Parked_far"))
	var a_near := dress.get_children().filter(func(n): return n is MultiMeshInstance3D and String(n.name).begins_with("Abandoned_") and !String(n.name).begins_with("Abandoned_far"))
	var a_far := dress.get_children().filter(func(n): return n is MultiMeshInstance3D and String(n.name).begins_with("Abandoned_far"))
	check(_count(p_near) == _count(p_far) and _count(p_near) > 100 and p_far.size() > 10 and _count(a_near) == dress.car_transforms.size() and _count(a_far) == _count(a_near),
		"Taipei: %d parked cars in %d cells, %d abandoned cars in %d cells, near and far alike" % [_count(p_near), p_far.size(), _count(a_near), a_far.size()])
	var trees := region.find_child("Trees", true, false)
	var t_near := trees.get_children().filter(func(n): return String(n.name).ends_with("_near"))
	var ranges_ok := t_near.all(func(n): return n.visibility_range_end == T101SiteBuilder.PROP_NEAR["Trees"])
	check(t_near.size() > 0 and ranges_ok and T101SiteBuilder.PROP_CHUNK["Trees"] <= 120.0 and T101SiteBuilder.PROP_NEAR["Trees"] <= 120.0, "the site's trees: %d cells of %d m, full to %d m" % [t_near.size(), T101SiteBuilder.PROP_CHUNK["Trees"], T101SiteBuilder.PROP_NEAR["Trees"]])
	# KI-078: the shadows' reach is looked after, and no occluder is so large that the engine's worker threads could wait for each other.
	var reach := region.get_node_or_null("DrawReach") as DrawReach
	var occ := region.find_children("*", "OccluderInstance3D", true, false)
	var most := 0
	for o : OccluderInstance3D in occ:
		if o.occluder is ArrayOccluder3D:
			most = maxi(most, (o.occluder as ArrayOccluder3D).vertices.size())
	check(reach != null and reach.counted > 1000 and occ.size() > 100 and most > 0 and most <= 1024, "%d things' shadows end where they are not worth it; %d occluders, the largest of %d corners" % [reach.counted if reach else 0, occ.size(), most])
