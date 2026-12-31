extends Node
## WP-076 stage 5a: the Nangang lab: the main gate from Songren Road, the compound from above, the lobby,
## the corridor and containment, the bioreactor hall, Victor Tsai's office, records, the loading apron,
## and the compound at night.
## godot --path . --resolution 1280x720 res://tools/qa/shots/lab_shots.tscn -- <out_dir>

const G := NangangLab.G
const L1 := NangangLab.L1
## [name, hour, eye (the player's feet + 1 m), look at]
const VIEWS := [
	["gate", 11.0, Vector3(331.0, G + 1.0, -6.0), Vector3(350.0, G + 1.5, -27.0)],
	["above", 11.0, Vector3(330.0, 70.0, 75.0), Vector3(410.0, 0.0, -30.0)],
	["lobby", 11.0, Vector3(383.0, G + 1.0, -46.5), Vector3(392.0, G + 1.4, -62.0)],
	["containment", 11.0, Vector3(421.0, G + 1.0, -61.8), Vector3(423.0, G + 1.0, -74.0)],
	["hall", 11.0, Vector3(439.5, G + 1.0, -46.5), Vector3(445.0, G + 3.0, -70.0)],
	["office", 11.0, Vector3(436.5, L1 + 1.0, -67.0), Vector3(430.0, L1 + 0.6, -77.0)],
	["records", 11.0, Vector3(408.5, L1 + 1.0, -66.0), Vector3(402.0, L1 + 0.6, -77.0)],
	["apron", 11.0, Vector3(440.0, G + 1.0, -22.0), Vector3(426.0, G + 2.0, -42.0)],
	["night", 21.5, Vector3(368.0, G + 1.0, 14.0), Vector3(410.0, G + 4.0, -44.0)],
]


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var out := "/tmp/shots"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	var scene := (load("res://game/world/regions/taipei/taipei_region.tscn") as PackedScene).instantiate()
	add_child(scene)
	get_tree().current_scene = scene
	for i in 40:
		await get_tree().process_frame
	var lighting := scene.get_node_or_null(^"Lighting")
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var lab := (scene as TaipeiRegion).lab
	for i in 10:
		await get_tree().physics_frame
	for g in lab.guards:
		g.perception.set_active(false)   # posed at their posts: they do not notice the camera
		g.set_physics_process(false)
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	var cam := get_viewport().get_camera_3d()
	for v in VIEWS:
		if lighting:
			lighting.call("set_time_of_day", v[1])
		p.global_position = v[2]
		for i in 20:
			await get_tree().physics_frame
		cam.look_at(v[3], Vector3.UP)
		await _shot(out, v[0])
	get_tree().quit()


func _shot(out: String, n: String) -> void:
	for i in 4:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("lab_%s.png" % n))
	print("shot ", n)
