extends "res://tools/qa/test_case.gd"
## Lists the kit's wall faces in a plane: FACE_SCRIPT (a district), FACE_AT "axis,value,sign" e.g. "x,-104,-1".
func run() -> void:
	var d : Node3D = (load(OS.get_environment("FACE_SCRIPT")) as GDScript).new()
	add_child(d)
	await frames(3)
	var q := OS.get_environment("FACE_AT").split(",")
	var ax := {"x": 0, "y": 1, "z": 2}[q[0]] as int
	for mi : MeshInstance3D in d.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null or !String(mi.name).contains("Walls"):
			continue
		for si in mi.mesh.get_surface_count():
			var a := mi.mesh.surface_get_arrays(si)
			var v : PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var n : PackedVector3Array = a[Mesh.ARRAY_NORMAL]
			var idx : PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] else PackedInt32Array(range(v.size()))
			for t in range(0, idx.size(), 3):
				var p := v[idx[t]]
				if absf(p[ax] - float(q[1])) < 0.03 and n[idx[t]][ax] * float(q[2]) > 0.9:
					print("FACE %s %.3f  %s %s %s" % [mi.mesh.surface_get_material(si).resource_name, p[ax], p.snapped(Vector3.ONE * 0.01), v[idx[t + 1]].snapped(Vector3.ONE * 0.01), v[idx[t + 2]].snapped(Vector3.ONE * 0.01)])
	check(true, "listed")
