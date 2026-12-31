extends "res://tools/qa/test_case.gd"
## WP-116: store kiosks. FamiWay "FamiWay Hub" (news, board, map, pass) and 7GO "GO Station" (news, board,
## pass: the brand has no printing). No power: the kiosk says so and does not open. Powered: it opens
## (movement paused), news shows the broadcasts, the board starts the sample side mission, printing gives
## the district map (flag map/xinyi_south) and the transport pass (flag pass/printed) once; Close resumes
## movement; printed state is saved.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
var SLOT := "qa_eft_kiosk_%d" % OS.get_process_id()

var p : EFTPlayer
var pic


func _count(id: StringName) -> int:
	var n := 0
	for s in p.inventory_data.inventory_slots:
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			n += s.quantity
	return n


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	p = find_player() as EFTPlayer
	pic = p.player_interaction_component
	var xs := get_tree().current_scene.find_children("*", "XinyiSouth", true, false)[0] as XinyiSouth
	var fw_power := xs.store.get_node("Power") as StorePower
	var go_power := xs.store_7go.get_node("Power") as StorePower
	var fk := fw_power.kiosk
	var gk := go_power.kiosk
	check(fk != null and gk != null and fk.kiosk_name() == "FamiWay Hub" and gk.kiosk_name() == "GO Station"
		and fk.services() == [&"news", &"board", &"map", &"pass", &"points", &"album"] and gk.services() == [&"news", &"board", &"pass", &"points", &"album"],
		"FamiWay Hub offers news, board, map and pass; GO Station news, board and pass (from the brands' kiosk services); both loyalty points and the album (WP-119)")

	# No power.
	var hints := []
	pic.hint_prompt.connect(func(_i, t): hints.append(String(t)))
	var kiosk_app : StoreAppliance = xs.store.appliances().filter(func(a): return a.kind == &"kiosk")[0]
	kiosk_app.interact(pic)
	check(!fk.is_open and hints.size() > 0 and hints.back() == "FamiWay Hub: no power.", "without power the kiosk says '%s' and stays shut" % [hints.back() if hints.size() else ""])

	# Power it (generator) and open.
	fw_power.fuel_hours = 4.0
	fw_power.set_generator(true)
	kiosk_app.interact(pic)
	await frames(2)
	check(fk.is_open and fk.visible and p.is_showing_ui and fk.button_names() == ["Service_news", "Service_board", "Service_map", "Service_pass", "Service_points", "Service_album", "Close"],
		"powered, it opens with a button per service and pauses the player")

	var news := fk.use(&"news")
	var board := fk.use(&"board")
	check(news.begins_with("NEWS FEED") and news.contains("XINYI GENERAL HOSPITAL") and news.contains("several violent incidents")
		and !news.contains("PLACEHOLDER") and board.contains("Accepted") and MissionManager.status(&"board_medicine") == MissionManager.Status.ACTIVE,
		"news shows the first night's headline (no placeholder); the request board starts the side mission 'Request: Painkillers'")
	# WP-187: the feed follows the story, newest first, three at most.
	for f in ["a1_prologue_done", "a1_morning_done", "a1_tower_done"]:
		MissionManager.set_flag(f)
	var later := fk.use(&"news")
	var items := StoreKiosk.news_items(get_tree())
	check(items.size() == 6 and items[0].title == "Evacuations suspended" and later.find("EVACUATIONS SUSPENDED") < later.find("CASES ACROSS TAIWAN")
		and !later.contains("XINYI GENERAL HOSPITAL") and later.count("\n\n") == 3 and later.contains("Taichung, Kaohsiung and Hualien. Do not"),
		"after the tower, the feed leads with 'Evacuations suspended' and shows the three newest items")
	for f in ["a1_prologue_done", "a1_morning_done", "a1_tower_done"]:
		MissionManager.set_flag(f, false)
	var map_text := fk.use(&"map")
	var again := fk.use(&"map")
	var pass_text := fk.use(&"pass")
	check(_count(&"district_map") == 1 and _count(&"transport_pass") == 1 and MissionManager.has_flag("map/xinyi_south") and MissionManager.has_flag("pass/printed")
		and map_text.begins_with("Printed") and again == "Out of paper." and pass_text.begins_with("Printed"),
		"printing gives the district map (flag map/xinyi_south) and a transport pass (flag pass/printed), once each")
	fk.close()
	await frames(2)
	check(!fk.is_open and !p.is_showing_ui, "Close leaves the kiosk and the player moves again")

	# Power cut while browsing: dark screen.
	fw_power.set_generator(false)
	check(fk.use(&"news") == "The screen is dark.", "if the power goes, the screen goes dark")

	# Save / load.
	CogitoSceneManager.save_game(SLOT)
	await seconds(0.5)
	fk.map_printed = false
	CogitoSceneManager.load_game(SLOT)
	await wait_until(func():
		var x = get_tree().current_scene.find_children("*", "XinyiSouth", true, false) if get_tree().current_scene else []
		if x.is_empty():
			return false
		var pw = (x[0] as XinyiSouth).store.get_node_or_null("Power")
		return pw != null and pw.kiosk != null and pw.kiosk.map_printed, 30.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(3)
	xs = get_tree().current_scene.find_children("*", "XinyiSouth", true, false)[0] as XinyiSouth
	var k2 := (xs.store.get_node("Power") as StorePower).kiosk
	check(k2.map_printed and k2.pass_printed and MissionManager.status(&"board_medicine") == MissionManager.Status.ACTIVE, "printed state and the board mission survive a save and load")
	Damageable.god_mode = false
	CogitoSceneManager.delete_save_slot(SLOT)
