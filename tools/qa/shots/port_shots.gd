extends Node
## WP-080 stage 2: Keelung's port (D-139). By day: through the Authority's open gate into its yard, the
## terminal and its hall, the berth and the evacuation ship, the ramp and the old fort, the Crew's broken fence,
## a container aisle, the cranes and the Orient Star, the Crew's office. At night: the harbour from the fort.
## godot --path . --resolution 1280x720 res://tools/qa/shots/port_shots.tscn -- <out_dir>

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
	get_viewport().get_texture().get_image().save_png(out.path_join("port_%s.png" % view))
	print("shot ", view)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	var scene := (load("res://game/world/regions/keelung/keelung_region.tscn") as PackedScene).instantiate()
	add_child(scene)
	get_tree().current_scene = scene
	for i in 40:
		await get_tree().process_frame
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var lighting := scene.get_node(^"Lighting")
	lighting.call("set_time_of_day", 14.0)
	p = get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	cam = get_viewport().get_camera_3d()
	for hud in get_tree().root.find_children("Player_HUD", "", true, false):
		(hud as CanvasItem).visible = false
	var k := get_tree().get_first_node_in_group(&"keelung_region") as KeelungRegion
	k.exit.set_physics_process(false)
	await _shot("gate", Vector3(-104.0, 1.0, -4.0), Vector3(-104.0, 3.0, -40.0))
	await _shot("yard", Vector3(-90.0, 1.0, -30.0), Vector3(-150.0, 2.0, -60.0))
	await _shot("terminal", Vector3(-64.0, 1.0, -110.0), Vector3(-90.0, 6.0, -170.0))
	await _shot("hall", Vector3(-72.0, 1.0, -172.0), Vector3(-130.0, 2.0, -160.0))
	await _shot("berth", Vector3(-80.0, 1.0, -250.0), Vector3(-48.0, 8.0, -310.0))
	await _shot("ramp", Vector3(-146.0, 1.0, -318.0), Vector3(-146.0, 9.0, -380.0))
	await _shot("fort", Vector3(-135.0, KeelungRegion.FORT_H + 1.0, -385.0), Vector3(-168.0, KeelungRegion.FORT_H + 1.0, -408.0))
	await _shot("crew_gap", Vector3(104.0, 1.0, -4.0), Vector3(104.0, 2.0, -40.0))
	await _shot("aisle", Vector3(104.0, 1.0, -70.0), Vector3(104.0, 3.0, -250.0))
	await _shot("cranes", Vector3(66.0, 1.0, -140.0), Vector3(55.0, 20.0, -260.0))
	await _shot("crew_office", Vector3(116.0, 1.0, -40.0), Vector3(133.0, 2.5, -51.0))
	lighting.call("set_time_of_day", 21.0)
	await get_tree().create_timer(1.0).timeout
	await _shot("night_harbour", Vector3(-125.0, KeelungRegion.FORT_H + 1.0, -380.0), Vector3(-48.0, 6.0, -300.0))
	await _shot("night_berth", Vector3(-80.0, 1.0, -230.0), Vector3(-48.0, 8.0, -300.0))
	get_tree().quit()
