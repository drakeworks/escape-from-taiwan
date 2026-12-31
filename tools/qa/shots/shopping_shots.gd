extends Node
## WP-079 stage 1: the shopping list (D-135). By day, with the list under way: the box truck in the yard
## (outside, and from the driver's seat), the battery crate on the top rack by the forklift and then on the floor,
## the depot's pump, the parts on the garage floor, the forklift's keys on the office desk.
## godot --path . --resolution 1280x720 res://tools/qa/shots/shopping_shots.tscn -- <out_dir>

const FLAGS := ["a1_done", "a2_done", "a3_wang_met", "a3_has_incense", "a3_incense", "a3_gate_open", "a3_rested", "a3_temple_in",
	"a3_trade_done", "a3_dusk", "a3_hives_lit", "a3_night_held", "a3_amy_met", "a3_fireworks_done", "a3_park_seen"]

var out := "/tmp/shots"
var cam : Camera3D
var p : Node3D


func _ready() -> void:
	_run.call_deferred()


func _shot(view: String, at: Vector3, look: Vector3) -> void:
	p.global_position = at
	for i in 12:
		await get_tree().physics_frame
	cam.look_at(look, Vector3.UP)
	await get_tree().create_timer(0.6).timeout
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("shopping_%s.png" % view))
	print("shot ", view)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	Act3Director.auto_run = false
	StorySequence.fast = true
	Damageable.god_mode = true
	var scene := (load("res://game/world/regions/new_taipei/new_taipei_landing.tscn") as PackedScene).instantiate()
	add_child(scene)
	get_tree().current_scene = scene
	for i in 40:
		await get_tree().process_frame
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	scene.get_node(^"Lighting").call("set_time_of_day", 11.0)
	p = get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	cam = get_viewport().get_camera_3d()
	var landing := get_tree().get_first_node_in_group(&"new_taipei_landing") as NewTaipeiLanding
	landing.exit.set_physics_process(false)
	for hud in get_tree().root.find_children("Player_HUD", "", true, false):
		(hud as CanvasItem).visible = false
	var mm := get_node("/root/MissionManager")
	for f in FLAGS:
		mm.set_flag(f, true)
	var d := get_tree().get_first_node_in_group(&"act3_director") as Act3Director
	d._find_world()
	d._lock_truck()
	d._industrial()
	await get_tree().create_timer(1.0).timeout
	var t := ZhongheIndustrial.TRUCK_POS
	await _shot("truck_yard", t + Vector3(5.5, 0.6, 6.5), t + Vector3(0, 0.6, 0))
	await _shot("truck_side", t + Vector3(-6.5, 0.6, -1.0), t + Vector3(0, 0.8, 0))
	var sp : Dictionary = ZhongheIndustrial.STORY_POINTS
	var pump : Vector3 = sp["diesel_pump"]
	await _shot("pump", pump + Vector3(2.5, 1.0, 3.0), pump + Vector3(0, 0.9, 0))
	var parts : Vector3 = sp["engine_parts"]
	await _shot("parts", parts + Vector3(2.0, 1.0, 2.6), parts + Vector3(0, 0.3, 0))
	var keys := ZhongheIndustrial.KEYS_SPOT
	await _shot("keys", keys + Vector3(1.4, 0.4, -1.6), keys)
	await _shot("crate_up", Vector3(-363.0, 1.0, 38.0), ZhongheIndustrial.BATTERY_SLOT + Vector3(0, 0.4, 0))
	await _shot("forklift", Vector3(-368.2, 1.0, 37.0), ZhongheIndustrial.FORKLIFT_PANEL)
	StoryKit.give(get_tree(), &"forklift_keys", 1)
	await d.use_forklift()
	await _shot("crate_down", Vector3(-362.5, 1.0, 39.5), ZhongheIndustrial.CRATE_FLOOR + Vector3(0, 0.6, 0))
	# The driver's seat, the truck running.
	for id in [&"diesel_can", &"truck_parts", &"truck_battery"]:
		StoryKit.give(get_tree(), id, 1)
	d.fit_truck()
	var truck := d.industry.truck
	truck.use_input_actions = false
	p.set_physics_process(true)
	truck.interact(null)
	for i in 20:
		await get_tree().physics_frame
	var eyes := p.get_node(^"Neck/Head") as Node3D
	eyes.rotation = Vector3.ZERO
	cam.rotation = Vector3.ZERO
	for i in 3:
		await RenderingServer.frame_post_draw
	await get_tree().create_timer(0.6).timeout
	get_viewport().get_texture().get_image().save_png(out.path_join("shopping_cab.png"))
	print("shot cab")
	get_tree().quit()
