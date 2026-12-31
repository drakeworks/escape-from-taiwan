extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 900
## WP-215: Class 3-2 (side_class). Thirty-one bowls at the Watch's kitchen; Yonghe High, its gate chained; in over the bicycle shed; the register: as long as he
## speaks the dead on the court do not move, and when the tape winds back they do; thirty pupils with their heads on their arms, a hand after each number;
## Pei-shan; both sides of the tape; thirty-one chairs; two rows on one rope across Zhulin Road, which stop when they lose sight of Zhen or one of the dead
## comes near; the gods laugh twice; jackets on the line, the morning's two rows, the number that counts down.

const REGION := "res://game/world/regions/new_taipei/new_taipei_landing.tscn"

var mm : Node
var region : NewTaipeiLanding
var s : SmallScenes
var c : SideClass
var h : YongheHigh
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


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	Damageable.god_mode = true
	CogitoSceneManager.start_new_game(REGION)
	await wait_until(func(): return get_tree().get_first_node_in_group(&"new_taipei_landing") != null, 120.0)
	region = get_tree().get_first_node_in_group(&"new_taipei_landing") as NewTaipeiLanding
	check(region != null and region.high != null and region.small != null, "New Taipei loads, with a school and its small scenes")
	if region == null or region.small == null:
		return
	await wait_until(func(): return StoryKit.player(get_tree()) != null, 30.0)
	await wait_until(func(): return region.navigation.navigation_mesh != null and region.navigation.navigation_mesh.get_polygon_count() > 0, 120.0)
	await frames(30)
	mm = get_node("/root/MissionManager")
	p = StoryKit.player(get_tree())
	s = region.small
	h = region.high
	c = s.stories.story(&"side_class") as SideClass
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
	var d := get_tree().get_first_node_in_group(&"act3_director") as Act3Director
	for f in ["a1_done", "a2_done", "a3_crossed", "a3_gate_open", "a3_rested", "a3_temple_in"]:
		mm.set_flag(f, true)
	mm.state[&"a3_temple"] = {"status": mm.Status.ACTIVE, "progress": {}, "elapsed": 0.0, "completions": 0}
	mm.complete(&"a3_temple", true)
	d._find_world()
	d._place_watch()
	await frames(10)
	# --- Thirty-one bowls ---
	check(c.bowls != null, "thirty-one bowls stand upside down on a table")
	_to(SideClass.TABLE + Vector3(2.6, 0, 1.6))
	var ok := await _until(func(): return mm.get_flag("side_class_asked", false))
	check(ok and mm.is_active(&"side_class") and s.spoken.has("side_class.01"), "she cooked for thirty-one (%s)" % [s.spoken])
	# --- The school ---
	check(!h.gate_open and h.links[0].enabled == false, "the gate is shut")
	var gate := Vector3(-139.0, 0.0, 48.1)
	check(!_walked(Vector3(-150.0, 0.1, 48.0), gate) or NavigationServer3D.map_get_path(region.get_world_3d().navigation_map, Vector3(-150.0, 0.1, 48.0), gate, true).size() > 0 and !h.gate_open, "nobody walks in")
	# Over the shed: up on the box, up on the wall, onto the roof. What he climbs is each time lower than he can reach.
	var space := region.get_world_3d().direct_space_state
	var top := func(x: float, z: float) -> float:
		var q := PhysicsRayQueryParameters3D.create(Vector3(x, 5.0, z), Vector3(x, -1.0, z), 1)
		var hit := space.intersect_ray(q)
		return hit.position.y if !hit.is_empty() else -9.0
	var box : float = top.call(YongheHigh.BOX.x, YongheHigh.BOX.z)
	var wall : float = top.call(YongheHigh.SITE.position.x, YongheHigh.BOX.z)
	var roof : float = top.call(YongheHigh.SHED.get_center().x, YongheHigh.BOX.z)
	check(box > 0.8 and box < 1.8 and wall - box < 1.8 and wall - box > 0.4 and roof > 1.8 and roof < 2.3, "a way in over the bicycle shed: the box %.2f, the wall %.2f, the roof %.2f" % [box, wall, roof])
	_to(Vector3(-133.0, 0.0, 60.0))
	ok = await _until(func(): return mm.get_flag("side_class_heard", false))
	check(ok and s.spoken.slice(-3) == ["side_class.02", "side_class.03", "side_class.04"], "somebody's calling the register (%s)" % [s.spoken.slice(-3)])
	check(c.dead.size() == 9 and c.klass != null and c.klass.pupils.size() == 30 and c._voices.size() == h.horns.size(), "nine on the court, thirty at their desks, five loudspeakers")
	_to(Vector3(-137.0, 0.0, 40.0))
	await wait_until(func(): return c.speaking and c.tape_at > 0.0, 20.0)
	await seconds(1.0)
	var was := c.dead.map(func(i): return i.global_position)
	await seconds(3.0)
	var moved := 0.0
	for k in c.dead.size():
		moved = maxf(moved, (c.dead[k] as Node3D).global_position.distance_to(was[k]))
	check(moved < 0.05 and c.dead.all(func(i): return !i.is_physics_processing()), "as long as he speaks they do not move (%.3f)" % moved)
	c._play_tape(float(c._times.to) + 0.5)
	await seconds(0.6)
	check(!c.speaking and c.dead.all(func(i): return i.is_physics_processing()), "when the tape winds back, they do")
	c._play_tape(4.0)
	await seconds(0.5)
	# --- Up the stair ---
	check(_walked(Vector3(-96.5, 0.1, 38.4), YongheHigh.corridor(64.0)), "up the stair and along the corridor on foot")
	var before := c.klass.raised
	c._play_tape(float(c._times.calls[4]) - 0.4)
	await wait_until(func(): return c.klass.raised > before, 10.0)
	await seconds(1.0)
	var hand := c.klass._hands.has(4)
	check(hand, "after number five a hand goes up")
	_to(Vector3(-91.6, YongheHigh.F2, 52.6))
	ok = await _until(func(): return mm.get_flag("side_class_met", false))
	check(ok and s.spoken.slice(-7) == ["side_class.05", "side_class.06", "side_class.07", "side_class.08", "side_class.09", "side_class.10", "side_class.11"], "are you somebody? (%s)" % [s.spoken.slice(-7)])
	await frames(5)
	# --- Side B ---
	check(c.deck.collision_layer == 3, "the rack by the broadcast room's door")
	_to(YongheHigh.corridor(63.2))
	await frames(4)
	c.deck.interact(p.player_interaction_component)
	ok = await wait_until(func(): return DialogueBox.current(get_tree()) != null and !DialogueBox.current(get_tree()).choice_texts().is_empty(), 10.0)
	check(ok and p.discoveries._card_text.text.contains("Side B: when somebody comes"), "the case says what is on it")
	DialogueBox.current(get_tree()).dialogue.choose(1)
	await wait_until(func(): return mm.get_flag("side_class_zhen", false), 10.0)
	check(StoryKit.count(get_tree(), &"tape_side_b") == 1 and c.tape_at < 0.0, "he keeps the tape, and it is quiet")
	_to(Vector3(-88.0, YongheHigh.F2, 53.2))
	ok = await wait_until(func(): return s.spoken.has("side_class.14"), 15.0)
	check(ok, "he did his job, every one of you, every morning")
	ok = await wait_until(func(): return c.klass != null and c.klass.standing, 10.0)
	check(ok and h.number.text == "23", "stand up, bow")
	ok = await wait_until(func(): return mm.get_flag("side_class_out", false) and !c._playing, 40.0)
	check(ok and h.number.text == "22" and c.line != null and c.klass == null, "she rubs out the number and writes one less")
	# --- The rope ---
	await frames(5)
	check(p.global_position.y < 1.6 and p.global_position.x < -136.0 and c.line.done == 0.0, "by the gate, in two rows")
	for i in c.dead:
		if is_instance_valid(i) and !i.is_dead:
			i.damageable.kill(null) if i.damageable.has_method("kill") else i.queue_free()
	if pop:
		pop.kill_all()
	await frames(10)
	check(c.line.why in ["", "sight"] and !c.line._moving, "they wait: the gate is chained")
	_to(Vector3(-139.6, 0.0, 48.1))
	c.unchain.interact(p.player_interaction_component)
	await frames(4)
	check(h.gate_open and mm.get_flag("side_class_gate", false), "the chain is off")
	Engine.time_scale = 4.0
	_to(Vector3(-146.0, 0.0, 48.0))
	s.tick(1.0)
	ok = await _until(func(): return c.line.done > 6.0, 20.0)
	check(ok and c.line.folk.size() == 8, "they come after him (%.1f m)" % c.line.done)
	_to(Vector3(-176.0, 0.0, 48.0))
	await frames(4)
	var at := c.line.done
	await seconds(1.0)
	check(c.line.why == "sight" and c.line.done - at < 0.4, "he is out of sight: they stop")
	_to(c.line.head() + Vector3(-6.0, 0, 0))
	var one := StoryKit.infected(region, c.line.head() + Vector3(-3.0, 0.05, 4.0))
	await seconds(0.6)
	at = c.line.done
	await seconds(1.0)
	check(c.line.why == "dead" and c.line.done - at < 0.4 and c.line._down, "one of the dead near: they crouch")
	one.queue_free()
	await frames(4)
	ok = await _until(func():
		_to(c.line.head() + Vector3(-5.0, 0, 0.9)) if c.line and is_instance_valid(c.line) else null
		return c._playing or mm.get_flag("side_class_done", false), 60.0)
	Engine.time_scale = 1.0
	check(ok, "to the temple's gate")
	ok = await wait_until(func(): return mm.get_flag("side_class_done", false) and !c._playing, 60.0)
	check(ok and c.laughing == 2 and s.spoken.slice(-2) == ["side_class.16", "side_class.17"], "the gods laugh twice, and then they say yes (%d, %s)" % [c.laughing, s.spoken.slice(-2)])
	await frames(4)
	check(mm.is_completed(&"side_class") and c.line == null and c.bowls == null and c._yard.size() > 8 and c.pei != null, "thirty-one jackets on the lines")
	# --- Afterwards ---
	check((c._yard[-1] as Label3D).text == "22", "a new board, the same number")
	TimeSkip.skip(get_tree(), 25.0)
	c.sync()
	check((c._yard[-1] as Label3D).text == "21", "the next day it is one less (%s)" % (c._yard[-1] as Label3D).text)
	_to(c.pei.global_position + Vector3(1.6, 0.0, -1.0))
	ok = await _until(func(): return mm.get_flag("side_class_b_said", false))
	check(ok and s.spoken.has("side_class.18") and StoryKit.count(get_tree(), &"tape_side_b") == 0, "there was another side to that tape: she takes it")
	var hour := RadioSchedule.hour(get_tree())
	TimeSkip.skip(get_tree(), fposmod(7.0 - hour, 24.0))
	_to(Vector3(-222.0, 0.0, 55.0))
	s.tick(1.0)
	await frames(3)
	check(c._rows.size() == 14 and c._morning != null, "in the morning, two rows on the steps, and somebody calls the numbers")
	# --- Loaded in the middle: the line waits at the gate ---
	mm.set_flag("side_class_done", false)
	mm.set_flag("side_class_gate", false)
	await frames(5)
	check(c.line != null and c.line.done == 0.0, "a save in the middle: they wait by the gate")
