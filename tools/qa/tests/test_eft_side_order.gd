extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 900
## WP-215: Order 2291 (side_order). The rider's scooter in Anhe's lanes, his mother on the phone; three doors read, a line at the second; Ah-Hui's congee, hot
## for two hours and then another; the bell on the fifth floor: not with empty hands and not with a cold one; both answers; ten minutes beside her; her
## window lit once he has been away, full bags on fourteen doors, order 2292 once a day; the phone on her sill, or not.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const BEFORE := ["a1_prologue_done", "a1_home", "a1_rules_heard", "a1_fever_done", "a1_morning_done", "a1_kao", "a1_hui_met", "a1_hui_home", "a1_kao_word", "a1_kao_pills_done", "a1_rage_done", "a1_cup_seen", "a1_oil_seen",
	"a1_sleeve_seen", "a1_tower_done", "a1_radio_done", "a1_done", "a1_stool_seen", "a1_stool_new", "a2_daan_done", "a2_studio_met", "a2_studio_done", "a2_market_done", "side_lu_done", "side_cat_done", "side_cat_note_safe"]

var mm : Node
var region : TaipeiRegion
var s : SmallScenes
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


## Rings, and answers her with [param answer] (0: he is not coming; 1: only the phone).
func _deliver(o: SideOrder, answer: int) -> bool:
	o.bell.interact(p.player_interaction_component)
	var box := await wait_until(func(): return DialogueBox.current(get_tree()) != null and !DialogueBox.current(get_tree()).choice_texts().is_empty(), 40.0)
	if !box:
		return false
	DialogueBox.current(get_tree()).dialogue.choose(answer)
	var sat := await wait_until(func(): return p.has_node(^"Seated"), 40.0)
	if sat:
		await frames(5)
		check(o.fang.humanoid.pose == &"sit" and o.fang.global_position.distance_to(p.global_position - Vector3(0, 1, 0)) < 1.9 and o._set.size() == 3 and !o.lanes().fang_door.is_open, "the two of them on two chairs, one bowl between them, the door shut")
	var done := await wait_until(func(): return mm.get_flag("side_order_done", false), 60.0)
	await frames(3)
	return done and sat


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	Damageable.god_mode = true
	CogitoSceneManager.start_new_game(REGION)
	region = await wait_for_scene("TaipeiRegion", 90.0) as TaipeiRegion
	check(region != null and region.small != null, "Taipei loads")
	if region == null:
		return
	await frames(20)
	mm = get_node("/root/MissionManager")
	p = StoryKit.player(get_tree())
	s = region.small
	var o := s.stories.story(&"side_order") as SideOrder
	var l := o.lanes()
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
	for f in BEFORE:
		mm.set_flag(f, true)
	mm.complete(XinyiSouth.FIRST_MISSION, true) if mm.is_active(XinyiSouth.FIRST_MISSION) else null
	var a1 := get_tree().get_first_node_in_group(&"act1_director") as Act1Director
	a1._find_world()
	a1._place_kao()
	a1._place_people()
	var h := s.house() as SafehouseInterior
	region.get_node("Lighting").call("set_time_of_day", 12.0)
	await frames(10)
	# --- The scooter, before and after act 3 has begun ---
	var dd = p.get_node(^"Discoveries")
	check(l.rider_mark != null and dd.props.has(&"p_rider") and dd.props[&"p_rider"].global_position.distance_to(l.rider_mark.global_position) < 0.05, "his phone lies in its holder")
	check(o.listen.collision_layer == 0 and dd.props[&"p_rider"].collision_layer == 3 and l.rider_phone.visible, "it can be looked at")
	_to(AnheLanes.RIDER + Vector3(0, AnheLanes.G, -1.6))
	s.tick(1.0)
	check(!mm.is_active(&"side_order"), "no story in it before the temple")
	mm.state[&"a3_temple"] = {"status": mm.Status.ACTIVE, "progress": {}, "elapsed": 0.0, "completions": 0}
	mm.complete(&"a3_temple", true)
	await frames(4)
	check(o.listen.collision_layer == 3 and dd.props[&"p_rider"].collision_layer == 0, "now there is somebody to listen to (%d %d, done %s)" % [o.listen.collision_layer, dd.props[&"p_rider"].collision_layer, mm.is_completed(&"a3_temple")])
	o.bell.interact(p.player_interaction_component) if o.bell.collision_layer != 0 else null
	o.listen.interact(p.player_interaction_component)
	var ok := await wait_until(func(): return mm.get_flag("side_order_phone", false), 30.0)
	check(ok and mm.is_active(&"side_order") and s.spoken.slice(-2) == ["side_order.01", "side_order.02"], "one congee, no scallions, two weeks late (%s)" % [s.spoken.slice(-2)])
	check(p.discoveries._card_text.text.contains("Paid: 0") and mm.get_flag("found/p_rider", false), "fourteen deliveries, paid nothing; it is in the journal")
	await frames(4)
	check(!l.rider_phone.visible and o.notes.size() == 3 and o.bags.size() == 11, "he takes the phone; an empty bag on each of fourteen doors")
	# --- Three doors ---
	var space := region.get_world_3d().direct_space_state
	for k in 3:
		var n := o.notes[k]
		var out := Vector3(0, 0, SideOrder.DOORS[k][2])
		_to(Vector3(n.global_position.x, AnheLanes.G, n.global_position.z) + out * 1.3)
		await frames(3)
		var eye := p.global_position + Vector3(0, 0.6, 0)
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(eye, n.global_position + (n.global_position - eye).normalized() * 0.2, 3, [p.get_rid()]))
		check(!hit.is_empty() and hit.collider == n, "door %d: the note is in reach (%s)" % [k, hit.collider.name if !hit.is_empty() else "nothing"])
		n.interact(p.player_interaction_component)
		await wait_until(func(): return !o._playing, 20.0)
		check(p.discoveries._card_text.text.contains(SideOrder.NOTES[k]), "it says: %s" % SideOrder.NOTES[k])
		check(s.spoken.has("side_order.03") == (k >= 1), "his line comes at the second door (%d)" % k)
	check(mm.get_flag("side_order_doors", false), "the three doors are read")
	# --- The congee ---
	check(o.bell.collision_layer == 0, "no ringing yet")
	_to(h.flat_point(1.6, 3.6))
	var hui := s.who(&"ah_hui")
	_to(hui.global_position + Vector3(0.9, 0, 0.4))
	ok = await _until(func(): return mm.get_flag("side_order_congee", false))
	check(ok and s.spoken.has("side_order.04") and StoryKit.count(get_tree(), &"hot_congee") == 1, "hold it straight, both hands")
	check(o.hot(), "it is hot")
	TimeSkip.skip(get_tree(), 2.2)
	check(!o.hot(), "for two hours")
	await frames(4)
	check(o.bell.collision_layer == 3, "a bell on the fifth floor")
	_to(o._landing())
	await frames(4)
	o.bell.interact(p.player_interaction_component)
	await frames(4)
	check(!o._playing and l.fang_door.is_locked, "nobody delivers a cold congee")
	_to(hui.global_position + Vector3(0.9, 0, 0.4))
	ok = await _until(func(): return o.hot(), 20.0)
	check(ok and StoryKit.count(get_tree(), &"hot_congee") == 1 and s.spoken.count("side_order.04") == 1, "Ah-Hui makes another, and says nothing")
	# --- The stairs are there to be walked ---
	var map := region.get_world_3d().navigation_map
	var foot := Vector3(-572.2, AnheLanes.G, 157.0)
	var path := NavigationServer3D.map_get_path(map, foot, o._landing(), true)
	check(path.size() > 6 and path[-1].distance_to(o._landing()) < 1.2, "up five floors on foot (%d points, ends %s, wants %s)" % [path.size(), path[-1] if path.size() else null, o._landing()])
	# --- He is not coming ---
	_to(o._landing())
	await frames(4)
	ok = await _deliver(o, 0)
	check(ok and mm.get_flag("side_order_told", false) and !mm.get_flag("side_order_phone_only", false), "he is told to say it")
	check(s.spoken.slice(-11) == ["side_order.05", "side_order.06", "side_order.07", "side_order.08", "side_order.09", "side_order.10", "side_order.11", "side_order.12", "side_order.13", "side_order.16", "side_order.17"],
		"fourteen. He told me he was saving for a car (%s)" % [s.spoken.slice(-11)])
	check(StoryKit.count(get_tree(), &"hot_congee") == 0 and mm.is_completed(&"side_order") and !p.has_node(^"Seated"), "delivered; he stands again (%s, %s, %s)" % [StoryKit.count(get_tree(), &"hot_congee"), mm.status(&"side_order"), p.has_node(^"Seated")])
	check(o.sill == null and !mm.get_flag("side_order_lit", false) and !o.glow.visible, "nothing has changed yet in the lane")
	# --- The next time ---
	_to(Vector3(-660.0, AnheLanes.G, 153.0))
	await frames(3)
	s.tick(1.0)
	await frames(4)
	check(mm.get_flag("side_order_lit", false) and o.glow.visible and o.steam.emitting and o.bags.size() == 14 and o.notes.is_empty(), "her window is lit and steams; a full bag on each of the fourteen doors")
	_to(Vector3(-563.0, AnheLanes.G, 153.0))
	ok = await _until(func(): return s.spoken.has("side_order.18"), 15.0)
	check(ok, "order twenty-two ninety-two! Mind the stairs!")
	await wait_until(func(): return !o._playing, 10.0)
	s.tick(1.0)
	await frames(3)
	check(o.gate != null, "a bag at her gate")
	if o.gate:
		o.gate.interact(p.player_interaction_component)
		await frames(4)
		s.tick(1.0)
		check(StoryKit.count(get_tree(), &"hot_congee") == 1 and o.gate == null, "one a day")
	# --- The other answer ---
	for f in ["side_order_told", "side_order_lit", "side_order_called", "side_order_done"]:
		mm.set_flag(f, false)
	StoryKit.take(get_tree(), &"hot_congee", 1)
	StoryKit.give(get_tree(), &"hot_congee", 1)
	mm.set_flag("side_order_hot_at", o.hours())
	await frames(4)
	_to(o._landing())
	l.fang_door.is_locked = true
	await frames(4)
	ok = await _deliver(o, 1)
	check(ok and mm.get_flag("side_order_phone_only", false) and s.spoken.slice(-4) == ["side_order.14", "side_order.15", "side_order.16", "side_order.17"], "I'll keep it charged (%s)" % [s.spoken.slice(-4)])
	await frames(5)
	check(o.sill != null, "the phone on her windowsill, plugged in: two minutes away")
