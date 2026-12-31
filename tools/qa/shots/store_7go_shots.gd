extends Node
## Screenshot driver (WP-114): the 7GO downtown store on Xinyi Rd, outside and inside (story mode).
## godot --path . --resolution 1280x720 res://tools/qa/shots/store_7go_shots.tscn -- <out_dir>

func _ready() -> void:
	var out := "/tmp/shots"
	if OS.get_cmdline_user_args().size() > 0:
		out = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	var region := (load("res://game/world/regions/taipei/taipei_region.tscn") as PackedScene).instantiate()
	add_child(region)
	for i in 40:
		await get_tree().process_frame
	var cam := Camera3D.new()
	add_child(cam)
	var g := XinyiSouthBuilder.GROUND
	var shots := [
		["7go_street", Vector3(-67.5, g + 1.7, 88.0), Vector3(-67.5, g + 2.0, 102.5)],
		["7go_arcade", Vector3(-60.0, g + 1.6, 100.0), Vector3(-70.0, g + 1.8, 102.5)],
		["7go_inside", Vector3(-67.5, g + 1.65, 104.0), Vector3(-67.5, g + 1.0, 114.0)],
		["7go_seating", Vector3(-63.0, g + 1.65, 108.0), Vector3(-71.0, g + 1.0, 103.5)],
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
	var xs : XinyiSouth = region.find_child("XinyiSouth", true, false)
	print("7go: containers=%d" % xs.store_7go.containers().size())
	get_tree().quit()
