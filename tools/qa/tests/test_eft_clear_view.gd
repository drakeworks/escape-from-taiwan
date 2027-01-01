extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 300
## WP-248 (D-315, KI-123): a clear view. Nothing of the HUD stands in the middle; health always at the lower left, breath while it is not full, hunger,
## thirst and rest only when they jump, pass a quarter or run low; messages never reach the bars; subtitles low and clear of the corner; nothing shows
## through any screen, and all of it is back after. The bag tells about the chosen thing from the first moment, shows all his needs, and its quick slots
## say what the strip shows.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"

var p : EFTPlayer
var hud : InventoryPlayerHud
var vitals : Vitals
var region : Node


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.saving_enabled = false
	CogitoSceneManager.start_new_game(TAIPEI)
	region = await wait_for_scene("TaipeiRegion", 90.0)
	await frames(20)
	p = find_player() as EFTPlayer
	hud = p.get_node(p.player_hud) as InventoryPlayerHud
	vitals = get_tree().get_first_node_in_group(Vitals.GROUP) as Vitals
	for c in p.get_children():
		if c is SurvivalNeeds or c is Fatigue:
			c.enabled = false
	for a : CogitoAttribute in p.player_attributes:
		a.set_process(false)
		a.set_attribute(a.value_max, a.value_max)
	await seconds(6.0)
	await _bars()
	await _messages()
	await _middle()
	await _screens()
	await _bag()
	await _facts()
	_thin_things()
	Damageable.god_mode = false
	CogitoSceneManager.saving_enabled = true


func _a(name_: String) -> CogitoAttribute:
	return p.get_attribute(name_) as CogitoAttribute


func _bars() -> void:
	check(vitals.shown() == ["health"], "at rest only his health stands there: %s" % [vitals.shown()])
	var whole := hud.get_viewport_rect().size
	var c := Vitals.corner(get_tree())
	check(c.position.x < 12.0 and c.end.y > whole.y - 12.0 and c.end.x < whole.x * 0.25 and c.position.y > whole.y * 0.75,
		"...at the lower left, over the quick slots: %s of %s" % [c, whole])
	# Breath: there while it is not full, gone soon after.
	_a("stamina").subtract(2.0)
	await seconds(0.4)
	var spent := vitals.shown()
	_a("stamina").add(50.0)
	await seconds(0.5)
	var full := vitals.shown()
	await seconds(2.2)
	check(spent == ["stamina", "health"] and full == ["stamina", "health"] and vitals.shown() == ["health"],
		"his breath shows when it is spent (%s), a moment longer (%s), then goes (%s)" % [spent, full, vitals.shown()])
	# Hunger: a slow decline says nothing; a meal, a quarter passed and being low do.
	var h := _a("hunger")
	h.set_attribute(90.0, 100.0)
	await seconds(5.0)
	var before := vitals.shown()
	for i in 30:
		h.subtract(0.2)
		await frames(1)
	await seconds(0.3)
	var slow := vitals.shown()
	h.subtract(8.9)      # 75.1
	await seconds(6.0)
	h.subtract(0.2)
	await seconds(0.5)
	var quarter := vitals.shown()
	await seconds(5.0)
	var after := vitals.shown()
	h.add(10.0)
	await seconds(0.5)
	var meal := vitals.shown()
	h.set_attribute(25.0, 100.0)
	await seconds(8.0)
	check(before == ["health"] and slow == ["health"] and quarter == ["hunger", "health"] and after == ["health"] and meal == ["hunger", "health"],
		"hunger: not for a slow decline (%s), at a quarter passed (%s), not for long (%s), at a meal (%s)" % [slow, quarter, after, meal])
	check(vitals.shown() == ["hunger", "health"], "...and it stays when he is low (%s)" % [vitals.shown()])
	h.set_attribute(100.0, 100.0)
	await seconds(6.0)


func _messages() -> void:
	for i in 9:
		p.player_interaction_component.send_hint(null, "Message %d, as long as one of the longer ones in the game, so that it takes its two lines." % i)
	await seconds(0.8)
	var there := hud.hint_area.get_children().filter(func(m): return !m.is_queued_for_deletion() and m.visible)
	var low := 0.0
	for m in there:
		low = maxf(low, (m as Control).get_global_rect().end.y)
	check(there.size() >= 2 and there.size() <= Vitals.MESSAGES and low < vitals.panel.global_position.y and "Message 8" in there[-1].hint_text.text,
		"nine messages at once: %d stand, the newest among them, and end at %d, over the bars (%d)" % [there.size(), low, vitals.panel.global_position.y])
	for m in hud.hint_area.get_children():
		m.queue_free()
	await frames(2)


## Everything of the HUD with something to see, on the screen.
func _parts() -> Dictionary:
	var out := {}
	out["strip"] = hud.inventory_interface.hot_bar_inventory
	out["bars"] = hud.ui_attribute_panel
	out["weapon"] = hud.wieldable_hud
	for l in get_tree().get_nodes_in_group(PlayerHudManager.LAYERS):
		for c in l.get_children():
			if c is Control:
				out["%s/%s" % [l.name, c.name]] = c
	return out


func _seen(c: Control) -> bool:
	return c.is_visible_in_tree() and c.modulate.a > 0.01 and (!(c.get_parent() is CanvasLayer) or c.get_parent().visible)


func _middle() -> void:
	var inv := p.inventory_data
	for it in [[&"baseball_bat", 1], [&"bandage", 3], [&"canned_food", 2]]:
		inv.pick_up_slot_data(ItemDatabase.make_slot(it[0], it[1]))
	for i in inv.inventory_slots.size():
		if inv.inventory_slots[i] and inv.inventory_slots[i].inventory_item is MeleeWeaponItemPD:
			inv.use_slot_data(i)
			break
	var caster := p.get_node(^"PowerCaster") as PowerCaster
	caster.unlock(&"divine_slipper")
	for n in ["hunger", "thirst", "fatigue", "stamina", "serum"]:
		_a(n).set_attribute(_a(n).value_max * 0.15, _a(n).value_max)
	(p.get_node(^"StatusEffects") as StatusEffects).add(&"bleeding")
	var subs := Subtitles.get_or_make(get_tree())
	subs.show_line("Zhen", "A line as long as a long line of dialogue gets, to see where it stands and how high it grows.")
	await seconds(2.0)
	var whole := hud.get_viewport_rect().size
	var middle := Rect2(whole * Vector2(0.28, 0.16), whole * Vector2(0.44, 0.66))
	var bad := PackedStringArray()
	var parts := _parts()
	var n := 0
	for k in parts:
		var c := parts[k] as Control
		if !_seen(c) or c.size.x >= whole.x - 2.0:      # (a veil over the whole picture is not a part)
			continue
		n += 1
		if middle.intersects(c.get_global_rect()) and c.get_global_rect().has_area():
			bad.append("%s %s" % [k, c.get_global_rect()])
	check(bad.is_empty() and n >= 4 and vitals.shown().size() == 6, "with everything shown at once (%d parts, %d bars) nothing stands in the middle: %s" % [n, vitals.shown().size(), bad])
	var line := subs.panel.get_global_rect()
	check(line.end.y > whole.y - 40.0 and !line.intersects(Vitals.corner(get_tree())) and line.end.x < Vitals.hand(get_tree()).position.x,
		"what is said stands low (%s), between the corner (%s) and what he holds (%s)" % [line, Vitals.corner(get_tree()), Vitals.hand(get_tree())])
	# The objective's marker keeps off the corner.
	p.player_interaction_component.send_hint(null, "A message at the upper left.")
	MissionManager.start(&"a2_hospital")
	await seconds(0.8)
	var panel := (p.find_child("MissionTracker", true, false) as MissionTracker)._panel.get_global_rect()
	check(panel.position.y < 120.0 and panel.position.y > 30.0, "the task stands in the corner, under what ails him (%s)" % panel)
	var over := 0
	var out := 0
	for x in range(24, int(whole.x) - 23, 8):
		for y in range(24, int(whole.y) - 37, 8):
			var at := Vitals.clear_of(get_tree(), Vector2(x, y), MissionTracker.MARKER_ROOM, panel)
			var mark := Rect2(at + MissionTracker.MARKER_ROOM.position, MissionTracker.MARKER_ROOM.size).grow(-0.5)
			if [Vitals.corner(get_tree()), Vitals.hand(get_tree()), Vitals.messages(get_tree()), panel, line].any(func(r): return r.intersects(mark)):
				over += 1
			if !Rect2(Vector2.ZERO, whole).encloses(mark):
				out += 1
	check(over == 0 and out == 0, "the objective's marker keeps off the corners, off what he holds, the messages and what is said, wherever it would be (over %d, outside %d)" % [over, out])
	subs.clear()


func _screens() -> void:
	var xs := region.find_child("XinyiSouth", true, false)
	var sh = xs.get("safehouse")
	var clerk = xs.get("clerk")
	var pic = p.player_interaction_component
	var standing := p.find_child("StandingPanel", true, false)
	var routes := p.find_child("RoutesPanel", true, false)
	var screens := [
		["the bag", func(): hud.toggle_inventory_interface(), func(): hud.toggle_inventory_interface()],
		["the map", func(): p.world_map.open(), func(): p.world_map.close()],
		["the journal: standing", func(): standing.toggle(), func(): standing.toggle()],
		["the journal: ways out", func(): routes.open(), func(): routes.close()],
		["the journal", func(): p.journal.open(), func(): p.journal.close()],
		["the pause menu", func(): p.open_pause_menu(), func(): p.get_node(p.pause_menu).close_pause_menu()],
		["the workbench", func(): sh.workbench.interact(pic), Callable()],
		["the bed", func(): sh.bed.interact_alt(pic), Callable()],
		["talking", func(): clerk.interact(pic), Callable()],
		["the test menu", func(): TestMenu.open(get_tree()), Callable()],
	]
	var parts := _parts()
	for s : Array in screens:
		pic.send_hint(null, "A message that waits.")
		await frames(3)
		var was := parts.keys().filter(func(k): return _seen(parts[k]))
		(s[1] as Callable).call()
		await frames(6)
		var through := parts.keys().filter(func(k): return _seen(parts[k]))
		if hud.crosshair.is_visible_in_tree() and hud.crosshair.modulate.a > 0.0:
			through.append("crosshair")
		if (s[2] as Callable).is_valid():
			(s[2] as Callable).call()
		else:
			await tap("menu" if !InputMap.has_action(&"ui_cancel") else "ui_cancel")
		await wait_until(func(): return !PlayerHudManager.screen_open(get_tree(), p), 4.0)
		await frames(4)
		var back := parts.keys().filter(func(k): return _seen(parts[k]))
		check(was.size() >= 4 and through.is_empty() and was.all(func(k): return k in back),
			"%s: %d parts step aside (through it: %s) and are back (missing: %s)" % [s[0], was.size(), through, was.filter(func(k): return !(k in back))])
		for m in hud.hint_area.get_children():
			m.queue_free()
	# The death screen is a layer of its own.
	var cover := CanvasLayer.new()
	cover.add_to_group(&"covers_hud")
	add_child(cover)
	await frames(3)
	var through := parts.keys().filter(func(k): return _seen(parts[k]))
	cover.queue_free()
	await frames(3)
	check(through.is_empty() and _seen(parts["strip"]), "nothing shows through a screen that covers everything (%s)" % [through])


func _bag() -> void:
	for a : CogitoAttribute in p.player_attributes:
		a.set_attribute(a.value_max * 0.5, a.value_max)
	await frames(2)
	await tap("inventory")
	await frames(6)
	var screen := hud.inventory_interface.get_node("EFTInventoryScreen") as EFTInventoryScreen
	var first : InventorySlotPD = p.inventory_data.inventory_slots.filter(func(s): return s != null)[0]
	var says := screen.detail_name.text
	check(screen.visible and first != null and says == first.inventory_item.name and screen.detail_facts.get_child_count() > 0,
		"the bag opens with the first thing told about: '%s', %d facts" % [says, screen.detail_facts.get_child_count()])
	var names := screen.needs.get_children().filter(func(b): return b.visible).map(func(b): return b.assigned_player_attribute.attribute_name)
	check(names == ["health", "hunger", "thirst", "fatigue", "serum"] and screen.needs.get_children().all(func(b): return !b.visible or (b.is_visible_in_tree() and int(b.attribute_label.text) == 50)),
		"all his needs stand in the bag (%s), whatever the HUD shows" % [names])
	check(screen.ailments.visible and screen.ailments.get_child_count() >= 1, "...and what ails him (%d)" % screen.ailments.get_child_count())
	# Nothing assigned to the keys: the list says what the strip shows and the key uses.
	var strip : Array = hud.inventory_interface.hot_bar_inventory.h_box_container.get_children().filter(func(c): return !c.is_queued_for_deletion())
	var same := true
	for k in 4:
		var s : InventorySlotPD = p.inventory_data.inventory_slots[k]
		var want := s.inventory_item.name if s else "empty"
		same = same and want in screen.quick_buttons[k].text and (strip[k].item_data == (s.inventory_item if s else null))
	check(same, "quick slots: '%s', '%s' as on the strip" % [screen.quick_buttons[0].text, screen.quick_buttons[3].text])
	var empty := p.inventory_data.inventory_slots.find(null)
	(hud.inventory_interface.inventory_ui.slot_array[empty] as Control).grab_focus()
	await frames(2)
	check(screen.detail_name.text == "Empty" and screen.detail_facts.get_child_count() == 0, "an empty place says so ('%s')" % screen.detail_name.text)
	await tap("inventory")
	await frames(3)


func _say(id: StringName) -> String:
	return ", ".join(ItemFacts.of(ItemDatabase.get_item(id)).map(func(f): return f[0]))


## Read from the things themselves.
func _facts() -> void:
	var knife := ItemDatabase.get_item(&"kitchen_knife") as MeleeWeaponItemPD
	var k := _say(&"kitchen_knife")
	check("Damage %d" % roundi(knife.weapon.light_damage) in k and "Reach" in k and "Condition" in k, "a knife: %s" % k)
	var gun := _say(&"police_pistol")
	check("Damage" in gun and "Loaded" in gun and "Heard" in gun, "a pistol: %s" % gun)
	var can := _say(&"canned_food")
	check("Food +" in can, "a can: %s" % can)
	var kit := _say(&"first_aid_kit")
	check("Health +40" in kit and "bleeding" in kit, "a first aid kit: %s" % kit)
	var rounds := _say(&"ammo_9mm")
	check("For: " in rounds, "rounds: %s" % rounds)
	var tape := _say(&"duct_tape")
	check("Workbench: " in tape, "tape: %s" % tape)
	var pack := _say(&"backpack")
	check("+6 places" in pack and "Carry +10 kg" in pack, "a backpack: %s" % pack)
	# Everything there is can be told about without a slip; what has a use says something.
	var mute := PackedStringArray()
	for id in ItemDatabase.ids():
		var it = ItemDatabase.get_item(id)
		if ItemFacts.of(it).is_empty() and (it is WieldableItemPD or it is ConsumableItemPD or it is ThrowableItemPD):
			mute.append(id)
	check(mute.is_empty(), "every weapon, food and medicine says what it does (silent: %s)" % [mute])


## KI-128: wires and far lights are drawn no finer than a dot of the screen. Godot 4.2's projection matrix has a negative height: a shader that divides by it
## without abs() widens by less than nothing, and every wire over the street was a row of pale dashes.
func _thin_things() -> void:
	var bad := PackedStringArray()
	var seen := 0
	var dirs : Array[String] = ["res://assets/street", "res://game", "res://assets/items"]
	while !dirs.is_empty():
		var d : String = dirs.pop_back()
		for sub in DirAccess.get_directories_at(d):
			dirs.append(d.path_join(sub))
		for f in DirAccess.get_files_at(d):
			if f.get_extension() in ["gdshader", "gdshaderinc"]:
				seen += 1
				for l in FileAccess.get_file_as_string(d.path_join(f)).split("\n"):
					var code := l.get_slice("//", 0)
					if "PROJECTION_MATRIX[1][1]" in code and "/" in code and !("abs(PROJECTION_MATRIX[1][1])" in code):
						bad.append("%s: %s" % [f, code.strip_edges()])
	check(bad.is_empty() and seen > 20, "no shader measures a dot of the screen with the wrong sign (%d shaders; %s)" % [seen, bad])
	var wires := 0
	for n in region.find_children("StreetWalls", "MeshInstance3D", true, false):
		var m := (n as MeshInstance3D).mesh as ArrayMesh
		for k in m.get_surface_count():
			if m.surface_get_name(k) == "cable":
				var uv : PackedVector2Array = m.surface_get_arrays(k)[Mesh.ARRAY_TEX_UV]
				wires += uv.size() / 6
				check(absf(absf(uv[0].x) - 1.0) < 0.01 and uv[0].y > 0.005 and uv[0].y < 0.05, "%s: its wires are strips that turn to the eye (radius %.3f m)" % [n.get_parent().name, uv[0].y])
	check(wires > 300, "%d pieces of wire over Taipei's streets" % wires)
