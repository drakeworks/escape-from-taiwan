extends Node
## Screenshot driver (WP-035): the starting safehouse in Xinyi South (story mode).
## godot --path . res://tools/qa/shots/safehouse_shots.tscn -- <out_dir>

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
	var sh : SafehouseInterior = region.find_child("SafehouseInterior", true, false)
	for i in 30:
		await get_tree().process_frame
	var cam := Camera3D.new()
	add_child(cam)
	var g := SafehouseInterior.GROUND
	var y4 := sh.level(SafehouseInterior.STOREY)
	var shots := [
		["safehouse_start_view", Vector3(-18.0, y4 + 1.65, 156.05), Vector3(0.0, y4 + 35.0, 0.0)],
		["safehouse_living", Vector3(-16.6, y4 + 1.65, 156.0), Vector3(-22.0, y4 + 0.9, 161.5)],
		["safehouse_bedroom", Vector3(-18.6, y4 + 1.65, 161.9), Vector3(-21.4, y4 + 0.3, 166.2)],
		["safehouse_door", Vector3(-24.2, y4 + 1.6, 157.9), Vector3(-27.1, y4 + 1.0, 156.0)],
		["safehouse_lane", Vector3(-40.0, g + 1.7, 147.0), Vector3(-26.0, y4 - 2.0, 158.0)],
		["safehouse_balcony_outside", Vector3(-22.0, g + 1.7, 138.0), Vector3(-18.0, y4 + 1.0, 155.0)],
		["safehouse_stairs", Vector3(-28.0, y4 + 1.65, 155.7), Vector3(-29.8, y4 - 1.2, 160.0)],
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
	print("safehouse: storage=%d lanterns=%d doors=%d" % [sh.storage.size(), sh.lanterns.size(), sh.doors.size()])
	get_tree().quit()
