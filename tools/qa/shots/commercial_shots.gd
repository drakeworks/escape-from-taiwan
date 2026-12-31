extends Node
## Screenshot driver (WP-034b): the clinic/pharmacy and office in Xinyi South (story mode).
## godot --path . res://tools/qa/shots/commercial_shots.tscn -- <out_dir>

func _ready() -> void:
	var out := "/tmp/shots"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	var region := (load("res://game/world/regions/taipei/taipei_region.tscn") as PackedScene).instantiate()
	add_child(region)
	for i in 30:
		await get_tree().process_frame
	var com : CommercialInterior = region.find_child("CommercialInterior", true, false)
	for d in com.doors.values():
		if !d.is_locked:
			d.open_door()
	for i in 30:
		await get_tree().process_frame
	var cam := Camera3D.new()
	add_child(cam)
	var g := CommercialInterior.GROUND
	var shots := [
		["commercial_arcade", Vector3(-99.0, g + 1.7, 96.5), Vector3(-95.0, g + 1.4, 103.0)],
		["commercial_pharmacy", Vector3(-97.5, g + 1.65, 103.6), Vector3(-86.0, g + 0.9, 109.5)],
		["commercial_waiting", Vector3(-95.2, g + 1.65, 104.0), Vector3(-106.0, g + 0.6, 108.0)],
		["commercial_corridor", Vector3(-95.0, g + 1.65, 111.5), Vector3(-95.0, g + 1.2, 125.0)],
		["commercial_stairs", Vector3(-86.9, g + 1.65, 120.45), Vector3(-84.6, g + 1.7, 123.6)],
		["commercial_office", Vector3(-88.0, com.level(1) + 1.65, 115.5), Vector3(-104.0, com.level(1) + 0.8, 104.0)],
	]
	for s in shots:
		cam.global_position = s[1]
		cam.look_at(s[2])
		cam.fov = 75.0
		cam.current = true
		for i in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join("%s.png" % s[0]))
	print("commercial: rooms=%d containers=%d doors=%d" % [com.rooms.size(), com.containers().size(), com.doors.size()])
	get_tree().quit()
