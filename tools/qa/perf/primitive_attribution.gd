extends Node
## Analysis helper (WP-095, D-164): at one Taipei view, the rendered primitives of the frame and how many go when
## each part of the region (the region's children, and Xinyi South's) is hidden in turn. Prints the largest.
## godot --path . --resolution 640x360 res://tools/qa/perf/primitive_attribution.tscn [-- <part> ...]
## (parts named after -- are broken down into their children too.)

const AT := Vector3(-40.0, 1.2, 150.0)   # Xinyi South, Lane A x Lane B (WP-043's view)
const LOOK := Vector3(-40.0, 1.2, 100.0)


func _prims() -> float:
	var s := 0.0
	await RenderingServer.frame_post_draw
	for i in 2:
		await RenderingServer.frame_post_draw
		s += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
	return s / 2.0


func _ready() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	var region := (load("res://game/world/regions/taipei/taipei_region.tscn") as PackedScene).instantiate()
	add_child(region)
	for i in 60:
		await get_tree().process_frame
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	p.global_position = AT
	p.look_at(Vector3(LOOK.x, AT.y, LOOK.z), Vector3.UP)
	await get_tree().create_timer(2.0).timeout
	var total := await _prims()
	print("ATTR total %d primitives" % total)
	var parts := []
	var xs := region.find_child("XinyiSouth", true, false)
	var deeper := []
	for name in OS.get_cmdline_user_args():   # names of parts to break down too (e.g. Surroundings Life)
		var part := region.find_child(name, true, false)
		if part:
			deeper.append_array(part.get_children())
	for n in region.get_children() + (xs.get_children() if xs else []) + deeper:
		if n is Node3D and (n as Node3D).visible and n != p:
			parts.append(n)
	var drops := []
	for n in parts:
		(n as Node3D).visible = false
		var without := await _prims()
		(n as Node3D).visible = true
		drops.append([total - without, String(region.get_path_to(n))])
	drops.sort_custom(func(a, b): return a[0] > b[0])
	for d in drops.slice(0, 24):
		print("ATTR %8d  %s" % [d[0], d[1]])
	get_tree().quit()
