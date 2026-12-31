extends Node
## WP-076 stage 4: Xinyi General: Ah-Hui at the entrance, Jun and Ah-Hui in the X-ray room, Penglai
## Security's team in the lobby (WP-144).
## godot --path . --resolution 1280x720 res://tools/qa/shots/act2_hospital_shots.tscn -- <out_dir>


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var out := "/tmp/shots"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	var scene := (load("res://game/world/regions/taipei/taipei_region.tscn") as PackedScene).instantiate()
	add_child(scene)
	get_tree().current_scene = scene
	for i in 40:
		await get_tree().process_frame
	var lighting := scene.get_node_or_null(^"Lighting")
	if lighting:
		lighting.call("set_time_of_day", 10.0)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
	var h := scene.find_child("XinyiHospital", true, false) as XinyiHospital
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	var cam := get_viewport().get_camera_3d()
	var hui := StoryKit.npc(h, "AhHui", "Ah-Hui", &"ah_hui", Act2Director.HUI_HOSPITAL, &"character.survivor_b")
	StoryKit.face(hui, Act2Director.HUI_HOSPITAL + Vector3(0, 0, -1.0))
	await _view(p, cam, Act2Director.HUI_HOSPITAL + Vector3(1.5, 1.0, -5.0), Act2Director.HUI_HOSPITAL + Vector3(0, 1.0, 0), out, "entrance")
	h.place_jun(true)
	h.open_xray()
	var xr : Vector3 = (h.get_node("HospitalXray") as Node3D).global_position
	hui.global_position = xr + Vector3(-0.5, 0.0, 0.8)
	for i in 30:
		await get_tree().physics_frame
	StoryKit.face(hui, h.jun.global_position)
	StoryKit.face(h.jun, hui.global_position)
	await _view(p, cam, xr + Vector3(2.5, 1.0, -1.5), (hui.global_position + h.jun.global_position) * 0.5 + Vector3(0, 1.0, 0), out, "reunion")
	for i in Act2Director.HOSPITAL_GUARDS.size():
		var g := (load("res://game/characters/penglai/penglai_guard.tscn") as PackedScene).instantiate() as PenglaiGuard
		h.add_child(g)
		g.global_position = Act2Director.HOSPITAL_GUARDS[i]
		g.perception.set_active(false)
		g.post_facing = Vector3(0, 0, -1)
	await _view(p, cam, Vector3(-158.0, XinyiHospital.GF1 + 1.0, 212.5), Vector3(-159.0, XinyiHospital.GF1 + 1.2, 222.0), out, "penglai_lobby")
	get_tree().quit()


func _view(p: Node3D, cam: Camera3D, at: Vector3, look: Vector3, out: String, n: String) -> void:
	p.global_position = at
	for i in 20:
		await get_tree().physics_frame
	cam.look_at(look, Vector3.UP)
	for i in 4:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("a2_hospital_%s.png" % n))
	print("shot ", n)
