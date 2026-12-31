extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 900
## WP-216: the Easter eggs of the story pack. The little green man (SmallJokes, SignalMan), pineapple cakes for a night shift, the claw machine (twenty goes,
## or the glass), noodles out of the bag, and the popped-rice machine (PopMachine) in the night market.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const BEFORE := ["a1_prologue_done", "a1_home", "a1_rules_heard", "a1_fever_done", "a1_morning_done", "a1_kao", "a1_hui_met", "a1_hui_home", "a1_kao_word", "a1_kao_pills_done", "a1_done", "a1_stool_seen",
	"a2_market_done", "a2_maya_joined", "a2_jun_alive", "a2_jun_told", "a2_hospital_done"]

var mm : Node
var region : TaipeiRegion
var s : SmallScenes
var p : Node3D


func _to(at: Vector3) -> void:
	p.global_position = at + Vector3(0, 1.0, 0)
	if p is CharacterBody3D:
		(p as CharacterBody3D).velocity = Vector3.ZERO


func _until(ok: Callable, seconds_ := 25.0, dt := 1.0) -> bool:
	var t0 := Time.get_ticks_msec()
	while !ok.call() and Time.get_ticks_msec() - t0 < seconds_ * 1000.0:
		s.tick(dt)
		await frames(3)
	return ok.call()


func _use(c: SideStory, key: StringName) -> void:
	var b : StaticBody3D = c.offers.get(key)
	check(b != null and is_instance_valid(b) and b.collision_layer != 0, "there is something to use: %s/%s" % [c.id, key])
	if b:
		b.interact(p.player_interaction_component)
		await frames(4)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	CogitoSceneManager.start_new_game(REGION)
	region = await wait_for_scene("TaipeiRegion", 120.0) as TaipeiRegion
	await frames(30)
	mm = get_node("/root/MissionManager")
	p = StoryKit.player(get_tree())
	s = region.small
	Damageable.god_mode = true
	for f in BEFORE:
		mm.set_flag(f, true)
	mm.complete(XinyiSouth.FIRST_MISSION, true) if mm.is_active(XinyiSouth.FIRST_MISSION) else null
	var a1 := get_tree().get_first_node_in_group(&"act1_director") as Act1Director
	a1._find_world()
	a1._place_kao()
	a1._place_people()
	a1._update_kao()
	await wait_until(func(): return s.stories != null and s.house() != null, 60.0)
	for l in get_tree().get_nodes_in_group(&"environment_controller"):
		l.set_time_of_day(12.0)
	var c := s.stories.story(&"small_jokes") as SmallJokes
	c.sync()
	await frames(6)
	await _green_man(c)
	await _claw(c)
	await _cakes(c)
	await _noodles()
	await _pop()


func _green_man(c: SmallJokes) -> void:
	check(c.man != null and SignalMan._walk.size() == 8 and SignalMan._run.size() == 8, "a small green man, eight steps of a walk and eight of a run")
	c.man.green = false
	c.man.left = 20.0
	_to(Vector3(SmallJokes.ROAD_X, SmallJokes.G, SmallJokes.KERBS[0] + 1.0))
	await seconds(1.0)
	var ok := await _until(func(): return mm.get_flag("side_greenman_seen", false), 20.0)
	check(ok and s.spoken[-1] == "side_greenman.01" and c.man.left <= 7.0, "red. I know nobody's coming (%s, %.1f s left)" % [s.spoken.slice(-1), c.man.left])
	c.man.left = 0.05
	await frames(5)
	check(c.man.green and c.man._counts[0].visible, "green")
	c.man.left = 6.5
	await wait_until(func(): return !s.busy(), 8.0)
	c.man.left = 6.5
	_to(Vector3(SmallJokes.ROAD_X, SmallJokes.G, 74.0))
	ok = await _until(func(): return s.spoken[-1] == "side_greenman.02", 6.0)
	check(ok, "all right, all right, I'm going")
	c.man.left = 0.05
	await frames(5)
	check(!c.man.green and !c.man._beeps.playing, "red again")


func _claw(c: SmallJokes) -> void:
	_to(SmallJokes.CLAWS[SmallJokes.LIT] + Vector3(0, 0, -1.4))
	await frames(4)
	check(c.kit != null and c.offers.has(&"claw") and c.offers.has(&"smash"), "a first aid kit among plush pineapples")
	# The machine can be reached: something to use in the hand's ray, from the pavement.
	var b := c.offers[&"claw"] as StaticBody3D
	var eye := SmallJokes.CLAWS[SmallJokes.LIT] + Vector3(0, 1.6, -1.5)
	var q := PhysicsRayQueryParameters3D.create(eye, b.global_position, 3)
	var hit := region.get_world_3d().direct_space_state.intersect_ray(q)
	check(!hit.is_empty() and hit.collider == b, "its button is what the hand finds (%s)" % [hit.get("collider")])
	for n in SmallJokes.GOES - 1:
		await _use(c, &"claw")
		await wait_until(func(): return !c._busy, 20.0)
		await frames(2)
	check(int(mm.get_flag("side_claw_goes", 0)) == 19 and !mm.get_flag("side_claw_done", false) and c.kit.global_position.distance_to(c._in(SmallJokes.PRIZE)) < 0.05, "nineteen times it lets go")
	check(["side_claw.01", "side_claw.02", "side_claw.03"].all(func(l): return s.spoken.has(l)), "he has things to say about it")
	var kits := StoryKit.count(get_tree(), &"first_aid_kit")
	await _use(c, &"claw")
	var ok := await wait_until(func(): return mm.get_flag("side_claw_done", false) and s.spoken[-1] == "side_claw.04", 20.0)
	await frames(4)
	check(ok and StoryKit.count(get_tree(), &"first_aid_kit") == kits + 1 and c.kit == null and !c.offers.has(&"claw") and !c.offers.has(&"smash"), "guaranteed at two hundred")
	mm.set_flag("side_claw_done", false)
	mm.set_flag("side_claw_goes", 0)
	await frames(4)
	await _use(c, &"smash")
	ok = await wait_until(func(): return s.spoken[-1] == "side_claw.05", 10.0)
	check(ok and mm.get_flag("side_claw_broken", false) and mm.get_flag("side_claw_done", false) and !c.shown.has(&"glass"), "or the glass")


func _cakes(c: SmallJokes) -> void:
	check(c.offers.has(&"cakes"), "a box on the counter of the eighth floor")
	await _use(c, &"cakes")
	await wait_until(func(): return mm.get_flag("side_pineapple_taken", false), 5.0)
	check(StoryKit.count(get_tree(), &"pineapple_cake") == 4 and mm.get_flag("side_pineapple_taken", false), "thank you for the night shift")
	for q in get_tree().get_nodes_in_group(&"story_sequence"):
		q.queue_free()
	await frames(4)
	for a2 in get_tree().get_nodes_in_group(&"act2_director"):
		a2._find_world() if a2.has_method("_find_world") else null
		a2._place_maya()
	await frames(6)
	var jun := s.who(&"jun")
	check(jun != null, "Jun is at home")
	if jun == null:
		return
	_to(s.house().flat_point(2.4, 4.0))
	await frames(2)
	if jun.global_position.distance_to(p.global_position) > 3.5:
		_to(jun.global_position + (s.house().flat_point(2.4, 4.0) - jun.global_position).normalized() * 1.4)
	var ok := await _until(func(): return mm.get_flag("side_pineapple_seen", false), 40.0, 0.6)
	check(ok and s.spoken.slice(-3) == ["side_pineapple.01", "side_pineapple.02", "side_pineapple.03"], "somebody brought pineapple cakes to a night shift (%s)" % [s.spoken.slice(-3)])


func _noodles() -> void:
	_to(s.house().flat_point(2.4, 4.0))
	var hui := s.who(&"ah_hui")
	if hui:
		_to(hui.global_position + (s.house().flat_point(2.4, 4.0) - hui.global_position).normalized() * 1.4)
	StoryKit.give(get_tree(), &"instant_noodles", 1)
	await wait_until(func(): return !s.busy(), 10.0)
	ItemDatabase.get_item(&"instant_noodles").use(p)
	var ok := await wait_until(func(): return s.spoken.has("side_noodles.01"), 12.0)
	await wait_until(func(): return s.spoken.has("side_noodles.02"), 12.0)
	check(ok and mm.get_flag("side_noodles_eaten", false) and (hui == null or s.spoken.has("side_noodles.02")), "straight from the bag (%s)" % [s.spoken.slice(-2)])


func _pop() -> void:
	var c := s.stories.story(&"side_pop") as PopMachine
	c.sync()
	await frames(3)
	var pop := PopulationManager.find(get_tree())
	pop.kill_all()
	_to(c.on_it(Vector3(-0.4, 0, 1.3)))
	var near_ := pop.spawn_at(c.on_it(Vector3(4.0, 0, 34.0)))
	check(near_ != null, "one of the dead, thirty-four metres off")
	near_.set_lod(Infected.Lod.FULL)
	await frames(6)
	await _use(c, &"crank")
	await seconds(0.5)
	_to(c.on_it(Vector3(0, 0, 5.5)))
	await frames(6)
	check(!c._turning and !mm.get_flag("side_pop_used", false) and c.offers.has(&"crank"), "whoever lets go has nothing")
	_to(c.on_it(Vector3(-0.4, 0, 1.3)))
	await _use(c, &"crank")
	var ok := await wait_until(func(): return s.spoken.has("side_pop.01"), 15.0)
	check(ok, "hands over your ears")
	ok = await wait_until(func(): return mm.get_flag("side_pop_used", false), 15.0)
	check(ok and StoryKit.count(get_tree(), &"popped_rice") == 1 and s.spoken[-1] == "side_pop.02" and !c.offers.has(&"crank"), "one bang, one bag")
	check(is_instance_valid(near_) and near_.perception.state != Perception.Alert.CALM, "and everybody dead looks this way")
	TimeSkip.skip(get_tree(), 25.0)
	s.tick(1.0)
	await frames(4)
	check(c.offers.has(&"crank"), "tomorrow again")
	pop.kill_all()
