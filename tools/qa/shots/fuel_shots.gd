extends Node
## WP-058 stage 1 (D-160): vehicle fuel. The dash gauge from the driver's seat; the refuel prompt with a fuel can
## carried; the road west refusing a car short of fuel; Keelung's pump with the car beside it; Tamsui's pump.
## godot --path . --resolution 1280x720 res://tools/qa/shots/fuel_shots.tscn -- <out_dir>

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"
const ID := &"taipei/Car"

var out := "/tmp/shots"


func _ready() -> void:
	_run.call_deferred()


func _arrive(n: String) -> void:
	var done := [false]
	var cb := func(_r): done[0] = true
	Vehicles.synced.connect(cb)
	for i in 2400:
		var cs := get_tree().current_scene
		if cs and cs.name == n and done[0]:
			break
		await get_tree().process_frame
	Vehicles.synced.disconnect(cb)
	for i in 30:
		await get_tree().process_frame
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	if env:
		env.set_time_of_day(11.0)


func _save(view: String) -> void:
	await get_tree().create_timer(0.8).timeout
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("fuel_%s.png" % view))
	print("shot ", view)


func _shot(view: String, at: Vector3, look: Vector3) -> void:
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	if p:
		p.set_physics_process(false)
		p.global_position = at
		for i in 12:
			await get_tree().physics_frame
		get_viewport().get_camera_3d().look_at(look, Vector3.UP)
	await _save(view)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	var ph := Node.new()
	ph.name = "Placeholder"
	get_tree().root.add_child.call_deferred(ph)
	await get_tree().process_frame
	get_tree().current_scene = ph
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.start_new_game(TAIPEI)
	await _arrive("TaipeiRegion")
	get_node("/root/MissionManager").set_flag("a2_done", true)
	var region := get_tree().current_scene
	var xs := region.find_child("XinyiSouth", true, false) as XinyiSouth
	var car := xs.car
	var p := StoryKit.player(get_tree()) as Node3D

	# The dash gauge, from the seat.
	car.use_input_actions = false
	car.enter(p)
	for i in 10:
		await get_tree().physics_frame
	get_viewport().get_camera_3d().look_at(car.gauge.global_position + Vector3(0, -0.05, 0), Vector3.UP)
	await _save("dash_gauge")

	# The refuel prompt (a fuel can carried), looking at the car's side.
	car.fuel = 6.0
	car.exit()
	for i in 6:
		await get_tree().physics_frame
	StoryKit.give(get_tree(), &"fuel_can", 1)
	var side := car.global_transform.basis.x
	await _shot("refuel_prompt", car.global_position - side * 3.2 + Vector3(0, 0.4, 0), car.global_position + Vector3(0, 0.3, 0))

	# The road west refuses the car short of fuel.
	var west : TravelExit = region.get_node("ExitWestXinyiRd")
	car.fuel = 1.5
	p.set_physics_process(true)
	car.global_position = west.global_position + Vector3(20, -0.6, 0)
	for i in 6:
		await get_tree().physics_frame
	car.enter(p)
	for i in 6:
		await get_tree().physics_frame
	car.global_position = west.global_position + Vector3(0, -0.6, 0)
	car.linear_velocity = Vector3.ZERO
	await get_tree().create_timer(1.2).timeout
	get_viewport().get_camera_3d().look_at(west.global_position + Vector3(-30, 3, 0), Vector3.UP)
	await _save("refused")
	car.exit()
	for i in 6:
		await get_tree().physics_frame

	# Keelung's pump, the car brought up to it.
	Vehicles.depart(car, &"keelung", &"FreewayWest")
	RegionManager.travel_to(&"keelung", &"FreewayWest")
	await _arrive("KeelungRegion")
	var k := get_tree().get_first_node_in_group(&"keelung_region") as KeelungRegion
	k.car.global_position = k.pump.global_position + Vector3(0, 0.9, 5.0)
	for i in 20:
		await get_tree().physics_frame
	var kp := k.pump.global_position
	await _shot("keelung_pump", kp + Vector3(-5.0, 0.6, 3.0), kp + Vector3(0, 1.0, 1.5))

	# Tamsui's pump.
	RegionManager.travel_to(&"tamsui", &"TamsuiStation")
	await _arrive("TamsuiRegion")
	var t := get_tree().get_first_node_in_group(&"tamsui_region") as TamsuiRegion
	var tp := t.pump.global_position
	await _shot("tamsui_pump", tp + Vector3(6.0, 0.6, -6.0), tp + Vector3(0, 1.0, 0))
	get_tree().quit()
