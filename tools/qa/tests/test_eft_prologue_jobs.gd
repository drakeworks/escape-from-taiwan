extends "res://tools/qa/test_case.gd"
## WP-258 (D-330, fixes 2 and 6 of the review): the last shift is worked, not watched.
## - A robot with real keys goes wherever the marker on the screen points and presses "interact" there: it does every job, never waits more than 15 seconds for
##   something to do, and the porter turns no later than before (89 s).
## - The jobs in another order; the work stops when he walks away and goes on from there; the carton can be set down; a shove lets go of the mop.
## - Who does nothing at all reaches the porter, has the umbrella in his hand and keeps none of the jobs on his list; what he carried is set down.
## QA_TIMEOUT: 420
## QA_ARGS: --fixed-fps 60

const PROLOGUE := "res://game/story/prologue/famiway_prologue.tscn"
const MISSION := &"a1_prologue"
## When the porter stood up in 0285, with somebody who gave Mr. Wu his tea at once.
const BEFORE := 89.0
const KEYS := ["forward", "interact", "sprint", "melee"]

var p : EFTPlayer
var pro : FamiWayPrologue
var mm : Node
var tracker : MissionTracker
var s := 0.0


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	mm = get_node("/root/MissionManager")
	StorySequence.fast = false
	Lessons.enabled = false
	await _robot()
	await _other_order()
	await _nobody()
	Lessons.enabled = true


func _open() -> void:
	mm.reset()
	if is_instance_valid(pro):
		pro.name = "Old"
		pro.process_mode = Node.PROCESS_MODE_DISABLED
	CogitoSceneManager.start_new_game(PROLOGUE)
	pro = await wait_for_scene("FamiWayPrologue", 60.0) as FamiWayPrologue
	await frames(5)
	p = StoryKit.player(get_tree()) as EFTPlayer
	tracker = p.find_children("*", "MissionTracker", true, false).front() if !p.find_children("*", "MissionTracker", true, false).is_empty() else get_tree().root.find_children("*", "MissionTracker", true, false).back()
	s = 0.0
	pro.start()


func _let_go() -> void:
	for a in KEYS:
		if Input.is_action_pressed(a):
			release(a)


## His body and his look towards [param at], as fast as a hand with a mouse; metres along the floor.
func _look(at: Vector3) -> float:
	var eye := p.get_viewport().get_camera_3d().global_position
	var d := at - eye
	var flat := Vector2(d.x, d.z).length()
	p.rotation.y = lerp_angle(p.rotation.y, atan2(-d.x, -d.z), 0.16)
	var head := p.get_node("Neck/Head") as Node3D
	head.rotation.x = lerpf(head.rotation.x, clampf(atan2(d.y, maxf(flat, 0.3)), -1.3, 1.2), 0.16)
	return flat


var _way := PackedVector3Array()
var _way_to := Vector3.INF
var _way_at := 0.0


## The next corner of the way to [param to]: looked up once, and again when he has not come nearer for three seconds.
func _next(to: Vector3) -> Vector3:
	if !_way_to.is_equal_approx(to) or s - _way_at > 3.0:
		_way = NavigationServer3D.map_get_path(p.get_world_3d().navigation_map, p.global_position, to, true)
		_way_to = to
		_way_at = s
	while _way.size() > 1 and Vector2(_way[0].x - p.global_position.x, _way[0].z - p.global_position.z).length() < 0.35:
		_way.remove_at(0)
		_way_at = s
	return _way[0] if !_way.is_empty() else to


func _sees(body: Node) -> bool:
	return p.player_interaction_component.interactable == body


func _robot() -> void:
	await _open()
	get_tree().node_added.connect(_hear)
	var gap := 0.0
	var worst := 0.0
	var when := 0.0
	var done := {}
	var steps := {}
	var hold := 0.0
	var pressed := 0.0
	var step_ := ""
	while s < 150.0 and pro.stage != "fight":
		await get_tree().physics_frame
		var dt := get_physics_process_delta_time()
		s += dt
		var cur = mm.current_objective(MISSION) if mm.is_active(MISSION) else null
		if cur and String(cur.id) != step_:
			step_ = String(cur.id)
			steps[step_] = s
			print("  %.1f  tracker: %s %s" % [s, cur.text, tracker.objective_lines()])
		for j in ["coffee", "mop", "lock", "noodles", "own", "eggs", "call", "arm"]:
			if !done.has(j) and mm.is_active(MISSION) and mm.is_objective_done(MISSION, StringName(j)):
				done[j] = s
				print("  %.1f  done: %s" % [s, j])
		var mark : Node3D = tracker._marker_target if is_instance_valid(tracker._marker_target) else null
		gap = 0.0 if mark else gap + dt
		if gap > worst:
			worst = gap
			when = s
		pressed -= dt
		hold -= dt
		if hold > 0.0:
			continue
		if Input.is_action_pressed("interact"):
			release("interact")
			continue
		if OS.has_environment("ROBOT") and Engine.get_physics_frames() % 60 == 0:
			print("  PROBE %.1f  at %s, %s" % [s, p.global_position.snapped(Vector3.ONE * 0.1), pro.npcs.keys().map(func(k): return "%s %s %.1f" % [k, pro.npcs[k].global_position.snapped(Vector3.ONE * 0.1), pro.npcs[k].velocity.length()] if is_instance_valid(pro.npcs[k]) else k)])
		if mark == null or pro.shift.mop.busy or pro.shift.shelf.busy:
			_let_go()
			continue
		var body := mark.get_parent()
		if body == pro:
			body = pro.back_door
		var at := mark.global_position
		var flat := _look(at) if p.global_position.distance_to(at) < 2.4 else _look(_next(at) + Vector3(0, 1.3, 0))
		if _sees(body) and flat < 2.3:
			if Input.is_action_pressed("forward"):
				release("forward")
			elif pressed <= 0.0:
				press("interact")
				hold = 0.1
				pressed = 0.6
		elif flat > 0.9 or p.global_position.distance_to(at) >= 2.4:
			if !Input.is_action_pressed("forward"):
				press("forward")
		elif Input.is_action_pressed("forward"):
			release("forward")
	_let_go()
	get_tree().node_added.disconnect(_hear)
	check(pro.stage == "fight", "the porter has turned")
	check(["coffee", "mop", "lock", "noodles", "own", "eggs", "call", "arm"].all(func(j): return done.has(j)), "every job is done by a robot that goes where the marker is (%s)" % [done])
	check(worst <= 15.0, "never more than 15 s without something to do (the longest: %.1f s, until %.1f s)" % [worst, when])
	check(s <= BEFORE, "he who works has no longer to wait for the porter than before: %.1f s (0285: %.0f s)" % [s, BEFORE])
	check(float(done.get("call", 999.0)) < float(steps.get("porter", 0.0)) and float(done.get("arm", 999.0)) <= float(steps.get("porter", 0.0)), "he has rung and has the umbrella before the porter gets up (%s)" % [steps])
	check(pro.shift.locked and pro.shift._bowls.filter(func(b): return b.visible).size() >= 7, "eight bowls on the board (one of them is Ting's)")


func _hear(n: Node) -> void:
	if n is StorySequence:
		(n as StorySequence).line_started.connect(func(id): print("  %.1f  says %s" % [s, id]))


func _wait(f: Callable, limit := 60.0) -> bool:
	return await wait_until(f, limit)


func _stand(at: Vector3) -> void:
	p.global_position = at
	p.velocity = Vector3.ZERO
	await frames(3)


func _listed(text: String) -> bool:
	return Array(tracker.objective_lines()).any(func(l): return text in l)


func _other_order() -> void:
	await _open()
	var sh := pro.shift
	check(await _wait(func(): return !pro.tea.interaction_nodes.is_empty(), 20.0) and !sh.mop.offered and !sh.can_lock and !_listed("Mop"), "no jobs before the tea is given")
	pro.tea.interact(p.player_interaction_component)
	await frames(3)
	check(_listed("Mop") and _listed("noodle") and _listed("Lock") and !_listed("optional"), "then there are four (%s)" % [tracker.objective_lines()])
	check(tracker._marker_target and tracker._marker_target.get_parent() == sh.coffee, "the marker stands at the first of them")
	# the back door first
	pro.on_back_door(p.player_interaction_component)
	check(sh.locked and mm.is_objective_done(MISSION, &"lock") and pro.back_door.interaction_text == "Back door: locked", "the back door is locked first")
	pro.on_back_door(p.player_interaction_component)
	check(pro.stage == "shift", "and nobody goes home by it yet")
	# the noodles: set down on the way, and taken up again
	check(!sh.shelf.offered, "nothing to fill the shelf with yet")
	sh.carton.take()
	await frames(3)
	check(sh.carton.carried() and sh.carton.held != null and sh.shelf.offered and !mm.has_flag("a1_noodles"), "the carton in both hands; no flag of the story's")
	sh.carton.set_down()
	await frames(3)
	check(!sh.carton.carried() and is_instance_valid(sh.carton.lying) and !sh.shelf.offered, "set down; the shelf waits")
	sh.carton.take()
	await frames(3)
	await _stand(sh.shelf.global_position + Vector3(0.8, 0.1 - sh.shelf.global_position.y, 0))
	sh.shelf.interact(null)
	await seconds(2.0)
	var half := sh._up
	await _stand(Vector3(1.3, 0.1, -5.5))
	check(half > 1 and half < 8 and !sh.shelf.busy and !sh.shelf.finished, "he walks away with the shelf half full (%d of 8)" % half)
	await _stand(sh.shelf.global_position + Vector3(0.8, 0.1 - sh.shelf.global_position.y, 0))
	sh.shelf.interact(null)
	await seconds(0.1)
	check(sh._up >= half, "and goes on from there")
	check(await _wait(func(): return mm.is_objective_done(MISSION, &"noodles"), 5.0) and !sh.carton.carried() and sh.carton.held == null, "the shelf is full, his hands are free")
	# the floor, with a shove in the middle
	await _stand(sh.mop.global_position + Vector3(0.9, 0.1, -0.4))
	sh.mop.interact(null)
	await seconds(1.0)
	var bar := get_tree().root.find_children("*", "EFTSearchProgress", true, false).filter(func(b): return b.visible)
	check(!bar.is_empty() and bar[0]._label.text == "Mopping the floor…" and sh.is_in_group(&"hands_full"), "a bar says what he is doing")
	var room := p.get_viewport().get_visible_rect().size
	var where_ : Rect2 = bar[0].shown_at() if !bar.is_empty() else Rect2()
	check(absf(where_.get_center().x - room.x * 0.5) < 3.0 and where_.position.y > room.y * 0.5 and where_.end.y < room.y * 0.72, "under the crosshair (KI-139: %s in %s)" % [where_, room])
	get_tree().call_group(&"hands_full", &"set_down")
	check(!sh.mop.busy and !sh.is_in_group(&"hands_full") and sh._mop.transform.is_equal_approx(sh._mop_rest), "a shove lets go of the mop: it stands in its bucket")
	sh.mop.interact(null)
	check(await _wait(func(): return mm.is_objective_done(MISSION, &"mop"), 3.5), "the rest of the floor takes no more than the rest of the time")
	await frames(3)
	sh.coffee.interact(null)
	await frames(3)
	check(sh._sign.visible and tracker._marker_target == null and _listed("✓ Mop"), "all four ticked, nothing marked")
	# what they want of him
	check(await _wait(func(): return sh.own.offered, 60.0) and _listed("Put your umbrella") and !sh.own_stand.offered, "Auntie Hui has laid his umbrella on the counter")
	await _stand(pro._counter_spot())
	sh.own.interact(null)
	await frames(3)
	check(sh.own_held.carried() and sh.own_stand.offered, "in his hand; the stand is marked")
	sh.own_stand.interact(null)
	await frames(3)
	check(!sh.own_held.carried() and mm.is_objective_done(MISSION, &"own") and pro.su.visible and pro.su.global_position.distance_to(pro.store.to_global(LocalThings.stand(pro.store.layout))) < 0.1, "and in the stand")
	check(await _wait(func(): return sh.eggs.offered, 60.0) and tracker._marker_target != null, "Auntie Hui wants her eggs, and they are marked")
	await _stand(pro._counter_spot())
	sh.eggs.interact(null)
	await seconds(1.5)
	check(mm.is_objective_done(MISSION, &"eggs") and pro.npcs["hui"].find_children("*", "MultiMeshInstance3D", true, false).size() >= 2, "the eggs in one hand, the newspaper in the other")
	check(await _wait(func(): return sh.phone.offered, 40.0) and !_listed("noodle") and !_listed("Mop"), "the telephone; the list of jobs is gone")
	sh.phone.interact(null)
	await frames(3)
	check(_listed("Take the big umbrella") and sh.umbrella.offered and tracker._marker_target and tracker._marker_target.get_parent() == sh.umbrella, "who rings at once can take the umbrella at once")
	sh.umbrella.interact(null)
	await frames(3)
	check(_listed("Stay behind the counter") and !_listed("Stop the porter") and pro.npcs.has("porter"), "nobody is told to stop a porter who is still himself")
	check(await _wait(func(): return pro.stage == "fight", 40.0) and _listed("Stop the porter"), "until he is not")


## Hands off, but for a carton that he has picked up and never brings anywhere.
func _nobody() -> void:
	await _open()
	var from := Engine.get_physics_frames()
	check(await _wait(func(): return pro.shift.on, 60.0), "Mr. Wu takes his tea himself after a while, and there are jobs")
	pro.shift.carton.take()
	check(await _wait(func(): return pro.stage == "fight", 120.0), "who does none of them gets to the porter")
	s = (Engine.get_physics_frames() - from) / 60.0
	check(s < 110.0, "in %.0f s, hands off" % s)
	check(["shift", "hui", "eggs", "late", "call", "arm", "behind"].all(func(i): return mm.is_objective_done(MISSION, StringName(i))) and !mm.is_objective_done(MISSION, &"mop"), "the story has done what was asked of him; the jobs are not done")
	check(pro.su.global_position.distance_to(pro.store.to_global(LocalThings.stand(pro.store.layout))) < 0.1 and !mm.is_objective_done(MISSION, &"own"), "his umbrella is in the stand all the same")
	check(!pro.shift.carton.carried() and !_listed("noodle") and !_listed("Mop") and !_listed("Lock"), "the carton is set down, and the list is short (%s)" % [tracker.objective_lines()])
	await seconds(1.0)
	var pic = p.player_interaction_component
	check(pic.is_wielding and EFTItemData.of(pic.equipped_wieldable_item).id == &"golf_umbrella", "the big umbrella is in his hand")
