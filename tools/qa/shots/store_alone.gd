extends Node3D
## One store by itself in daylight, from four corners and from above (WP-221). Args: <out.jpg> <layout> [night]
## godot --path . --resolution 960x540 res://tools/qa/shots/store_alone.tscn -- /tmp/x.jpg famiway_suburban


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var light := (load("res://taipei101/scenes/parts/lighting.tscn") as PackedScene).instantiate()
	add_child(light)
	if a.size() > 2:
		light.call("set_time_of_day", 21.0)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(90, 90)
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.25, 0.25, 0.25)
	pm.material = gm
	ground.mesh = pm
	add_child(ground)
	var l := load("res://game/world/stores/layouts/%s.tres" % a[1]) as StoreLayout
	var store := StoreBuilder.build(l, null, true)
	add_child(store)
	var cam := Camera3D.new()
	cam.fov = 55.0
	add_child(cam)
	cam.make_current()
	var d := l.depth
	var mid := Vector3(0, 1.8, -d * 0.5)
	var shots : Array[Image] = []
	for p in [Vector3(12, 2.2, 9), Vector3(-15, 2.2, 6), Vector3(13, 2.2, -d - 9), Vector3(-12, 2.2, -d - 8), Vector3(9, 11, -d - 8), Vector3(3, 1.7, -d - 5)]:
		cam.position = p
		cam.look_at(mid if p.z != -d - 5 else Vector3(0, 1.8, -d))
		for i in 14:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		shots.append(get_viewport().get_texture().get_image())
	var w := shots[0].get_width()
	var h := shots[0].get_height()
	var sheet := Image.create(w * 2, h * 3, false, shots[0].get_format())
	for i in shots.size():
		sheet.blit_rect(shots[i], Rect2i(0, 0, w, h), Vector2i(i % 2 * w, i / 2 * h))
	sheet.save_jpg(a[0], 0.88)
	get_tree().quit()
