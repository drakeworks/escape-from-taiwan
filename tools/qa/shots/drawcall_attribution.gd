extends Node
## Analysis helper (WP-037): at one view, the draw calls of the whole frame and how many disappear when
## each part of the region is hidden in turn (software Vulkan is fine: draw calls do not depend on GPU).
## godot --path . --resolution 1280x720 res://tools/qa/shots/drawcall_attribution.tscn -- <view index>

const VIEWS := [
	["Lane A x Lane B", Vector3(-40.0, 1.2, 150.0), Vector3(-40.0, 1.2, 100.0)],
	["Alley C", Vector3(-80.5, 1.2, 140.0), Vector3(-80.5, 1.2, 100.0)],
	["Parking lot", Vector3(-25.0, 1.2, 135.0), Vector3(-25.0, 1.2, 105.0)],
]


func _dc() -> float:
	var s := 0.0
	for i in 6:
		await RenderingServer.frame_post_draw
		s += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	return s / 6.0


func _ready() -> void:
	var vi := 0
	if OS.get_cmdline_user_args().size() > 0:
		vi = int(OS.get_cmdline_user_args()[0])
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	var region := (load("res://game/world/regions/taipei/taipei_region.tscn") as PackedScene).instantiate()
	add_child(region)
	for i in 60:
		await get_tree().process_frame
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	var v : Array = VIEWS[vi]
	p.global_position = v[1]
	p.look_at(Vector3(v[2].x, p.global_position.y, v[2].z), Vector3.UP)
	p.set_physics_process(false)
	for i in 30:
		await get_tree().process_frame
	var total := await _dc()
	print("ATTR view %s total %.0f" % [v[0], total])
	var parts := []
	for c in region.get_children():
		if c is Node3D:
			parts.append(c)
	var xs := region.find_children("*", "XinyiSouth", true, false)
	if xs.size():
		for c in xs[0].get_children():
			if c is Node3D:
				parts.append(c)
		var navn := xs[0].get_node_or_null("Navigation")
		if navn:
			for c in navn.get_children():
				if c is Node3D:
					parts.append(c)
	for c in parts:
		if !(c as Node3D).visible:
			continue
		(c as Node3D).visible = false
		var d := await _dc()
		(c as Node3D).visible = true
		print("ATTR %6.0f  %s" % [total - d, region.get_path_to(c)])
	# Shadows: turn off the sun's shadow.
	var sun : DirectionalLight3D
	for l in region.find_children("*", "DirectionalLight3D", true, false):
		if (l as DirectionalLight3D).shadow_enabled:
			sun = l
			break
	if sun:
		sun.shadow_enabled = false
		print("ATTR %6.0f  <sun shadows (%s, %d splits, max distance %.0f)>" % [total - await _dc(), sun.name, sun.directional_shadow_mode, sun.directional_shadow_max_distance])
		sun.shadow_enabled = true
	get_tree().quit()
