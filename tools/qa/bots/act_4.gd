extends "res://tools/qa/bots/campaign_bot.gd"
## QA_TIMEOUT: 20000
## QA_ARGS: --fixed-fps 60
## WP-197: Act 4 from the save Act 3 left (bot_at_act4), by one way out (BOT_ROUTE: ship, freighter, boat, plane,
## stay), each with another of Victor's fates and another answer to the last question, to the end card and the menu.

const PLANS := {
	"ship": {"victor": "Hand him to Colonel Ho", "last": "Accept Uncle Kao", "region": "KeelungRegion", "ko": "Hold up", "mum": "Tell her"},
	"freighter": {"victor": "Take his deal", "last": "Leave Maya behind", "region": "KeelungRegion", "ko": "Say nothing", "mum": "I'm fine"},
	"boat": {"victor": "", "last": "I stay", "region": "TamsuiRegion", "ko": "Hold up", "mum": "Tell her"},   # (no answer to Victor: he turns)
	"plane": {"victor": "Leave him to the infected", "last": "Accept Captain Chen", "region": "SongshanRegion", "ko": "Say nothing", "mum": "I'm fine"},
	"stay": {"victor": "Kill him", "last": "", "region": "TaipeiRegion", "ko": "Hold up", "mum": "Tell her"},
}


func needs(route: String) -> void:
	await lighten([&"suppressant", &"painkillers", &"first_aid_kit", &"fuel_can", &"diesel_can", &"fuel_pump", &"crowbar", &"lin_research"])   # room for what the way out takes
	match route:
		"ship":
			await drive_to("KeelungRegion")
			await step(&"a4_papers", &"ask", func(): await use(target(&"a3_check")), {"time": 60.0})
			await step(&"a4_papers", &"medicine", func():
				await supplies(&"first_aid_kit", 2)
				await use(target(&"a4_cart")), {"rewind": false})
			await step(&"a4_papers", &"fuel", func():
				await supplies(&"fuel_can", 1)
				await use(target(&"a4_genset")))
			await step(&"a4_papers", &"maya", func(): await go_to(target(&"a4_infirmary"), 2.5), {"time": 90.0})
			await step(&"a4_papers", &"night", func():   # WP-212: until morning
				await use(target(&"a4_bed_nine"))
				await wait_until(func(): return DialogueBox.current(get_tree()) != null, 120.0)
				await say("Stay beside her"), {"time": 120.0, "restarts": true})
		"freighter":
			await drive_to("KeelungRegion")
			await step(&"a4_freighter", &"price", func():
				await supplies(&"fuel_can", 2)
				await use(target(&"a4_fei_pay"))
				if !mm.get_flag("a4_fei_paid", false):   # (told about his brother, he asks nothing)
					await say("Two fuel cans"))
			await step(&"a4_freighter", &"night", func():
				await wait_hours(22.5)
				await guards_down(60.0)
				await use(target(&"a4_searchlight")))
		"boat":
			await drive_to("NewTaipeiLanding")
			await step(&"a4_pump", &"find", func():
				await infected_down()
				await use(target(&"a4_pump_crate")))
			if have(&"diesel_can") < 1:
				await infected_down()
				await use(target(&"a3_pump"))
			await drive_to("TamsuiRegion")
			await step(&"a4_pump", &"show", func():
				await infected_down()
				await go_to(target(&"a3_chen")))
		"plane":
			await drive_to("SongshanRegion")
			await step(&"a4_plane", &"amy", func():
				await infected_down()
				await go_to(target(&"a4_amy")))
			await step(&"a4_plane", &"fuel", func():
				await infected_down()
				await use(target(&"a4_avgas_pump"))
				await use(target(&"a4_avgas_pump")))
			await step(&"a4_plane", &"cage", func():
				await supplies(&"crowbar", 1)
				await use(target(&"a4_parts_cage")))
			await step(&"a4_plane", &"repair", func():
				await use(target(&"a4_engine"))
				for i in 60:
					await infected_down(250.0)
					await seconds(1.0)
					if is_done(&"a4_plane", &"repair"):
						break)
			await step(&"a4_runway", &"wreckage", func():
				for i in 4:
					await infected_down(120.0)
					await use(target(StringName("a4_wreck_%d" % i)))
					if i == Act4Songshan.CATERING:   # somebody is in it
						await wait_until(func(): return mm.get_flag("a4_hao_found", false), 90.0)
						await use(target(StringName("a4_wreck_%d" % i)))
				await seconds(4.0))
			await step(&"a4_runway", &"hold", func():
				await use(target(&"a4_engine"))
				for i in 150:
					await infected_down(400.0)
					await seconds(1.0)
					if is_done(&"a4_runway", &"hold"):
						break)
		"stay":
			await drive_to("TaipeiRegion")
			await step(&"a4_stay", &"research", func():
				await guards_down(200.0)
				await use(target(&"a4_lab_server")))
			await step(&"a4_stay", &"fuel", func():
				await guards_down(200.0)
				await supplies(&"fuel_can", 1)
				await use(target(&"a4_lab_generator")))
			await step(&"a4_stay", &"power", func():
				await guards_down(200.0)
				await use(target(&"a2_pb7c")))


func post(route: String) -> Node3D:
	return target(StringName("route_" + route))


func act4(route: String) -> void:
	var plan : Dictionary = PLANS[route]
	var routes := get_node(^"/root/Routes")
	await needs(route)
	if blocked:
		return
	await drive_to(plan.region)
	await use(post(route))
	await say("Choose it")
	await seconds(1.5)
	if String(routes.committed) != route:
		block("%s cannot be chosen" % route)
		return
	if !routes.is_ready(StringName(route)):
		block("%s: its missions are done, and it still wants: %s" % [route, routes.status(StringName(route)).filter(func(r): return !r[1] and !r[2])])
		return
	await save_and_load("%s chosen" % route)
	# --- The call ---
	for k in 4:
		if mm.get_flag("a4_mum_called", false):
			break
		await infected_down(60.0)
		await wait_until(func(): return DialogueBox.current(get_tree()) != null or mm.get_flag("a4_mum_called", false), 60.0)
		if DialogueBox.current(get_tree()) != null:
			await say(plan.mum)
		await wait_until(func(): return mm.get_flag("a4_mum_called", false), 40.0)
	if !mm.get_flag("a4_mum_called", false):
		problem("the phone never rang")
	# --- The last night ---
	await infected_down()
	if !routes.in_hours("20-3", hour()):
		await wait_hours(21.0)
	await step(&"a4_last_night", &"ko", func():
		await seconds(4.0)
		if get_node(^"/root/LastNight").parley:   # WP-212: they come to talk
			await say(plan.ko)
			await wait_until(func(): return !get_node(^"/root/LastNight").parley, 60.0)
		if !is_done(&"a4_last_night", &"ko"):
			await guards_down(120.0), {"restarts": true, "wait": 60.0, "time": 120.0})
	await step(&"a4_last_night", &"victor", func():
		if get_node(^"/root/LastNight").state != "victor":   # after a load he comes again
			await wait_until(func(): return get_node(^"/root/LastNight").state == "victor", 30.0)
		await infected_down()
		await go_to(target(&"a4_victor"), 3.0)
		if plan.victor != "":
			await say(plan.victor)
		else:   # say nothing, and see
			await wait_until(func(): return is_instance_valid(get_node(^"/root/LastNight").turned), 150.0)
			await seconds(3.0)
			await infected_down(), {"time": 180.0, "mid": 0, "restarts": true})   # (he is gone, or dead, after a load)
	if blocked:
		return
	if mm.is_active(&"a4_broadcast") and route == "stay":
		await step(&"a4_broadcast", &"lulu", func(): await go_to(target(&"a4_lulu"), 1.5), {"time": 90.0})
	# --- Leaving ---
	await infected_down(100.0)
	for w in [["ship", 23.0], ["freighter", 23.0], ["boat", 5.0]]:
		if w[0] == route:
			await wait_hours(w[1])
	if route == "ship" and !routes.clean(&"port_authority"):
		await supplies(&"suppressant", 1)
		problem("the gangway's check: a fever, and the bot has no way to take a suppressant yet")
	await use(post(route))
	var gap : String = routes.departure_gap(StringName(route))
	if gap != "":
		block("%s cannot leave: %s" % [route, gap])
		return
	await say("Leave")
	if plan.last != "":
		await wait_until(func(): return DialogueBox.current(get_tree()) != null, 60.0)
		await say(plan.last)
	if !await wait_until(func(): return EndCard.current != null and is_instance_valid(EndCard.current), 60.0):
		block("%s: no ending" % route)
		return
	print("BOT ENDING %s: %s, score %d" % [route, "good" if EndCard.current.ending.good else "bitter", EndCard.current.ending.score])
	var t0 := Time.get_ticks_msec()
	while EndCard.current != null and is_instance_valid(EndCard.current) and Time.get_ticks_msec() - t0 < 120000:
		if EndCard.current._next.is_visible_in_tree() and !EndCard.current._next.disabled:
			EndCard.current._next.pressed.emit()
		for i in 30:
			await get_tree().process_frame
	await until(func(): return get_tree().current_scene != null and get_tree().current_scene.scene_file_path == String(ProjectSettings.get_setting("application/run/main_scene")), 60.0)
	if get_tree().current_scene == null or get_tree().current_scene.scene_file_path != String(ProjectSettings.get_setting("application/run/main_scene")):
		block("%s: the end card does not lead back to the menu" % route)


func run() -> void:
	boot("bot_campaign")
	var route := OS.get_environment("BOT_ROUTE")
	if route == "":
		route = "boat"
	if await resume("act4"):
		for id in mm.active_missions():
			rewound.erase(id)
		await act4(route)
	finish("Act 4, by the %s" % route)
