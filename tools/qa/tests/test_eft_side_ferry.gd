extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1200
## WP-215: The Ferry (side_ferry). Keelung's terminal: 212 names, an orange under number 188, and the woman whose name it is. A key in the pocket of a coat;
## stall 56, its shutter down since that day; and what he tells her to do. Told: she walks with him to Colonel Ho, who writes it on the sheet himself, and
## opens the stall. Kept: two oranges, and a colonel who wonders why.

const REGION := "res://game/world/regions/keelung/keelung_region.tscn"

var mm : Node
var region : KeelungRegion
var s : SmallScenes
var c : SideFerry
var stall : Stall56
var p : Node3D


func _to(at: Vector3) -> void:
	p.global_position = at + Vector3(0, 1.0, 0)
	if p is CharacterBody3D:
		(p as CharacterBody3D).velocity = Vector3.ZERO


func _until(ok: Callable, seconds_ := 25.0) -> bool:
	var t0 := Time.get_ticks_msec()
	while !ok.call() and Time.get_ticks_msec() - t0 < seconds_ * 1000.0:
		s.tick(1.0)
		await frames(3)
	return ok.call()


func _use(key: StringName) -> void:
	var b : StaticBody3D = c.offers.get(key)
	check(b != null and is_instance_valid(b) and b.collision_layer != 0, "there is something to use: %s" % key)
	if b:
		b.interact(p.player_interaction_component)
		await frames(4)


func _choose(k: int) -> void:
	var ok := await wait_until(func(): return DialogueBox.current(get_tree()) != null and !DialogueBox.current(get_tree()).choice_texts().is_empty(), 15.0)
	check(ok, "a choice is asked for")
	if ok:
		DialogueBox.current(get_tree()).dialogue.choose(k)


func _clock(h: float) -> void:
	for l in get_tree().get_nodes_in_group(&"environment_controller"):
		l.set_time_of_day(h)


func _front() -> Vector3:
	return stall.to_global(Vector3(0, 0, 1.7))


## As far as the question: she has heard about the pan.
func _as_far_as_the_question() -> void:
	mm.set_flag("a3_authority_done", true)
	_clock(9.5)
	_to(SideFerry.HERS + Vector3(1.2, 0, 1.6))
	var ok := await _until(func(): return mm.get_flag("side_ferry_met", false))
	check(ok and mm.is_active(&"side_ferry") and s.spoken.slice(-6) == ["side_ferry.01", "side_ferry.02", "side_ferry.03", "side_ferry.04", "side_ferry.05", "side_ferry.06"], "number 188 (%s)" % [s.spoken.slice(-6)])
	await frames(4)
	check(c.shown.has(&"list") and c.shown.has(&"orange") and !c.shown.has(&"line"), "four sheets, an orange, no name written over")
	await _use(&"pocket")
	await frames(6)
	check(mm.get_flag("side_ferry_key", false), "a key with a wooden tag: 56")
	for n in get_tree().get_nodes_in_group(&"story_page"):
		n.queue_free()
	_to(_front())
	s.tick(1.0)
	await _use(&"shutter")
	ok = await _until(func(): return mm.get_flag("side_ferry_name", false))
	check(ok and stall.up > 0.95 and s.spoken[-1] == "side_ferry.07", "somebody washed the pan (up %.2f)" % stall.up)
	_to(SideFerry.HERS + Vector3(1.2, 0, 1.6))


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	CogitoSceneManager.start_new_game(REGION)
	await wait_until(func(): return get_tree().get_first_node_in_group(&"keelung_region") != null and StoryKit.player(get_tree()) != null, 120.0)
	region = get_tree().get_first_node_in_group(&"keelung_region") as KeelungRegion
	check(region != null and region.small != null and region.stall != null, "Keelung loads, with stall 56 in the lane")
	if region == null or region.small == null:
		return
	await wait_until(func(): return region.navigation.navigation_mesh != null and region.navigation.navigation_mesh.get_polygon_count() > 0, 200.0)
	await frames(30)
	mm = get_node("/root/MissionManager")
	p = StoryKit.player(get_tree())
	s = region.small
	c = s.stories.story(&"side_ferry") as SideFerry
	stall = region.stall
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
	_clock(9.5)
	_to(SideFerry.HERS + Vector3(1.2, 0, 1.6))
	s.tick(1.0)
	await frames(3)
	check(!mm.is_active(&"side_ferry") and c.zhu == null, "nobody at the wall before the Coast Guard lets him in")
	_to(_front())
	s.tick(1.0)
	check(stall.up == 0.0 and stall.lock.collision_layer != 0, "stall 56 is shut")
	await _as_far_as_the_question()
	# --- "Tell him. I'll come with you." ---
	c.tick(1.0)
	await _choose(0)
	await frames(6)
	check(mm.get_flag("side_ferry_told", false) and c.zhu.mode == &"Follow" and s.spoken.slice(-3) == ["side_ferry.08", "side_ferry.09", "side_ferry.10"], "what would you do? (%s)" % [s.spoken.slice(-3)])
	# She can walk it.
	var map : RID = region.get_world_3d().navigation_map
	var path := NavigationServer3D.map_get_path(map, c.zhu.global_position, Act3Keelung.DESK + Vector3(0, 0, 2.5), true)
	check(!path.is_empty() and path[-1].distance_to(Act3Keelung.DESK + Vector3(0, 0, 2.5)) < 2.5, "from the wall to the Colonel's desk there is a way (%s)" % [path[-1] if path.size() else null])
	var from := c.zhu.global_position
	_to(from + Vector3(0, 0, 12.0))
	Engine.time_scale = 4.0
	var ok := await wait_until(func(): return c.zhu.global_position.distance_to(from) > 4.0, 20.0)
	Engine.time_scale = 1.0
	check(ok, "she comes with him")
	var d := c.director()
	if d and d.ho == null:
		d.region = region   # (as after the road: act 3's own flags are not set here)
		d._place_people()
		await frames(6)
	check(d != null and d.ho != null and is_instance_valid(d.ho), "Colonel Ho is at his desk")
	var ho_at : Vector3 = d.ho.global_position
	_to(Act3Keelung.DESK + Vector3(0.8, 0, 3.0))
	c.zhu.global_position = Act3Keelung.DESK + Vector3(-1.0, 0.1, 3.6)
	var at_wall := [false]
	ok = await _until(func():
		at_wall[0] = at_wall[0] or d.ho.global_position.distance_to(SideFerry.LIST) < 2.5
		return mm.get_flag("side_ferry_done", false), 40.0)
	check(ok and at_wall[0] and s.spoken.slice(-3) == ["side_ferry.11", "side_ferry.12", "side_ferry.13"], "he goes to the wall himself, and asks how one writes it (%s)" % [s.spoken.slice(-3)])
	await frames(10)
	check(mm.is_completed(&"side_ferry") and c.shown.has(&"line") and c.shown.has(&"orange_2") and d.ho.global_position.distance_to(ho_at) < 0.5, "line 188 in his handwriting; two oranges; he is back at his desk")
	# --- Stall 56 is open ---
	_to(_front() + Vector3(0, 0, 0.6))
	c._called = 0.0
	ok = await _until(func(): return s.spoken[-1] == "side_ferry.14", 15.0)
	check(ok and c.zhu.global_position.distance_to(stall.global_position) < 1.5 and is_instance_valid(c._fry), "stall 56 smells of frying")
	await _use(&"squid")
	await wait_until(func(): return !c.offers.has(&"squid"), 4.0)
	check(StoryKit.count(get_tree(), &"fried_squid") == 1 and !c.offers.has(&"squid"), "fried squid, once a day (%d; %s, %s)" % [StoryKit.count(get_tree(), &"fried_squid"), mm.get_flag("side_ferry_meal_at", null), c.hours()])
	TimeSkip.skip(get_tree(), 25.0)
	_clock(12.0)
	c.sync()
	check(c.offers.has(&"squid"), "and tomorrow again")
	_clock(3.0)
	_to(SideFerry.HERS + Vector3(1.0, 0, 3.0))
	s.tick(1.0)
	await frames(4)
	check(c.zhu == null or !is_instance_valid(c.zhu), "nobody fries at three in the morning")
	# --- "Keep the name. Look after it." ---
	for k in ["met", "key", "open", "name", "told", "kept", "done", "why", "meal_at"]:
		mm.set_flag("side_ferry_" + k, false)
	mm.state.erase(&"side_ferry")
	stall.set_up(0.0)
	c._heard = false
	c._called = 0.0
	c._state = -1
	c.sync()
	await frames(4)
	await _as_far_as_the_question()
	c.tick(1.0)
	await _choose(1)
	ok = await _until(func(): return mm.get_flag("side_ferry_done", false))
	await frames(6)
	check(ok and mm.get_flag("side_ferry_kept", false) and s.spoken.slice(-2) == ["side_ferry.15", "side_ferry.16"] and !c.shown.has(&"line") and c.shown.has(&"orange_2"), "she will be the two of them (%s)" % [s.spoken.slice(-2)])
	_to(ho_at + Vector3(0.6, 0, 2.6))
	ok = await _until(func(): return mm.get_flag("side_ferry_why", false))
	check(ok and s.spoken[-1] == "side_ferry.17", "a colonel wonders why")
