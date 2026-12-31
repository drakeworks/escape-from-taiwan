extends Node
## WP-067 (D-191): a supply drop's crate in Taipei, and the map marking it.
## godot --path . --resolution 1280x720 res://tools/qa/shots/world_events_shots.tscn -- <out_dir>

var out := "/tmp/shots"


func _ready() -> void:
	_run.call_deferred()


func _save(name: String) -> void:
	await get_tree().create_timer(1.0).timeout
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("%s.png" % name))
	print("shot ", name)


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
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	if env and env.has_method("set_time_of_day"):
		env.set_time_of_day(15.0)
	var we := p.get_node("WorldEvents") as WorldEvents
	var id := we.trigger(&"supply_drop")
	var c := we.crates[id] as Node3D
	var from := c.global_position + Vector3(0.0, 3.2, 2.6)
	cam.global_position = from
	cam.look_at(c.global_position + Vector3.UP * 0.3, Vector3.UP)
	await _save("event_supply_crate")
	var map := p.get_node("WorldMap") as WorldMap
	map.open()
	while !map.picture_done():
		await get_tree().process_frame
	await _save("event_on_map")
	get_tree().quit()
