extends Node
## WP-075: views of the Anhe lanes: Lane 78 from Keelung Road and mid-way, the Xinyi Road fronts, an alley,
## the breakfast shop, the laundromat, the hardware store, the pocket park and its shrine, Xinyi Anhe's exit 2,
## the rooftops; the lane at night; stage 2: the garage (front, inside, a ramp, 2F, the camp, the roof)
## and the walk-up (gate, stair, a landing, the roof).
## godot --path . --resolution 1280x720 res://tools/qa/shots/anhe_shots.tscn -- <out_dir>

## [name, feet position, look-at point, hour of the day]
const VIEWS := [
	["lane_mouth", Vector3(-537.00, 0.15, 153.00), Vector3(-600.00, 3.00, 153.00), 11.0],
	["lane_mid", Vector3(-618.00, 0.15, 153.50), Vector3(-680.00, 3.00, 152.00), 15.0],
	["xinyi_front", Vector3(-640.00, 0.15, 98.00), Vector3(-600.00, 5.00, 104.00), 11.0],
	["alley", Vector3(-648.00, 0.15, 102.50), Vector3(-648.00, 2.00, 140.00), 11.0],
	["breakfast", Vector3(-666.50, 0.15, 102.00), Vector3(-666.50, 1.50, 110.00), 11.0],
	["laundromat", Vector3(-655.50, 0.15, 152.00), Vector3(-655.50, 1.20, 143.00), 11.0],
	["hardware", Vector3(-579.50, 0.15, 152.00), Vector3(-579.50, 1.20, 143.00), 11.0],
	["park", Vector3(-627.50, 0.15, 156.80), Vector3(-640.00, 2.50, 171.00), 11.0],
	["shrine", Vector3(-639.00, 0.15, 169.00), Vector3(-645.00, 1.20, 169.00), 11.0],
	["station", Vector3(-556.50, 0.15, 97.00), Vector3(-556.50, 2.00, 108.00), 11.0],
	["rooftops", Vector3(-545.00, 24.00, 150.00), Vector3(-640.00, 14.00, 150.00), 11.0],
	["lane_night", Vector3(-560.00, 0.15, 153.00), Vector3(-640.00, 2.50, 153.00), 21.5],
	["garage_front", Vector3(-648.00, 0.15, 153.50), Vector3(-668.00, 3.50, 160.00), 11.0],
	["garage_inside", Vector3(-660.00, 0.15, 161.00), Vector3(-680.00, 1.20, 185.00), 11.0],
	["garage_ramp", Vector3(-680.00, 0.15, 164.00), Vector3(-688.00, 1.50, 185.00), 11.0],
	["garage_2f", Vector3(-656.00, 3.15, 195.00), Vector3(-656.00, 4.50, 170.00), 11.0],
	["garage_camp", Vector3(-678.00, 6.15, 193.00), Vector3(-688.00, 6.60, 203.00), 11.0],
	["garage_roof", Vector3(-660.00, 9.15, 205.00), Vector3(-680.00, 9.50, 165.00), 11.0],
	["walkup_gate", Vector3(-624.00, 0.15, 152.00), Vector3(-624.00, 2.00, 160.00), 11.0],
	["walkup_stair", Vector3(-624.60, 0.15, 158.90), Vector3(-624.60, 1.60, 166.50), 11.0],
	["walkup_landing", Vector3(-622.20, 6.30, 160.20), Vector3(-621.20, 7.30, 159.30), 11.0],
	["walkup_roof", Vector3(-614.50, 13.20, 161.00), Vector3(-622.00, 14.00, 174.00), 11.0],
	["walkup_roof_back", Vector3(-619.00, 13.20, 179.00), Vector3(-616.00, 13.50, 160.00), 11.0],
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
	for v in VIEWS:
		if lighting:
			lighting.call("set_time_of_day", v[3])
		p.global_position = v[1] + Vector3(0, 1.0, 0)
		await get_tree().process_frame
		cam.look_at(v[2], Vector3.UP)
		for i in 8:
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join("anhe_%s.png" % v[0]))
		print("shot ", v[0])
	get_tree().quit()
