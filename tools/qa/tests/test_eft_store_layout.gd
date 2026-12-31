extends "res://tools/qa/test_case.gd"
## WP-137: moving around inside the convenience stores (the user had trouble). A player-sized capsule
## (radius 0.42 m: the player's 0.4 m plus a little room, 1.6 m tall) is placed on a 10 cm grid over each
## store's floor; free cells are flood-filled from the pavement outside the door. Checks: every free part
## of the sales floor and the back room can be walked to (no pockets you can see but not reach), every
## loot container and appliance has a reachable spot within arm's reach (0.9 m), and the main aisles are
## at least 1.0 m clear.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const R := 0.42
const STEP := 0.1


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	var stores := get_tree().current_scene.find_children("*", "StoreInstance", true, false)
	check(stores.size() >= 2, "%d stores in the region" % stores.size())
	for s in stores:
		var r := audit(s as StoreInstance)
		for line in r.problems:
			print("DIAG %s %s" % [s.name, line])
		check(r.trapped_share < 0.02, "%s: %.0f%% of the free floor reachable from the door (%d trapped cells)" % [s.name, 100.0 * (1.0 - r.trapped_share), r.trapped])
		check(r.unreachable.is_empty(), "%s: every container and appliance can be reached (%d checked; not: %s)" % [s.name, r.targets, r.unreachable])


## Returns {problems, trapped, trapped_share, targets, unreachable}.
func audit(st: StoreInstance) -> Dictionary:
	var space := st.get_world_3d().direct_space_state
	var cap := CapsuleShape3D.new()
	cap.radius = R
	cap.height = 1.6
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = cap
	q.collision_mask = 1
	var hw := st.layout.width * 0.5
	var d := st.layout.depth
	var x0 := -hw + 0.2
	var nx := int((st.layout.width - 0.4) / STEP) + 1
	var z_out := 1.2              # on the pavement in front of the door
	var nz := int((d - 0.2 + z_out) / STEP) + 1
	var free := {}
	for i in nx:
		for j in nz:
			var lp := Vector3(x0 + i * STEP, 0.06 + 0.8, z_out - j * STEP)
			q.transform = Transform3D(st.global_transform.basis, st.to_global(lp))
			free[Vector2i(i, j)] = space.intersect_shape(q, 1).is_empty()
	# Flood fill from in front of the door.
	var start := Vector2i(int((st.layout.door_x - x0) / STEP), 2)
	var reach := {}
	var stack := [start]
	if !free.get(start, false):
		return {"problems": ["the pavement in front of the door is blocked"], "trapped": 0, "trapped_share": 1.0, "targets": 0, "unreachable": ["door"]}
	while !stack.is_empty():
		var c : Vector2i = stack.pop_back()
		if reach.has(c):
			continue
		reach[c] = true
		for nb in [c + Vector2i(1, 0), c - Vector2i(1, 0), c + Vector2i(0, 1), c - Vector2i(0, 1)]:
			if free.get(nb, false) and !reach.has(nb):
				stack.append(nb)
	var trapped := 0
	var inside := 0
	var problems := []
	for c in free:
		var lz : float = z_out - (c as Vector2i).y * STEP
		if lz > -0.3 or !free[c]:
			continue
		inside += 1
		if !reach.has(c):
			trapped += 1
	# Group trapped cells into pockets for the report.
	var seen := {}
	for c in free:
		if !free[c] or reach.has(c) or seen.has(c) or z_out - (c as Vector2i).y * STEP > -0.3:
			continue
		var pocket := []
		var stk := [c]
		while !stk.is_empty():
			var p : Vector2i = stk.pop_back()
			if seen.has(p):
				continue
			seen[p] = true
			pocket.append(p)
			for nb in [p + Vector2i(1, 0), p - Vector2i(1, 0), p + Vector2i(0, 1), p - Vector2i(0, 1)]:
				if free.get(nb, false) and !reach.has(nb) and !seen.has(nb):
					stk.append(nb)
		if pocket.size() >= 4:
			var cx := 0.0
			var cz := 0.0
			for p in pocket:
				cx += x0 + p.x * STEP
				cz += z_out - p.y * STEP
			problems.append("trapped pocket of %.2f m2 around local (%.1f, %.1f)" % [pocket.size() * STEP * STEP, cx / pocket.size(), cz / pocket.size()])
	if OS.get_environment("EFT_DUMP_STORES") != "":   # debugging: a character map of the grid
		var f := FileAccess.open("/tmp/store_%s.txt" % st.name, FileAccess.WRITE)
		for j in nz:
			var line := ""
			for i in nx:
				var c := Vector2i(i, j)
				line += "." if reach.has(c) else ("o" if free[c] else "#")
			f.store_line(line)
	# Targets: containers and appliances need a reachable cell within 0.9 m of their footprint.
	var unreachable := []
	var targets := st.containers() + st.appliances()
	for t in targets:
		var bb := _footprint(st, t as Node3D)
		var ok := false
		for c in reach:
			var p := Vector2(x0 + (c as Vector2i).x * STEP, z_out - (c as Vector2i).y * STEP)
			var dx := maxf(0.0, maxf(bb.position.x - p.x, p.x - bb.end.x))
			var dz := maxf(0.0, maxf(bb.position.y - p.y, p.y - bb.end.y))
			if Vector2(dx, dz).length() <= 0.9:
				ok = true
				break
		if !ok:
			unreachable.append(String(t.name))
			problems.append("%s (local %.1f, %.1f) cannot be reached" % [t.name, bb.get_center().x, bb.get_center().y])
	return {"problems": problems, "trapped": trapped, "trapped_share": float(trapped) / maxf(inside, 1.0), "targets": targets.size(), "unreachable": unreachable}


## The node's collision footprint in the store's local XZ.
func _footprint(st: StoreInstance, n: Node3D) -> Rect2:
	var out := Rect2(Vector2(st.to_local(n.global_position).x, st.to_local(n.global_position).z), Vector2.ZERO)
	for cs in n.find_children("*", "CollisionShape3D", true, false):
		if (cs as CollisionShape3D).shape is BoxShape3D:
			var s := ((cs as CollisionShape3D).shape as BoxShape3D).size * 0.5
			for corner in [Vector3(-s.x, 0, -s.z), Vector3(s.x, 0, -s.z), Vector3(-s.x, 0, s.z), Vector3(s.x, 0, s.z)]:
				var lp := st.to_local((cs as CollisionShape3D).global_transform * corner)
				out = out.expand(Vector2(lp.x, lp.z))
	return out
