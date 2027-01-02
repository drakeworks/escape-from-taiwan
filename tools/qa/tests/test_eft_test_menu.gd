extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 900
## WP-233: the test menu. It opens by keys that a Mac's laptop has (the key left of 1, on American and European keyboards, Cmd+T; B and Cmd+B for a report), from the pause menu and
## the title; every page builds and every button on it has something behind it; the switches do what they say and come off again; a report holds the picture, the spot, the mission,
## a save; a chapter begins in a slot of its own and the player's saves stay as they are; a place in another region is reached.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"

var p : EFTPlayer
var dt : Node


func _key(physical: Key, printed := KEY_NONE, meta := false) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = physical
	ev.keycode = printed if printed != KEY_NONE else physical
	ev.meta_pressed = meta
	ev.pressed = true
	send(ev)
	await frames(2)
	var up := ev.duplicate()
	up.pressed = false
	send(up)
	await frames(2)


func _menu() -> TestMenu:
	return TestMenu.current(get_tree())


func _on_title() -> bool:
	return get_tree().current_scene != null and get_tree().current_scene is EFTMainMenu


func run() -> void:
	dt = get_node("/root/DevTools")
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	p = find_player() as EFTPlayer
	dt.run("tp -40 1.2 140")
	await frames(10)
	await _keys()
	await _pages()
	await _switches()
	await _zhen()
	await _them()
	await _the_view()
	await _reported()
	await _chapters()
	await _elsewhere()


func _keys() -> void:
	var worked := []
	for k : Array in [[KEY_QUOTELEFT, KEY_QUOTELEFT, false, "`"], [KEY_SECTION, KEY_SECTION, false, "§ (a European Mac, left of 1)"], [KEY_QUOTELEFT, KEY_ASCIITILDE, false, "~"], [KEY_T, KEY_T, true, "Cmd+T"]]:
		await _key(k[0], k[1], k[2])
		var opened := _menu() != null and get_tree().paused
		await _key(k[0], k[1], k[2])
		if opened and _menu() == null and !get_tree().paused:
			worked.append(k[3])
	check(worked.size() == 4, "the menu opens and closes with %s, the game standing still meanwhile" % ", ".join(worked))
	await _key(KEY_T)
	check(_menu() == null, "T alone stays the flashlight")
	await _key(KEY_B)
	var by_b := _menu() != null and TestMenu.last_page == "report"
	await _key(KEY_ESCAPE)
	var esc := _menu() == null and !get_tree().paused
	await _key(KEY_B, KEY_B, true)
	var by_cmd := _menu() != null and TestMenu.last_page == "report"
	var note := _menu().find_child("Note", true, false) as LineEdit if _menu() else null
	if note:
		note.grab_focus()
	await _key(KEY_QUOTELEFT)
	check(by_b and by_cmd and esc and _menu() != null, "B and Cmd+B open the report; Esc closes it; while something is written the menu's key does not close it")
	if _menu():
		_menu().close()
	await frames(3)
	var pm := get_tree().current_scene.find_child("PauseMenu", true, false)
	pm.open_pause_menu()
	await frames(2)
	var b := pm.find_child("TestMenuButton", true, false) as Button
	if b:
		b.pressed.emit()
	await frames(2)
	var from_pause := _menu() != null
	if _menu():
		_menu().close()
	await frames(2)
	check(from_pause and get_tree().paused and pm.visible, "the pause menu has an entry for it, and is still there when it closes")
	pm.close_pause_menu()
	await frames(2)


func _pages() -> void:
	var m : TestMenu = dt.open_menu()
	var bad := []
	var n := 0
	for pg : Array in TestMenu.PAGES:
		m.show_page(pg[0])
		await frames(2)
		var bs := m._body.find_children("*", "BaseButton", true, false)
		n += bs.size()
		if bs.is_empty():
			bad.append("%s is empty" % pg[1])
		await frames(4)
		var bar := m._scroll.get_v_scroll_bar()
		if bar.visible and m._body.get_combined_minimum_size().y <= m._scroll.size.y:
			bad.append("%s: a bar with nothing to scroll (%d in %d)" % [pg[1], m._body.get_combined_minimum_size().y, m._scroll.size.y])
		for b in bs:
			if b is Button and !(b is CheckButton) and (b as Button).text.strip_edges() == "":
				bad.append("%s: a button without words" % pg[1])
	for k : Array in TestMenu.KITS:
		for t : Array in k[1]:
			if !ItemDatabase.has_item(StringName(t[0])):
				bad.append("no item %s" % t[0])
	for k : Array in TestMenu.KINDS:
		if !ResourceLoader.exists(k[1]):
			bad.append("no kind %s" % k[1])
	var ids := {}
	for r : Array in TestPlaces.regions():
		if get_node("/root/RegionManager").get_definition(r[0]) == null:
			bad.append("no region %s" % r[0])
		for pl : Dictionary in r[2]:
			if ids.has(pl.id):
				bad.append("two places called %s" % pl.id)
			ids[pl.id] = true
	check(bad.is_empty() and n > 120, "every page is built: %d buttons and switches, %d places (%s)" % [n, ids.size(), ", ".join(bad)])
	m.close()
	await frames(2)


func _switches() -> void:
	var s : TestSwitches = dt.switches
	var needs := p.find_children("*", "SurvivalNeeds", true, false)[0] as SurvivalNeeds
	var tired := p.find_children("*", "Fatigue", true, false)[0] as Fatigue
	needs.enabled = true
	for w in ["god", "needs", "ammo", "unseen", "frozen", "no_new"]:
		s.set_on(w, true)
	await frames(3)
	var h0 : float = p.damageable.health.value_current
	p.damageable.apply_damage(DamageInfo.new(30.0, DamageInfo.Type.BITE))
	check(p.damageable.health.value_current == h0 and !needs.enabled and !tired.enabled and Perception.blind, "on: nothing hurts him, no hunger or tiredness, nobody notices him")
	var c := s.caster()
	c.serum().set_attribute(1.0, c.serum().value_max)
	await frames(4)
	check(c.serum().value_current == c.serum().value_max, "the serum fills up again by itself")
	s.all_off()
	await frames(2)
	check(!Damageable.god_mode and needs.enabled and tired.enabled and !Perception.blind and TestSwitches.NAMES.keys().all(func(w: String) -> bool: return !s.is_on(w)) and !s.is_processing(), "all off again, and nothing runs")
	needs.enabled = false


func _zhen() -> void:
	var s : TestSwitches = dt.switches
	p.damageable.health.set_attribute(10.0, p.damageable.health.value_max)
	s.heal()
	var full : bool = p.damageable.health.value_current == p.damageable.health.value_max
	var c := s.caster()
	s.all_powers()
	var up := s.set_infection(55)
	var at_55 := is_equal_approx(s.infection().exposure, 55.0)
	s.set_infection(0)
	check(full and c.power_ids().all(func(id): return c.is_unlocked(id)) and at_55 and s.infection().exposure < 0.01, "full health; all %d powers; infection to 55 (%s) and back to nothing" % [c.power_ids().size(), up])


func _them() -> void:
	var s : TestSwitches = dt.switches
	var pop := PopulationManager.find(get_tree())
	var kinds := []
	for k : Array in TestMenu.KINDS:
		var before := pop.managed.size()
		dt.run("spawn %s 1" % String(k[0]).to_lower())
		await frames(3)
		if pop.managed.size() > before and pop.managed[-1].settings == load(k[1]):
			kinds.append(k[0])
	check(kinds.size() == TestMenu.KINDS.size(), "each kind can be put before him: %s" % ", ".join(kinds))
	s.set_on("unseen", true)
	s.set_on("frozen", true)
	await seconds(0.5)
	var at := pop.managed.filter(func(i) -> bool: return !i.is_dead).map(func(i) -> Vector3: return i.global_position)
	await seconds(1.0)
	var now := pop.managed.filter(func(i) -> bool: return !i.is_dead).map(func(i) -> Vector3: return i.global_position)
	var still := at.size() == now.size() and range(at.size()).all(func(i: int) -> bool: return at[i].distance_to(now[i]) < 0.001)
	s.set_on("frozen", false)
	await seconds(2.0)
	var calm := pop.managed.filter(func(i) -> bool: return !i.is_dead).all(func(i) -> bool: return i.perception.state == Perception.Alert.CALM)
	check(still and calm, "frozen, %d of them stand where they are; unseen, none of them wakes with Zhen six metres away" % at.size())
	s.set_on("unseen", false)
	for i in pop.managed.filter(func(i) -> bool: return !i.is_dead):      # (they stand as it happens, and now and then all five looked away from him for these eight seconds)
		var to : Vector3 = find_player().global_position - i.global_position
		(i.facing_node if i.facing_node else i).global_rotation.y = atan2(-to.x, -to.z)
	var woke := await wait_until(func() -> bool: return pop.managed.any(func(i) -> bool: return !i.is_dead and i.perception.state != Perception.Alert.CALM), 8.0)
	check(woke, "switched off, they notice him")
	dt.run("kill_all")
	await frames(3)
	check(pop.managed.all(func(i) -> bool: return i.is_dead or !i.is_inside_tree() or i.get_parent() == pop.pool), "and all can be taken away")
	s.heal()


func _the_view() -> void:
	dt.run("time 18")
	dt.run("weather rain")
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	check(absf(env.time_of_day - 18.0) < 0.05 and Weather.find(get_tree()).state == Weather.State.RAIN, "time and weather")
	dt.run("weather clear")
	dt.run("slow 0.25")
	var slow := Engine.time_scale == 0.25
	dt.run("slow 1")
	var s : TestSwitches = dt.switches
	var hud := get_tree().current_scene.find_child("Player_HUD", true, false) as CanvasItem
	s.set_on("no_hud", true)
	await frames(2)
	var hidden := !hud.visible
	s.set_on("no_hud", false)
	check(slow and Engine.time_scale == 1.0 and hidden and hud.visible, "slow motion; the display goes and comes back")
	var was := get_viewport().get_camera_3d()
	var fc := FreeCamera.start(get_tree())
	await frames(2)
	var on := get_viewport().get_camera_3d() == fc.cam and p.is_movement_paused
	fc.global_position += Vector3(0, 12, 0)
	await frames(2)
	await _key(KEY_ESCAPE)
	await frames(2)
	check(on and get_viewport().get_camera_3d() == was and !p.is_movement_paused and !get_tree().paused, "the free camera flies while Zhen stands, and Esc gives his eyes back without the pause menu")


func _reported() -> void:
	CogitoSceneManager.saving_enabled = true
	var slots_before := CogitoSceneManager.list_save_slots()
	var active := CogitoSceneManager._active_slot
	var m : TestMenu = dt.open_menu("report")
	await frames(2)
	(m.find_child("Note", true, false) as LineEdit).text = "the lamp hangs in the air"
	var path := m.save_report()
	m.close()
	await frames(2)
	var z := ZIPReader.new()
	var ok := path != "" and z.open(path) == OK
	var files := z.get_files() if ok else PackedStringArray()
	var d : Dictionary = JSON.parse_string(z.read_file("report.json").get_string_from_utf8()) if files.has("report.json") else {}
	var words := z.read_file("report.txt").get_string_from_utf8() if files.has("report.txt") else ""
	check(files.has("save/player.res") and files.has("save/TaipeiRegion.res") and words.contains("the lamp hangs in the air") and String(d.get("look_at", "")).begins_with("taipei;")
		and Vector3(d.zhen[0], d.zhen[1], d.zhen[2]).distance_to(p.global_position) < 1.0 and d.has("missions") and d.has("flags") and d.has("carries"),
		"a report holds the words, the spot, what he carries, the story and a save (%s)" % ", ".join(files))
	z.close()
	check(CogitoSceneManager.list_save_slots() == slots_before and CogitoSceneManager._active_slot == active, "and leaves the player's slots as they were")
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(BugReport.DIR.path_join(path.get_file())))


func _chapters() -> void:
	var missing := []
	var all := 0
	for a : Array in StoryChapters.ACTS:
		for c : Array in a[1]:
			all += 1
			if !StoryChapters.has(c[0]):
				missing.append(c[0])
	check(missing.is_empty(), "%d places to begin in the story, each with its save (missing: %s)" % [all, ", ".join(missing)])
	CogitoSceneManager.save_game("A")
	var mine := FileAccess.get_file_as_bytes(CogitoPlayerState.get_file_path("A"))
	if !StoryChapters.has("a3_temple"):
		return
	CogitoSceneManager.reload_on_load = true
	StoryChapters.begin(get_tree(), "a3_temple")
	var there := await wait_until(func() -> bool: return get_tree().current_scene != null and get_tree().current_scene.name == "NewTaipeiLanding" and !CogitoSceneManager.is_loading, 200.0)
	await seconds(2.0)
	var mm := get_node("/root/MissionManager")
	check(there and mm.is_active(&"a3_temple") and mm.get_flag("a2_done", false) and StoryChapters.playing(), "a chapter begins where it says: the temple, Act 2 behind him")
	EFTSave.autosave("test")
	check(FileAccess.get_file_as_bytes(CogitoPlayerState.get_file_path("A")) == mine and !CogitoSceneManager.slot_exists("autosave") and CogitoSceneManager.slot_exists(StoryChapters.AUTOSAVE), "its saves go to slots of its own")


func _elsewhere() -> void:
	p = find_player() as EFTPlayer
	TestPlaces.go(get_tree(), "ts_beach")
	var there := await wait_until(func() -> bool: return get_tree().current_scene != null and get_tree().current_scene.name == "TamsuiRegion", 200.0)
	var at : Vector3 = TestPlaces.find("ts_beach")[1].pos
	var stood := await wait_until(func() -> bool: return find_player() != null and find_player().global_position.distance_to(at) < 2.0, 20.0)
	check(there and stood and dt.pending_place == "", "a place in another region: Tamsui's beach")
	get_tree().change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await wait_until(_on_title, 30.0)
	await frames(5)
	var b := get_tree().current_scene.find_child("TestMenuButton", true, false) as Button if get_tree().current_scene else null
	check(b != null and EFTSave.autosave_slot == EFTSave.AUTOSAVE_SLOT and CogitoSceneManager._active_slot != StoryChapters.SLOT, "on the title: an entry for it, and the player's own slots again")
	for s in ["A", StoryChapters.SLOT, StoryChapters.AUTOSAVE]:
		CogitoSceneManager.delete_save_slot(s)
