extends "res://tools/qa/bots/campaign_bot.gd"
## QA_TIMEOUT: 20000
## QA_ARGS: --fixed-fps 60
## WP-197: Act 3, from the save Acts 1 and 2 left (bot_at_act3): New Taipei, Tamsui, Keelung, the last ship. Leaves
## bot_at_act4.


func d3() -> Node:
	return director(&"act3_director")


func act3() -> void:
	await step(&"a3_crossing", &"cross", func(): await travel("ExitWestXinyiRd", "NewTaipeiLanding"))
	# --- The Temple Watch ---
	await step(&"a3_temple", &"gate", func():
		await infected_down()
		await go(Act3Director.GATE_AREA, 1.0))
	await step(&"a3_temple", &"wang", func():
		await go(Act3Director.GATE_AREA, 1.0)
		await infected_down(), {"time": 60.0})
	await step(&"a3_temple", &"incense", func():
		await infected_down()
		await use(d3().incense_pickup))
	await step(&"a3_temple", &"light", func(): await use(target(&"a3_altar")))
	await step(&"a3_temple", &"enter", func():
		await wait_until(func(): return mm.get_flag("a3_gate_open", false), 60.0)
		await go(Act3Director.PLAZA_AREA, 1.0))
	await step(&"a3_temple", &"rest", func(): await use(target(&"a3_cot")))
	# --- Sister Hsu ---
	await step(&"a3_trade", &"trade", func():
		await use(target(&"a3_trader"))
		var menu : TraderMenu = d3().trade_menu
		if menu == null:
			problem("Sister Hsu does not trade")
			return
		for i in [&"suppressant", &"bandage", &"painkillers", &"first_aid_kit", &"plasters", &"batteries"]:
			if have(i) > 0:
				menu.set_give(i, 1)
				break
		menu.set_take(&"cloth_rags", 1)
		menu.confirm()
		await seconds(0.5)
		await _close_all())
	# --- The night of the fireworks ---
	await step(&"a3_fireworks", &"dusk", func(): await wait_hours(18.5))
	await step(&"a3_fireworks", &"hives", func():
		await infected_down()
		await go(Act3Director.HIVES_AREA, 1.5), {"time": 90.0, "restarts": true})
	await step(&"a3_fireworks", &"hold", func():   # WP-212: the first wave, then A-Ming
		await go(Act3Director.HOLD_AREA, 1.5)
		for i in 150:
			await infected_down(150.0)
			await seconds(1.0)
			if is_done(&"a3_fireworks", &"hold"):
				break, {"restarts": true})
	await step(&"a3_fireworks", &"sleeve", func():
		await wait_until(func(): return DialogueBox.current(get_tree()) != null, 60.0)
		await say("Roll up your sleeve"), {"restarts": true, "time": 90.0})
	await step(&"a3_fireworks", &"quiet", func():
		for i in 150:
			await infected_down(150.0)
			await seconds(1.0)
			if d3().stage == "after":
				break
		await go(d3().wang.global_position, 2.0), {"restarts": true, "time": 60.0})
	await step(&"a3_fireworks", &"amy", func():
		await infected_down()
		await go_to(target(&"a3_amy")), {"time": 90.0})
	# --- The truck ---
	await step(&"a3_industrial", &"park", func(): await go(Act3Director.PARK_AREA, 1.0))
	await step(&"a3_industrial", &"diesel", func():
		await infected_down()
		await use(target(&"a3_pump"))
		await use(d3().truck))
	await step(&"a3_industrial", &"parts", func():
		await infected_down()
		await use(target(&"a3_parts"))
		await use(d3().truck))
	await step(&"a3_industrial", &"battery", func():
		await infected_down()
		if have(&"forklift_keys") < 1:
			await use(get_tree().get_first_node_in_group(&"a3_pickup_forklift_keys"))
		await use(target(&"a3_forklift"), 5.0)
		await use(get_tree().get_first_node_in_group(&"a3_pickup_truck_battery"))
		await use(d3().truck))
	await step(&"a3_industrial", &"start", func():
		await infected_down()
		await _seat(d3().truck)
		await _close_all())
	# --- Tamsui ---
	await step(&"a3_roads", &"tamsui", func():
		if have(&"diesel_can") < 1:
			await use(target(&"a3_pump"))
		await travel("ExitTamsui", "TamsuiRegion", my_car()))
	await step(&"a3_tamsui", &"meet", func():
		await infected_down()
		await go_to(target(&"a3_chen")), {"time": 90.0})
	await step(&"a3_tamsui", &"diesel", func():
		await infected_down()
		await use(target(&"a3_chen_toolbox")))
	await step(&"a3_tamsui", &"find_rope", func():   # WP-210
		await infected_down()
		await use(target(&"a3_chen_rope")), {"time": 60.0})
	await step(&"a3_tamsui", &"rope", func():
		await infected_down()
		await use(target(&"a3_chen_toolbox")), {"time": 60.0})
	await step(&"a3_tamsui", &"hold", func():
		await infected_down()
		await use(target(&"a3_chen_hatch")), {"time": 120.0})
	await step(&"a3_tamsui", &"choice", func():
		if DialogueBox.current(get_tree()) == null:   # loaded while he waited for the answer: ask him again
			await use(target(&"a3_chen_hatch"))
		await say("Open it with him"), {"time": 60.0})
	await step(&"a3_tamsui", &"done", func():
		await use(target(&"a3_chen_hatch"))
		for i in 60:
			await infected_down()
			await seconds(1.0)
			if mm.get_flag("a3_chen_crew_out", false):
				break, {"restarts": true, "time": 200.0})
	# --- Keelung ---
	await step(&"a3_roads", &"keelung", func():
		if get_tree().current_scene.name == "TamsuiRegion":
			await travel("ExitToYonghe", "NewTaipeiLanding", my_car())
		if get_tree().current_scene.name == "NewTaipeiLanding":
			await travel("ExitFuheBridge", "TaipeiRegion", my_car())
		await travel("ExitEastKeelung", "KeelungRegion", my_car()), {"mid": 0})
	await step(&"a3_road", &"tunnel", func():
		await infected_down()
		await go(Act3Keelung.TUNNEL_AREA, 1.5))
	await step(&"a3_road", &"harbour", func(): await go(Act3Keelung.HARBOUR_AREA, 1.5))
	await step(&"a3_authority", &"gate", func(): await go(Act3Keelung.DESK + Vector3(0, 0, 2.0), 1.0))
	await step(&"a3_authority", &"check", func(): await use(target(&"a3_check")))
	await step(&"a3_authority", &"queue", func():   # WP-212
		await go_to(target(&"a3_wu"), 3.0)
		await say("Tell him what the band is."), {"time": 60.0})
	await step(&"a3_authority", &"berth", func(): await go(Act3Keelung.BERTH_SPOT, 2.0))
	await step(&"a3_crew", &"fei", func():
		await go(Act3Keelung.FEI_SPOT, 2.0)
		await say("Put A-Ming's band"), {"time": 60.0})
	await step(&"a3_crew", &"orient", func(): await go(Act3Keelung.VICTOR_SPOT + Vector3(2.0, 0, 0), 2.0))
	await step(&"a3_crew", &"escape", func(): await go(Act3Keelung.HARBOUR_AREA, 1.5))
	# --- The Blue Line (WP-212) ---
	await step(&"a3_lastship", &"announce", func(): pass, {"time": 90.0})
	await step(&"a3_lastship", &"line", func():
		await go(Act3Keelung.DESK + Vector3(0, 0, 2.0), 1.0)
		await use(target(&"a3_check")), {"time": 120.0})
	if !await wait_until(func(): return mm.get_flag("a3_done", false), 30.0):
		block("Act 3 does not end")


func run() -> void:
	boot("bot_campaign")
	if await resume("act3"):
		await act3()
	if !blocked:
		await _close_all()
		CogitoSceneManager.save_game("bot_at_act4")
	finish("Act 3")
