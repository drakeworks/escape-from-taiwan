extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1500
## WP-215: Two Tickets (side_tickets). A bride with two tickets on Tamsui's pier; at nine a light on the other side. By fireworks: two waves along the
## promenade, and a rowing boat out of the dark. By Captain Chen's small boat: it leaks on the left, and he brings him over himself. Then one round table,
## a red envelope, and afterwards her lamp on the pier, answered every night.

const REGION := "res://game/world/regions/tamsui/tamsui_region.tscn"

var mm : Node
var region : TamsuiRegion
var s : SmallScenes
var c : SideTickets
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


## Tamsui, by day, and the bride's story begun: she waits with two tickets.
func _begin() -> bool:
	CogitoSceneManager.start_new_game(REGION)
	await seconds(1.0)
	await wait_until(func(): return get_tree().get_first_node_in_group(&"tamsui_region") != null and StoryKit.player(get_tree()) != null, 120.0)
	region = get_tree().get_first_node_in_group(&"tamsui_region") as TamsuiRegion
	if region == null or region.small == null:
		check(false, "Tamsui loads, with its small scenes")
		return false
	await wait_until(func(): return region.navigation.navigation_mesh != null and region.navigation.navigation_mesh.get_polygon_count() > 0, 200.0)
	await frames(30)
	mm = get_node("/root/MissionManager")
	p = StoryKit.player(get_tree())
	s = region.small
	c = s.stories.story(&"side_tickets") as SideTickets
	_clock(19.0)
	return true


func _meets_her() -> void:
	_to(Vector3(39.0, 0.0, 80.0))
	s.tick(1.0)
	await frames(3)
	check(!mm.is_active(&"side_tickets") and c.bride == null, "nobody there before Captain Chen's part is done")
	mm.set_flag("a3_tamsui_done", true)
	c.ask_sync()
	var ok := await _until(func(): return mm.get_flag("side_tickets_met", false))
	check(ok and mm.is_active(&"side_tickets") and s.spoken.slice(-5) == ["side_tickets.01", "side_tickets.02", "side_tickets.03", "side_tickets.04", "side_tickets.05"], "is that the ferry? (%s)" % [s.spoken.slice(-5)])
	await frames(6)
	check(c.bride.humanoid.pose == &"sit" and is_instance_valid(c.tickets) and c._burning and c.shown.has(&"case"), "a bride on a suitcase, two tickets, her lamp lit")
	# Nine o'clock.
	await _use(&"wait")
	var glint := [false]
	ok = await _until(func():
		glint[0] = glint[0] or is_instance_valid(c.light) and c.light.visible
		return mm.get_flag("side_tickets_light", false), 40.0)
	check(ok and glint[0] and !c._burning and s.spoken.slice(-2) == ["side_tickets.06", "side_tickets.07"], "her lamp out; two flashes, then two again (%s)" % [s.spoken.slice(-2)])
	check(p.get_node_or_null(^"Seated") == null, "he is on his feet again")


## One table with a red plastic cloth.
func _wedding(gift: int) -> void:
	await _use(&"stay")
	check(!c._playing and !mm.get_flag("side_tickets_done", false), "not today")
	TimeSkip.skip(get_tree(), 20.0)
	_clock(17.5)
	s.tick(1.0)
	await _use(&"stay")
	await wait_until(func(): return c._table.size() > 10, 15.0)
	await _choose(gift)
	var ok := await _until(func(): return mm.get_flag("side_tickets_done", false), 40.0)
	await frames(10)
	check(ok and mm.is_completed(&"side_tickets") and s.spoken.slice(-3) == ["side_tickets.16", "side_tickets.17", "side_tickets.18"], "twenty tables, less nineteen (%s)" % [s.spoken.slice(-5)])
	check(p.get_node_or_null(^"Seated") == null and c._table.is_empty() and c.bride.visible and c.groom.visible and c.bride.humanoid.pose != &"sit", "the table is gone; the two are there")
	check(c._burning and c._on_the_pier(p.global_position), "her lamp burns on the pier")


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	if !(await _begin()):
		return
	# --- With fireworks ---
	await _meets_her()
	var caster = p.get_node(^"PowerCaster")
	if caster.is_unlocked(&"beehive_blast"):
		caster.unlocked.erase(&"beehive_blast")
	await _use(&"answer")
	await _choose(0)
	await frames(6)
	check(!mm.get_flag("side_tickets_fire", false) and !c._playing, "no fireworks: the aunties have some")
	caster.unlock(&"beehive_blast")
	Damageable.god_mode = true
	var map : RID = region.get_world_3d().navigation_map
	await _use(&"answer")
	await _choose(0)
	var ok := await wait_until(func(): return c.raid != null and c.raid.running, 30.0)
	check(ok and mm.get_flag("side_tickets_fire", false) and c.bride.humanoid.pose != &"sit" and s.spoken[-1] == "side_tickets.08", "the shoes; the rack over the water")
	var broken := []
	for src : Vector3 in c.raid.sources:
		var a := NavigationServer3D.map_get_closest_point(map, src)
		var path := NavigationServer3D.map_get_path(map, a, c.raid.goal, true)
		if path.is_empty() or path[-1].distance_to(c.raid.goal) > 1.5:
			broken.append([src, path[-1] if path.size() else null])
	check(broken.is_empty(), "all Tamsui can walk to the end of the pier (%s)" % [broken])
	var raid := c.raid
	var waves := []
	raid.wave_started.connect(func(_i, n): waves.append(n))
	var first := raid.alive.size()
	Engine.time_scale = 4.0
	var near := 99.0
	var t0 := Time.get_ticks_msec()
	while near > 9.0 and Time.get_ticks_msec() - t0 < 60000:
		await get_tree().physics_frame
		for i in raid.alive:
			if is_instance_valid(i):
				near = minf(near, i.global_position.distance_to(raid.goal))
	Engine.time_scale = 1.0
	check(first == 5 and near < 9.1, "%d of them, as far as the end of the pier (%.1f m)" % [first, near])
	t0 = Time.get_ticks_msec()
	while c.raid != null and Time.get_ticks_msec() - t0 < 60000:
		if is_instance_valid(raid):
			for i in raid.alive:
				if is_instance_valid(i) and !i.is_dead:
					i.damageable.apply_damage(DamageInfo.new(100000.0, DamageInfo.Type.ENVIRONMENTAL))
		await frames(5)
	ok = await wait_until(func(): return mm.get_flag("side_tickets_met_groom", false) and !c._playing, 40.0)
	check(waves == [7], "then seven more (%s)" % [waves])
	check(ok and s.spoken.slice(-4) == ["side_tickets.10", "side_tickets.11", "side_tickets.12", "side_tickets.13"], "he rowed it himself (%s)" % [s.spoken.slice(-4)])
	check(is_instance_valid(c.groom) and !is_instance_valid(c.boat) and region.get_node_or_null(^"PoHanRows") == null and c.tickets == null, "one Po-han, and no boat on the river")
	await _wedding(1)
	check(mm.get_flag("side_tickets_1400", false) and s.spoken.has("side_tickets.14"), "fourteen hundred: not with a four in it")
	# --- By boat ---
	Damageable.god_mode = false
	if !(await _begin()):
		return
	await _meets_her()
	await _use(&"answer")
	await _choose(1)
	await frames(6)
	check(mm.get_flag("side_tickets_boat", false) and c._burning and c.shown.has(&"rowboat"), "his small one, on the sand")
	_to(c._small_boat() + Vector3(1.6, 0.6, 0))
	s.tick(1.0)
	await _use(&"small_boat")
	ok = await wait_until(func(): return mm.get_flag("side_tickets_lent", false), 15.0)
	check(ok and s.spoken[-1] == "side_tickets.09", "she leaks on the left")
	await frames(6)
	# He never bails: she fills, and he is back on the sand.
	StorySequence.fast = false
	c._the_small_one(null)
	ok = await wait_until(func(): return c.row != null and c.row.boat != null and p.get_node_or_null(^"Seated") != null, 20.0)
	check(ok, "he sits in the boat")
	c.row.full = 0.97
	ok = await wait_until(func(): return c.row == null, 30.0)
	await seconds(4.0)
	check(ok and !c._playing and !mm.get_flag("side_tickets_met_groom", false) and p.global_position.distance_to(c._small_boat()) < 5.0, "she fills up: back on the sand (%s)" % p.global_position)
	# He bails when it is needed.
	StorySequence.fast = true
	_clock(21.2)
	s.tick(1.0)
	c._playing = false
	await _use(&"small_boat")
	await wait_until(func(): return c.row != null and c.row.boat != null, 20.0)
	var two := [false]
	ok = await wait_until(func():
		two[0] = two[0] or c.row != null and c.row.with_him
		return mm.get_flag("side_tickets_met_groom", false) and !c._playing, 90.0)
	check(ok and two[0] and c.row == null, "over by the light, and home by her lamp with one man more")
	check(c._on_the_pier(p.global_position) and p.get_node_or_null(^"Seated") == null and region.get_node_or_null(^"PoHanInTheBoat") == null, "on the pier, on his feet (%s)" % p.global_position)
	await _wedding(0)
	check(mm.get_flag("side_tickets_1200", false) and !s.spoken.has("side_tickets.14"), "twelve hundred")
	# Every night at nine the other side answers.
	c._flash_t = 0.0
	_clock(21.1)
	_to(Vector3(39.0, 0.0, 78.0))
	ok = await _until(func(): return is_instance_valid(c.light) and c.light.visible, 10.0)
	check(ok and c._burning, "at nine there is a light on the other side, and hers stays lit")
