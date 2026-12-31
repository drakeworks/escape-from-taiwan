extends "res://tools/qa/test_case.gd"
## WP-190 (D-258): draw distances. A store's fixtures and goods have an 80 m draw distance (InteriorCull) while its
## shell, signs and lights keep theirs; objects marked by RangeFade fade (with margins) on the High graphics level
## only, and keep no margin otherwise (a margin without the fade is hysteresis).

func run() -> void:
	var layout := load("res://game/world/stores/layouts/7go_downtown.tres") as StoreLayout
	check(layout != null, "a store layout to build")
	if layout == null:
		return
	var store := StoreBuilder.build(layout)
	add_child(store)
	await frames(2)
	var inside := 0
	var inside_set := 0
	var shell_set := 0
	var labels_set := 0
	for g in store.find_children("*", "GeometryInstance3D", true, false):
		var under_shell := false
		var n : Node = g
		while n != store:
			if String(n.name) == "Shell":
				under_shell = true
			n = n.get_parent()
		var gi := g as GeometryInstance3D
		if g is Label3D:
			labels_set += 1 if gi.visibility_range_end > 0.0 and gi.visibility_range_end <= 80.0 else 0
		elif under_shell:
			shell_set += 1 if gi.visibility_range_end > 0.0 and gi.visibility_range_end <= 80.0 else 0
		elif g is MeshInstance3D or g is MultiMeshInstance3D:
			inside += 1
			var near := gi.visibility_range_end > 0.0 and gi.visibility_range_end <= 80.0
			if !near and gi.get_parent() is RoomSet:   # WP-204: what is welded into one mesh is shown by its set
				near = (gi.get_parent() as RoomSet).far_by <= 80.0
			inside_set += 1 if near else 0
			if !near:
				print("drawn at any distance: ", store.get_path_to(g))
	check(inside > 3 and inside_set == inside and shell_set == 0 and labels_set == 0,
		"a store's fixtures and goods are drawn within 80 m (%d of %d); its shell and signs keep their distance (%d, %d)" % [inside_set, inside, shell_set, labels_set])

	var gq := get_node("/root/GraphicsQuality")
	var was : StringName = gq.level
	var a := MeshInstance3D.new()
	a.mesh = BoxMesh.new()
	a.visibility_range_end = 100.0
	add_child(a)
	var was_enabled := RangeFade.enabled
	RangeFade.enabled = true   # the mechanism, though the game keeps it off (KI-062)
	gq.set_level(&"medium", false)
	RangeFade.mark(a, 8.0)
	var low_ok := a.visibility_range_fade_mode == GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED and a.visibility_range_end_margin == 0.0
	gq.set_level(&"high", false)
	var high_ok := a.visibility_range_fade_mode == GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF and a.visibility_range_end_margin == 8.0
	gq.set_level(&"low", false)
	var back_ok := a.visibility_range_fade_mode == GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED and a.visibility_range_end_margin == 0.0
	RangeFade.enabled = false
	gq.set_level(&"high", false)
	var off_ok := a.visibility_range_fade_mode == GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED and a.visibility_range_end_margin == 0.0
	RangeFade.enabled = was_enabled
	gq.set_level(was, false)
	var b := MeshInstance3D.new()
	b.visibility_range_end = 100.0
	b.visibility_range_end_margin = 150.0   # its own hysteresis (the tower's): left alone
	RangeFade.mark(b)
	check(low_ok and high_ok and back_ok and off_ok and !b.is_in_group(RangeFade.GROUP),
		"draw-distance fades on High only, with margins only while fading, and not at all while RangeFade is off (KI-062); an object with its own margins is left alone")
	HeadlessMeshKeeper.free_offtree(b)
	a.queue_free()
	store.queue_free()
