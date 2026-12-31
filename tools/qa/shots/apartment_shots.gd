extends Node
## Screenshot driver (WP-034a): the walk-up apartment interior in Xinyi South (story mode).
## godot --path . res://tools/qa/shots/apartment_shots.tscn -- <out_dir>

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
	var apt : ApartmentInterior = region.find_child("ApartmentInterior", true, false)
	for d in apt.doors.values():
		if !d.is_locked:
			d.open_door()
	for i in 30:
		await get_tree().process_frame
	var cam := Camera3D.new()
	add_child(cam)
	var shots := [
		["apartment_entrance", Vector3(-90.0, 1.7, 150.5), Vector3(-90.0, 1.6, 156.0)],
		["apartment_stairs", Vector3(-90.0, 1.75, 155.6), Vector3(-90.6, 2.6, 159.5)],
		["apartment_landing_3f", apt.landing_point(2) + Vector3(0.6, 1.6, 0.2), apt.landing_point(2) + Vector3(-3.0, 1.2, 0.6)],
		["apartment_2w_living", apt.unit_point("2W", 3.8, 2.0, 1.6), apt.unit_point("2W", 12.0, 5.0, 0.9)],
		["apartment_2e_kitchen", apt.unit_point("2E", 2.8, 2.2, 1.6), apt.unit_point("2E", 0.3, 6.0, 0.9)],
		["apartment_2e_bedroom", apt.unit_point("2E", 6.5, 6.6, 1.6), apt.unit_point("2E", 6.5, 11.0, 0.5)],
		["apartment_roof", Vector3(-83.0, 17.1, 163.0), Vector3(-89.5, 16.4, 157.5)],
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
	print("apartment: units=%d containers=%d doors=%d" % [apt.units.size(), apt.containers().size(), apt.doors.size()])
	get_tree().quit()
