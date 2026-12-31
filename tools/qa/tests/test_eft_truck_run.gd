extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1500
## QA_ARGS: --fixed-fps 30
## WP-213: evening collection ([TruckRun]). The seat, the card, one can of petrol; Ah-Hui with two bags; the dead down Xinyi Road behind the tune; Commander
## Ko at the gate on a Wednesday; the yard, the guards busy, Zhen left alone; loaded afterwards, the truck stands where he left it.
## The truck drives itself here, from point to point down the middle of what is free.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const BEFORE := ["a1_prologue_done", "a1_home", "a1_fever_done", "a1_morning_done", "a1_hui_met", "a1_hui_home", "a1_kao", "a1_kao_word", "a1_kao_pills_done", "a1_rage_done", "a1_tower_done",
	"a1_radio_done", "a1_done", "a2_daan_done", "a2_broadcast", "a2_studio_done", "a2_studio_met", "a2_market_lead", "a2_maya_met", "a2_raid_won", "a2_maya_joined", "a2_market_done", "a2_power_heard",
	"a2_hosp_met", "a2_jun_found", "a2_jun_alive", "a2_hui_knows", "a2_evidence_2", "a2_evidence_found_said", "a2_hospital_out", "a2_hospital_done", "a2_lab_lead"]
## Down Xinyi Road's near lanes, left into Songren Road, right into the gate, across the yard.
const WAY := [Vector2(-20.0, 91.0), Vector2(60.0, 90.0), Vector2(140.0, 91.0), Vector2(180.0, 89.0), Vector2(197.0, 86.0), Vector2(214.0, 90.0), Vector2(243.0, 92.5), Vector2(255.0, 84.0), Vector2(284.0, 83.5), Vector2(300.0, 82.5), Vector2(306.5, 72.0),
	Vector2(308.5, 50.0), Vector2(309.0, 10.0), Vector2(310.0, -6.0), Vector2(317.0, -18.0), Vector2(328.0, -24.0), Vector2(340.0, -25.0), Vector2(352.0, -25.0), Vector2(366.0, -23.0)]

var stuck := []


## The point [param d] metres along the way.
func _along(d: float) -> Vector2:
	for i in WAY.size() - 1:
		var l : float = (WAY[i] as Vector2).distance_to(WAY[i + 1])
		if d <= l:
			return (WAY[i] as Vector2).lerp(WAY[i + 1], d / l)
		d -= l
	return WAY[-1]


## Follows the way as one drives: looking some metres ahead. Returns how far it came (the points passed).
func _drive(car: DrivableCar, until: Callable, limit := 300.0) -> int:
	var k := 0
	var t := 0.0
	var still := 0.0
	var done := 0.0
	var to_point := [0.0]
	for i in WAY.size() - 1:
		to_point.append(to_point[-1] + (WAY[i] as Vector2).distance_to(WAY[i + 1]))
	car.use_input_actions = false
	while k < WAY.size() and t < limit and !until.call():
		await get_tree().physics_frame
		var dt := 1.0 / 30.0
		t += dt
		var at := Vector2(car.global_position.x, car.global_position.z)
		while done < to_point[-1] and at.distance_to(_along(done + 0.5)) < at.distance_to(_along(done)):
			done += 0.5
		while k < WAY.size() and done >= to_point[k] - 4.0:
			k += 1
		var to := _along(done + 10.0) - at
		var nose := Vector2(car.global_basis.z.x, car.global_basis.z.z)
		var off := nose.angle_to(to)
		car.steer_input = clampf(-off * 1.6, -1.0, 1.0)
		car.throttle_input = 1.0 if car.speed_kmh() < (22.0 if absf(off) < 0.35 else 11.0) else 0.0
		car.handbrake = false
		still = still + dt if car.speed_kmh() < 1.5 else 0.0
		if still > 4.0:
			stuck.append(at)
			var box := BoxShape3D.new()
			box.size = Vector3(3.0, 1.4, 9.0)
			var q := PhysicsShapeQueryParameters3D.new()
			q.shape = box
			q.transform = car.global_transform.translated_local(Vector3(0, 1.0, 0))
			q.exclude = [car.get_rid()]
			q.collision_mask = 0xffffffff
			for h in car.get_world_3d().direct_space_state.intersect_shape(q, 16):   # what is in its way
				print("STUCK by ", (h.collider as Node).get_path(), " ", (h.collider as Node3D).global_position, " health ", car.get("health"), " fuel ", car.get("fuel"))
			break
	car.throttle_input = 0.0
	car.steer_input = 0.0
	car.handbrake = true
	return k


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	Damageable.god_mode = true
	var kept := load(REGION)   # here, not on the thread: at a fixed step the test's 90 seconds are over in two
	CogitoSceneManager.start_new_game(REGION)
	var region := await wait_for_scene("TaipeiRegion", 90.0) as TaipeiRegion
	check(region != null and kept != null, "Taipei loads")
	if region == null:
		return
	await frames(20)
	var mm := get_node("/root/MissionManager")
	var p := StoryKit.player(get_tree())
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
	for f in BEFORE:
		mm.set_flag(f, true)
	(get_tree().get_first_node_in_group(&"act1_director") as Act1Director).evaluate()
	await frames(30)
	region.get_node("Lighting").call("set_time_of_day", 18.0)
	var d := get_tree().get_first_node_in_group(&"act2_director") as Act2Director
	d.evaluate()
	await wait_until(func(): return d.truck_run != null, 20.0)
	var r := d.truck_run
	check(r != null and r.stage == "waiting" and r.seat != null and d.stage == "lab_road", "after Lulu's news the truck at the end of Lane A can be used")
	if r == null:
		return
	p.global_position = GarbageTruck.POS + Vector3(3.4, 1.0, -3.2)
	await wait_until(func(): return d.spoken.has("a2_truck.01"), 10.0)
	check(d.spoken.has("a2_truck.01"), "\"The garbage truck. He did his round every evening, until the tank was empty.\"")
	r.seat.interact(null)
	await frames(5)
	check(r.stage == "waiting" and !mm.get_flag("a2_truck_started", false), "no petrol: a card, and no more")
	StoryKit.give(get_tree(), &"fuel_can", 1)
	r.seat.interact(null)
	await wait_until(func(): return r.driven(), 10.0)
	check(r.driven() and StoryKit.count(get_tree(), &"fuel_can") == 0 and !r.old.visible and r.music.playing and mm.get_flag("a2_truck_started", false), "one can: Zhen at the wheel, and the tune")
	await seconds(1.0)
	var up := r.car.global_basis.y.y
	check(up > 0.97 and absf(r.car.global_position.y - 0.62) < 0.25 and r.car.speed_kmh() < 2.0, "it stands on its wheels (up %.2f, y %.2f, %.1f km/h)" % [up, r.car.global_position.y, r.car.speed_kmh()])
	var k := await _drive(r.car, func(): return r.stage == "yard")
	print("TRUCK points %d of %d, at %s, spawned %d, stuck %s, engine %.0f" % [k, WAY.size(), r.car.global_position, r.spawned, stuck, r.car.engine])
	check(d.spoken.has("a2_truck.02") and d.spoken.has("a2_truck.03") and d.spoken.has("a2_truck.04"), "Lane A: \"Wait! Wait! I've got two bags!\"")
	check(r.spawned >= 15 and d.spoken.has("a2_truck.05"), "down Xinyi Road they come out of the lanes and follow (%d)" % r.spawned)
	check(d.spoken.has("a2_truck.06") and d.spoken.has("a2_truck.07"), "Lulu has had three calls")
	check(stuck.is_empty() and r.stage == "yard", "the road is free for a truck all the way into the yard (stuck at %s)" % [stuck])
	if r.stage != "yard":
		return
	await wait_until(func(): return d.spoken.has("a2_truck.11"), 15.0)
	var at_gate := ["a2_truck.08", "a2_truck.09", "a2_truck.10", "a2_truck.11"]
	check(d.spoken.filter(func(x): return x in at_gate) == at_gate and !d.spoken.has("a2_lab.01") and !d.spoken.has("a2_lab_ko.01"), "\"It's Wednesday. There is no collection on Wednesday.\"")
	check(mm.get_flag("a2_truck_used", false) and mm.get_flag("a2_lab_in", false) and !mm.get_flag("a2_lab_quiet", false), "in by the front")
	r.car.exit()
	await frames(10)
	check(!p.has_meta(&"in_vehicle"), "he gets out")
	var near := r.crowd.filter(func(i): return is_instance_valid(i) and !i.is_dead and i.global_position.distance_to(r.car.global_position) < 60.0).size()
	var t0 := 0.0
	var fought := false
	var at_zhen := 0
	while t0 < 25.0:
		await seconds(0.5)
		t0 += 0.5
		for g in r.guards:
			if is_instance_valid(g) and !g.is_dead:
				fought = fought or g.target is Infected
				if g.mode == PenglaiGuard.Mode.COMBAT and g.target == p:
					at_zhen += 1
	var inside : int = d.lab.guards.filter(func(g): return is_instance_valid(g) and !g.is_dead and NangangLab.B.has_point(Vector2(g.global_position.x, g.global_position.z))).size()
	check(near >= 15 and fought and at_zhen == 0, "behind it comes everybody (%d near), the guards have their hands full, and leave Zhen alone (%d)" % [near, at_zhen])
	check(inside == 0, "nobody is left in the building (%d)" % inside)
	var at = mm.get_flag("a2_truck_at", [])
	check(at is Array and at.size() == 3 and Vector2(at[0], at[1]).distance_to(Vector2(r.car.global_position.x, r.car.global_position.z)) < 1.0, "where it stands is kept (%s)" % [at])
	# After a load: a truck in the yard, silent; none at the kerb.
	r.car.queue_free()
	r.queue_free()
	d.truck_run = null
	await frames(5)
	d._truck()
	await frames(5)
	var left := region.get_node_or_null(^"GarbageTruckLeft") as Node3D
	check(d.truck_run.stage == "done" and left != null and !(region.find_child("XinyiSouth", true, false).garbage_truck as Node3D).visible, "loaded afterwards: it stands in the yard")
	Damageable.god_mode = false
	StorySequence.fast = false
