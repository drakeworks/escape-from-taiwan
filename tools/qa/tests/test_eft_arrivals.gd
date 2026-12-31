extends "res://tools/qa/test_case.gd"
## WP-156 (D-225): nobody arrives inside anything (KI-046). Keelung's arrival stood on the freeway's median barrier,
## so Zhen arrived inside it and was pushed 0.6 m aside, and a save made then restored him inside it again.
## - Every connector of every region (where a journey puts the player): the player's box (0.7 x 1.6 x 0.7 m,
##   centred on the marker, as the player is placed) overlaps no solid geometry, and there is ground under it
##   within 1.5 m.
## - Keelung: Zhen arrives where the connector is and stays there (not pushed aside); a save there and a load
##   puts him back within 5 cm.

const BOX := Vector3(0.7, 1.6, 0.7)
const SLOT := "qa_arrival"


## Problems at each connector of the region scene [param path]: [name, what].
func _connectors(path: String) -> Array:
	var out := []
	GameMode.set_mode(GameMode.Mode.STORY)
	var scene := (load(path) as PackedScene).instantiate()
	get_tree().root.add_child(scene)
	await frames(30)
	var space := (scene as Node3D).get_world_3d().direct_space_state
	var p := scene.find_children("*", "CharacterBody3D", true, false).filter(func(n): return n.is_in_group(&"Player"))
	var exclude : Array[RID] = []
	for b in scene.find_children("*", "CharacterBody3D", true, false):
		exclude.append((b as CharacterBody3D).get_rid())   # people and vehicles are not the ground's fault
	var cons := scene.get_node_or_null(^"Connectors")
	var count := 0
	for m in (cons.get_children() if cons else []):
		if !(m is Marker3D):
			continue
		count += 1
		var at := (m as Marker3D).global_position
		var q := PhysicsRayQueryParameters3D.create(at, at - Vector3(0, 1.5, 0))
		q.exclude = exclude
		if space.intersect_ray(q).is_empty():
			out.append([m.name, "no ground within 1.5 m under it"])
		var sq := PhysicsShapeQueryParameters3D.new()
		var bs := BoxShape3D.new()
		bs.size = BOX - Vector3(0.02, 0.02, 0.02)
		sq.shape = bs
		sq.transform = Transform3D(Basis(), at)
		sq.exclude = exclude
		sq.collision_mask = 1
		var touching := space.intersect_shape(sq, 4)
		if !touching.is_empty():
			out.append([m.name, "inside %s" % touching.map(func(t): return (t.collider as Node).get_parent().name if t.collider else "?")])
	scene.queue_free()
	await frames(5)
	return [count, out]


func run() -> void:
	var regions := {}
	for f in DirAccess.get_directories_at("res://game/world/regions"):
		var def := "res://game/world/regions/%s/region.tres" % f
		if ResourceLoader.exists(def):
			regions[f] = (load(def) as RegionDefinition).scene_path
	var total := 0
	var bad := {}
	for r in regions:
		var res : Array = await _connectors(regions[r])
		total += int(res[0])
		if !(res[1] as Array).is_empty():
			bad[r] = res[1]
	check(regions.size() >= 5 and total >= regions.size() and bad.is_empty(),
		"%d connectors in %d regions: a player's box stands clear on ground at each (problems: %s)" % [total, regions.size(), bad])

	# Keelung: arrive, stay put, save and load there.
	GameMode.set_mode(GameMode.Mode.STORY)
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game("res://game/world/regions/keelung/keelung_region.tscn")
	await wait_for_scene("KeelungRegion", 120.0)
	await frames(60)
	var p := find_player()
	var k := get_tree().get_first_node_in_group(&"keelung_region") as KeelungRegion
	var marker := get_tree().current_scene.find_child("FreewayWest", true, false) as Marker3D
	var off := Vector2(p.global_position.x - marker.global_position.x, p.global_position.z - marker.global_position.z).length()
	var settled := p.is_on_floor()
	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.save_game(SLOT)
	var saved := p.global_position
	await frames(5)
	CogitoSceneManager.load_game(SLOT)
	var p_id := p.get_instance_id()   # an id: a lambda must not capture a player that gets freed
	await wait_until(func(): return find_player() != null and find_player().get_instance_id() != p_id, 60.0)
	await frames(60)
	var p2 := find_player()
	var back := p2.global_position.distance_to(saved) if p2 else 99.0
	if !(off < 0.1 and settled and back < 0.05):
		print("DIAG arrival: player %s on floor %s; marker %s; saved %s; loaded %s" % [saved, settled, marker.global_position, saved, p2.global_position if p2 else null])
	check(off < 0.1 and settled and back < 0.05,
		"Keelung: Zhen arrives at the connector (%.2f m off) on his feet; saved there and loaded, he is back %.3f m from the spot" % [off, back])
	CogitoSceneManager.delete_save_slot(SLOT)
	EFTSave.autosave_on_region_change = true
