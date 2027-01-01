extends "res://tools/qa/test_case.gd"
## WP-247 (KI-122, KI-127): every shop, before and after the outbreak: who walks in from the street gets through the doors (they opened for Zhen alone), behind
## the counter and into the back room, and behind the counter again from there.
## QA_TIMEOUT: 240
## QA_ARGS: --fixed-fps 60

const DIR := "res://game/world/stores/layouts/"


func run() -> void:
	var i := 0
	for f in DirAccess.get_files_at(DIR):
		var l := load(DIR + f.trim_suffix(".remap")) as StoreLayout
		for out in [false, true]:
			if out and l.stuck_door_open <= 0.6:
				continue      # (stuck shut until somebody forces it: the workshop's own shop)
			await _shop(l, out, Vector3(60.0 * i, 0, 0))
			i += 1
	check(i >= 15, "%d shops walked through" % i)


func _shop(l: StoreLayout, out: bool, at: Vector3) -> void:
	var nav := NavigationAutoBaker.new()
	nav.position = at
	nav.bake_bounds = AABB(Vector3(-9, -1, -16), Vector3(18, 5, 22))
	var ground := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(18, 1, 8)
	cs.shape = b
	ground.add_child(cs)
	ground.position = Vector3(0, -0.5, 4.0)
	nav.add_child(ground)
	var s := StoreBuilder.build(l, null, out)
	nav.add_child(s)
	add_child(nav)
	await wait_until(func(): return nav.is_baked, 20.0)
	await seconds(0.3)
	var who := StoryKit.npc(nav, "Walker", "Walker", &"", Vector3(clampf(l.door_x, -3.0, 3.0), 0.1, 2.5))
	var counter : Rect2 = s.areas[&"counter"]
	var behind := s.to_global(Vector3(counter.end.x - 0.45 - StoreBuilder.STAFF_GAP * 0.5, 0.1, counter.get_center().y))
	var back := s.to_global(Vector3(0, 0.1, -l.depth + 1.4))
	await frames(5)
	var went := []
	for goal : Vector3 in [behind, back, behind]:
		who.walk_to(goal, true)
		var t := 0.0
		while t < 12.0 and _off(who, goal) > 1.0:
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
		went.append("%.1f s" % t if t < 12.0 else "stuck at %.1v" % s.to_local(who.global_position))
	check(went.all(func(w): return !w.begins_with("stuck")), "%s, %s: behind the counter, into the back room and back (%s)" % [l.store_id, "after the outbreak" if out else "open", ", ".join(went)])
	nav.queue_free()
	await frames(3)


func _off(who: Node3D, goal: Vector3) -> float:
	return Vector2(who.global_position.x - goal.x, who.global_position.z - goal.z).length()
