extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 900
## WP-215: the talks at home (HomeTalks) and the small local things (LocalThings).
## - A talk needs a quiet minute, both people, nobody hungry; one a visit, each once, in the pack's order; Uncle Kao comes up for his; walked out on, it is
##   played another time. The earthquake, the taped stool, the radio without its green bag.
## - The parcel and the belt; the bag on the generator in B2, which stops once a day until it is changed; the umbrella; Mr. Wu's receipt and the draw; no
##   eating in the station; the large iced milk tea; "Welcome to FamiWay", also to the dead.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const BEFORE := ["a1_prologue_done", "a1_home", "a1_rules_heard", "a1_fever_done", "a1_morning_done", "a1_kao", "a1_hui_met", "a1_hui_home", "a1_kao_word", "a1_kao_pills_done", "a1_rage_done", "a1_cup_seen", "a1_oil_seen",
	"a1_sleeve_seen", "a1_tower_done", "a1_radio_done", "a1_done", "a1_stool_seen", "a2_daan_done", "a2_studio_met", "a2_studio_done", "side_lu_done", "side_cat_done"]

var mm : Node
var region : TaipeiRegion
var s : SmallScenes
var p : Node3D
var sh : SafehouseInterior


func _to(at: Vector3) -> void:
	p.global_position = at + Vector3(0, 1.0, 0)
	if p is CharacterBody3D:
		(p as CharacterBody3D).velocity = Vector3.ZERO


func _until(ok: Callable, seconds_ := 30.0, dt := 6.0) -> bool:
	var t0 := Time.get_ticks_msec()
	while !ok.call() and Time.get_ticks_msec() - t0 < seconds_ * 1000.0:
		s.tick(dt)
		await frames(3)
	return ok.call()


## Out of the house and in again.
func _visit() -> void:
	_to(Vector3(-44.0, SafehouseInterior.GROUND, 150.0))
	for i in 3:
		s.tick(1.0)
		await frames(2)
	_to(sh.flat_point(4.2, 4.4))
	await frames(4)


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
	sh = s.house()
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
	a1._update_kao()
	region.get_node("Lighting").call("set_time_of_day", 12.0)
	await frames(10)
	await _talks()
	await _things()
	Damageable.god_mode = false
	StorySequence.fast = false


func _talks() -> void:
	await _visit()
	for i in 5:
		s.tick(6.0)
		await frames(2)
	check(s.played.is_empty(), "not before a quiet minute (%s)" % [s.played])
	var ok := await _until(func(): return s.played.size() > 0, 60.0)
	check(ok and s.played[0] == &"home_hui_kao_sugar" and mm.get_flag("heard_home_hui_kao_sugar", false), "sugar on the tomatoes; Uncle Kao has come up for it (%s)" % [s.played])
	check(s.spoken.slice(-5) == ["home_hui_kao_sugar.01", "home_hui_kao_sugar.02", "home_hui_kao_sugar.03", "home_hui_kao_sugar.04", "home_hui_kao_sugar.05"], "all of it (%s)" % [s.spoken.slice(-5)])
	for i in 24:
		s.tick(6.0)
		await frames(1)
	check(s.played.size() == 1, "one talk a visit (%s)" % [s.played])
	await _visit()
	ok = await _until(func(): return s.played.size() > 1, 60.0)
	check(ok and s.played[1] == &"home_hui_kao_stool", "the tape (%s)" % [s.played])
	await frames(4)
	check(s.things.wanted()["stool"][0] == "stool_taped", "the stool in one piece, with a great deal of red tape")
	mm.set_flag("a2_market_done", true)
	await _visit()
	ok = await _until(func(): return s.current == &"home_hui_kao_quake" or s.played.has(&"home_hui_kao_quake"), 60.0)
	check(ok and s.things.there.has("lamp"), "four point two (%s)" % [s.played])
	await _until(func(): return s.current == &"", 20.0)
	# Hungry, nobody talks.
	mm.set_flag("a2_maya_joined", true)
	var st := Household.state()
	check(!SmallScenes.hungry(&"ah_hui"), "nobody is hungry")
	st["hungry"] = {"ah_hui": 3}
	check(SmallScenes.hungry(&"ah_hui") or !Household.residents().has(&"ah_hui"), "Ah-Hui has not eaten for days")
	st["hungry"] = {}
	mm.set_flag("a2_jun_alive", true)
	mm.set_flag("a2_jun_told", true)
	s.things.radio(true, false)
	check(!s.things.wanted().has("radio_bag") and s.things._playing != null, "the radio plays, the green bag is gone from it")
	s.things.radio(false, false)
	check(s.things._playing == null and s.things.wanted().has("radio_bag"), "it goes out")
	for t : Array in HomeTalks.ALL:
		check(HomeTalks.steps(s, t[0]).filter(func(x): return x is String).all(func(x): return !VoiceLibrary.line(x).is_empty()), "%s has its lines" % t[0])


func _things() -> void:
	var l := s.stories.story(&"local_things") as LocalThings
	check(l != null, "the small things are there")
	_to(Vector3(-44.0, SafehouseInterior.GROUND, 150.0))
	var shop := l.shop()
	# --- The umbrella, the receipt ---
	_to(shop.to_global(LocalThings.stand(shop.layout) + Vector3(-0.6, 0, -1.0)))
	s._aside_at = -1000.0
	var ok := await _until(func(): return mm.get_flag("side_umbrella_gone", false), 20.0, 0.5)
	check(ok and l._said.has("side_umbrella.01"), "somebody took his umbrella")
	check(!s.aside_free(), "and nothing small is said for five minutes")
	check(l.receipt != null, "a receipt by the till")
	if l.receipt:
		l.receipt.interact(p.player_interaction_component)
	await wait_until(func(): return mm.get_flag("side_receipt_kept", false), 8.0)
	check(StoryKit.count(get_tree(), &"wu_receipt") == 1 and l.receipt == null, "Mr. Wu's receipt is kept")
	var item : InventoryItemPD
	for slot in p.inventory_data.inventory_slots:
		if slot and EFTItemData.of(slot.inventory_item) and EFTItemData.of(slot.inventory_item).id == &"wu_receipt":
			item = slot.inventory_item
	check(item != null and !item.use(p), "looked at, not used up")
	await frames(5)
	check(!mm.get_flag("side_receipt_won", false), "the draw has not been held")
	mm.set_flag("a3_crossed", true)
	for id in ["radio.01", "radio.03", "radio.02", "radio.04", "radio.06", "radio.05", "radio_market.01", "radio_bea.01", "radio_tune.01", "radio_truck.01", "side_cat.14", "radio.09", "radio.08", "radio_typhoon.01"]:
		mm.set_flag("heard/" + id, true)
	region.get_node("Lighting").call("set_time_of_day", 23.0)
	var fresh := RadioSchedule.listen(get_tree())
	check(fresh.any(func(x): return x.id == &"side_receipt.02") and mm.get_flag("side_receipt_drawn", false), "two, nine, one (%s)" % [fresh.map(func(x): return x.id)])
	item.use(p)
	await wait_until(func(): return mm.get_flag("side_receipt_won", false), 8.0)
	check(mm.get_flag("side_receipt_won", false), "Mr. Wu has won two hundred dollars")
	region.get_node("Lighting").call("set_time_of_day", 12.0)
	# --- The parcel ---
	mm.set_flag("a2_hospital_done", true)
	await frames(4)
	check(l.parcel != null, "a parcel with a name on it")
	if l.parcel:
		l.parcel.interact(p.player_interaction_component)
	await wait_until(func(): return mm.get_flag("side_parcel_found", false), 8.0)
	_to(sh.flat_point(1.6, 3.6))
	ok = await _until(func(): return mm.get_flag("side_parcel_done", false), 25.0, 0.6)
	check(ok and s.spoken.slice(-6) == ["side_parcel.02", "side_parcel.03", "side_parcel.04", "side_parcel.05", "side_parcel.06", "side_parcel.07"], "the last three numbers of your phone, please (%s)" % [s.spoken.slice(-6)])
	await frames(4)
	check(l.belt != null and is_instance_valid(l.belt), "she wears it")
	# --- The generator and its green bag ---
	var acc := T101Access.find(get_tree())
	acc.set_power(true)
	s.tick(0.5)
	check(acc.power, "it runs")
	Household.state()["hours"] = s.hours() + 25.0
	s.tick(0.5)
	check(!acc.power and acc.stalled, "a day later it has coughed and stopped")
	acc.generator_interact(p.player_interaction_component)
	check(acc.power and !acc.stalled, "the cord starts it again, without fuel")
	l._the_bag(null, &"b2")
	await frames(4)
	check(!mm.get_flag("side_snack_b2", false), "no fresh bag, no change")
	StoryKit.give(get_tree(), &"coconut_puffs")
	l._the_bag(null, &"b2")
	await frames(4)
	check(mm.get_flag("side_snack_b2", false) and l.bag_looks[&"b2"][0] == "bag_good" and l._said.has("side_snack.01"), "a fresh one, green, in date")
	Household.state()["hours"] = s.hours() + 60.0
	s.tick(0.5)
	check(acc.power, "and it runs")
	# --- The tea ---
	region.get_node("Lighting").call("set_time_of_day", 7.0)
	s.tick(0.5)
	check(l.tea != null, "a cup on the table in the morning")
	if l.tea:
		l.tea.interact(p.player_interaction_component)
	await frames(8)
	check(l.tea_t >= 0.0 and l._said.has("side_milktea.01"), "drink it slowly")
	s.tick(0.5)
	check(l.tea == null, "one a day")
	p.stamina_attribute.subtract(40.0)
	await frames(4)
	check(p.stamina_attribute.value_current >= p.stamina_attribute.value_max - 1.0, "he does not tire")
	l.tea_t = LocalThings.TEA_LASTS + LocalThings.TEA_THEN
	_to(Vector3(-44.0, SafehouseInterior.GROUND, 150.0))
	await wait_until(func(): return mm.get_flag("side_milktea_had", false), 10.0)
	check(!p.CAN_SPRINT and mm.get_flag("side_milktea_had", false), "he should have drunk it slowly")
	check(!HomeKit.toilets.is_empty(), "there are toilets")
	_to(HomeKit.toilets[0] + Vector3(0.2, 0, 0.2))
	await frames(5)
	check(p.CAN_SPRINT and l.tea_t < 0.0, "just in time")
	# --- The station ---
	s._aside_at = -1000.0
	_to(Vector3(-190.0, MrtStation.BOOTH.position.y * 0.0 - 12.0, 75.0))
	mm.report(&"eaten", &"onigiri")
	await wait_until(func(): return mm.get_flag("side_mrt_said", false), 8.0)
	check(mm.get_flag("side_mrt_said", false), "that's a fine")
	# --- Welcome ---
	_to(shop.to_global(Vector3(shop.layout.door_x, 0, -1.2)))
	await frames(3)
	s._aside_at = -1000.0
	p.discoveries.audio.stop()   # (a message that came in meanwhile)
	p.remarks.hush()
	p.remarks._next.clear()
	p.remarks.on_shop_bell(shop, null)
	check(p.remarks.said.has("side_welcome.01"), "welcome to FamiWay (%s; inside %s, busy %s, scene %s, free %s, on %s)" % [p.remarks.said.slice(-3), shop.has_customer(p), p.remarks.busy(), p.remarks._scene_on(), s.aside_free(), get_tree().get_nodes_in_group(&"story_sequence").map(func(q): return [q.steps, q.running, q.get_parent().name]), ])
	p.remarks.hush()
	s._aside_at = -1000.0
	p.remarks.on_shop_bell(shop, p)
	check(!p.remarks.said.has("side_welcome.02"), "at most once in ten minutes")
	p.remarks.hush()
	p.remarks._next.clear()
	p.remarks.on_shop_bell(shop, p)
	check(p.remarks.said.has("side_welcome.02"), "welcome; no, no, no")
