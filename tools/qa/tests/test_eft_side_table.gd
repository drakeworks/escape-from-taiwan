extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1200
## WP-215: A Table for the Hungry (side_table). Keelung's night market after nine: don't whistle; rice in twelve bowls, the chopsticks laid flat; seven
## lanterns down to the harbour steps; midnight, twenty of them past the table and down to the water; nobody who sits still is hurt, whoever gets up has a
## fight and tries again; somebody who had no funeral. Afterwards the table one door nearer to the sea, and nobody else in the street.

const REGION := "res://game/world/regions/keelung/keelung_region.tscn"

var mm : Node
var region : KeelungRegion
var s : SmallScenes
var c : SideTable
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
		await wait_until(func(): return !c._playing, 10.0)
		await frames(4)


func _clock(h: float) -> void:
	for l in get_tree().get_nodes_in_group(&"environment_controller"):
		l.set_time_of_day(h)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	CogitoSceneManager.start_new_game(REGION)
	await wait_until(func(): return get_tree().get_first_node_in_group(&"keelung_region") != null, 120.0)
	region = get_tree().get_first_node_in_group(&"keelung_region") as KeelungRegion
	check(region != null and region.small != null, "Keelung loads, with its small scenes")
	if region == null or region.small == null:
		return
	await wait_until(func(): return StoryKit.player(get_tree()) != null, 30.0)
	await wait_until(func(): return region.navigation.navigation_mesh != null and region.navigation.navigation_mesh.get_polygon_count() > 0, 200.0)
	await frames(30)
	mm = get_node("/root/MissionManager")
	p = StoryKit.player(get_tree())
	s = region.small
	c = s.stories.story(&"side_table") as SideTable
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
	_clock(15.0)
	mm.set_flag("a3_fei_met", true)
	_to(Vector3(60.0, 0.0, 52.0))
	s.tick(1.0)
	await frames(3)
	check(!mm.is_active(&"side_table") and !c.shown.has(&"table"), "nothing by day")
	_clock(21.5)
	var ok := await _until(func(): return mm.get_flag("side_table_met", false))
	check(ok and mm.is_active(&"side_table") and s.spoken.slice(-4) == ["side_table.01", "side_table.02", "side_table.03", "side_table.04"], "don't whistle. Not at night (%s)" % [s.spoken.slice(-4)])
	await frames(4)
	for k in 4:
		await _use(&"rice")
	check(c._filled == 12 and s.spoken.has("side_table.05"), "twelve bowls; the chopsticks lie flat (%s)" % [s.spoken.slice(-1)])
	for k in 7:
		await _use(StringName("light_%d" % k))
	ok = await _until(func(): return mm.get_flag("side_table_laid", false))
	check(ok and s.spoken.slice(-3) == ["side_table.06", "side_table.07", "side_table.08"], "the one you were just going to say (%s)" % [s.spoken.slice(-3)])
	# The way they come.
	var map : RID = region.get_world_3d().navigation_map
	var from := Vector3(59.2, 0.1, 74.0)
	var broken := []
	for w : Vector3 in SideTable.WAY + [Vector3(48.0, 0.0, -27.5)]:
		var path := NavigationServer3D.map_get_path(map, from, w, true)
		if path.is_empty() or path[-1].distance_to(w) > 1.6:
			broken.append([w, path[-1] if path.size() else null])
		from = w
	check(broken.is_empty(), "one can walk from the market down to the harbour steps (%s)" % [broken])
	# --- The first night he gets up ---
	await frames(4)
	await _use(&"sit")
	ok = await wait_until(func(): return c.dead != null and c.dead.crowd.size() == 20 and c._seat != null, 15.0)
	check(ok, "midnight: twenty of them")
	await seconds(1.5)
	Damageable.god_mode = true
	Input.action_press(&"jump")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release(&"jump")
	await frames(5)
	check(!c._sitting and int(mm.get_flag("side_table_tries", 0)) == 1 and !mm.get_flag("side_table_done", false), "whoever gets up tries again tomorrow")
	for n in c.get_children():
		if n is Procession:
			n.queue_free()
	await frames(5)
	# --- He sits still ---
	c.sync()
	await frames(4)
	_clock(23.0)
	Damageable.god_mode = false
	var health = p.get_attribute("health")
	var was : float = health.value_current
	await _use(&"sit")
	ok = await wait_until(func(): return c.dead != null and c.dead.crowd.size() == 20 and c._seat != null, 15.0)
	Engine.time_scale = 5.0
	var close := 99.0
	var paused := 0
	var t0 := Time.get_ticks_msec()
	while c._sitting and !c._playing and Time.get_ticks_msec() - t0 < 90000:
		await get_tree().physics_frame
		if c.dead == null:
			break
		for i in c.dead.living():
			close = minf(close, i.global_position.distance_to(p.global_position))
			paused = maxi(paused, int(c.dead.paused(i)) + 0)
	Engine.time_scale = 1.0
	check(s.spoken.has("side_table.09") and paused > 0, "let them look: they only want what everybody wants")
	check(close < 3.2 and health.value_current >= was - 0.5, "close enough to touch, and nobody is hurt (%.1f m; health %.0f of %.0f)" % [close, health.value_current, was])
	var there : int = c.dead.there() if c.dead else -1
	check(there >= 18, "they stand at the water (%d of 20)" % there)
	ok = await wait_until(func(): return DialogueBox.current(get_tree()) != null and !DialogueBox.current(get_tree()).choice_texts().is_empty(), 20.0)
	check(ok and DialogueBox.current(get_tree()).choice_texts().size() == 2, "one bowl is left (A-Ming's name is not known yet)")
	DialogueBox.current(get_tree()).dialogue.choose(1)
	ok = await wait_until(func(): return mm.get_flag("side_table_done", false), 30.0)
	check(ok and mm.get_flag("side_table_porter", false) and s.spoken.slice(-2) == ["side_table.14", "side_table.17"] and mm.is_completed(&"side_table"), "the porter; he told him to lock the doors (%s)" % [s.spoken.slice(-2)])
	await frames(10)
	var zone = pop.zone(&"kl_market") if pop else null
	check(p.get_node_or_null(^"Seated") == null and c.dead == null and zone != null and !zone.enabled, "nobody else in the street at night")
	var z0 : float = c.z_now()
	TimeSkip.skip(get_tree(), 24.0)
	c._shown_for = -1
	s.tick(1.0)
	await frames(4)
	check(absf(z0 - c.z_now() - SideTable.DOOR) < 0.1 and c.shown[&"table"].global_position.z < z0 - 4.0, "the next night one door further down (%.1f, %.1f)" % [z0, c.z_now()])
	await _use(&"greet")
	check(s.spoken[-1] == "side_table.18", "six more doors, and then it's the sea")
	_clock(12.0)
	s.tick(1.0)
	await frames(4)
	check(!c.shown.has(&"table") and zone.enabled, "by day it is a street like any other")
