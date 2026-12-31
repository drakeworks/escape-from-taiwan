extends Node
## WP-064 (D-188): the map, open in Taipei (the district map printed), Keelung and Tamsui.
## godot --path . --resolution 1280x720 res://tools/qa/shots/world_map_shots.tscn -- <out_dir>

var out := "/tmp/shots"


func _ready() -> void:
	_run.call_deferred()


func _region(path: String, name: String) -> void:
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	var scene := (load(path) as PackedScene).instantiate()
	add_child(scene)
	get_tree().current_scene = scene
	RegionManager._set_current(RegionManager.region_for_scene(path))
	for i in 40:
		await get_tree().process_frame
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	var map := p.get_node("WorldMap") as WorldMap
	map.open()
	while !map.picture_done():
		await get_tree().process_frame
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("%s.png" % name))
	print("shot ", name, " ", map.title.text)
	map.close()
	scene.queue_free()
	for i in 5:
		await get_tree().process_frame


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	MissionManager.set_flag("map/xinyi_south")   # the district map printed: the stores show
	await _region("res://game/world/regions/taipei/taipei_region.tscn", "map_taipei")
	await _region("res://game/world/regions/keelung/keelung_region.tscn", "map_keelung")
	await _region("res://game/world/regions/tamsui/tamsui_region.tscn", "map_tamsui")
	get_tree().quit()
