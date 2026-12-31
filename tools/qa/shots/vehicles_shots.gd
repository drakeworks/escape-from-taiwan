extends Node
## WP-065 stage 2 (D-159): vehicles go where they are driven. Taipei's car taken to New Taipei (parked beside
## Zhen at the foot of the Fuhe Bridge); Taipei's Xinyi South lot without it; the car back by Xinyi Road's
## west end; at Tamsui in the stand-in truck's place; at Songshan Airport's arrival (a spot found beside it).
## godot --path . --resolution 1280x720 res://tools/qa/shots/vehicles_shots.tscn -- <out_dir>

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


func _shot(view: String, at: Vector3, look: Vector3) -> void:
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	if p:
		p.set_physics_process(false)
		p.global_position = at
		for i in 12:
			await get_tree().physics_frame
		get_viewport().get_camera_3d().look_at(look, Vector3.UP)
	await get_tree().create_timer(0.8).timeout
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("vehicles_%s.png" % view))
	print("shot ", view)


## A view of the car from ahead of Zhen's arrival point, looking back at it (the road exit stays behind it).
func _car_view(view: String) -> void:
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	var car := Vehicles.find(ID)
	var ahead := -p.global_transform.basis.z
	await _shot(view, p.global_position + ahead * 9.0 + Vector3(0, 2.5, 0), car.global_position if car else p.global_position)


func _go(region: StringName, connector: StringName, scene_name: String) -> void:
	var car := Vehicles.find(ID)
	if car:
		Vehicles.depart(car, region, connector)
	RegionManager.travel_to(region, connector)
	await _arrive(scene_name)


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
	await _go(&"new_taipei", &"FuheBridgeEnd", "NewTaipeiLanding")
	await _car_view("new_taipei_arrival")
	RegionManager.travel_to(&"taipei", &"XinyiSouthSafehouse")   # on foot: the car stays in New Taipei
	await _arrive("TaipeiRegion")
	var lot := XinyiSouth.CAR_POS
	await _shot("taipei_lot_empty", lot + Vector3(-6.0, 2.0, 7.0), lot)
	RegionManager.travel_to(&"new_taipei", &"FuheBridgeEnd")
	await _arrive("NewTaipeiLanding")
	await _go(&"taipei", &"WestXinyiRd", "TaipeiRegion")
	await _car_view("taipei_west_back")
	await _go(&"tamsui", &"TamsuiStation", "TamsuiRegion")
	await _car_view("tamsui_in_truck_place")
	await _go(&"songshan", &"DunhuaNorth", "SongshanRegion")
	await _car_view("songshan_parked")
	get_tree().quit()
