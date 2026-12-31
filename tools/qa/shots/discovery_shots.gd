extends Node
## WP-070 (D-189): a note on the street by the safehouse door, a phone on the road, the reading card and the
## journal's page (Midnight Taipei on air).
## godot --path . --resolution 1280x720 res://tools/qa/shots/discovery_shots.tscn -- <out_dir>

var out := "/tmp/shots"


func _ready() -> void:
	_run.call_deferred()


func _save(name: String) -> void:
	await get_tree().create_timer(1.0).timeout
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("%s.png" % name))
	print("shot ", name)


func _look_at_prop(d: DiscoveryDirector, id: StringName, p: Node3D, cam: Camera3D) -> void:
	var b : Node3D = d.props[id]
	var from := b.global_position + Vector3(1.4, 1.6, 1.4)
	p.global_position = from - Vector3(0, 1.6, 0)
	for i in 6:
		await get_tree().physics_frame
	cam.global_position = from
	cam.look_at(b.global_position, Vector3.UP)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	var path := "res://game/world/regions/taipei/taipei_region.tscn"
	var scene := (load(path) as PackedScene).instantiate()
	add_child(scene)
	get_tree().current_scene = scene
	RegionManager._set_current(RegionManager.region_for_scene(path))
	for i in 60:
		await get_tree().process_frame
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	var cam := get_viewport().get_camera_3d()
	for hud in get_tree().root.find_children("Player_HUD", "", true, false):
		(hud as CanvasItem).visible = false
	var d := p.get_node("Discoveries") as DiscoveryDirector
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	if env and env.has_method("set_time_of_day"):
		env.set_time_of_day(16.0)
	await _look_at_prop(d, &"n_stairwell", p, cam)
	await _save("discovery_note_street")
	await _look_at_prop(d, &"p_rider", p, cam)
	await _save("discovery_phone_road")
	d.read(&"p_rider")
	await _save("discovery_card")
	d.close_card()
	var mm := get_node("/root/MissionManager")
	for f in ["a1_fever_done", "a1_radio_done", "a1_tower_done"]:
		mm.set_flag(f, true)
	d.read(&"n_clinic_flyer")
	d.close_card()
	if env and env.has_method("set_time_of_day"):
		env.set_time_of_day(23.0)
	var j := p.get_node("JournalPanel") as JournalPanel
	j.open()
	await _save("discovery_journal")
	get_tree().quit()
