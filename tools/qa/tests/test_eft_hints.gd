extends "res://tools/qa/test_case.gd"
## Hints on the HUD (WP-196, D-268): several at once stand one under another, none over another, however many lines
## each has; a long one stays long enough to read (16 characters a second), a short one as before.

const LONG := "Songshan Airport: the terminal is ahead, past Minquan East Road; the runway beyond it. The flight school's hangar and the fuel farm are at the east end of the apron. Dunhua North Road behind you goes back into the city."


func run() -> void:
	CogitoSceneManager.start_new_game("res://game/world/regions/tamsui/tamsui_region.tscn")
	await wait_until(func(): return get_tree().current_scene != null and get_tree().current_scene.scene_file_path.ends_with("tamsui_region.tscn") and find_player() != null, 120.0)
	await seconds(1.0)
	var p := find_player()
	var area := p.find_child("HintArea", true, false) as Control
	if area == null:
		area = get_tree().root.find_child("HintArea", true, false) as Control
	for c in area.get_children():
		c.queue_free()
	await frames(3)
	var pic = p.player_interaction_component
	pic.send_hint(null, LONG)
	pic.send_hint(null, "Picked up a torch.")
	pic.send_hint(null, "On the radio, FM 91.3 · Emergency Broadcast: \"Lock your doors\". (J: the journal)")
	await seconds(0.8)
	var rects := []
	for c in area.get_children():
		rects.append((c.get_node("HBoxContainer") as Control).get_global_rect())
	var apart := rects.size() == 3
	for i in rects.size():
		for j in range(i + 1, rects.size()):
			if (rects[i] as Rect2).grow(-1.0).intersects((rects[j] as Rect2).grow(-1.0)):
				apart = false
	check(apart, "three hints, one of several lines, one under another: %s" % [rects])
	var long_t : float = area.get_child(0).hint_timer.wait_time
	var short_t : float = area.get_child(1).hint_timer.wait_time
	check(long_t >= LONG.length() / 16.0 and is_equal_approx(short_t, 4.5), "the long one stays %.1f s, the short one %.1f s" % [long_t, short_t])
