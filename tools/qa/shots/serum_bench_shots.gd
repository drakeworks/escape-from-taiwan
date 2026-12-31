extends Node
## WP-109 (D-206): the serum bench in the Nangang lab's Lab A, then its screen with a note filed and powers refined.
## godot --path . --resolution 1280x720 res://tools/qa/shots/serum_bench_shots.tscn -- <out_dir>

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
	var lab := scene.find_children("*", "NangangLab", true, false)[0] as NangangLab
	var bench := lab.serum_bench
	p.set_physics_process(false)
	p.global_position = Vector3(0, -200, 0)
	var cam := get_viewport().get_camera_3d()
	cam.global_position = bench.global_position + Vector3(-1.2, 0.75, -1.6)
	cam.look_at(bench.global_position + Vector3(0.1, 0.1, 0), Vector3.UP)
	await get_tree().create_timer(0.8).timeout
	await _shot("serum_bench")
	var caster := p.get_node("PowerCaster") as PowerCaster
	for id in [&"beehive_blast", &"lure_scream", &"regenerate", &"puppet"]:
		caster.unlock(id)
	var inv : InventoryPD = p.get("inventory_data")
	Money.give(inv, &"formula_lure_scream", 1)
	Money.give(inv, &"formula_regenerate", 1)
	Money.give(inv, PowerUpgrades.SAMPLE, 4)
	var menu := bench.open_menu(caster, inv)
	menu.refine(&"regenerate")
	menu.refine(&"regenerate")
	await get_tree().create_timer(0.4).timeout
	await _shot("serum_bench_menu")
	get_tree().quit()
