extends "res://tools/qa/test_case.gd"
## WP-162 (D-236): the local play log (PlayLog autoload, user://playlogs/*.jsonl).
## - A new game opens a log: new_game (mode, difficulty), then the region.
## - Act ends (a1_done...), a death (region, place, cause), a save and a load, an ending and quitting are logged,
##   with play seconds that only grow.
## - The Accessibility option turns it off (nothing written); on again by reset; the tab has the switch and the
##   folder button.

const TEST_PATH := "user://test_play_log.cfg"
const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SLOT := "qa_play_log"


func _lines(path: String) -> Array:
	var out := []
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return out
	while !f.eof_reached():
		var l := f.get_line().strip_edges()
		if l != "":
			out.append(JSON.parse_string(l))
	return out


func _events(path: String) -> Array:
	return _lines(path).map(func(d): return String(d.get("event", "")))


func run() -> void:
	var acc := get_node("/root/Accessibility")
	var real_path : String = acc.path
	acc.path = TEST_PATH
	acc.reset()
	var pl := get_node("/root/PlayLog")
	check(acc.play_log and pl.enabled(), "the play log is on by default")

	GameMode.set_mode(GameMode.Mode.STORY)
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	await seconds(1.5)
	var path : String = pl.path
	var ev := _events(path)
	check(path.begins_with("user://playlogs/") and ev.size() >= 2 and ev[0] == "new_game" and ev.has("region"),
		"a new game opens a log (%s): %s" % [path.get_file(), ev])
	var first : Dictionary = _lines(path)[0]
	check(first.get("mode") == "story" and first.get("difficulty") == "normal", "the first line has the mode and difficulty (%s)" % first)

	var mm := get_node("/root/MissionManager")
	mm.set_flag("a1_done", true)
	await frames(2)
	var p := find_player() as EFTPlayer
	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.save_game(SLOT)
	await frames(5)
	CogitoSceneManager.load_game(SLOT)   # the same scene: the state loads in place
	await frames(30)
	var at_load : float = pl.play_seconds
	await seconds(1.5)
	var counting : bool = pl.play_seconds > at_load + 1.0
	(find_player() as EFTPlayer).damageable.apply_damage(DamageInfo.new(10000.0, DamageInfo.Type.BITE))
	await seconds(1.0)
	EndCard.show_for(get_tree(), &"ship")
	await frames(3)
	pl._notification(NOTIFICATION_WM_CLOSE_REQUEST)
	var lines := _lines(path)
	ev = lines.map(func(d): return String(d.get("event", "")))
	var death := lines.filter(func(d): return d.get("event") == "death")
	var act := lines.filter(func(d): return d.get("event") == "act_end")
	var end := lines.filter(func(d): return d.get("event") == "ending")
	var times : Array = lines.map(func(d): return float(d.get("at", -1.0)))
	var rising := true
	for i in range(1, times.size()):
		rising = rising and times[i] >= times[i - 1]
	check(act.size() == 1 and act[0].get("flag") == "a1_done", "the end of Act 1 is logged")
	check(death.size() == 1 and death[0].get("cause") == "bite" and (death[0].get("place") as Array).size() == 3 and death[0].get("region") != "",
		"a death is logged with its region, place and cause (%s)" % [death])
	check(ev.has("save") and ev.has("load") and end.size() == 1 and end[0].get("route") == "ship" and ev.back() == "quit",
		"a save, a load, the ending (%s) and quitting are logged: %s" % [end, ev])
	check(rising and times.back() > 1.0 and times.back() < 30.0 and counting, "play seconds only grow, keep counting after a load and leave the loading out (last %.1f)" % times.back())

	var before := _lines(path).size()
	acc.set_option("play_log", false)
	pl.write("test_event")
	check(_lines(path).size() == before and !pl.enabled(), "off: nothing is written")
	var panel := AccessibilityPanel.new()
	get_tree().root.add_child(panel)
	await frames(2)
	var sw := panel.find_child("PlayLog", true, false) as CheckButton
	var btn := panel.find_child("OpenPlayLogs", true, false)
	var shown_off := sw != null and !sw.button_pressed
	panel.reset_all()
	check(shown_off and btn != null and acc.play_log and sw.button_pressed, "the tab shows the switch and the folder button; reset turns the log back on")
	panel.queue_free()
	for c in get_tree().root.get_children():
		if c is EndCard:
			c.queue_free()

	acc.path = real_path
	acc.load_file()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	CogitoSceneManager.delete_save_slot(SLOT)
