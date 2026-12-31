extends Node
## WP-076 stage 2: Lulu's studio: the top landing and the open door, the room from the door, the desk, the
## records, the cat, the aerial and generator on the roof, the lit window from the lane at night, the room at night.
## godot --path . --resolution 1280x720 res://tools/qa/shots/act2_studio_shots.tscn -- <out_dir>

## [name, feet position, look-at point, hour of the day]
const VIEWS := [
	["landing", Vector3(-623.40, 9.30, 160.30), Vector3(-619.00, 10.50, 159.40), 11.0, false],
	["studio_door", Vector3(-620.30, 9.30, 159.30), Vector3(-614.50, 10.30, 166.00), 11.0, false],
	["desk", Vector3(-617.30, 9.30, 162.00), Vector3(-613.60, 10.20, 164.50), 11.0, false],
	["records", Vector3(-617.00, 9.30, 165.00), Vector3(-617.00, 10.30, 171.50), 11.0, false],
	["cat", Vector3(-619.00, 9.00, 167.30), Vector3(-620.45, 9.70, 167.25), 11.0, false],
	["roof_aerial", Vector3(-620.00, 13.20, 170.00), Vector3(-615.00, 16.20, 164.00), 11.0, false],
	["window_night", Vector3(-610.00, 0.15, 151.50), Vector3(-616.50, 10.90, 158.00), 21.0, false],
	["studio_night", Vector3(-620.30, 9.30, 159.30), Vector3(-614.50, 10.30, 166.00), 22.0, false],
]


func _ready() -> void:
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
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	var cam := get_viewport().get_camera_3d()
	var d := scene.find_child("Act2Director", true, false) as Act2Director
	if d:
		d._find_world()
		d._place_lulu()
		d.dr_lin = StoryKit.npc(scene, "DrLin", "Dr. Lin", &"dr_lin_room", Act2Director._studio_floor(AnheLanes.STUDIO_COT + Vector3(0.9, 0.0, -1.7)), &"character.survivor_c", Color(0.95, 0.95, 1.0))
	for v in VIEWS:
		if lighting:
			lighting.call("set_time_of_day", v[3])
		p.global_position = v[1] + Vector3(0, 1.0, 0)
		await get_tree().process_frame
		cam.look_at(v[2], Vector3.UP)
		for i in 8:
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join("a2_studio_%s.png" % v[0]))
		print("shot ", v[0])
	get_tree().quit()
