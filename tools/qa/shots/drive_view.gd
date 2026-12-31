extends "res://tools/qa/test_case.gd"
## The vehicles the player drives and the rubbish truck (WP-202): outside, and from the driver's eye. /tmp/look/drive_N.jpg.
func run() -> void:
	var root := Node3D.new()
	get_tree().root.add_child(root)
	root.add_child((load("res://taipei101/scenes/parts/lighting.tscn") as PackedScene).instantiate())
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	cs.shape = WorldBoundaryShape3D.new()
	body.add_child(cs)
	var g := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(300, 300)
	pm.material = load("res://taipei101/materials/asphalt.tres")
	g.mesh = pm
	body.add_child(g)
	root.add_child(body)
	var cars := []
	for i in 2:
		var c := DrivableCar.new()
		c.body_kind = [&"sedan", &"delivery"][i]
		c.position = Vector3(i * 6.0, 1.0, 0)
		root.add_child(c)
		cars.append(c)
	var t := GarbageTruck.new()
	root.add_child(t)
	t.set_process(false)
	t.position = Vector3(15, 0, 0)
	VehicleModels.leave(root, null, Transform3D(Basis(Vector3.UP, 0.4), Vector3(1.5, 0, 14)), "car_paint_yellow")
	for c in get_tree().root.find_children("*", "CanvasLayer", true, false):
		c.visible = false
	var cam := Camera3D.new()
	cam.fov = 70.0
	cam.near = 0.05
	root.add_child(cam)
	cam.make_current()
	await seconds(2.0)
	var n := 1
	var views := [[Vector3(3.6, 1.7, 4.2), Vector3(0, 0.8, 0)], [Vector3(2.8, 1.9, -5.2), Vector3(0.3, 0.8, 0)], [Vector3(9.2, 1.8, 5.0), Vector3(6, 1.1, 0)], [Vector3(17, 2.2, 6.5), Vector3(15, 1.4, 0)], [Vector3(9.5, 2.0, 4.5), Vector3(14, 1.4, 0)]]
	for i in 2:
		var c : DrivableCar = cars[i]
		var eye := c.global_transform * c.seat
		views.append([eye, eye + Vector3(-0.05, -0.10, 1.0)])
	var k := 0
	for v in views:
		k += 1
		for i in 2:
			(cars[i] as DrivableCar)._cockpit.visible = k > 5
		cam.look_at_from_position(v[0], v[1])
		await frames(4)
		get_viewport().get_texture().get_image().save_jpg("/tmp/look/drive_%d.jpg" % n, 0.9)
		n += 1
	check(true, "%d pictures" % (n - 1))
