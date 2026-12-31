extends Node3D
## WP-234: faces from near, with the mouth in each of its shapes:
##   godot --path . --resolution 1600x900 res://tools/qa/visual/mouth_shots.tscn -- <out dir> [who,who...] [letters, or raw:open=1,bare=.5] [front|side|low]
## One picture a person and a side: the letters beside each other.

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var out : String = a[0]
	var who : PackedStringArray = (a[1] if a.size() > 1 else "kao,dr_lin,captain_chen,zhen").split(",")
	var letters : String = a[2] if a.size() > 2 else "XABCDEFGH"
	var sides : PackedStringArray = (a[3] if a.size() > 3 else "front,side").split(",")
	DirAccess.make_dir_recursive_absolute(out)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.32, 0.35, 0.38)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.75, 0.8, 0.9)
	env.environment.ambient_light_energy = 0.55
	env.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment.ssao_enabled = true
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, 152, 0)
	sun.light_energy = 1.5
	sun.shadow_enabled = true
	add_child(sun)
	var cam := Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.near = 0.02
	for w in who:
		var row := []
		for i in letters.length():
			var s := (load("res://assets/people/%s.gltf" % w) as PackedScene).instantiate() as Node3D
			add_child(s)
			s.position.x = i * 1.6
			var f := s.find_child("Face", true, false) as MeshInstance3D
			var t := s.find_child("Teeth", true, false) as MeshInstance3D
			for mi : MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false):          # the hair as the game draws it
				for k in mi.mesh.get_surface_count():
					var hm := mi.mesh.surface_get_material(k) as StandardMaterial3D
					if hm and hm.resource_name == "Strands":
						mi.set_surface_override_material(k, HumanoidVisual.hair_like(hm))
			var sh : Dictionary = LipSync.SHAPES[letters[i]]
			for mi : MeshInstance3D in [f, t]:
				for n : StringName in sh:
					mi.set_blend_shape_value(mi.find_blend_shape_by_name(n), sh[n])
			t.visible = !sh.is_empty()
			row.append(s)
		for side in sides:
			var pics : Array[Image] = []
			for s : Node3D in row:
				var sk := s.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
				var h := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Head")).origin + Vector3(0, -0.005, 0.05)
				cam.fov = 24.0
				cam.global_position = h + {"front": Vector3(0.05, 0.0, 0.75), "side": Vector3(0.62, 0.02, 0.42), "low": Vector3(-0.2, -0.22, 0.68), "talk": Vector3(0.15, 0.05, 1.5), "near": Vector3(0.04, -0.03, 0.36)}[side]
				cam.look_at(h)
				for k in 4:
					await get_tree().process_frame
				await RenderingServer.frame_post_draw
				var im := get_viewport().get_texture().get_image()
				var q := mini(im.get_width(), im.get_height())
				im = im.get_region(Rect2i((im.get_width() - q) / 2, (im.get_height() - q) / 2, q, q))
				im.resize(640, 640, Image.INTERPOLATE_LANCZOS)
				im.convert(Image.FORMAT_RGB8)
				pics.append(im)
			var cols := mini(pics.size(), 5)
			var sheet := Image.create(640 * cols, 640 * ceili(pics.size() / float(cols)), false, Image.FORMAT_RGB8)
			for i in pics.size():
				sheet.blit_rect(pics[i], Rect2i(0, 0, 640, 640), Vector2i(i % cols, i / cols) * 640)
			sheet.save_jpg("%s/%s_%s.jpg" % [out, w, side], 0.92)
			print("SHOT %s %s" % [w, side])
		for s : Node in row:
			s.queue_free()
	get_tree().quit()
