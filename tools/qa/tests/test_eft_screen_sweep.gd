extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 900
## The screen sweep (WP-195, D-263): every button on every in-game screen clicked once, the way a player does it.
## Each screen is opened in Taipei (inventory, map, the journal's three pages, pause, crafting, sleep, household,
## the clerk's dialogue and trade, the serum bench, the end card). Its buttons are the visible, enabled buttons that
## appeared when it opened. Each is clicked with the mouse at its centre (through the viewport's input, so a button
## covered by another control or outside the window fails), and
## - reached: its pressed signal must fire;
## - response: something on screen must change (a page, a text, a count, the screen closing) or the inventory; a
##   button that changes nothing is listed as quiet in the report (an already chosen tab is quiet by design);
## - the game goes on: still the same region, the player there; a screen a button closed is opened again.
## Moving the mouse with a screen up must not turn the view behind it. Then Escape must close the screen and give the
## game back (unpaused, no screen up). The pause menu is opened again at the end: nothing an earlier screen left
## behind may take its clicks.
## Buttons that leave the game or the region (quit, main menu, load, new game, restart) are not clicked; they are
## listed. The report goes to /tmp/screen_sweep.json. SCREENS=<a,b> limits the screens.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"
const LEAVES := ["quit", "exit", "main menu", "main_menu", "load", "new game", "restart", "desktop", "try again", "give up"]

var p : PlayerController
var pic
var hud
var region : Node
var report := []
var failures := []
var quiet := []
var overlays := []   # screens over the game that do not pause it or set is_showing_ui: the map, the journal pages


func run() -> void:
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.switch_active_slot_to("qa_screens_%d" % OS.get_process_id())
	CogitoSceneManager.saving_enabled = false
	var before := _scene_id()
	CogitoSceneManager.start_new_game(TAIPEI)
	await wait_until(func(): return _scene_id() != before and find_player() != null, 150.0)
	await seconds(3.0)
	region = get_tree().current_scene
	p = find_player()
	pic = p.player_interaction_component
	hud = p.get_node(p.player_hud) if p.get("player_hud") else null
	for it in [[&"bandage", 3], [&"canned_food", 2], [&"bottled_water", 2], [&"metal_pipe", 1], [&"batteries", 2], [&"scrap_metal", 4]]:
		if ItemDatabase.get_item(it[0]):
			p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(it[0], it[1]))
	var xs := region.find_child("XinyiSouth", true, false)
	var sh = xs.get("safehouse") if xs else null
	var clerk = xs.get("clerk") if xs else null
	var standing := p.find_child("StandingPanel", true, false)
	var routes := p.find_child("RoutesPanel", true, false)
	overlays = [p.world_map, standing, routes, p.journal]
	var screens := [
		["inventory", func(): hud.toggle_inventory_interface()],
		["map", func(): p.world_map.open()],
		["journal_standing", func(): standing.toggle()],
		["journal_routes", func(): routes.open()],
		["journal_notes", func(): p.journal.open()],
		["pause", func(): p.open_pause_menu()],
		["crafting", func(): sh.workbench.interact(pic)],
		["sleep", func(): sh.bed.interact_alt(pic)],
		["household", func(): region.find_children("*", "SafehouseInterior", true, false)[0].household.open_menu()],
		["dialogue", func(): clerk.interact(pic)],
		["trade", func(): clerk.open_trade()],
		["serum_bench", func(): _serum_bench()],
		# Last, the pause menu again: a page closed earlier must leave nothing over it that takes the clicks (the
		# journal's hidden box did).
		["pause_again", func(): p.open_pause_menu()],
		["end_card", func(): EndCard.show_for(get_tree(), &"ship")],
	]
	var want := OS.get_environment("SCREENS")
	for s in screens:
		if want != "" and !want.split(",").has(s[0]):
			continue
		await _screen(s[0], s[1])
	var f := FileAccess.open("/tmp/screen_sweep.json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"screens": report, "failures": failures, "quiet": quiet}, "  "))
	f.close()
	for q in quiet:
		print("SCREEN QUIET ", q)
	for fl in failures:
		print("SCREEN FAIL ", fl)
	var clicked : int = report.reduce(func(a, r): return a + int(r.clicked), 0)
	check(report.size() > 0 and failures.is_empty(),
		"every button on %d screens clicked (%d buttons, %d quiet): each reached and the game goes on; Escape closes each screen (%d failing)" % [report.size(), clicked, quiet.size(), failures.size()])
	CogitoSceneManager.saving_enabled = true


func _serum_bench() -> void:
	var sb := SerumBenchMenu.new()
	sb.name = "QASerumBench"
	region.add_child(sb)
	sb.caster = p.get_node_or_null(^"PowerCaster")
	sb.inventory = p.inventory_data
	await frames(2)
	sb.open()


## Visible, enabled buttons on screen now, by path.
func _buttons() -> Dictionary:
	var out := {}
	var vr := get_viewport().get_visible_rect()
	for b in get_tree().root.find_children("*", "BaseButton", true, false):
		var bb := b as BaseButton
		if !bb.is_visible_in_tree() or bb.disabled:
			continue
		var r := _rect(bb)
		if r.size.x < 2 or r.size.y < 2:
			continue
		out[String(get_tree().root.get_path_to(bb))] = r.intersects(vr)
	return out


## A button's place: its path from the root, each generated name (@Button@123) replaced by its kind and its index
## among its parent's children.
func _key(n: Node) -> String:
	var parts := PackedStringArray()
	var x := n
	while x and x != get_tree().root:
		var nm := String(x.name)
		parts.insert(0, ("%s#%d" % [x.get_class(), x.get_index()]) if nm.begins_with("@") else nm)
		x = x.get_parent()
	return "/".join(parts)


func _find(key: String) -> BaseButton:
	for path in _buttons():
		var b := get_tree().root.get_node(path) as BaseButton
		if _key(b) == key:
			return b
	return null


func _rect(c: Control) -> Rect2:
	var xf := c.get_global_transform_with_canvas()
	return Rect2(xf.origin, c.size * xf.get_scale())


## What a player sees change: the visible controls, their texts, the inventory, the pause.
func _state() -> String:
	var parts := PackedStringArray()
	for c in get_tree().root.find_children("*", "Control", true, false):
		var cc := c as Control
		if !cc.is_visible_in_tree():
			continue
		var t := ""
		if "text" in cc and cc.get("text") is String:
			t = cc.get("text")
		if cc is BaseButton and (cc as BaseButton).toggle_mode:
			t += "|on" if (cc as BaseButton).button_pressed else "|off"
		if cc is Range:
			t += "|%s" % (cc as Range).value
		if cc is TextureRect and (cc as TextureRect).texture:
			t += "|tex%d" % (cc as TextureRect).texture.get_rid().get_id()
		parts.append(cc.name + ":" + t)
	parts.append("inv:" + str(p.inventory_data.inventory_slots.map(func(s): return [s.inventory_item.name, s.quantity] if s and s.inventory_item else null)))
	parts.append("paused:%s" % get_tree().paused)
	return str(hash("\n".join(parts)))


## Visible controls under a point that stop or pass the mouse, other than the button and its parents: what may
## have taken the click. With their canvas layer.
func _covering(at: Vector2, b: Control) -> String:
	var out := PackedStringArray()
	for c in get_tree().root.find_children("*", "Control", true, false):
		var cc := c as Control
		if cc == b or cc.is_ancestor_of(b) or b.is_ancestor_of(cc) or !cc.is_visible_in_tree() or cc.mouse_filter == Control.MOUSE_FILTER_IGNORE:
			continue
		if _rect(cc).has_point(at):
			var layer : CanvasLayer = null
			var up := cc.get_parent()
			while up and layer == null:
				layer = up as CanvasLayer
				up = up.get_parent()
			out.append("%s (%s, layer %s)" % [get_tree().root.get_path_to(cc), cc.get_class(), layer.layer if layer else 0])
	return "; ".join(out.slice(0, 4)) if !out.is_empty() else "none"


func _click(at: Vector2) -> void:
	var m := InputEventMouseMotion.new()
	m.position = at
	m.global_position = at
	send(m)
	await frames(1)
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = at
		e.global_position = at
		send(e)
		await frames(1)


## One Escape press, as the keyboard sends it (key code and physical key), through the viewport.
func _escape() -> void:
	for down in [true, false]:
		var k := InputEventKey.new()
		k.keycode = KEY_ESCAPE
		k.physical_keycode = KEY_ESCAPE
		k.pressed = down
		send(k)
		await frames(2)
	await frames(6)


func _ui_up() -> bool:
	for o in overlays:
		if is_instance_valid(o) and (o.is_open() if o.has_method("is_open") else bool(o.get("visible"))):
			return true
	return get_tree().paused or (p.get("is_showing_ui") and p.is_showing_ui) or DialogueBox.current(get_tree()) != null


func _pause_shown() -> bool:
	var pm := get_tree().current_scene.find_child("PauseMenu", true, false)
	return pm != null and pm.get("visible") == true and (pm.get_node_or_null(^"Content") == null or pm.get_node(^"Content").visible)


func _close_all() -> void:
	for i in 4:
		if !_ui_up():
			break
		await _escape()
	var box := DialogueBox.current(get_tree())
	if box:
		box.dialogue.end()
	for n in get_tree().root.find_children("QASerumBench", "", true, false):
		n.queue_free()
	for n in get_tree().root.find_children("*", "EndCard", true, false):
		n.close()
	get_tree().paused = false
	await frames(4)


func _screen(name: String, open: Callable) -> void:
	await _close_all()
	var base := _buttons()
	open.call()
	await frames(8)
	if name == "map":
		for i in 600:
			if p.world_map.picture_done():
				break
			await frames(1)
	if name == "end_card":
		await seconds(3.0)
	# Pages over the game that report themselves open (the household's and the serum bench's menus) count as up.
	for n in get_tree().root.find_children("*", "", true, false):
		if n.has_method("is_open") and !(n in overlays) and n.is_open() and (n is CanvasLayer or n is Control):
			overlays.append(n)
	# The cursor is for the screen: moving it must not turn the view behind (it did behind the map and journal).
	var yaw := p.global_rotation.y
	var pitch := p.head.rotation.x
	var mm := InputEventMouseMotion.new()
	mm.relative = Vector2(240, 120)
	mm.position = get_viewport().get_visible_rect().get_center()
	mm.global_position = mm.position
	send(mm)
	await frames(3)
	if absf(angle_difference(yaw, p.global_rotation.y)) > 0.01 or absf(pitch - p.head.rotation.x) > 0.01:
		failures.append("%s: moving the mouse turned the view behind the screen (%.1f° yaw, %.1f° pitch)" % [name, rad_to_deg(angle_difference(yaw, p.global_rotation.y)), rad_to_deg(p.head.rotation.x - pitch)])
	var mine := {}
	var now := _buttons()
	for k in now:
		if !base.has(k):
			mine[k] = now[k]
	var r := {"screen": name, "buttons": mine.size(), "clicked": 0, "left_alone": [], "results": []}
	print("SCREEN %s: %d buttons" % [name, mine.size()])
	r["opened"] = _ui_up()
	if !_ui_up():
		failures.append("%s: did not open (no screen up, not paused)" % name)
	# Screens rebuild their rows after a click (the trade list, a conversation's choices), so a button is followed by
	# its place (its path with generated names replaced by kind and position), not by its node.
	var keys := []
	for path0 in mine:
		keys.append(_key(get_tree().root.get_node(path0)))
	for key0 in keys:
		var b := _find(key0)
		if b == null:
			# Gone after an earlier button (the screen closed, the conversation moved on): open it again.
			await _close_all()
			open.call()
			await frames(8)
			b = _find(key0)
			if b == null:
				r.results.append({"path": key0, "skipped": "not there after reopening (a step an earlier choice moved past)"})
				continue
		var path := String(get_tree().root.get_path_to(b))
		mine[path] = _rect(b).intersects(get_viewport().get_visible_rect())
		var label : String = (b.get("text") as String) if b.get("text") is String else ""
		var key := (label + " " + String(b.name)).to_lower()
		if LEAVES.any(func(w): return key.contains(w)):
			r.left_alone.append("%s \"%s\"" % [b.name, label])
			continue
		if !mine[path]:
			failures.append("%s: %s \"%s\" lies outside the window" % [name, path, label])
			continue
		var got := [false]
		var on_press := func(): got[0] = true
		b.pressed.connect(on_press)
		var s0 := _state()
		var shown0 := b.is_visible_in_tree()
		await _click(_rect(b).get_center())
		await frames(4)
		if is_instance_valid(b) and b.pressed.is_connected(on_press):
			b.pressed.disconnect(on_press)
		var res := {"path": path, "text": label, "reached": got[0]}
		r.clicked += 1
		if !got[0]:
			failures.append("%s: clicking %s \"%s\" at its centre did not press it (controls there that take the mouse: %s)" % [name, path, label, _covering(_rect(b).get_center(), b)])
		elif _state() == s0 and shown0:
			quiet.append("%s: %s \"%s\"" % [name, path, label])
			res["quiet"] = true
		if get_tree().current_scene != region or !is_instance_valid(p) or !p.is_inside_tree():
			failures.append("%s: %s \"%s\" left the region or lost the player" % [name, path, label])
			r.results.append(res)
			report.append(r)
			return
		# A popup (an option list) or a confirm box the button opened: close it before the next.
		for pop in get_tree().root.find_children("*", "PopupMenu", true, false):
			if (pop as Window).visible:
				(pop as Window).hide()
		r.results.append(res)
	# Escape gives the game back (a second press for a screen inside another: an option list, a confirm box).
	var after := []
	for i in 2:
		if _ui_up():
			await _escape()
			after.append("paused %s, ui %s, pause menu %s" % [get_tree().paused, p.get("is_showing_ui"), _pause_shown()])
	r["after_escapes"] = after
	var box := DialogueBox.current(get_tree())
	var closed : bool = !_ui_up()
	r["escape_closes"] = closed
	# A conversation ends by its own lines; the end card is the game's end and closes by its own button.
	if !closed and name != "dialogue" and name != "end_card":
		failures.append("%s: Escape did not give the game back (after each press: %s)" % [name, " / ".join(after)])
	report.append(r)
	await _close_all()
