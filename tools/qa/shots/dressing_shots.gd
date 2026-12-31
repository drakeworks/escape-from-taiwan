extends Node
## Screenshot driver (WP-037): the Xinyi South outbreak dressing (signs, shutters, notices, graffiti,
## rubbish, lamps, cables) from the main routes, story mode.
## godot --path . --resolution 1280x720 res://tools/qa/shots/dressing_shots.tscn -- <out_dir>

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
		["dress_xinyi_rd_commercial", Vector3(-95.0, g + 1.7, 84.0), Vector3(-95.0, g + 3.0, 100.0)],
		["dress_xinyi_rd_store", Vector3(-62.0, g + 1.7, 84.0), Vector3(-62.0, g + 3.0, 100.0)],
		["dress_store_closeup", Vector3(-62.0, 4.4, 92.0), Vector3(-62.0, 4.4, 99.0)],
		["dress_arcade_shutters", Vector3(-70.0, g + 1.6, 97.0), Vector3(-80.0, g + 1.2, 102.5)],
		["dress_lane_b_wall", Vector3(-72.0, g + 1.7, 149.0), Vector3(-72.0, g + 2.0, 155.0)],
		["dress_lane_a_north", Vector3(-40.0, g + 1.7, 150.0), Vector3(-40.0, g + 3.0, 100.0)],
		["dress_lane_b_west", Vector3(-42.0, g + 1.7, 150.0), Vector3(-100.0, g + 1.5, 151.0)],
		["dress_alley_c", Vector3(-80.5, g + 1.7, 140.0), Vector3(-80.5, g + 1.5, 100.0)],
		["dress_safehouse_door", Vector3(-38.5, g + 1.7, 163.0), Vector3(-34.0, g + 1.5, 163.5)],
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
	var d : XinyiSouthDressing = region.find_child("Dressing", true, false)
	print("dressing: signs=%d labels=%d bags=%d lights=%d ambience=%d" % [d.signs.size(), d.labels.size(), d.bags.multimesh.instance_count, d.lights.size(), d.ambience.size()])
	get_tree().quit()
