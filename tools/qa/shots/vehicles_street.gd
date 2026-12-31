extends "res://tools/qa/test_case.gd"
## The vehicles of WP-202 side by side in daylight (VEH_ONLY="sedan,bus" for some, VEH_NEAR=1 close by); pictures to /tmp/look/vehicles_N.jpg.
const ALL := [["car_paint_white", ""], ["car_paint_yellow", ""], ["police", ""], ["car_paint_red", ""], ["car_paint_silver", ""], ["black_metal", ""],
	["ambulance", ""], ["car_paint_blue", ""], ["car_paint_silver", "boot"], ["car_paint_white", "crash"], ["steel_brushed", "crash"], ["car_paint_red", "burnt"], ["lorry", ""], ["semi", ""], ["bus", ""]]

func run() -> void:
	var root := Node3D.new()
	get_tree().root.add_child(root)
	root.add_child((load("res://taipei101/scenes/parts/lighting.tscn") as PackedScene).instantiate())
	var g := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(300, 300)
	pm.material = load("res://taipei101/materials/asphalt.tres")
	g.mesh = pm
	root.add_child(g)
	var only := OS.get_environment("VEH_ONLY").split(",", false)
	var x := 0.0
	var spots := []
	for a in ALL:
		var type : String = VehicleModels.PAINT[a[0]][0] if VehicleModels.PAINT.has(a[0]) else a[0]
		if !only.is_empty() and !only.has(type) and !only.has(a[1]):
			continue
		var big : bool = type in ["lorry", "semi", "bus"]
		var colour := Color(0.45, 0.10, 0.07) if type == "semi" else Color(0.08, 0.22, 0.45) if type == "lorry" else Color(0.85, 0.86, 0.87)
		VehicleModels.leave(root, null, Transform3D(Basis(Vector3.UP, 0.0), Vector3(x, 0, 0)), a[0], a[1], colour)
		spots.append([x, big])
		x += 6.0 if big else 3.6
	for c in get_tree().root.find_children("*", "CanvasLayer", true, false):
		c.visible = false
	var cam := Camera3D.new()
	cam.fov = 50.0
	root.add_child(cam)
	cam.make_current()
	await frames(30)
	var n := 1
	var views := []
	if OS.get_environment("VEH_NEAR") != "":
		for s in spots:
			for side in [1.0, -1.0]:
				views.append([Vector3(s[0] + 2.2, 1.7, side * (9.0 if s[1] else 4.6)), Vector3(s[0], 0.8, 0)])
	else:
		var i := 0
		while i < spots.size():
			var m : float = (spots[i][0] + spots[mini(i + 3, spots.size() - 1)][0]) * 0.5
			var d := 15.0 if spots[mini(i + 3, spots.size() - 1)][1] else 11.0
			for side in [1.0, -1.0]:
				views.append([Vector3(m + 4.0 * side, 3.2, side * d), Vector3(m, 0.7, 0)])
			i += 4
	for v in views:
		cam.look_at_from_position(v[0], v[1])
		await frames(4)
		get_viewport().get_texture().get_image().save_jpg("/tmp/look/vehicles_%d.jpg" % n, 0.9)
		n += 1
	check(n > 1, "%d pictures" % (n - 1))
