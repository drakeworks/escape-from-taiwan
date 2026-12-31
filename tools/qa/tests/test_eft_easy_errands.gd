extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1800
## WP-216: the six easy errands of the story pack, part E, one after the other in Taipei. The Red Envelope (taken, and given back), Fix Your Window Screens
## (the van, the five behind it, two batteries, the windows), Why They Avoid the Market (wood, the jar, the fire, the box eaten and carried open), Vote for
## Number Three (the lamp, the lobby), It Flies (the slipper, and what happens when it is not hit), Dice for Sausages (his dice, honest ones, the old ones back).

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"

const BEFORE := ["a1_prologue_done", "a1_home", "a1_rules_heard", "a1_fever_done", "a1_morning_done", "a1_kao", "a1_hui_met", "a1_hui_home", "a1_kao_word", "a1_kao_pills_done", "a1_rage_done", "a1_cup_seen", "a1_oil_seen",
	"a1_sleeve_seen", "a1_tower_done", "a1_radio_done", "a1_done", "a1_stool_seen", "a2_daan_done", "a2_market_done", "a2_lab_done"]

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


func _choose(k: int, most := 20.0) -> void:
	var ok := await wait_until(func(): return DialogueBox.current(get_tree()) != null and !DialogueBox.current(get_tree()).choice_texts().is_empty(), most)
	check(ok, "a choice is asked for")
	if ok:
		DialogueBox.current(get_tree()).dialogue.choose(k)


func _clock(h: float) -> void:
	for l in get_tree().get_nodes_in_group(&"environment_controller"):
		l.set_time_of_day(h)


func _clear() -> void:
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()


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
	await wait_until(func(): return scenes_ready(), 60.0)
	mm.complete(XinyiSouth.FIRST_MISSION, true) if mm.is_active(XinyiSouth.FIRST_MISSION) else null
	var a1 := get_tree().get_first_node_in_group(&"act1_director") as Act1Director
	a1._find_world()
	a1._place_kao()
	a1._place_people()
	a1._update_kao()
	await frames(10)
	check(s.who(&"ah_hui") != null and s.who(&"uncle_kao") != null, "they are at home")
	await _envelope()
	await _screens()
	await _tofu()
	await _dice()
	await _vote()
	await _roach()


func scenes_ready() -> bool:
	return s != null and s.stories != null and s.house() != null


#region The Red Envelope
func _envelope() -> void:
	var c := s.stories.story(&"side_envelope") as SideEnvelope
	_clock(14.0)
	c.sync()
	_to(SideEnvelope.AT + Vector3(9.0, 0, 1.0))
	s.tick(1.0)
	await frames(4)
	check(c.offers.has(&"envelope") and !mm.is_active(&"side_envelope"), "a red envelope on an empty pavement, and nothing in the journal")
	_to(SideEnvelope.AT + Vector3(2.2, 0, 1.0))
	var ok := await _until(func(): return s.spoken.has("side_envelope.01"))
	check(ok, "no. No, no, no")
	await wait_until(func(): return !c._playing, 8.0)
	await _use(c, &"envelope")
	await _choose(1, 40.0)
	ok = await _until(func(): return mm.get_flag("side_envelope_done", false) and !c._playing)
	check(ok and mm.get_flag("side_envelope_no", false) and mm.is_completed(&"side_envelope") and s.spoken.slice(-2) == ["side_envelope.13", "side_envelope.14"] and s.spoken.has("side_envelope.10"),
		"son-in-law! Given back: an honest answer (%s)" % [s.spoken.slice(-3)])
	await frames(6)
	check(c.offers.has(&"envelope"), "and it lies there again, straightened")
	var was := s.spoken.size()
	await _use(c, &"envelope")
	await _choose(0, 40.0)
	ok = await _until(func(): return mm.get_flag("side_envelope_yes", false) and !c._playing)
	check(ok and !mm.get_flag("side_envelope_no", false) and s.spoken.slice(was) == ["side_envelope.11", "side_envelope.12"] and !c.offers.has(&"envelope"), "a second time they only smile: her picture (%s)" % [s.spoken.slice(was)])
	await wait_until(func(): return !is_instance_valid(c.liao) and !is_instance_valid(c.mrs), 10.0)
	check(!is_instance_valid(c.liao), "they have gone home")
	s.things.refresh()
	check(s.things.there.has("shufen") and !s.things.there.has("shufen_bowl"), "Shu-fen by the television")
	_to(s.house().flat_point(2.2, 4.0))
	ok = await _until(func(): return mm.get_flag("side_envelope_wife", false), 40.0, 0.6)
	check(ok and s.spoken.slice(-3) == ["side_envelope.15", "side_envelope.16", "side_envelope.17"], "my wife. Has she eaten? (%s)" % [s.spoken.slice(-3)])
	await frames(6)
	check(s.things.there.has("shufen_bowl"), "a very small bowl before her")
	Household.state()["day"] = int(Household.state().get("day", 0)) + 3
	s.tick(1.0)
	await frames(4)
	var hungry = p.get_attribute("hunger")
	hungry.value_current = 20.0
	await _use(c, &"soup")
	check(hungry.value_current > 50.0 and !c.offers.has(&"soup"), "on the third morning soup at the door, for the son-in-law")
#endregion


#region Fix Your Window Screens
func _screens() -> void:
	var c := s.stories.story(&"side_screens") as SideScreens
	_clock(10.0)
	_to(Vector3(-60.0, XinyiSouthBuilder.GROUND, 146.0))
	c.sync()
	s.tick(1.0)
	await frames(6)
	check(c.van != null and is_instance_valid(c.van) and c.chiu != null, "a small blue van in Lane B")
	s.tick(1.0)
	await frames(6)
	check(c.dead.size() == SideScreens.DEAD, "five behind it (%d)" % c.dead.size())
	var from := c.van.global_position
	Engine.time_scale = 4.0
	await seconds(8.0)
	Engine.time_scale = 1.0
	check(c.van.global_position.distance_to(from) > 6.0 and c.van.global_position.distance_to(from) < 14.0, "it goes at a walk (%.1f m in 8 s)" % c.van.global_position.distance_to(from))
	# Its whole way is free: nothing stands where it drives.
	var in_way := {}
	var body := BoxShape3D.new()
	body.size = Vector3(1.8, 1.5, 4.4)
	var sq := PhysicsShapeQueryParameters3D.new()
	sq.shape = body
	sq.collision_mask = 1
	for k in int(c.length()):
		sq.transform = c.at(float(k)) * Transform3D(Basis(), Vector3(0, 1.1, 0))
		for h in region.get_world_3d().direct_space_state.intersect_shape(sq, 8):
			if h.collider is StaticBody3D and h.collider != c.van:
				in_way["%s at %d m %s" % [(h.collider as Node).name, k, c.at(float(k)).origin.snapped(Vector3.ONE * 0.1)]] = true
	check(in_way.is_empty(), "nothing stands in its way (%s)" % [in_way.keys().slice(0, 12)])
	var after := 0
	for i in c.dead:
		after += int(is_instance_valid(i) and i.global_position.distance_to(c.van.global_position) < 22.0)
	check(after >= 3, "and they walk behind (%d of 5: %s)" % [after, c.dead.map(func(i): return [snappedf(i.global_position.distance_to(c.van.global_position), 0.1), i.current_state(), i.is_dead] if is_instance_valid(i) else null)])
	_clear()
	_to(c.van.global_transform * Vector3(2.4, 0, 0.6))
	var ok := await _until(func(): return mm.get_flag("side_screens_met", false))
	check(ok and mm.is_active(&"side_screens") and s.spoken.slice(-4) == ["side_screens.03", "side_screens.04", "side_screens.05", "side_screens.06"], "nobody ever stops me (%s)" % [s.spoken.slice(-4)])
	await wait_until(func(): return !c._playing and c.offers.has(&"batteries"), 10.0)
	var stood := c.van.global_position
	StoryKit.give(get_tree(), &"batteries", 2)
	await _use(c, &"batteries")
	ok = await _until(func(): return mm.get_flag("side_screens_batteries", false), 30.0)
	check(ok and s.spoken.slice(-8)[0] == "side_screens.07" and s.spoken[-1] == "side_screens.14" and StoryKit.count(get_tree(), &"batteries") == 0 and c.van.global_position.distance_to(stood) < 0.3, "it is him, cold and all (%s)" % [s.spoken.slice(-3)])
	await frames(6)
	await _use(c, &"windows")
	ok = await _until(func(): return mm.get_flag("side_screens_done", false) and !c._playing, 30.0)
	await frames(4)
	var panes := c.shown.keys().filter(func(k): return String(k).begins_with("screen_")).size()
	check(ok and mm.is_completed(&"side_screens") and panes >= 3 and SafehouseUpgrades.screened() and s.at_home(), "new wire on %d windows, and Zhen at home" % panes)
	check(s.spoken.has("side_screens.15") or s.who(&"ah_hui") == null, "at last: those mosquitoes")
#endregion


#region Why They Avoid the Market
func _tofu() -> void:
	var c := s.stories.story(&"side_tofu") as SideTofu
	_clock(16.0)
	c.sync()
	_to(SideTofu.CART + Vector3(0.6, 0, 2.2))
	var ok := await _until(func(): return mm.get_flag("side_tofu_met", false))
	check(ok and mm.is_active(&"side_tofu") and s.spoken.slice(-6) == ["side_tofu.01", "side_tofu.02", "side_tofu.03", "side_tofu.04", "side_tofu.05", "side_tofu.06"] and c.three.size() == 3, "her oil is cold; three in the back lane (%s)" % [s.spoken.slice(-6)])
	await frames(4)
	StoryKit.give(get_tree(), &"scrap_wood", 2)
	s.tick(1.0)
	await _use(c, &"wood")
	check(mm.get_flag("side_tofu_wood", false) and StoryKit.count(get_tree(), &"scrap_wood") == 0, "two pieces for the fire")
	await frames(4)
	check(c.jar.lying != null, "the jar stands in the tea shop")
	var map : RID = region.get_world_3d().navigation_map
	var path := NavigationServer3D.map_get_path(map, SideTofu.CART + Vector3(0, 0, 2.0), SideTofu.JAR + Vector3(0, 0, 1.0), true)
	check(!path.is_empty() and path[-1].distance_to(SideTofu.JAR) < 2.2, "one can walk to it (%s)" % [path[-1] if path.size() else null])
	c.jar.take()
	await frames(4)
	check(c.jar.carried() and !Reek.on, "in his arms, carefully")
	(p as CharacterBody3D).velocity = Vector3(5.6, 0, 0)
	c._process(0.016)
	await frames(2)
	check(Reek.on and c._slopped and c.jar.carried(), "he has run with it: down his front")
	Reek.of(get_tree()).left = 0.01
	await frames(3)
	check(!Reek.on, "the smell has gone")
	c._slopped = false
	(p as CharacterBody3D).velocity = Vector3.ZERO
	_to(SideTofu.CART + Vector3(0.6, 0, 2.2))
	c.sync()
	await frames(3)
	await _use(c, &"jar")
	await frames(4)
	check(mm.get_flag("side_tofu_jar", false) and !c.jar.carried() and c.shown.has(&"jar_here"), "beside her cart")
	var far : float = c.three[0].global_position.distance_to(SideTofu.OFF) if c.three.size() and is_instance_valid(c.three[0]) else 0.0
	await _use(c, &"light")
	ok = await _until(func(): return mm.get_flag("side_tofu_done", false), 30.0)
	check(ok and mm.is_completed(&"side_tofu") and s.spoken.slice(-2) == ["side_tofu.08", "side_tofu.09"] and is_instance_valid(c._fire) and StoryKit.count(get_tree(), &"stinky_tofu") == 1, "the oil talks; a box (%s)" % [s.spoken.slice(-2)])
	_clock(21.0)
	s.tick(1.0)
	await frames(3)
	var pop := PopulationManager.find(get_tree())
	check(SideTofu.QUIET_ZONES.all(func(z): return pop.zone(z) == null or !pop.zone(z).enabled) and pop.zone(&"market_street_west") != null, "that end of the market is quiet at night")
	# The box: eaten; carried open.
	var item = ItemDatabase.get_item(&"stinky_tofu")
	var hungry = p.get_attribute("hunger")
	hungry.value_current = 20.0
	item.use(p)
	await _choose(0)
	await wait_until(func(): return StoryKit.count(get_tree(), &"stinky_tofu") == 0, 8.0)
	await wait_until(func(): return mm.get_flag("side_tofu_eaten", false), 8.0)
	check(hungry.value_current > 45.0 and mm.get_flag("side_tofu_eaten", false), "better than it smells")
	StoryKit.give(get_tree(), &"stinky_tofu", 1)
	item.use(p)
	await _choose(1)
	await wait_until(func(): return Reek.on, 8.0)
	check(Reek.on and StoryKit.count(get_tree(), &"stinky_tofu") == 0, "carried open")
	_clock(12.0)
	_to(Vector3(-613.0, NightMarket.G, 24.0))
	var inf := pop.spawn_at(Vector3(-613.0, NightMarket.G, 28.0))
	inf.global_rotation.y = 0.0   # (it looks to -z: at him)
	await seconds(2.0)
	check(inf.perception.state != Perception.Alert.ALERTED and !inf.perception.can_see_target, "one of the dead before his face does not see him")
	Reek.of(get_tree()).left = 0.01
	await frames(4)
	inf.global_position = p.global_position + Vector3(0, -0.9, 3.4)
	StoryKit.face(inf, p.global_position)
	ok = await wait_until(func(): return is_instance_valid(inf) and (inf.perception.can_see_target or inf.perception.state != Perception.Alert.CALM), 8.0)
	check(ok, "without the smell it does")
	_clear()
	Reek.start(get_tree(), 60.0, true)
	_to(s.house().flat_point(2.2, 4.0))
	ok = await _until(func(): return mm.get_flag("side_tofu_home", false), 30.0)
	check(ok and s.spoken.has("side_tofu.11") and s.spoken.has("side_tofu.12"), "take that outside; did you get the pickled cabbage?")
	Reek.of(get_tree()).left = 0.01
	await frames(4)
	var board := (Household.RUMOURS as Array).map(func(r): return Household.rumour_text(r))
	check(board.any(func(r): return "It's the tofu" in r) and !board.any(func(r): return "Nobody knows why" in r), "the rumour has an answer")
#endregion


#region Dice for Sausages
func _dice() -> void:
	var c := s.stories.story(&"side_dice") as SideDice
	mm.set_flag("a3_crossed", true)
	for q in [1, 2, 3, 4, 5, 6]:   # which face is up
		var up := SideDice.showing(q).inverse() * Vector3.UP
		var face := {1: Vector3.UP, 6: Vector3.DOWN, 2: Vector3.BACK, 5: Vector3.FORWARD, 3: Vector3.RIGHT, 4: Vector3.LEFT}[q] as Vector3
		check(up.distance_to(face) < 0.01, "a die shows %d (%s)" % [q, up])
	check(SideDice.worth([6, 6, 6, 6]) == 106 and SideDice.worth([3, 3, 6, 6]) == 12 and SideDice.worth([2, 2, 6, 5]) == 11 and SideDice.worth([1, 2, 3, 4]) == 0, "how four dice count")
	_clock(12.0)
	_to(SideDice.CART + Vector3(-0.6, 0, -2.0))
	s.tick(1.0)
	await frames(3)
	check(c.tu == null, "not by day")
	_clock(20.5)
	s.tick(1.0)
	await frames(6)
	check(c.tu != null and c.dice.size() == 4, "a grill, a bowl, four dice")
	var ok := await _until(func(): return mm.get_flag("side_dice_hello", false))
	check(ok and mm.is_active(&"side_dice") and s.spoken[-1] == "side_dice.01", "one sausage, one tin")
	StoryKit.give(get_tree(), &"canned_food", 5)
	for k in 3:
		await wait_until(func(): return !c._playing, 10.0)
		s.tick(0.1)
		await frames(2)
		var tins := StoryKit.count(get_tree(), &"canned_food")
		await _use(c, &"roll")
		await wait_until(func(): return !c._playing, 15.0)
		check(StoryKit.count(get_tree(), &"canned_food") == tins - 1 and StoryKit.count(get_tree(), &"grilled_sausage") == 0, "go %d: he keeps the tin" % (k + 1))
	check(s.spoken.has("side_dice.03") and s.spoken.has("side_dice.04"), "you always win")
	s.tick(0.5)
	await _choose(1, 30.0)
	ok = await _until(func(): return mm.get_flag("side_dice_done", false), 30.0)
	check(ok and mm.get_flag("side_dice_seen", false) and mm.get_flag("side_dice_honest", false) and mm.is_completed(&"side_dice") and s.spoken[-1] == "side_dice.09", "that's how my dice work. Honest dice, then (%s)" % [s.spoken.slice(-4)])
	# The next night she stands there and does not roll.
	Household.state()["day"] = int(Household.state().get("day", 0)) + 1
	s.tick(1.0)
	await frames(6)
	check(c.offers.has(&"back") and is_instance_valid(c.her), "she stands by the cart, and does not roll")
	await _use(c, &"back")
	ok = await wait_until(func(): return mm.get_flag("side_dice_lose", false), 15.0)
	check(ok and s.spoken[-1] == "side_dice.08", "his old dice back")
	Household.state()["day"] = int(Household.state().get("day", 0)) + 1
	s.tick(1.0)
	await frames(6)
	StoryKit.give(get_tree(), &"canned_food", 2)
	await _use(c, &"roll")
	await wait_until(func(): return !c._playing, 15.0)
	check(StoryKit.count(get_tree(), &"grilled_sausage") == 1, "a sausage on the house; he has to lose for it first")
#endregion


#region Vote for Number Three
func _vote() -> void:
	var c := s.stories.story(&"side_vote") as SideVote
	_clock(10.0)
	c.sync()
	check(c.shown.has(&"poster_0") and c.hung == null, "posters in the lane, and no Mr. Hung before act 3 is over")
	mm.set_flag("a3_done", true)
	_to(Vector3(-40.0, XinyiSouthBuilder.GROUND, 140.0))
	s.tick(1.0)
	await frames(6)
	check(c.hung != null, "now he comes himself")
	_to(c.hung.global_position + Vector3(1.6, -0.05, 1.6))
	var ok := await _until(func(): return mm.get_flag("side_vote_met", false), 40.0)
	check(ok and mm.is_active(&"side_vote") and s.spoken.slice(-5) == ["side_vote.02", "side_vote.03", "side_vote.04", "side_vote.05", "side_vote.06"], "nobody has told him officially (%s)" % [s.spoken.slice(-5)])
	await frames(6)
	StoryKit.give(get_tree(), &"batteries", 1)
	StoryKit.give(get_tree(), &"duct_tape", 1)
	await _use(c, &"mend")
	ok = await _until(func(): return mm.get_flag("side_vote_lamp", false) and !c._playing, 30.0)
	check(ok and s.spoken.slice(-2) == ["side_vote.07", "side_vote.08"] and is_instance_valid(c.light), "number three held the ladder (%s)" % [s.spoken.slice(-2)])
	_clock(20.0)
	_to(Vector3(-32.4, XinyiSouthBuilder.GROUND, 161.6))
	s.tick(1.0)
	await frames(8)
	s.tick(1.0)
	await frames(4)
	check(c.light.light_energy > 5.0 and !PopulationManager.find(get_tree()).zone(SideVote.ZONE).enabled, "it lights the lane, and the dead do not like it (%.1f)" % c.light.light_energy)
	await _use(c, &"vote")
	await _choose(1)
	ok = await _until(func(): return mm.get_flag("side_vote_done", false), 30.0)
	await frames(6)
	check(ok and mm.get_flag("side_vote_kao", false) and mm.is_completed(&"side_vote") and s.spoken.slice(-2) == ["side_vote.12", "side_vote.13"] and is_instance_valid(c._sash), "no. I was sitting. The sash is Uncle Kao's (%s)" % [s.spoken.slice(-2)])
	Household.state()["day"] = int(Household.state().get("day", 0)) + 1
	_clock(8.2)
	_to(Vector3(-39.0, XinyiSouthBuilder.GROUND, 147.0))
	s.tick(1.0)
	await frames(6)
	ok = await _until(func(): return s.spoken.has("side_vote.15"), 25.0)
	var pop := PopulationManager.find(get_tree())
	pop.spawn_at(Vector3(-62.0, XinyiSouthBuilder.GROUND, 150.0))
	await wait_until(func(): return mm.get_flag("side_vote_report", false), 10.0)
	check(ok and SideVote.reported(get_tree()).size() >= 1, "at eight the lane is reported on; who is about is on the map")
	_clear()
#endregion


#region It Flies
func _roach() -> void:
	var c := s.stories.story(&"side_roach") as SideRoach
	var caster = p.get_node(^"PowerCaster")
	caster.unlock(SideRoach.POWER)
	mm.set_flag("a2_jun_told", true)
	mm.set_flag("a2_bowl_given", true)
	_clock(20.0)
	_to(s.house().flat_point(2.0, 3.9))
	var ok := await _until(func(): return c.flying, 90.0, 0.6)
	check(ok and mm.is_active(&"side_roach") and s.spoken.has("side_roach.04") and MusicDirector.forced == MusicDirector.Mood.COMBAT, "it opens its wings; the music is the music of the raid")
	if !ok:
		return
	await seconds(1.0)
	var kao := s.who(&"uncle_kao")
	check(kao != null and kao.global_position.y > s.house().flat_point(0, 0).y + 0.6, "Uncle Kao is on the table")
	await wait_until(func(): return s.spoken.has("side_roach.06"), 10.0)
	c._t = SideRoach.LASTS + 1.0
	ok = await wait_until(func(): return mm.get_flag("side_roach_hides", false) and !c.flying, 10.0)
	check(ok and SideRoach.keeps_awake(get_tree()) and MusicDirector.forced == -1 and s.house().bed.sleep_refusal() == "Not until somebody finds it.", "it got away: nobody sleeps (%s)" % s.house().bed.sleep_refusal())
	check(kao.global_position.y < s.house().flat_point(0, 0).y + 0.5, "and he is down again")
	await wait_until(func(): return s.spoken.has("side_roach.08") and !s.busy(), 10.0)
	c._out_in = 0.5
	ok = await _until(func(): return c.flying, 15.0)
	check(ok, "there it is again")
	# Whatever else he throws goes past; the slipper does not.
	caster.equip(SideRoach.POWER)
	check(caster.cast(), "grandpa's slipper (%s)" % caster.refusal())
	ok = await wait_until(func(): return mm.get_flag("side_roach_done", false), 25.0)
	if !ok and c.flying:
		caster.cooldowns.clear()
		caster.serum().add(100.0)
		caster.cast()
		ok = await wait_until(func(): return mm.get_flag("side_roach_done", false), 25.0)
	await frames(6)
	check(ok and mm.is_completed(&"side_roach") and s.spoken.has("side_roach.07") and s.spoken.slice(-2) == ["side_roach.09", "side_roach.10"] and !SideRoach.keeps_awake(get_tree()) and MusicDirector.forced == -1, "this is the big one. I was guarding the ceiling (%s)" % [s.spoken.slice(-3)])
	s.things.refresh()
	check(s.things.there.has("print"), "the print of a slipper on the kitchen wall")
#endregion
