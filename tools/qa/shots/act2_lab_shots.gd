extends Node
## WP-076 stage 5b: the lab's story: Lulu's news at the studio, Commander Ko on the radio across from the main
## gate, Victor Tsai's recording at his laptop, Ko's "all teams" at the dock gate. Each with its subtitle.
## godot --path . --resolution 1280x720 res://tools/qa/shots/act2_lab_shots.tscn -- <out_dir>

const G := NangangLab.G
const L1 := NangangLab.L1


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
		lighting.call("set_time_of_day", 10.5)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var lab := (scene as TaipeiRegion).lab
	for i in 10:
		await get_tree().physics_frame
	for g in lab.guards:
		g.perception.set_active(false)
		g.set_physics_process(false)
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	var cam := get_viewport().get_camera_3d()
	# Lulu at her desk, Dr. Lin by her camp bed (as Act2Director places them).
	var st := AnheLanes.STUDIO
	var lulu_at := Act2Director._studio_floor(Vector3(st.end.x - 1.35, 0, AnheLanes.STUDIO_DESK_Z + 0.4))
	var lin_at := Act2Director._studio_floor(AnheLanes.STUDIO_COT + Vector3(0.9, 0.0, -1.7))
	var lulu := StoryKit.npc(scene, "DJLulu", "DJ Lulu", &"dj_lulu_room", lulu_at, &"character.survivor_b", Color(0.85, 0.7, 1.0))
	var lin := StoryKit.npc(scene, "DrLin", "Dr. Lin", &"dr_lin_room", lin_at, &"character.survivor_c", Color(0.95, 0.95, 1.0))
	var eye := Act2Director._studio_floor(Vector3(st.get_center().x - 1.2, 0, st.get_center().y + 1.5)) + Vector3(0, 1.0, 0)
	StoryKit.face(lulu, eye)
	StoryKit.face(lin, eye)
	await _view(p, cam, eye, (lulu_at + lin_at) * 0.5 + Vector3(0, 1.2, 0), "a2_lab_lead.01", {&"dj_lulu_room": lulu}, out, "lead")
	await _view(p, cam, Vector3(322.0, G + 1.0, -22.0), Vector3(350.0, G + 1.6, -27.0), "a2_lab_ko.01", {}, out, "ko_radio")
	await _view(p, cam, Vector3(432.5, L1 + 1.0, -73.6), NangangLab.LAPTOP + Vector3(0, 0.75, 0), "a2_lab.04", {&"victor_tsai": lab.props[1]}, out, "victor")
	await _view(p, cam, Vector3(428.0, G + 1.0, 46.0), Vector3(428.0, G + 1.6, 20.0), "a2_lab_ko.05", {}, out, "all_teams")
	get_tree().quit()


func _view(p: Node3D, cam: Camera3D, at: Vector3, look: Vector3, line: String, speakers: Dictionary, out: String, n: String) -> void:
	p.global_position = at
	for i in 20:
		await get_tree().physics_frame
	cam.look_at(look, Vector3.UP)
	var seq := StorySequence.play(self, [line], speakers)
	await get_tree().create_timer(0.8).timeout
	for i in 4:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("a2_lab_%s.png" % n))
	print("shot ", n)
	if is_instance_valid(seq):
		seq.queue_free()
