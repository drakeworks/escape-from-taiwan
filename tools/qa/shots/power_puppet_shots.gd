extends Node
## WP-108 power 5 (D-205): Puppet: the violet puppet going for another infected down lane B.
## godot --path . --resolution 1280x720 res://tools/qa/shots/power_puppet_shots.tscn -- <out_dir>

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
	p.look_at(Vector3(OPEN.x - 9.0, OPEN.y, OPEN.z), Vector3.UP)
	var head := p.get_node("Neck/Head") as Node3D
	head.rotation.x = -0.12
	var pup : Infected = pop.spawn_at(NavigationServer3D.map_get_closest_point(map, OPEN + Vector3(-5, 0, 0)))
	for off in [Vector3(-9, 0, 0.7), Vector3(-12, 0, -0.8)]:
		pop.spawn_at(NavigationServer3D.map_get_closest_point(map, OPEN + off))
	await get_tree().create_timer(1.0).timeout
	var caster := p.get_node("PowerCaster") as PowerCaster
	(ItemDatabase.get_item(&"syringe_puppet") as PowerUnlockItemPD).use(p)
	caster.equip(&"puppet")
	caster.cast()
	await get_tree().create_timer(3.2).timeout
	await _shot("power_puppet")
	get_tree().quit()
