extends Node
## WP-108 power 4 (D-204): Regenerate: halfway through, the HUD's health climbing, the green glow at Zhen's feet (dusk).
## godot --path . --resolution 1280x720 res://tools/qa/shots/power_regen_shots.tscn -- <out_dir>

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
	var pop := PopulationManager.find(get_tree())
	pop.kill_all()
	pop.set_process(false)
	var map : RID = scene.get_world_3d().navigation_map
	p.global_position = OPEN
	p.look_at(Vector3(OPEN.x - 9.0, OPEN.y, OPEN.z), Vector3.UP)
	var head := p.get_node("Neck/Head") as Node3D
	head.rotation.x = -0.55
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	if env and env.has_method("set_time_of_day"):
		env.set_time_of_day(19.2)
	p.get_attribute("health").set_attribute(35.0, 100.0)
	var caster := p.get_node("PowerCaster") as PowerCaster
	(ItemDatabase.get_item(&"syringe_regen") as PowerUnlockItemPD).use(p)
	caster.equip(&"regenerate")
	caster.cast()
	await get_tree().create_timer(2.8).timeout
	await _shot("power_regen")
	get_tree().quit()
