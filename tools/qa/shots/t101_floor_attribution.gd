extends Node
## Analysis helper (WP-126): at one Taipei 101 view (perf_capture_t101's VIEWS), the frame's draw calls
## and how many disappear when each loaded floor is hidden in turn. Draw calls do not depend on the GPU,
## so the software renderer is fine.
## godot --path . --resolution 1280x720 res://tools/qa/shots/t101_floor_attribution.tscn -- <view index>

const Capture := preload("res://tools/qa/shots/perf_capture_t101.gd")


func _dc() -> float:
	var s := 0.0
	for i in 6:
		await RenderingServer.frame_post_draw
		s += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	return s / 6.0


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var v : Array = Capture.VIEWS[int(args[0]) if args.size() > 0 else 0]
	var scene := (load("res://taipei101/scenes/taipei101.tscn") as PackedScene).instantiate()
	add_child(scene)
	for i in 60:
		await get_tree().process_frame
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	var streamer := get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	p.set_physics_process(false)
	var y := T101Spec.elevation(v[1]) + 1.7
	p.global_position = v[2] + Vector3(0, y - 0.8, 0)
	p.look_at(Vector3(v[3].x, p.global_position.y, v[3].z), Vector3.UP)
	var t_end := Time.get_ticks_msec() + 20000
	await get_tree().process_frame
	while Time.get_ticks_msec() < t_end and (streamer.is_building() or !streamer._queue.is_empty()):
		await get_tree().process_frame
	await get_tree().create_timer(2.0).timeout
	streamer.set_process(false)   # its storey culling would undo the hiding below
	var total := await _dc()
	print("ATTR %s: %.0f draw calls, %d floors loaded" % [v[0], total, streamer.loaded.size()])
	var keys := streamer.loaded.keys()
	keys.sort()
	for k in keys:
		var n := streamer.loaded[k] as Node3D
		if !n.visible:
			print("ATTR   %s: hidden (storey culling)" % k)
			continue
		n.visible = false
		var without := await _dc()
		n.visible = true
		print("ATTR   %s: %.0f" % [k, total - without])
	get_tree().quit()
