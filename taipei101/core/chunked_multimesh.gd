class_name ChunkedMultiMesh
## Many copies of a mesh, drawn in square cells (WP-096 stage 1, D-165). A single MultiMesh over a whole city is
## culled and distance-faded as one: every copy is drawn whenever any is in view, and its visibility range is
## measured to the middle of the map. Split into cells of [param cell] m, each cell is culled by the camera and
## by its own distance; with [param far_mesh], copies are drawn in full only up to [param near_end] m and as
## the cheaper mesh from there to [param far_end] m (visibility ranges, no fade).

## Builds the cells under [param parent], named "<base>_<cx>_<cz>" (and "..._far"). [param colors]: per-copy
## colours (empty: none). Returns the near instances.
static func build(parent: Node, base: String, mesh: Mesh, xforms: Array, far_mesh: Mesh = null, near_end := 110.0,
		far_end := 600.0, cell := 60.0, colors: Array = [], shadow := GeometryInstance3D.SHADOW_CASTING_SETTING_OFF) -> Array[MultiMeshInstance3D]:
	var cells := {}
	for i in xforms.size():
		var o : Vector3 = (xforms[i] as Transform3D).origin
		var k := Vector2i(floori(o.x / cell), floori(o.z / cell))
		if !cells.has(k):
			cells[k] = []
		cells[k].append(i)
	var out : Array[MultiMeshInstance3D] = []
	for k in cells:
		var idx : Array = cells[k]
		var near := _mmi(mesh, xforms, idx, colors)
		near.name = "%s_%d_%d" % [base, k.x, k.y]
		near.visibility_range_end = near_end if far_mesh else far_end
		near.cast_shadow = shadow if far_mesh == null else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		RangeFade.mark(near)   # WP-190: fades on High
		parent.add_child(near)
		out.append(near)
		if far_mesh and shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:   # the simple one throws the shadow (0249, KI-078)
			var shade := _mmi(far_mesh, xforms, idx, colors)
			shade.name = near.name + "_shade"
			shade.visibility_range_end = near_end
			shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			parent.add_child(shade)
		if far_mesh:
			var far := _mmi(far_mesh, xforms, idx, colors)
			far.name = near.name + "_far"
			far.visibility_range_begin = near_end
			far.visibility_range_end = far_end
			far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			RangeFade.mark(far)
			parent.add_child(far)
	return out


static func _mmi(mesh: Mesh, xforms: Array, idx: Array, colors: Array) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = !colors.is_empty()
	mm.mesh = mesh
	mm.instance_count = idx.size()
	for j in idx.size():
		mm.set_instance_transform(j, xforms[idx[j]])
		if !colors.is_empty():
			mm.set_instance_color(j, colors[idx[j]])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	return mmi


## Several fields sharing cells (WP-096, D-165): [param fields] maps a key (a car colour) to its transforms;
## near each key keeps its own mesh ([param mesh_of].call(key)); far, every key of a cell is ONE MultiMesh of
## [param far_mesh] tinted per copy ([param far_color_of].call(key)): one draw call a cell instead of one a key.
static func build_fields(parent: Node, base: String, fields: Dictionary, mesh_of: Callable, far_mesh: Mesh,
		far_color_of: Callable, near_end := 90.0, far_end := 300.0, cell := 60.0) -> void:
	var cells := {}
	for key in fields:
		for x in fields[key]:
			var o : Vector3 = (x as Transform3D).origin
			var c := Vector2i(floori(o.x / cell), floori(o.z / cell))
			if !cells.has(c):
				cells[c] = {}
			if !cells[c].has(key):
				cells[c][key] = []
			cells[c][key].append(x)
	for c in cells:
		var far_x := []
		var far_c := []
		for key in cells[c]:
			var list : Array = cells[c][key]
			var idx := range(list.size())
			var near := _mmi(mesh_of.call(key), list, idx, [])
			near.name = "%s_%s_%d_%d" % [base, key, c.x, c.y]
			near.visibility_range_end = near_end
			RangeFade.mark(near)
			near.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			parent.add_child(near)
			far_x.append_array(list)
			for i in list.size():
				far_c.append(far_color_of.call(key))
		var far := _mmi(far_mesh, far_x, range(far_x.size()), far_c)
		far.name = "%s_far_%d_%d" % [base, c.x, c.y]
		far.visibility_range_begin = near_end
		far.visibility_range_end = far_end
		far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		RangeFade.mark(far)
		parent.add_child(far)
