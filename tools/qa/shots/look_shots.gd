extends Node
## Look screenshots for the visual polish pass (WP-130, VISUAL_POLISH_PLAN.md): the same fixed views at
## the same times of day, before and after a change, with the HUD hidden and no infected.
## Args: <out_dir> [hours, comma-separated; default 11,17.8,21.5] [quality: low|medium|high] [weather: clear|overcast|rain]
## godot --path . --resolution 1280x720 res://tools/qa/shots/look_shots.tscn -- /tmp/look 11,21.5 high
## Writes <view>_<hour>.png per view and hour, and sheet_<hour>.png (all views, 2 per row).

const VIEWS := [
	["safehouse", Vector3(-18.0, 10.3, 156.05), Vector3(-30.0, 10.3, 150.0)],
	["lane_a_b", Vector3(-40.0, 1.2, 150.0), Vector3(-40.0, 1.2, 100.0)],
	["famiway", Vector3(-46.0, 1.2, 110.0), Vector3(-55.0, 1.2, 110.0)],
	["xinyi_rd_101", Vector3(-40.0, 1.2, 96.0), Vector3(0.0, 1.2, 0.0)],
	["alley_c", Vector3(-80.5, 1.2, 140.0), Vector3(-80.5, 1.2, 100.0)],
	["parking", Vector3(-25.0, 1.2, 135.0), Vector3(-25.0, 1.2, 105.0)],
	# Street-detail kit (WP-133); pick views with the fifth argument, e.g. "noodle_lanterns,shrine".
	["noodle_lanterns", Vector3(-96.0, 1.2, 93.5), Vector3(-106.0, 1.2, 100.5)],
	["lane_b_facades", Vector3(-97.0, 1.2, 150.0), Vector3(-40.0, 1.2, 150.0)],
	["shrine", Vector3(-39.5, 1.2, 180.5), Vector3(-46.0, 1.2, 187.0)],
	["rooftops", Vector3(-84.0, 16.5, 172.0), Vector3(-50.0, 16.5, 178.0)],
	["lane_a_mouth", Vector3(-38.5, 1.2, 95.5), Vector3(-47.0, 1.2, 101.5)],
	["safehouse_mosaic", Vector3(-41.0, 1.2, 151.0), Vector3(-28.0, 1.2, 166.0)],   # WP-132
	# First day (WP-134): the garbage truck, the arcade shop fronts, a dropped bubble tea in Lane A.
	["garbage_truck", Vector3(-41.0, 1.05, 94.5), Vector3(-56.0, 1.05, 92.0)],
	["arcade_fronts", Vector3(-80.0, 1.2, 96.3), Vector3(-104.0, 1.2, 101.5)],
	["lane_a_panic", Vector3(-39.0, 1.2, 103.5), Vector3(-43.0, 1.2, 112.0)],
	# Hero models (WP-135): the player's car and the lot, Xinyi Rd's trees and parked cars.
	["player_car", Vector3(-15.5, 1.3, 133.5), Vector3(-22.0, 1.0, 140.0)],
	["xinyi_trees", Vector3(-30.0, 1.2, 93.0), Vector3(-75.0, 1.2, 97.5)],
	["scooters", Vector3(-61.5, 1.15, 95.3), Vector3(-57.0, 0.9, 97.4)],
]


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "/tmp/look"
	var hours : Array[float] = [11.0, 17.8, 21.5]
	if args.size() > 1:
		hours.clear()
		for h in args[1].split(","):
			hours.append(h.to_float())
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	var region := (load("res://game/world/regions/taipei/taipei_region.tscn") as PackedScene).instantiate()
	add_child(region)
	for i in 60:
		await get_tree().process_frame
	if args.size() > 2:
		var gq := get_node_or_null("/root/GraphicsQuality")
		if gq:
			gq.call("set_level", args[2])
	if args.size() > 3:
		var w := Weather.find(get_tree())
		var wi := Weather.STATE_NAMES.find(StringName(args[3]))
		if w and wi >= 0:
			w.set_state(wi, true, 1.0 if wi == Weather.State.RAIN else 0.0, 48.0)   # held through the hours rendered
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	env.set("day_night_cycle", false)
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	for h in hours:
		env.call("set_time_of_day", h)
		var shots : Array[Image] = []
		for v in VIEWS:
			if args.size() > 4 and !args[4].split(",").has(String(v[0])):
				continue
			p.global_position = v[1]
			var look : Vector3 = v[2]
			p.look_at(Vector3(look.x, p.global_position.y, look.z), Vector3.UP)
			for i in 45:   # streaming, shadows and SDFGI settle
				await get_tree().process_frame
			for c in get_tree().root.find_children("*", "CanvasLayer", true, false):
				(c as CanvasLayer).visible = false   # the scene only
			for c in get_tree().root.find_children("*", "Control", true, false):
				if !((c as Control).get_parent() is Control):   # top-level UI (the HUD hangs under the region)
					(c as Control).visible = false
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var img := get_viewport().get_texture().get_image()
			img.save_png(out.path_join("%s_%s.png" % [v[0], str(h).replace(".", "_")]))
			shots.append(img)
		var w := shots[0].get_width() / 2
		var hh := shots[0].get_height() / 2
		var sheet := Image.create(w * 2, hh * ((shots.size() + 1) / 2), false, shots[0].get_format())
		for k in shots.size():
			var s := shots[k].duplicate() as Image
			s.resize(w, hh)
			sheet.blit_rect(s, Rect2i(0, 0, w, hh), Vector2i((k % 2) * w, (k / 2) * hh))
		sheet.save_png(out.path_join("sheet_%s.png" % str(h).replace(".", "_")))
		print("look sheet ", h)
	get_tree().quit()
