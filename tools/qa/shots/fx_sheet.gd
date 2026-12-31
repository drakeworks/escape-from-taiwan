extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 500
## WP-206: the effects, each some frames after it began, before a tiled wall on a concrete floor (run with --fixed-fps 60). FX_HOUR, FX_ONLY.
## Pictures to /tmp/look/fx_N.jpg.
var n := 1
var cam : Camera3D


func _shot(what: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("/tmp/look/fx_%d.jpg" % n, 0.92)
	print("picture %d %s" % [n, what])
	n += 1


func run() -> void:
	var root := Node3D.new()
	get_tree().root.add_child(root)
	get_tree().current_scene = root
	var light := (load("res://taipei101/scenes/parts/lighting.tscn") as PackedScene).instantiate()
	root.add_child(light)
	if OS.get_environment("FX_HOUR") != "":
		light.call("set_time_of_day", float(OS.get_environment("FX_HOUR")))
	var kit := MeshKit.new()
	kit.set_material("w", StreetKit.wall_material("plaster"))
	kit.set_material("f", StreetKit.pavement())
	kit.solid_box("w", Vector3(0, 2, -1.6), Vector3(12, 4, 0.2))
	kit.box("w", Vector3(0, 2, -1.6), Vector3(12, 4, 0.2))
	kit.solid_box("f", Vector3(0, -0.1, 0), Vector3(12, 0.2, 12))
	kit.box("f", Vector3(0, -0.1, 0), Vector3(12, 0.2, 12))
	kit.build_into(root, "Room", true, 1)
	for c in get_tree().root.find_children("*", "CanvasLayer", true, false):
		c.visible = false
	cam = Camera3D.new()
	cam.fov = 50.0
	root.add_child(cam)
	cam.position = Vector3(0.75, 1.45, 0.75)
	cam.look_at(Vector3(0, 0.98, -0.9))
	cam.make_current()
	await frames(20)
	var only := OS.get_environment("FX_ONLY").split(",", false)
	var tree := get_tree()
	for kind : String in ["blood", "sparks", "dust", "splinters", "splash", "dirt", "shards"]:
		if !only.is_empty() and !only.has(kind):
			continue
		var fwd := Vector3(0.1, 0.15, -1) if kind == "blood" else Vector3(0.1, 0.35, 1)
		ImpactFx.burst(tree, Vector3(0, 1.1, -0.4 if kind == "blood" else -1.45), fwd, StringName(kind))
		if kind == "blood":
			for k in 3:
				ImpactFx.mark(tree, Vector3(-0.7 + k * 0.8, 0.0, -0.6 + 0.5 * (k % 2)), Vector3.UP, &"blood", 0.8)
				ImpactFx.mark(tree, Vector3(-0.9 + k * 0.85, 1.25, -1.5), Vector3.BACK, &"spatter", 0.9)
			ImpactFx.mark(tree, Vector3(1.3, 0.0, 0.4), Vector3.UP, &"pool", 1.0)
		else:
			ImpactFx.mark(tree, Vector3(0, 1.1, -1.5), Vector3.BACK, ImpactFx.HOLES.get(StringName(kind), &"hole"), 0.16)
		await frames(4)
		await _shot(kind + " at 4")
		await frames(10)
		await _shot(kind + " at 14")
		await frames(70)
	for kind : StringName in GunFx.KINDS:
		if !only.is_empty() and !only.has(String(kind)):
			continue
		var who := Node3D.new()
		root.add_child(who)
		GunFx.of(who, kind).shot(Vector3(-0.05, 1.15, -0.35), Vector3(0.85, 0.05, -0.35))
		await frames(1)
		await _shot(String(kind))
		await frames(14)
		await _shot(String(kind) + " at 15")
		await frames(60)
	check(n > 1, "%d pictures" % (n - 1))
