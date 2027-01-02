extends "res://tools/qa/bots/campaign_bot.gd"
## QA_TIMEOUT: 20000
## QA_ARGS: --fixed-fps 60
## Acts 1 and 2 (WP-197): see campaign_bot.gd.

var xs : XinyiSouth


func district(id: String) -> LootContainer:
	for c in get_tree().current_scene.find_children("*", "LootContainer", true, false):
		if (c as LootContainer).get_container_id() == id:
			return c
	return null


func xinyi() -> XinyiSouth:
	xs = get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
	return xs


func flat() -> void:
	var sh := xinyi().safehouse
	place_player(player, sh.flat_point(3.0, 3.0, 0.9), sh.flat_point(1.0, 3.0, 1.0))
	await seconds(1.0)


## On to a floor of Taipei 101 (the lifts are their own tests'), once it is there.
func tower_floor(key: String, at: Vector3) -> Node:
	var streamer := get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	player.set_physics_process(false)
	player.velocity = Vector3.ZERO
	player.global_position = at
	var fl := T101FloorLoot.find(get_tree())
	var ok := await until(func():
		player.global_position = at
		return fl.placed.has(key) and streamer.loaded.has(key), 120.0)
	await seconds(0.5)
	player.set_physics_process(true)
	if !ok:
		problem("Taipei 101's floor %s never came" % key)
		return null
	return streamer.loaded[key]


func t101_box(key: String, n: int) -> LootContainer:
	for c in T101FloorLoot.find(get_tree()).containers_of(key):
		if is_instance_valid(c) and c.container_id == "t101/%s/%d" % [key, n]:
			return c
	return null


func by_category(cat: StringName, n: int, from: Array) -> void:
	for c in from:
		if mm.count_category(cat) >= n:
			return
		await loot(c)


func act1() -> void:
	# --- The prologue ---
	if !await resume():
		if blocked:
			return
		CogitoSceneManager.start_new_game(PROLOGUE)
		if !await arrived("FamiWayPrologue"):
			block("the prologue does not open")
			return
		await step(&"a1_prologue", &"serve", func():
			await use(get_tree().current_scene.tea), {"save": false, "mid": 0})
		var shift = get_tree().current_scene.shift      # the jobs, in the order of the list (WP-258)
		await step(&"a1_prologue", &"coffee", func(): await use(shift.coffee), {"save": false, "mid": 0})
		await step(&"a1_prologue", &"mop", func(): await use(shift.mop), {"save": false, "mid": 0})
		await step(&"a1_prologue", &"lock", func(): await use(get_tree().current_scene.back_door), {"save": false, "mid": 0})
		await step(&"a1_prologue", &"noodles", func():
			if !shift.carton.carried():
				await use(shift.carton.lying)
			await use(shift.shelf), {"save": false, "mid": 0})
		await step(&"a1_prologue", &"eggs", func(): await use(shift.eggs), {"wait": 200.0, "save": false, "mid": 0})
		await step(&"a1_prologue", &"call", func(): await use(shift.phone), {"wait": 60.0, "save": false, "mid": 0})
		await step(&"a1_prologue", &"arm", func(): await use(shift.umbrella), {"wait": 60.0, "save": false, "mid": 0})
		await step(&"a1_prologue", &"porter", func(): await infected_down(), {"wait": 200.0, "save": false, "mid": 0})
		await step(&"a1_prologue", &"shutter", func():
			await wait_until(func(): return get_tree().current_scene.stage == "shutter" and !speaking(), 40.0)
			await use(get_tree().current_scene.shutter.control), {"save": false, "mid": 0})
		await step(&"a1_prologue", &"leave", func():
			await wait_until(func(): return get_tree().current_scene.stage == "closed" and !speaking(), 40.0)
			await use(get_tree().current_scene.back_door), {"save": false, "mid": 0})
		if blocked or !await arrived("TaipeiRegion"):
			return
	# --- The fever night ---
	await step(&"a1_fever", &"door", func():
		await wait_until(func(): return director(&"act1_director").stage == "door", 40.0)
		var d = xinyi().safehouse.doors.get("flat")
		if d and !d.is_open:
			await use(d), {"restarts": true})
	# (a load starts the night over: the door once more)
	await step(&"a1_fever", &"rest", func():
		await wait_until(func(): return director(&"act1_director").stage == "door" or is_done(&"a1_fever", &"rest") or speaking(), 40.0)
		var d = xinyi().safehouse.doors.get("flat")
		if director(&"act1_director").stage == "door" and d and !d.is_open:
			await use(d), {"time": 240.0, "wait": 200.0})
	# --- The first day ---
	await step(&"a1_morning", &"lobby", func(): await go_to(director(&"act1_director").kao, 2.0), {"at": func(): return director(&"act1_director").kao.global_position})
	await step(&"a1_ah_hui", &"find", func(): await go_to(director(&"act1_director").ah_hui, 1.8), {"at": func(): return director(&"act1_director").ah_hui.global_position})
	var store := func(ids: Array) -> Array:
		return get_tree().current_scene.find_children("*", "LootContainer", true, false).filter(func(c): return ids.any(func(i): return String(c.get_container_id()).contains(i)))
	print("BOT containers near the FamiWay: ", get_tree().current_scene.find_children("*", "LootContainer", true, false).filter(func(c): return c.global_position.distance_to(Vector3(-50, 1, 110)) < 14.0).map(func(c): return c.get_container_id()))
	var famiway := func() -> Array:
		return get_tree().current_scene.find_children("*", "LootContainer", true, false).filter(func(c): return c.global_position.distance_to(Vector3(-50, 1, 110)) < 14.0)
	await step(&"supply_run", &"drinks", func(): await by_category(&"water", 2, famiway.call()), {"at": func(): return Vector3(-50, 1, 110)})
	await step(&"supply_run", &"meals", func(): await by_category(&"food", 2, famiway.call()), {"at": func(): return Vector3(-50, 1, 110)})
	await step(&"supply_run", &"medicine", func():
		await by_category(&"medical", 2, ["commercial/1F/treatment_cabinet", "commercial/1F/pharmacy_shelf_0", "commercial/1F/pharmacy_shelf_1", "commercial/1F/store_bag"].map(func(i): return district(i))), {"at": func(): return Vector3(-95, 1, 112)})
	await step(&"supply_run", &"back", func(): await flat())
	await step(&"a1_ah_hui", &"home", func(): await go_to(director(&"act1_director").ah_hui, 1.8))
	# --- Ah-Hui's back ---
	await step(&"a1_kao_pills", &"word", func():
		await use(director(&"act1_director").kao)
		await say("What does she need")
		await say("I'll find some")
		await _close_all(), {"at": func(): return director(&"act1_director").kao.global_position})
	await step(&"a1_kao_pills", &"pills", func():
		await lighten([&"suppressant", &"painkillers", &"fuel_can", &"golf_umbrella", &"first_aid_kit"])
		for i in ["commercial/1F/pharmacy_shelf_0", "commercial/1F/pharmacy_shelf_1", "commercial/1F/treatment_cabinet", "commercial/1F/store_bag"]:
			if have(&"painkillers") < 2:
				await loot(district(i)))
	await step(&"a1_kao_pills", &"bring", func():
		await use(director(&"act1_director").kao)
		await say("Here are the painkillers")
		await seconds(0.5)
		await _close_all())
	# --- Uncle Rage ---
	await step(&"a1_rage", &"hold", func():
		await go_to(director(&"act1_director").kao, 2.0)
		await seconds(6.0)
		await infected_down(), {"restarts": true})
	await step(&"a1_rage", &"talk", func(): await infected_down(), {"time": 150.0})
	# --- The tower ---
	await step(&"a1_tower", &"note", func():
		var fl : Node = await tower_floor("T:1", Vector3(20.0, T101Spec.elevation(1) + 1.0, 12.0))
		if fl:
			await use(fl.find_child("RadioNote", true, false)))
	await step(&"a1_tower", &"power", func():
		var gp := T101Access.GENERATOR_POS
		await tower_floor("K:-2", Vector3(gp.x + 3.0, T101Spec.elevation(-2) + 1.0, gp.z + 3.0))
		if have(&"fuel_can") < 1:
			await loot(t101_box("K:-2", 0), {&"fuel_can": 1})
		await use(T101Access.find(get_tree()).generator))
	await step(&"a1_tower", &"offices", func(): await tower_floor("T:33", Vector3(-12.0, T101Spec.elevation(33) + 1.0, -10.0)))
	await step(&"a1_tower", &"doses", func():
		await tower_floor("T:33", Vector3(-12.0, T101Spec.elevation(33) + 1.0, -10.0))
		await loot(t101_box("T:33", 10), {&"suppressant": 4}))
	await step(&"a1_tower", &"files", func():
		var fl : Node = await tower_floor("T:33", Vector3(12.0, T101Spec.elevation(33) + 1.0, -12.0))
		if fl:
			await use(fl.find_child("PaymentRecord", true, false)))
	await step(&"t101_radio", &"radio", func():
		var fl : Node = await tower_floor("T:89", Vector3(15.0, T101Spec.elevation(89) + 1.0, 15.0))
		if fl:
			await use(fl.find_child("EmergencyRadio", true, false)))
	# --- The raid ---
	await step(&"a1_raid", &"home", func(): await flat())
	await step(&"a1_raid", &"warn", func(): pass, {"restarts": true, "wait": 120.0})
	await step(&"a1_raid", &"escape", func():
		await wait_until(func(): return director(&"act1_director").stage == "escape", 60.0)
		await go(Act1Director.ESCAPE, 1.0), {"time": 120.0, "save": false})
	await wait_until(func(): return director(&"act1_director").stage == "act1_done", 90.0)
	if director(&"act1_director").stage != "act1_done":
		block("Act 1 does not end")


## Up in Lulu's studio, No. 9's top floor.
func studio() -> void:
	var st := AnheLanes.STUDIO
	await go(Act2Director._studio_floor(Vector3(st.get_center().x, 0, st.get_center().y - 1.0)), 1.0)


## At home for a while (WP-213): past Uncle Kao in the hall, up to the flat, and what is said there. [param want]: the flags it should leave.
func at_home(want: Array) -> void:
	await go(SmallScenes.KAO_DOWN + Vector3(-1.5, 0, 0.8), 1.2)
	var t := 0.0
	while t < 26.0 and !want.all(func(f): return mm.get_flag(f, false)):
		await seconds(2.0)
		t += 2.0
	await flat()
	t = 0.0
	while t < 170.0 and !want.all(func(f): return mm.get_flag(f, false)):
		await seconds(2.0)
		t += 2.0
	for f in want:
		if !mm.get_flag(f, false):
			problem("at home: %s was not heard (played %s, kao %s)" % [f, SmallScenes.find(get_tree()).played, SmallScenes.find(get_tree()).who(&"uncle_kao")])
	print("BOT at home: ", SmallScenes.find(get_tree()).played)


## Act 2. [param answer]: "protect", "witness" or "give_up", to Commander Ko.
func act2(answer: String) -> void:
	var d := func(): return director(&"act2_director")
	# --- Through the tunnels to Daan ---
	await step(&"a2_daan", &"handle", func(): await loot(get_tree().current_scene.find_children("*", "LootContainer", true, false).filter(func(c): return c.container_id == "mrt/service_cabinet")[0], {MrtStation.WINCH_HANDLE: 1}))
	await step(&"a2_daan", &"gate", func():
		await use(target(&"mrt_winch"))
		await seconds(3.0)
		await infected_down()
		await wait_until(func(): return mm.get_flag("mrt_gate_open", false) or !d.call().mrt.cranking, 90.0))
	await step(&"a2_daan", &"exit", func():
		await infected_down()
		await use(target(&"anhe_exit")))
	await step(&"a2_daan", &"no9", func(): await go(Act2Director.NO9_GATE, 1.0))
	# --- DJ Lulu ---
	await step(&"a2_studio", &"up", func(): await studio())
	await step(&"a2_studio", &"lulu", func(): await studio(), {"time": 150.0, "at": func(): return d.call().lulu.global_position})
	await at_home(["a1_stool_seen"])
	# --- The night market ---
	await step(&"a2_market", &"camp", func(): await go(Vector3(-675.0, NightMarket.G, -8.0), 1.0))
	await step(&"a2_market", &"maya", func(): await go_to(d.call().maya), {"time": 120.0, "restarts": true, "at": func(): return d.call().maya.global_position})
	await step(&"a2_market", &"raid", func():
		await go(MarketRaid.GOAL, 2.0)
		await wait_until(func(): return d.call().stage == "raid", 90.0)
		for i in 120:
			await infected_down(140.0)
			await seconds(1.0)
			if d.call().stage != "raid":
				break, {"time": 30.0, "restarts": true})
	await step(&"a2_market", &"join", func(): await go_to(d.call().maya))
	# --- Xinyi General ---
	await step(&"a2_hospital", &"front", func(): await go(Act2Director.HUI_HOSPITAL, 2.0))
	await step(&"a2_hospital", &"jun", func():
		await infected_down()
		await go_to(d.call()._hui(), 2.0)
		await wait_until(func(): return mm.get_flag("a2_hosp_met", false) and !speaking(), 60.0)
		await go_to(d.call().hospital.get_node("HospitalRadiology"), 2.0)
		await seconds(1.0)
		await infected_down()
		await go_to(d.call().hospital.get_node("HospitalXray"), 1.5), {"time": 60.0})
	await step(&"a2_hospital", &"records", func():
		await infected_down()
		await use(target(&"a2_evidence_2")))
	await step(&"a2_hospital", &"out", func():
		await wait_until(func(): return d.call().stage == "penglai", 60.0)
		await guards_down()
		await go(Act2Director.HUI_HOSPITAL + Vector3(0, 0, -6.0), 1.5), {"time": 40.0})
	await at_home(["a2_jun_told", "a2_bowl_given"] if mm.get_flag("a2_jun_alive", false) else ["a2_kitchen_shut"])
	await save_and_load("at home after the hospital")
	# --- The Nangang lab ---
	await step(&"a2_lab", &"lead", func(): await studio(), {"time": 90.0})
	await step(&"a2_lab", &"in", func(): await go_to(target(&"a2_evidence_3"), 1.2), {"time": 60.0})
	for k in [[&"schedule", &"a2_evidence_3"], [&"victor", &"a2_victor"], [&"pb7c", &"a2_pb7c"]]:
		await step(&"a2_lab", k[0], func():
			await guards_down(200.0)
			await use(target(k[1]))
			await wait_until(func(): return !speaking(), 60.0))
	await step(&"a2_lab", &"out", func():
		await wait_until(func(): return d.call().stage == "lab_escape", 60.0)
		await guards_down(300.0)
		await go(ObjectivePlaces.position_of(&"a2_lab_gate") + Vector3(-9.0, -1.4, 0), 2.0))
	# --- Dr. Lin's fate ---
	await step(&"a2_lin", &"call", func(): await studio(), {"time": 90.0})
	await step(&"a2_lin", &"answer", func():
		await say({"protect": "Protect her", "witness": "Make her a witness", "give_up": "Give her up"}[answer]), {"time": 90.0})
	await step(&"a2_lin", &"home", func():
		await guards_down(400.0)
		await flat(), {"restarts": true})   # (the night, the broadcast and the act's end follow by themselves)
	await step(&"a2_lin", &"radio", func(): await flat(), {"time": 120.0, "restarts": true, "save": false})
	await step(&"a2_lin", &"kao", func(): await go(SmallScenes.KAO_DOWN + Vector3(-1.5, 0, 0.8), 1.2), {"time": 60.0, "restarts": true, "save": false})
	if !await wait_until(func(): return director(&"act2_director").stage == "done", 60.0):
		block("Act 2 does not end")
	await seconds(5.0)
	await save_and_load("Act 2 is over")


func run() -> void:
	boot("bot_campaign")
	await act1()
	if !blocked:
		var answer := OS.get_environment("BOT_LIN")
		await act2(answer if answer != "" else "protect")
	if !blocked:
		CogitoSceneManager.save_game("bot_at_act3")
	finish("Acts 1 and 2")
