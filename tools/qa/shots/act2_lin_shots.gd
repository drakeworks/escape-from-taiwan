extends Node
## WP-076 stage 6: Ko's offer on screen at the studio, Penglai's squad in Lane A, the bridges broadcast in the
## safehouse flat at night, the end-of-act card.
## godot --path . --resolution 1280x720 res://tools/qa/shots/act2_lin_shots.tscn -- <out_dir>

const G := XinyiSouthBuilder.GROUND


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
	lighting.call("set_time_of_day", 16.0)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var lab := (scene as TaipeiRegion).lab
	for g in lab.guards:
		g.queue_free()
	var d := get_tree().get_first_node_in_group(&"act2_director") as Act2Director
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	var cam := get_viewport().get_camera_3d()
	# Ko's offer at the studio: Lulu at her desk, Dr. Lin by the camp bed, both facing Zhen.
	var st := AnheLanes.STUDIO
	var lulu_at := Act2Director._studio_floor(Vector3(st.end.x - 1.35, 0, AnheLanes.STUDIO_DESK_Z + 0.4))
	var lin_at := Act2Director._studio_floor(Vector3(st.get_center().x + 1.0, 0, st.get_center().y - 2.5))
	var lulu := StoryKit.npc(scene, "DJLulu", "DJ Lulu", &"dj_lulu_room", lulu_at, &"character.survivor_b", Color(0.85, 0.7, 1.0))
	var lin := StoryKit.npc(scene, "DrLin", "Dr. Lin", &"dr_lin_room", lin_at, &"character.survivor_c", Color(0.95, 0.95, 1.0))
	var eye := Act2Director._studio_floor(Vector3(st.get_center().x - 1.5, 0, st.get_center().y + 2.5)) + Vector3(0, 1.0, 0)
	p.global_position = eye
	for i in 20:
		await get_tree().physics_frame
	StoryKit.face(lulu, eye)
	StoryKit.face(lin, eye)
	cam.look_at((lulu_at + lin_at) * 0.5 + Vector3(0, 1.0, 0), Vector3.UP)
	d._ask_ko()
	await _shot(out, "offer")
	var box := DialogueBox.current(get_tree())
	if box:
		box.dialogue.end()
	# The squad in Lane A.
	d._place_squad()
	for i in 10:
		await get_tree().physics_frame
	for g in d.squad:
		g.perception.set_active(false)
		g.set_physics_process(false)
	await _view(p, cam, Vector3(-41.0, G + 1.0, 134.0), Vector3(-39.5, G + 1.2, 168.0), "", out, "squad")
	# Night in the flat: Midnight Taipei.
	lighting.call("set_time_of_day", 23.0)
	var sh := d._safehouse() as SafehouseInterior
	await _view(p, cam, sh.flat_point(1.2, 1.2) + Vector3(0, 1.0, 0), sh.flat_point(6.0, 8.0, 1.0), "a2_bridges.01", out, "broadcast")
	var cover := StoryKit.overlay(get_tree(), Color(0, 0, 0, 1), "ActEndOverlay")
	var card := StoryKit.card(get_tree(), "End of Act 2", "The bridges close at dawn. Act 3: across the river, New Taipei.")
	await _shot(out, "end")
	card.queue_free()
	cover.queue_free()
	get_tree().quit()


func _view(p: Node3D, cam: Camera3D, at: Vector3, look: Vector3, line: String, out: String, n: String) -> void:
	p.global_position = at
	for i in 20:
		await get_tree().physics_frame
	cam.look_at(look, Vector3.UP)
	var seq : Node = StorySequence.play(self, [line], {}) if line != "" else null
	await _shot(out, n)
	if is_instance_valid(seq):
		seq.queue_free()


func _shot(out: String, n: String) -> void:
	await get_tree().create_timer(0.8).timeout
	for i in 4:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("a2_lin_%s.png" % n))
	print("shot ", n)
