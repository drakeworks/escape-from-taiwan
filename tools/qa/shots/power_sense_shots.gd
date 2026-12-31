extends Node
## WP-108 power 2 (D-202): Hive Sense: infected glowing red through the lane's walls.
## godot --path . --resolution 1280x720 res://tools/qa/shots/power_sense_shots.tscn -- <out_dir>

var out := "/tmp/shots"
const OPEN := Vector3(-40.0, 1.1, 150.0)


func _ready() -> void:
	_run.call_deferred()


func _shot(name: String) -> void:
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join(name + ".png"))
	print("shot " + name)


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
	for i in 90:
		await get_tree().process_frame
	var p := get_tree().get_first_node_in_group("Player") as EFTPlayer
	for hud in get_tree().root.find_children("Player_HUD", "", true, false):
		(hud as CanvasItem).visible = false
	var pop := PopulationManager.find(get_tree())
	pop.kill_all()
	pop.set_process(false)
	var map : RID = scene.get_world_3d().navigation_map
	p.global_position = OPEN
	p.look_at(Vector3(OPEN.x, OPEN.y, OPEN.z - 9.0), Vector3.UP)
	var head := p.get_node("Neck/Head") as Node3D
	head.rotation.x = -0.12
	# Some in the lane, some in the buildings either side.
	for off in [Vector3(0.6, 0, -12), Vector3(-0.4, 0, -22), Vector3(-9, 0, -6), Vector3(-12, 0, -16), Vector3(9, 0, -9), Vector3(11, 0, -19)]:
		var inf : Infected = pop.spawn_at(NavigationServer3D.map_get_closest_point(map, OPEN + off))
		if inf:
			inf.perception.set_active(false)
	await get_tree().create_timer(1.0).timeout
	var caster := p.get_node("PowerCaster") as PowerCaster
	(ItemDatabase.get_item(&"syringe_sense") as PowerUnlockItemPD).use(p)
	caster.equip(&"hive_sense")
	caster.cast()
	await get_tree().create_timer(1.5).timeout
	await _shot("power_sense")
	get_tree().quit()
