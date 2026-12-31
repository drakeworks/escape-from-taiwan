extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1800
## WP-233: every place the test menu can go to, in all five regions: Zhen stands on something there, close under where he was put, and can walk away from it.

const LETS_BE := 1.6                 # as far as he may drop to the ground (m)

var p : EFTPlayer


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	Damageable.god_mode = true
	var seen := {}
	for r : Array in TestPlaces.regions():
		if seen.has(r[0]):
			continue
		seen[r[0]] = true
		var def = get_node("/root/RegionManager").get_definition(r[0])
		CogitoSceneManager.start_new_game(def.scene_path)
		await wait_for_scene(String(def.scene_path).get_file().get_basename().to_pascal_case(), 90.0)
		await frames(30)
		p = find_player() as EFTPlayer
		var bad := []
		var n := 0
		for g : Array in TestPlaces.regions():
			if g[0] != r[0]:
				continue
			for pl : Dictionary in g[2]:
				n += 1
				var w := await _stands(pl)
				if w != "":
					bad.append("%s: %s" % [pl.id, w])
		check(bad.is_empty() and n > 0, "%s: %d places, on firm ground and free to go (%s)" % [r[0], n, "; ".join(bad)])


func _stands(pl : Dictionary) -> String:
	TestPlaces.put(get_tree(), pl)
	var from : Vector3 = pl.pos
	for i in 90:
		await get_tree().physics_frame
		if i > 20 and p.is_on_floor():
			break
	if !p.is_on_floor():
		return "nothing under him, now at %s" % p.global_position.snapped(Vector3.ONE * 0.1)
	var d := p.global_position - from
	if absf(d.y) > LETS_BE or Vector2(d.x, d.z).length() > 1.0:
		return "moved by %s" % d.snapped(Vector3.ONE * 0.1)
	# Free to go: some way open for 1.2 m, knee high obstacles stepped over.
	var up := p.global_transform.translated(Vector3.UP * 0.35)
	for k in 8:
		if !p.test_move(up, Vector3.FORWARD.rotated(Vector3.UP, TAU * k / 8.0) * 1.2):
			return ""
	return "shut in"
