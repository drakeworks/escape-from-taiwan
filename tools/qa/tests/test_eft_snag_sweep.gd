extends "res://tools/qa/tests/test_eft_region_routes.gd"
## WP-190 (D-258): the snag sweep. The route tests prove paths on the infected's navigation mesh; this walks the
## player's own body. In each of the five regions (a new game there, the meshes baked, every door opened, as in
## test_eft_region_routes), the player walks from the site's start to up to [constant PER_REGION] targets (stores,
## outposts, departures, then the rest, nearest first, up to [constant MAX_PATH] m of path) by pressing forward
## and sprint and turning towards the next corner of the path, the way a player would. When he stops making
## progress he jumps and steps aside as a player would; if he is still held after [constant STUCK_S] s, that is a
## snag: its place is reported and he is put past it. Falling more than 3 m below the path is reported too.
## A region passes with no snag and no fall (a known one would go in KNOWN with its reason). Road exits are not
## walked into (their travel prompt stops the player, as it should).
## QA_TIMEOUT: 1500

const PER_REGION := 6
const MAX_PATH := 220.0
const STUCK_S := 4.0
const KNOWN := {}

var snags := []


## The side on which the way ahead is open after the fewest steps, as a player sees it. (By a coin's toss he went the wrong way
## beside the arcade at the 7GO now and then and leaned on the house's wall until he counted as held: full QA of 0268.)
func _free_side(p: Node3D) -> StringName:
	var ahead : Vector3 = -p.global_basis.z * 0.6
	for k in range(1, 9):
		for side in [&"right", &"left"]:
			var step : Vector3 = p.global_basis.x * (0.25 * k if side == &"right" else -0.25 * k)
			if !p.test_move(p.global_transform, step) and !p.test_move(p.global_transform.translated(step), ahead):
				return side
	return &"left" if randf() < 0.5 else &"right"


func _walk(p: Node3D, path: PackedVector3Array, key: String) -> Dictionary:
	var i := 1
	var t_total := 0.0
	var limit := 12.0
	for k in range(1, path.size()):
		limit += path[k].distance_to(path[k - 1]) / 2.5
	var last_pos := p.global_position
	var still := 0.0
	var nudged := false
	var snag_at := []
	var falls := 0
	Input.action_press(&"forward")
	Input.action_press(&"sprint")
	while i < path.size() and t_total < limit:
		var target := path[i]
		var flat := Vector3(target.x, p.global_position.y, target.z)
		if Vector2(p.global_position.x - target.x, p.global_position.z - target.z).length() < 0.4:          # (at 0.7 he cut the corner of the arcade at the 7GO and hung on it, by luck of his side step: WP-233)
			i += 1
			continue
		if flat.distance_to(p.global_position) > 0.05:
			p.look_at(flat, Vector3.UP)
		await get_tree().physics_frame
		var dt := get_physics_process_delta_time()
		t_total += dt
		if p.global_position.y < minf(target.y, path[i - 1].y) - 3.0:
			falls += 1
			snag_at.append(["fell", target])
			p.global_position = target + Vector3(0, 1.0, 0)
			p.velocity = Vector3.ZERO
			i += 1
			continue
		if Vector2(p.global_position.x - last_pos.x, p.global_position.z - last_pos.z).length() > 0.5:
			last_pos = p.global_position
			still = 0.0
			nudged = false
			continue
		still += dt
		if still > 1.2 and !nudged:
			nudged = true   # a player would hop and side-step
			Input.action_press(&"jump")
			Input.action_press(_free_side(p))
			await seconds(0.5)
			Input.action_release(&"jump")
			Input.action_release(&"left")
			Input.action_release(&"right")
		if still > STUCK_S:
			snag_at.append(["held", p.global_position.snapped(Vector3(0.1, 0.1, 0.1))])
			p.global_position = target + Vector3(0, 1.0, 0)   # past it
			p.velocity = Vector3.ZERO
			last_pos = p.global_position
			still = 0.0
			nudged = false
			i += 1
	Input.action_release(&"forward")
	Input.action_release(&"sprint")
	if p.get("is_showing_ui"):
		p.is_showing_ui = false
	return {"reached": i >= path.size(), "snags": snag_at, "seconds": t_total}


func run() -> void:
	PopulationManager.default_auto_spawn = false
	Damageable.god_mode = true
	var walked := 0
	for id in REGIONS:
		var def : RegionDefinition = get_node("/root/RegionManager").get_definition(id)
		CogitoSceneManager.start_new_game(def.scene_path)
		await wait_until(func(): return get_tree().current_scene != null and get_tree().current_scene.scene_file_path == def.scene_path, 120.0)
		await frames(30)
		var root := get_tree().current_scene
		var p := find_player()
		var map : RID = p.get_world_3d().navigation_map
		var bakers := root.find_children("*", "NavigationAutoBaker", true, false)
		await wait_until(func(): return bakers.all(func(b): return !is_instance_valid(b) or b.is_baked), 180.0)
		# Vehicles somebody can drive are put away: the walkable mesh rightly knows nothing of them, and a player looks
		# where he is going (test_eft_held_up has an infected go round one).
		for car in root.find_children("*", "DrivableCar", true, false):
			car.stow()
		for d in root.find_children("*", "CogitoDoor", true, false):
			d.is_locked = false
			d.open_door(p)
		await seconds(2.5)
		var pop := PopulationManager.find(get_tree())
		if pop:
			pop.kill_all()
		var targets := _targets(root)
		var arrivals := targets.filter(func(t): return t[0] == "arrival")
		var order := {"store": 0, "outpost": 1, "departure": 2, "exit": 3, "marker": 4, "arrival": 5}
		var plans := []
		for t in targets:
			if t[0] == "exit":
				continue
			for b in bakers:
				if !_bounds(b).has_point(t[2]):
					continue
				var st := _start(b, arrivals, map)
				if st.is_empty():
					break
				var goal := NavigationServer3D.map_get_closest_point(map, t[2])
				var path := NavigationServer3D.map_get_path(map, st[1], goal, true)
				var length := 0.0
				for k in range(1, path.size()):
					length += path[k].distance_to(path[k - 1])
				if path.size() >= 2 and length > 4.0 and length <= MAX_PATH:
					plans.append([order.get(t[0], 9), length, "%s/%s/%s" % [id, t[0], t[1]], path])
				break
		plans.sort_custom(func(a, b): return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
		var done := 0
		for plan in plans:
			if done >= PER_REGION:
				break
			var path : PackedVector3Array = plan[3]
			if p.get("is_showing_ui"):
				p.is_showing_ui = false
			p.global_position = path[0] + Vector3(0, 1.0, 0)
			p.velocity = Vector3.ZERO
			await frames(3)
			var r := await _walk(p, path, plan[2])
			done += 1
			walked += 1
			var real : Array = r.snags.filter(func(s): return !KNOWN.has(plan[2]))
			print("SNAG %s: %.0f m in %.1f s, reached %s, %s" % [plan[2], plan[1], r.seconds, r.reached, r.snags])
			if !real.is_empty() or !r.reached:
				snags.append([plan[2], r.reached, real])
		check(done > 0 or id == &"songshan", "%s: %d walks of the player's body" % [id, done])
	check(walked >= 14, "%d walks over the five regions" % walked)
	check(snags.is_empty(), "the player's body walks every route without a snag, a fall or running out of time: %s" % [snags])
