extends Node3D
## WP-235: skirts, coats and hair on the move, each person twice: with the swing (left) and without (right). They stand, walk, turn round, run and stop.
##   bash tools/qa/visual/quietly.sh <godot> --audio-driver Dummy --fixed-fps 60 --resolution 1000x700 --path . res://tools/qa/visual/swing_film.tscn -- <out dir> who,who [side|back|front|quarter,...] [every n-th frame] [walk,run clips: walk,run]
## Prints how far the hems went, whether they rest at the end, and how long a body takes (ms).
const PLAN := [["idle", 0.8, 0.0, 0.0], ["walk", 2.0, 1.35, 0.0], ["walk", 0.7, 0.9, 1.0], ["run", 1.4, 3.6, 0.0], ["idle", 2.2, 0.0, 0.0]]      # clip, seconds, metres a second, half turns

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var hands := preload("res://tools/qa/visual/hands_off.gd").new()
	hands.size = Vector2i(1000, 700)
	get_tree().root.add_child.call_deferred(hands)
	DirAccess.make_dir_recursive_absolute(a[0])
	var sides : PackedStringArray = (a[2] if a.size() > 2 else "quarter").split(",")
	var every := int(a[3]) if a.size() > 3 else 6
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.32, 0.35, 0.38)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.75, 0.8, 0.9)
	env.environment.ambient_light_energy = 0.55
	env.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, 152, 0)
	sun.light_energy = 1.5
	sun.shadow_enabled = true
	add_child(sun)
	var cam := Camera3D.new()
	cam.fov = 30.0
	add_child(cam)
	cam.current = true
	for who in a[1].split(","):
		for side in sides:
			var pair : Array[HumanoidVisual] = []
			for i in 2:
				var v := HumanoidVisual.new()
				v.catalog_id = _id(who)
				add_child(v)
				if v.swing:
					v.swing.on = i == 0
				pair.append(v)
			var n := 0
			var far := 0.0
			var at := Vector3.ZERO
			var yaw := 0.0
			var took := 0
			var ran := 0
			for p in PLAN:
				for v in pair:
					v.play(StringName(p[0]), 0.2)
				for f in int(float(p[1]) * 60.0):
					yaw += PI * float(p[3]) / (float(p[1]) * 60.0)
					var ahead := Vector3.BACK.rotated(Vector3.UP, yaw)          # (a model looks to its +Z)
					at += ahead * float(p[2]) / 60.0
					var right := Vector3.RIGHT
					for i in 2:
						pair[i].global_position = at + right * (0.55 if i == 0 else -0.55)
						pair[i].rotation.y = yaw
					var c : Vector3 = {"side": Vector3(4.6, 0.2, 0), "back": Vector3(0, 0.2, -4.6), "front": Vector3(0, 0.2, 4.6), "quarter": Vector3(-1.6, 0.35, -4.3)}[side]
					cam.global_position = at + Vector3(0, 0.95, 0) + c
					cam.look_at(at + Vector3(0, 0.95, 0))
					await get_tree().process_frame
					if pair[0].swing:
						far = maxf(far, pair[0].swing.away())
						if ran < 200:
							var t := Time.get_ticks_usec()
							pair[1].swing.place(1.0 / 60.0, true)
							took += Time.get_ticks_usec() - t
							ran += 1
							pair[1].swing.place(1.0 / 60.0, false)
					if n % every == 0:
						await RenderingServer.frame_post_draw
						get_viewport().get_texture().get_image().save_jpg("%s/%s_%s_%03d_%s.jpg" % [a[0], who, side, n / every, p[0]], 0.9)
					n += 1
			print("SWING %s %s: farthest %.3f m, at the end %.4f m, %.3f ms a body" % [who, side, far, pair[0].swing.away() if pair[0].swing else -1.0, took / 1000.0 / maxi(ran, 1)])
			for v in pair:
				v.queue_free()
			await get_tree().process_frame
	get_tree().quit()


static func _id(who: String) -> StringName:
	var t := FileAccess.get_file_as_string("res://game/assets/asset_catalog.tres")
	var at := t.find("res://assets/people/%s.gltf" % who)
	var r := RegEx.create_from_string("\"([a-z0-9_.]+)\": \\{")
	var id := ""
	for m in r.search_all(t.substr(0, at)):
		if m.get_string(1).begins_with("character") or m.get_string(1).begins_with("infected") or m.get_string(1).contains("."):
			id = m.get_string(1)
	return StringName(id)
