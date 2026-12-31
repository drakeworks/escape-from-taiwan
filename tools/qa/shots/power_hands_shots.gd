extends Node3D
## Pictures of Zhen's hands in the powers' moves (WP-218), alone before a plain street-like ground: one sheet per move.
## Args: <out.png> <move> <columns> <times...>; the things of the move are in his hands.
## godot --path . --resolution 640x360 res://tools/qa/shots/power_hands_shots.tscn -- /tmp/x.png slipper_raise 4 0.1 0.3 0.5 0.7


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.46, 0.53, 0.60)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.62, 0.68, 0.78)
	env.environment.ambient_light_energy = 0.55
	env.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, 35, 0)
	sun.light_energy = 1.3
	add_child(sun)
	var floor_ := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(60, 60)
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.32, 0.32, 0.33)
	pm.material = gm
	floor_.mesh = pm
	add_child(floor_)
	var cam := Camera3D.new()
	cam.position.y = 1.65
	cam.fov = 75.0
	cam.near = 0.05
	add_child(cam)
	var hands := PowerHands.new()
	cam.add_child(hands)
	await get_tree().process_frame
	var move := StringName(a[1])
	var cols := int(a[2])
	var shots : Array[Image] = []
	hands.play(move)
	hands.set_process(false)
	if move.begins_with("slipper") and move != &"slipper_follow" and move != &"slipper_reach":
		hands.hold(PowerThings.model("slipper", true), PowerHands.SLIPPER)
	elif move.begins_with("stool"):
		hands.carry(PowerThings.model("stool", true))
	elif move == &"hive_light":
		hands.hold(PowerThings.incense(true), PowerHands.INCENSE)
	for k in range(3, a.size()):
		var at := a[k]
		if at.begins_with("s"):
			hands.swing = float(at.substr(1))
		hands.t = float(at) if !at.begins_with("s") else 1.0
		hands._pose(hands.t)
		if OS.has_environment("ROUND"):      # ROUND="0,90,180": as a thing in the world, seen from round about (degrees)
			for mi : MeshInstance3D in hands.find_children("*", "MeshInstance3D", true, false):
				for i in mi.mesh.get_surface_count():
					if mi.get_active_material(i) is ShaderMaterial:
						(mi.get_active_material(i) as ShaderMaterial).set_shader_parameter(&"in_hand", 0.0)
			var mid := hands.global_transform * hands.hand(1).origin + hands.global_basis * hands.hand(1).basis * Vector3(0, 0, -0.06)
			var eye := Camera3D.new()
			eye.fov = 30.0
			eye.near = 0.01
			add_child(eye)
			eye.make_current()
			for y in OS.get_environment("ROUND").split(","):
				var d := Vector3(sin(deg_to_rad(float(y))), 0.25, cos(deg_to_rad(float(y)))).normalized()
				eye.global_position = mid + d * 0.55
				eye.look_at(mid)
				for i in 2:
					await get_tree().process_frame
				await RenderingServer.frame_post_draw
				shots.append(get_viewport().get_texture().get_image())
			continue
		for i in 2:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		shots.append(get_viewport().get_texture().get_image())
	var w := shots[0].get_width()
	var h := shots[0].get_height()
	var sheet := Image.create(w * cols, h * int(ceil(shots.size() / float(cols))), false, shots[0].get_format())
	for i in shots.size():
		sheet.blit_rect(shots[i], Rect2i(0, 0, w, h), Vector2i(i % cols * w, i / cols * h))
	sheet.save_png(a[0])
	get_tree().quit()
