extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1200
## WP-215: One Last Song (side_song). Forty under Mrs. Tseng's window, who stand; up the steel stair by the garage and over two planks; Uncle Bao and his
## thirty-one letters; loudspeaker, cable, petrol, gate; he sings and they go: out of the lane, round the corner, through the gate, all of them; Mrs. Tseng
## down her stair behind them, listening once; the gate pushed shut from outside; a hundred points. Then the other way: the machine by itself. The evenings.

const REGION := "res://game/world/regions/new_taipei/new_taipei_landing.tscn"

var mm : Node
var region : NewTaipeiLanding
var s : SmallScenes
var c : SideSong
var o : OldHouses
var p : Node3D


func _to(at: Vector3) -> void:
	p.global_position = at + Vector3(0, 1.0, 0)
	if p is CharacterBody3D:
		(p as CharacterBody3D).velocity = Vector3.ZERO


func _until(ok: Callable, seconds_ := 30.0) -> bool:
	var t0 := Time.get_ticks_msec()
	while !ok.call() and Time.get_ticks_msec() - t0 < seconds_ * 1000.0:
		s.tick(1.0)
		await frames(3)
	return ok.call()


func _walked(from: Vector3, to: Vector3) -> bool:
	var path := NavigationServer3D.map_get_path(region.get_world_3d().navigation_map, from, to, true)
	if path.is_empty() or path[-1].distance_to(to) > 1.3:
		print("PATH from %s to %s ends %s (%d)" % [from, to, path[-1] if path.size() else null, path.size()])
		return false
	return true


func _use(key: StringName) -> void:
	var b : StaticBody3D = c._props.get(key)
	check(b != null and is_instance_valid(b) and b.collision_layer != 0, "there is something to use: %s" % key)
	if b:
		b.interact(p.player_interaction_component)
		await wait_until(func(): return !c._playing, 10.0)
		await frames(4)


## From the machine to the gate, sung or not.
func _the_night(answer: int) -> void:
	_to(o.hut.at(3.4, 4.2))
	await frames(4)
	c._props[&"machine"].interact(p.player_interaction_component)
	var ok := await wait_until(func(): return DialogueBox.current(get_tree()) != null and !DialogueBox.current(get_tree()).choice_texts().is_empty(), 10.0)
	check(ok, "sing, or leave it down there")
	DialogueBox.current(get_tree()).dialogue.choose(answer)
	ok = await wait_until(func(): return c.singing and c.song != null and c.song.playing, 20.0)
	check(ok, "it begins")
	_to(Vector3(-318.0, OldHouses.ROOF, 55.0))
	Engine.time_scale = 5.0
	var t0 := Time.get_ticks_msec()
	while c.inside() < c.alive().size() and Time.get_ticks_msec() - t0 < 150000:
		await seconds(1.0)
	Engine.time_scale = 1.0
	var left := c.alive().filter(func(i): return !OldHouses.in_yard(i.global_position)).map(func(i): return [i.global_position.snapped(Vector3(0.1, 0.1, 0.1)), c._on_way.get(i, -1), i.current_state()])
	check(c.alive().size() == 40 and c.inside() == 40, "forty of them go up the lane, round the corner and through the gate (%d inside; %s)" % [c.inside(), left])


func _out() -> void:
	for i in c.alive():
		if !OldHouses.in_yard(i.global_position):
			var k := c.crowd.find(i)
			print("  info outside: %d at %s, on the way %s, its spot %s, %s, awake %s, held %s" % [k, i.global_position, c._on_way.get(i, -1), c._yard_spot(k), i.current_state(), i.perception.active, c._held.get(i)])


func _bring_her() -> void:
	_to(Vector3(-315.6, OldHouses.F3, 38.9))
	s.tick(1.0)
	await frames(6)
	check(_walked(Vector3(-312.0, OldHouses.F3, 38.9), Vector3(-316.5, OldHouses.F3, 38.8)), "out of her room by its door")
	check(c.tseng.mode == &"Follow" and o.flat_door.is_open and !o.door.is_locked, "she comes with him; her door is open")
	o.door.open_door(p) if !o.door.is_open else null
	for at in [Vector3(-315.6, 4.65, 45.9), Vector3(-317.7, 3.1, 39.0), Vector3(-316.6, 1.55, 45.9), Vector3(-317.7, 0.0, 38.8), Vector3(-317.7, 0.0, 36.0), Vector3(-313.0, 0.0, 35.8)]:
		_to(at)
		await _until(func(): return c.tseng.global_position.distance_to(p.global_position) < 4.6, 25.0)
	await _until(func(): return mm.get_flag("side_song_out", false), 25.0)
	check(mm.get_flag("side_song_out", false) and c.tseng.global_position.y < 1.0, "down the stair and out into the lane on her own feet (%s)" % c.tseng.global_position)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	Damageable.god_mode = true
	CogitoSceneManager.start_new_game(REGION)
	await wait_until(func(): return get_tree().get_first_node_in_group(&"new_taipei_landing") != null, 120.0)
	region = get_tree().get_first_node_in_group(&"new_taipei_landing") as NewTaipeiLanding
	check(region != null and region.old != null and region.small != null, "New Taipei loads, with two old houses behind the garage")
	if region == null or region.small == null:
		return
	await wait_until(func(): return StoryKit.player(get_tree()) != null, 30.0)
	await wait_until(func(): return region.navigation.navigation_mesh != null and region.navigation.navigation_mesh.get_polygon_count() > 0, 120.0)
	await frames(30)
	mm = get_node("/root/MissionManager")
	p = StoryKit.player(get_tree())
	s = region.small
	o = region.old
	c = s.stories.story(&"side_song") as SideSong
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.auto_spawn = false if "auto_spawn" in pop else false
	for f in ["a1_done", "a2_done", "a3_crossed", "a3_gate_open", "a3_rested", "a3_temple_in"]:
		mm.set_flag(f, true)
	for l in get_tree().get_nodes_in_group(&"environment_controller"):
		l.set_time_of_day(11.0)
	_to(Vector3(-337.5, 0.0, 30.0))
	s.tick(1.0)
	check(!mm.is_active(&"side_song") and c.crowd.is_empty(), "nothing before the industrial park")
	mm.set_flag("a3_industrial_done", true)
	s.tick(1.0)
	await frames(4)
	s.tick(1.0)
	check(mm.is_active(&"side_song") and c.crowd.size() == 40, "forty of them in the lane (%d)" % c.crowd.size())
	await seconds(1.5)
	check(c.crowd.all(func(i): return OldHouses.in_lane(i.global_position) and !i.is_physics_processing()), "they stand and look up")
	# --- The ways ---
	check(_walked(Vector3(-337.5, 0.1, 15.0), Vector3(-320.0, OldHouses.ROOF, 30.0)), "up the steel stair onto the garage's roof")
	check(_walked(Vector3(-320.0, OldHouses.ROOF, 30.0), Vector3(-326.0, OldHouses.ROOF, 38.7)), "over the planks onto Uncle Bao's")
	check(_walked(Vector3(-326.0, OldHouses.ROOF, 38.7), Vector3(-318.0, OldHouses.ROOF, 58.0)) and _walked(Vector3(-318.0, OldHouses.ROOF, 58.0), Vector3(-320.0, 0.1, 67.0)), "over the roofs and down into the yard")
	check(!_walked(Vector3(-298.5, 0.1, 69.0), Vector3(-306.0, 0.1, 69.0)) or !o.link.enabled, "its gate is shut")
	check(_walked(Vector3(-317.7, 0.1, 38.6), Vector3(-316.5, OldHouses.F3, 38.8)), "up her stair to the third floor")
	# --- She whispers ---
	_to(Vector3(-312.0, OldHouses.ROOF, 31.6))
	var ok := await _until(func(): return mm.get_flag("side_song_asked", false))
	check(ok and s.spoken.slice(-2) == ["side_song.01", "side_song.02"], "not so loud (%s)" % [s.spoken.slice(-2)])
	_to(o.hut.at(3.4, 2.4))
	ok = await _until(func(): return mm.get_flag("side_song_bao", false))
	check(ok and s.spoken.slice(-5) == ["side_song.03", "side_song.04", "side_song.05", "side_song.06", "side_song.07"] and c.bao.humanoid.pose == &"sit", "thirty-one complaints, all from her (%s)" % [s.spoken.slice(-5)])
	await frames(6)
	check(!c.lace.visible and !c._props.has(&"machine"), "the lace is off the machine; nothing is ready yet")
	# --- Four things ---
	await _use(&"take_box")
	check(c.box.carried() and !c._props.has(&"take_box"), "a loudspeaker in both hands")
	_to(Vector3(-317.0, 0.0, 64.0))
	await _use(&"hang_box")
	check(mm.get_flag("side_song_speaker", false) and !c.box.carried(), "on the yard's wall")
	await _use(&"take_cable")
	await _use(&"genset")
	check(mm.get_flag("side_song_cable", false), "its cable to the generator")
	await _use(&"genset")
	check(!mm.get_flag("side_song_petrol", false), "no petrol yet")
	StoryKit.give(get_tree(), &"fuel_can", 1)
	await _use(&"genset")
	check(mm.get_flag("side_song_petrol", false) and StoryKit.count(get_tree(), &"fuel_can") == 0, "one can of petrol")
	await _use(&"gate")
	check(mm.get_flag("side_song_gate", false) and o.gate_at < 0.05 and o.link.enabled, "the gate is open")
	check(mm.get_flag("side_song_ready", false) and c._props.has(&"machine"), "all four are ticked off")
	check(c.crowd.all(func(i): return OldHouses.in_lane(i.global_position)), "and nobody has stirred in the lane")
	# --- He sings ---
	await _the_night(0)
	check(mm.get_flag("side_song_live", false) and c.bao.global_position.distance_to(OldHouses.SONG_SPOT) < 1.0 and s.spoken.has("side_song.08") and s.spoken.has("side_song.09") and s.spoken.has("side_song.10"), "good evening, Zhonghe (%s)" % c.bao.global_position)
	_to(Vector3(-299.6, 0.0, 73.2))
	await frames(4)
	c._props[&"shut"].interact(p.player_interaction_component)
	await frames(4)
	check(!mm.get_flag("side_song_done", false) and o.gate_at < 0.05, "not without Mrs. Tseng")
	await _bring_her()
	check(s.spoken.has("side_song.11") and s.spoken.has("side_song.12"), "he's flat. Be quiet, I'm listening")
	_out()
	_to(Vector3(-299.6, 0.0, 73.2))
	await frames(6)
	c._props[&"shut"].interact(p.player_interaction_component)
	ok = await wait_until(func(): return mm.get_flag("side_song_done", false), 40.0)
	check(ok and o.gate_at > 0.99 and s.spoken[-1] == "side_song.13" and c.points != null and mm.is_completed(&"side_song"), "a hundred! Did you hear that? (%s)" % [s.spoken[-1]])
	await wait_until(func(): return c.tseng.global_position.y > 5.0, 10.0)
	check(c.tseng.global_position.y > 5.0 and c.bao.global_position.y > 5.0 and c.inside() == 40, "everybody is at home, and forty of them in the yard (she %s, he %s, %d)" % [c.tseng.global_position, c.bao.global_position, c.inside()])
	await frames(6)
	check(c.song != null and c.song.playing, "the machine plays on, as long as there is petrol")
	# --- The evening ---
	TimeSkip.skip(get_tree(), 8.3)
	_to(Vector3(-322.0, 0.0, 35.8))
	ok = await _until(func(): return s.spoken.has("side_song.16"), 20.0)
	check(ok, "complaint number thirty-two! It was too short!")
	await _until(func(): return c.song == null, 5.0)
	check(c.song == null, "the petrol is gone")
	# --- The other way ---
	await _until(func(): return mm.get_flag("side_song_told", false) and !c._playing, 10.0)
	for f in ["side_song_done", "side_song_live", "side_song_out", "side_song_told"]:
		mm.set_flag(f, false)
	mm.set_flag("side_song_evening", c.hours())
	mm.state[&"side_song"] = {"status": mm.Status.ACTIVE, "progress": {}, "elapsed": 0.0, "completions": 0}
	c._no_crowd()
	c._evening = false
	c.singing = false
	c.shut_now = false
	if c.points:
		c.points.queue_free()
	await frames(6)
	s.tick(1.0)
	c.sync()
	await frames(6)
	check(c.crowd.size() == 40 and c._props.has(&"machine"), "once more, the other answer")
	await _the_night(1)
	check(mm.get_flag("side_song_machine", false) and s.spoken.has("side_song.14") and OldHouses.in_yard(c.machine.global_position) and c.lace.visible, "the machine stands in the yard, its lace over it")
	await _bring_her()
	_to(Vector3(-299.6, 0.0, 73.2))
	await frames(6)
	c._props[&"shut"].interact(p.player_interaction_component)
	ok = await wait_until(func(): return mm.get_flag("side_song_done", false), 40.0)
	_out()
	print("  info out %s in %d of %d playing %s singing %s props %s" % [mm.get_flag("side_song_out", false), c.inside(), c.alive().size(), c._playing, c.singing, c._props.keys()])
	check(ok and s.spoken[-1] == "side_song.15", "it's going to be very quiet now (%s)" % [s.spoken[-1]])
	await frames(10)
	_to(SideSong.HIS_STEP + Vector3(0.8, 0, -1.6))
	ok = await _until(func(): return s.spoken.has("side_song.17"), 15.0)
	check(ok and c.bao.global_position.distance_to(SideSong.HIS_STEP) < 1.5, "well, go on, then (%s)" % c.bao.global_position)
