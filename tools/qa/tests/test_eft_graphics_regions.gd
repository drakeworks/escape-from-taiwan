extends "res://tools/qa/tests/test_eft_graphics_audit.gd"
## WP-093 stage 1 (D-179): the graphics audit of WP-140 (flicker, mipmaps, pop-in), run on the four regions it
## never covered: New Taipei, Tamsui, Keelung and Songshan, each loaded in story mode as a new game there.
## The same rules and limits as the Taipei audit (test_eft_graphics_audit); a finding names its region.
## Set EFT_AUDIT_DUMP=1 to print every finding.

const REGIONS := [&"new_taipei", &"tamsui", &"keelung", &"songshan"]


func _reset() -> void:
	_plane = PackedFloat32Array()
	_poly = []
	_owner = PackedInt32Array()
	_mat = PackedInt64Array()
	_key = PackedInt32Array()
	_owners = []
	_ranges = []
	_invisible_overlap = {}
	_buckets = {}


func _load(id: StringName) -> Node3D:
	var def : RegionDefinition = get_node("/root/RegionManager").get_definition(id)
	var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
	CogitoSceneManager.start_new_game(def.scene_path)
	var arrived := func() -> bool:
		var cs := get_tree().current_scene
		return cs != null and cs.get_instance_id() != before and cs.scene_file_path == def.scene_path and find_player() != null
	await wait_until(arrived, 120.0)
	await frames(20)
	return get_tree().current_scene as Node3D


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.switch_active_slot_to(SLOT)
	EFTSave.autosave_on_region_change = false
	var dump := OS.get_environment("EFT_AUDIT_DUMP") == "1"
	var flicker := {}
	var nomip := {}
	var pops := {}
	var stats := []
	for id in REGIONS:
		var region := await _load(id)
		var p := find_player()
		if p:
			p.set_physics_process(false)
		_reset()
		var t0 := Time.get_ticks_msec()
		_collect(region)
		var found := _coplanar()
		var space := region.get_world_3d().direct_space_state
		for n in found.keys():
			var e : Array = found[n]
			var mats := (e[4] as String).split(" / ")
			if !_visible(space, e[3]) or mats[0] == mats[1] or e[0] < MIN_REPORT:
				found.erase(n)
		var lines := []
		var detail := []
		for n in found.keys():
			var e : Array = found[n]
			lines.append("%.2f m² gap %.1f mm at %s: %s [%s]" % [e[0], e[1] * 1000.0, (e[2] as Vector3).snapped(Vector3.ONE * 0.1), n, e[4]])
			detail.append("%s: first rects %s; seen at %s" % [n, e[5], (e[3] as Array).map(func(x): return (x[0] as Vector3).snapped(Vector3.ONE * 0.1))])
		if !lines.is_empty():
			flicker[id] = lines
		var bad := _no_mipmaps(ShaderWarmup.collect(region).values())
		if !bad.is_empty():
			nomip[id] = bad
		var pp := []
		for n in region.find_children("*", "GeometryInstance3D", true, false):
			var g := n as GeometryInstance3D
			if g.visibility_range_end <= 0.0 or g.visibility_range_end >= POP_RANGE:
				continue
			var size := g.get_aabb().size.length()
			if size > POP_SIZE:
				pp.append("%s (%.1f m, ends %.0f m)" % [region.get_path_to(g), size, g.visibility_range_end])
		if !pp.is_empty():
			pops[id] = pp
		stats.append("%s %d triangles from %d meshes in %d ms" % [id, _plane.size(), _owners.size(), Time.get_ticks_msec() - t0])
		if dump:
			for l in lines:
				print("  FLICKER %s %s" % [id, l])
			for l in detail:
				print("  WHERE %s %s" % [id, l])
			for b in bad:
				print("  NOMIP %s %s" % [id, b])
			for l in pp:
				print("  POP %s %s" % [id, l])
	check(flicker.is_empty(), "no visible overlapping same-facing surfaces closer than %.0f mm in the four regions (%s): %s"
		% [GAP * 1000.0, ", ".join(stats), JSON.stringify(flicker).left(900)])
	check(nomip.is_empty(), "every texture on a 3D material in the four regions has mipmaps: %s" % JSON.stringify(nomip).left(600))
	check(pops.is_empty(), "nothing larger than %.1f m disappears closer than %.0f m in the four regions: %s" % [POP_SIZE, POP_RANGE, JSON.stringify(pops).left(600)])
	CogitoSceneManager.delete_save_slot(SLOT)
