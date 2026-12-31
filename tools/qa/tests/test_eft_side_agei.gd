extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 900
## WP-215: A-gei for One (side_agei). Mrs. Yeh's shop on Tamsui's old street: she has eaten already; three knocks; the tray in both hands, the key, a room with
## a window on the river; an old man in a tie, whose son is late (or who is told the truth); the half bowl down to her; something for three; a bell on the
## door. Afterwards: a hot a-gei once a day, the pier at dusk, "come on a Sunday".

const REGION := "res://game/world/regions/tamsui/tamsui_region.tscn"

var mm : Node
var region : TamsuiRegion
var s : SmallScenes
var c : SideAgei
var h : AgeiHouse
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


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	CogitoSceneManager.start_new_game(REGION)
	await wait_until(func(): return get_tree().get_first_node_in_group(&"tamsui_region") != null, 120.0)
	region = get_tree().get_first_node_in_group(&"tamsui_region") as TamsuiRegion
	check(region != null and region.agei != null and region.small != null, "Tamsui loads, with Mrs. Yeh's house in the old street")
	if region == null or region.small == null:
		return
	await wait_until(func(): return StoryKit.player(get_tree()) != null, 30.0)
	await frames(30)
	mm = get_node("/root/MissionManager")
	p = StoryKit.player(get_tree())
	s = region.small
	h = region.agei
	c = s.stories.story(&"side_agei") as SideAgei
	for l in get_tree().get_nodes_in_group(&"environment_controller"):
		l.set_time_of_day(11.0)
	_to(Vector3(-16.0, 0.0, -2.0))
	s.tick(1.0)
	check(!mm.is_active(&"side_agei"), "nothing before Captain Chen")
	mm.start(&"a3_tamsui") if mm.status(&"a3_tamsui") != mm.Status.ACTIVE else null
	mm.state[&"a3_tamsui"] = {"status": mm.Status.ACTIVE, "progress": {}, "elapsed": 0.0, "completions": 0}
	s.tick(1.0)
	await frames(4)
	c.sync()
	check(mm.is_active(&"side_agei"), "past the only lit shop: a story in the journal")
	# --- The shop ---
	_to(Vector3(-16.2, 0.0, -10.2))
	var ok := await _until(func(): return mm.get_flag("side_agei_met", false))
	check(ok and s.spoken.slice(-5) == ["side_agei.01", "side_agei.02", "side_agei.03", "side_agei.04", "side_agei.05"], "she has eaten already (%s)" % [s.spoken.slice(-5)])
	await frames(4)
	check(h.door.is_locked and !h.door.is_open, "a locked door upstairs")
	await _use(&"tray")
	check(c.tray.carried() and mm.get_flag("side_agei_key", false), "the tray in both hands")
	# The stair takes him up.
	_to(Vector3(-12.95, 0.0, -12.2))
	await frames(10)
	var foot := p.global_position.y
	for k in 21:
		_to(Vector3(-12.95, AgeiHouse.GF * clampf((k - 1) / 20.0, 0.0, 1.0) + 0.25, -12.6 - 0.28 * k))
		await frames(3)
	await frames(20)
	check(p.global_position.y - foot > 3.3, "up the stair (%.2f m)" % (p.global_position.y - foot))
	_to(Vector3(-17.1, AgeiHouse.GF, -15.4))
	s.tick(1.0)
	await _use(&"door")
	ok = await wait_until(func(): return mm.get_flag("side_agei_open", false), 10.0)
	check(ok and !h.door.is_locked and h.door.is_open, "her key fits")
	# --- An old man at the window ---
	_to(Vector3(-17.0, AgeiHouse.GF, -11.5))
	s.tick(1.0)
	await _choose(0)
	ok = await _until(func(): return mm.get_flag("side_agei_up", false))
	check(ok and mm.get_flag("side_agei_son", false) and s.spoken.slice(-6) == ["side_agei.06", "side_agei.07", "side_agei.08", "side_agei.09", "side_agei.10", "side_agei.11"], "there you are. Is the ferry in? (%s)" % [s.spoken.slice(-6)])
	check(!c.tray.carried() and c.half.carried(), "half a bowl, to take down")
	# --- Half a bowl ---
	_to(Vector3(-16.4, 0.0, -10.4))
	await frames(4)
	await _use(&"serve")
	ok = await _until(func(): return mm.get_flag("side_agei_told", false))
	check(ok and !c.half.carried() and s.spoken.slice(-3) == ["side_agei.14", "side_agei.15", "side_agei.16"], "he says you give him yours (%s)" % [s.spoken.slice(-3)])
	# --- Something for three ---
	await frames(4)
	var had := c.foods().size()
	for f in c.foods():
		StoryKit.take(get_tree(), f[1], 1)
	await _use(&"cook")
	check(!mm.get_flag("side_agei_done", false), "not with an empty bag (he had %d)" % had)
	StoryKit.give(get_tree(), &"instant_noodles", 2)
	StoryKit.give(get_tree(), &"canned_food", 2)
	var hungry = p.get_attribute("hunger")
	hungry.value_current = 30.0
	await _use(&"cook")
	ok = await _until(func(): return mm.get_flag("side_agei_done", false), 30.0)
	check(ok and c.foods().size() == 1 and s.spoken.slice(-2) == ["side_agei.17", "side_agei.18"] and hungry.value_current > 60.0, "three. Sit down, before it gets cold (%s; %d left; hunger %.0f)" % [s.spoken.slice(-2), c.foods().size(), hungry.value_current])
	await frames(10)
	check(mm.is_completed(&"side_agei") and c.shown.has(&"bell") and h.door.is_open and p.get_node_or_null(^"Seated") == null, "a bell over the door; the door upstairs stands open; he is on his feet")
	check(c.mr.humanoid.pose == &"sit" and c.mr.global_position.y < 1.0, "Mr. Yeh sits at the table")
	# --- Afterwards ---
	_to(Vector3(-17.4, 0.0, -8.9))
	await _use(&"daily")
	check(StoryKit.count(get_tree(), &"a_gei") == 1 and !c.offers.has(&"daily"), "a hot a-gei, once a day")
	TimeSkip.skip(get_tree(), 4.0)
	_to(Vector3(-16.4, 0.0, -11.0))
	ok = await _until(func(): return s.spoken.has("side_agei.19"))
	check(ok, "come on a Sunday, if you can")
	for l in get_tree().get_nodes_in_group(&"environment_controller"):
		l.set_time_of_day(17.8)
	_to(Vector3(40.0, 0.0, 62.0))
	ok = await _until(func(): return c.mr.global_position.distance_to(SideAgei.PIER_END) < 1.0 and c.mrs.global_position.distance_to(SideAgei.PIER_END) < 1.0, 10.0)
	check(ok and is_instance_valid(c.hat), "at dusk they stand at the end of the pier, his hat in his hand (%s, %s)" % [c.mr.global_position, c.mrs.global_position])
