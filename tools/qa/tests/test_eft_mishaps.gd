extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1500
## WP-242: what goes wrong for a player, not for a tester: dying far from home, dying twice, a bag with no room left when something is handed over,
## a story thing put down and left behind, settings files that are damaged, another program brought to the front in the middle of play,
## and keys pressed, doors gone through twice or an infected at his throat while a region loads.
## MISHAPS=death,bag,drop,files,focus,hurry runs only those.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"
const REGIONS : Array[String] = ["taipei", "new_taipei", "tamsui", "songshan", "keelung"]
var SLOT := "qa_mishaps_%d" % OS.get_process_id()
var only := OS.get_environment("MISHAPS").split(",", false)
var p : EFTPlayer


func _start(id: String) -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	var before := get_tree().current_scene
	CogitoSceneManager.start_new_game(RegionManager.get_definition(StringName(id)).scene_path)
	await wait_until(func(): return get_tree().current_scene != null and get_tree().current_scene != before and RegionManager.current_id == StringName(id) and find_player() != null and !CogitoSceneManager.is_loading, 200.0)
	await seconds(1.5)
	_bind()


func _bind() -> void:
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Infection", "Fatigue"]:
		p.get_node(n).enabled = false


func _have(id: StringName) -> int:
	return StoryKit.count(get_tree(), id)


## Of [param id] on the ground within reach of the player.
func _ground(id: StringName) -> int:
	var n := 0
	for c in get_tree().current_scene.find_children("*", "PickupComponent", true, false):
		var s = c.slot_data
		if s and !c.is_queued_for_deletion() and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id and (c.get_parent() as Node3D).global_position.distance_to(p.global_position) < 3.0:
			n += s.quantity
	return n


## Every slot taken by something nothing stacks with.
func _fill() -> void:
	var inv := p.inventory_data
	for i in inv.inventory_slots.size():
		inv.inventory_slots[i] = ItemDatabase.make_slot(&"metal_pipe", 1)
	(inv as EFTInventoryPD).max_total_weight = INF


func _empty() -> void:
	var inv := p.inventory_data
	for i in inv.inventory_slots.size():
		inv.inventory_slots[i] = null
	inv.inventory_updated.emit(inv)


func _die() -> void:
	Damageable.god_mode = false
	await seconds(0.4)
	p.damageable.apply_damage(DamageInfo.new(10000.0, DamageInfo.Type.BLUNT))
	await frames(3)


func _walks() -> float:
	var from := p.global_position
	var yaw := p.global_rotation.y
	var best := 0.0
	for i in 4:
		p.global_rotation.y = yaw + i * PI * 0.5
		press("forward")
		await seconds(0.8)
		release("forward")
		best = maxf(best, Vector2(p.global_position.x - from.x, p.global_position.z - from.z).length())
		if best > 0.8:
			break
	return best


func run() -> void:
	get_node("/root/EFTSave").autosave_slot = SLOT + "_auto"
	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.reload_on_load = true   # as in the game
	for part in ["bag", "focus", "files", "drop", "death", "hurry"]:
		if only.is_empty() or part in only:
			await call("_" + part)
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.delete_save_slot(SLOT + "_auto")


#region No room
func _bag() -> void:
	await _start("taipei")
	var pic = p.player_interaction_component
	# A gift in a talk.
	_fill()
	var d := Dialogue.new()
	d.player = p
	var a := DialogueAction.new()
	a.kind = DialogueAction.Kind.GIVE_ITEM
	a.key = "bandage"
	a.value = "2"
	d._run(a)
	await seconds(0.2)
	check(_have(&"bandage") + _ground(&"bandage") == 2, "a gift in a talk, no room: at his feet (%d)" % (_have(&"bandage") + _ground(&"bandage")))
	# Something made at the bench: what it is made of is gone, so it must be somewhere.
	var made := 0
	var lost : Array[String] = []
	for r in Crafting.recipes():
		_empty()
		var inv := p.inventory_data
		(inv as EFTInventoryPD).max_total_weight = INF
		_fill()
		var at := 0
		for list in [r.inputs, r.tools]:
			for id in list:
				var many := int(r.inputs[id]) + 1 if list is Dictionary else 1   # one more than it takes: the slot stays taken
				inv.inventory_slots[at] = ItemDatabase.make_slot(StringName(id), many)
				at += 1
		if !Crafting.missing(r, [inv]).is_empty():
			continue
		var before := _have(r.output) + _ground(r.output)
		var left := {}
		for id in r.inputs:
			left[id] = _have(StringName(id))
		Crafting.craft(r, inv, [])
		await get_tree().process_frame
		var used := false
		for id in r.inputs:
			used = used or _have(StringName(id)) < left[id]
		if used and _have(r.output) + _ground(r.output) < before + r.output_count:
			lost.append(String(r.output))
		made += 1
	check(made > 5 and lost.is_empty(), "%d things made with a full bag: none lost (%s)" % [made, ", ".join(lost)])
	# A plank pulled off a door.
	_empty()
	var door := get_tree().current_scene.find_children("*", "SurvivalDoor", true, false)[0] as SurvivalDoor
	door.barricade_level = maxi(door.barricade_level, 1)
	_fill()
	door.remove_plank(pic)
	await seconds(0.2)
	check(_have(&"wood_planks") + _ground(&"wood_planks") >= 1, "a plank pulled off a door, no room: at his feet")
	# Hot water on one pot of noodles out of a stack.
	var power : StorePower = null
	for n in get_tree().current_scene.find_children("*", "", true, false):
		if n is StorePower:
			power = n
			break
	if power:
		_empty()
		_fill()
		p.inventory_data.inventory_slots[0] = ItemDatabase.make_slot(StorePower.NOODLES, 2)
		power.store.power_on = true
		power._use_coffee(pic)
		await seconds(0.2)
		check(_have(StorePower.NOODLES) + _have(StorePower.HOT_NOODLES) + _ground(StorePower.HOT_NOODLES) == 2, "hot water on noodles, no room: none lost")
	# What the clerk gives for a favour.
	var clerk := get_tree().current_scene.find_children("*", "StoreClerk", true, false)
	if !clerk.is_empty():
		_empty()
		_fill()
		var r : Array = clerk[0].request()
		var at := 0
		for id in r[0]:
			p.inventory_data.inventory_slots[at] = ItemDatabase.make_slot(id, int(r[0][id]) + 1)
			at += 1
		var short : Array[String] = []
		var had := {}
		for id in r[1]:
			had[id] = _have(id) + _ground(id)
		clerk[0].meet_request(p.inventory_data)
		await seconds(0.2)
		for id in r[1]:
			if _have(id) + _ground(id) < int(had[id]) + int(r[1][id]):
				short.append(String(id))
		check(short.is_empty(), "the clerk's thanks, no room: none lost (%s)" % ", ".join(short))
	# A mission's reward.
	_empty()
	_fill()
	var def := MissionDefinition.new()
	def.reward_items = {"bandage": 3}
	var was := _ground(&"bandage")
	MissionManager._grant_rewards(def)
	await seconds(0.2)
	check(_have(&"bandage") + _ground(&"bandage") - was == 3, "a reward, no room: at his feet")
	_empty()
#endregion


#region Another program in front
func _focus() -> void:
	await _start("taipei")
	AwayPause.enabled = true
	get_tree().root.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	await seconds(0.3)
	var menu := p.get_node(p.pause_menu) as Control
	check(get_tree().paused and menu.visible, "another program comes to the front: the game waits at the pause menu")
	get_tree().root.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	await seconds(0.3)
	check(get_tree().paused, "back again: it still waits, until he is ready")
	if menu.visible:
		menu.close_pause_menu()
	await seconds(0.3)
	check(!get_tree().paused and !p.is_movement_paused, "and goes on")
	# With a screen open nothing may be laid over it, or left behind it.
	p._on_pause_movement()
	get_tree().root.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	await seconds(0.2)
	check(get_tree().paused and !menu.visible, "with a screen open the world is held, without a menu over it")
	get_tree().root.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	await seconds(0.2)
	check(!get_tree().paused, "and goes on when he is back")
	p._on_resume_movement()
	await seconds(0.2)
	# Away while a region loads: it must not start without him.
	get_tree().root.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	RegionManager.travel_to(&"tamsui")
	get_tree().paused = false
	await wait_until(func(): return RegionManager.current_id == &"tamsui" and find_player() != null and !CogitoSceneManager.is_loading, 200.0)
	_bind()
	(p.find_children("*", "AwayPause", true, false)[0] as AwayPause)._away = true   # (headless has no window to ask)
	await seconds(4.0)
	check(get_tree().paused, "a region that finishes loading meanwhile waits for him")
	get_tree().root.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	if (p.get_node(p.pause_menu) as Control).visible:
		p.get_node(p.pause_menu).close_pause_menu()
	await seconds(0.3)
	check(!get_tree().paused and !p.is_movement_paused, "and goes on when he says so")
	AwayPause.enabled = false
#endregion


#region Damaged settings
func _files() -> void:
	var path := OptionsConstants.config_file_name
	var keep := FileAccess.get_file_as_bytes(path) if FileAccess.file_exists(path) else PackedByteArray()
	var junk := {"cut off": "[Options]\n\nsfx_volume=0.5\nwindow_mo", "noise": "\u0001\u0002 not a file at all {{{", "empty": "",
		"of other kinds": "[Options]\noptions_version=2\nsfx_volume=\"loud\"\nmusic_volume=null\nwindow_mode=\"big\"\nrender_scale=\"x\"\nvsync=\"no\"\nmsaa_3d=\"much\"\nmsaa_2d=[]\ngui_scale=\"huge\"\nresolution_index=\"a\"\nVoice=3\ngraphics_quality=7\nmouse_sensitivity=\"fast\"\nhead_bobble=\"yes\"\ninvert_vertical_axis=\"a\"\n",
		"out of range": "[Options]\noptions_version=2\nsfx_volume=-4.0\nmusic_volume=900.0\nvoice_volume=nan\nwindow_mode=99\nrender_scale=0.0\nmsaa_3d=77\nmsaa_2d=-3\ngui_scale=0.0\nresolution_index=-9\ngraphics_quality=\"best\"\nmouse_sensitivity=0.0\nhead_bobble=9\n"}
	for what in junk:
		var f := FileAccess.open(path, FileAccess.WRITE)
		f.store_string(junk[what])
		f.close()
		var s = load("res://framework/ui/menus/Scripts/startup_loader.gd").new()
		add_child(s)
		var bad := []
		var vp := get_viewport()
		if !(vp.scaling_3d_scale >= 0.25 and vp.scaling_3d_scale <= 2.0):
			bad.append("picture scale %s" % vp.scaling_3d_scale)
		if get_tree().root.content_scale_factor < 0.7:
			bad.append("interface scale %s" % get_tree().root.content_scale_factor)
		for b in ["SFX", "Music", "Voice", "Ambience"]:
			var db := AudioServer.get_bus_volume_db(AudioServer.get_bus_index(b))
			if is_nan(db) or db > 6.0:
				bad.append("%s %s dB" % [b, db])
		s.queue_free()
		GraphicsQuality._ready()
		if !(GraphicsQuality.level in GraphicsQuality.LEVELS):
			bad.append("quality")
		# The options page reads it, and the player.
		var page = load("res://framework/ui/menus/Scenes/OptionsTabMenu.tscn")
		if page:
			var o : Node = page.instantiate()
			add_child(o)
			await frames(2)
			o.queue_free()
		await _start("taipei")
		if !(p.MOUSE_SENS > 0.0):
			bad.append("the mouse does not turn him (%s)" % p.MOUSE_SENS)
		check(bad.is_empty(), "settings %s: the game can be seen, heard and played (%s)" % [what, ", ".join(bad)])
	DirAccess.remove_absolute(path)
	if !keep.is_empty():
		var f := FileAccess.open(path, FileAccess.WRITE)
		f.store_buffer(keep)
		f.close()
#endregion


#region A story thing put down
func _drop() -> void:
	await _start("taipei")
	_empty()
	StoryKit.give(get_tree(), &"mrt_winch_handle", 1)
	var hud := get_tree().current_scene.find_child("Player_HUD", true, false)
	hud._on_inventory_interface_drop_slot_data(p.inventory_data.inventory_slots[0])
	_empty()
	print("  let go at %s" % hud.get_parent().get_child(-1).get("position"))
	await seconds(1.5)
	for c in get_tree().current_scene.find_children("*", "PickupComponent", true, false):
		if c.slot_data and EFTItemData.of(c.slot_data.inventory_item) and EFTItemData.of(c.slot_data.inventory_item).id == &"mrt_winch_handle":
			print("  put down at %s, he is at %s" % [(c.get_parent() as Node3D).global_position, p.global_position])
	check(_ground(&"mrt_winch_handle") == 1, "a story thing put down lies there")
	p.open_pause_menu()
	p.get_node(p.pause_menu)._on_save_button_pressed()
	await frames(3)
	var id := get_tree().current_scene.get_instance_id()
	CogitoSceneManager.load_game(SLOT)
	await wait_until(func(): return get_tree().current_scene != null and get_tree().current_scene.get_instance_id() != id and find_player() != null and !CogitoSceneManager.is_loading, 200.0)
	_bind()
	await seconds(2.0)
	check(_ground(&"mrt_winch_handle") == 1, "after a save and a load too")
	# Put down with a wall before him: on this side of it, all round the room.
	var here := p.global_position
	var gone : Array[String] = []
	for k in 8:
		place_player(p, here, here + Vector3(0, -0.3, -3).rotated(Vector3.UP, TAU * k / 8.0))
		await frames(4)
		get_tree().current_scene.find_child("Player_HUD", true, false)._on_inventory_interface_drop_slot_data(ItemDatabase.make_slot(&"truck_parts", 1))
		await seconds(0.9)
		if _ground(&"truck_parts") != k + 1:
			gone.append("%d°" % (k * 45))
			break
	check(gone.is_empty(), "facing any wall of the flat, what he puts down stays in the room (gone: %s)" % ", ".join(gone))
	var at := p.global_position
	for to in [&"new_taipei", &"taipei"]:
		RegionManager.travel_to(to)
		await wait_until(func(): return RegionManager.current_id == to and find_player() != null and !CogitoSceneManager.is_loading, 200.0)
		await seconds(2.0)
		_bind()
	place_player(p, at, at + Vector3(0, 0, -10))
	await seconds(0.5)
	check(_ground(&"mrt_winch_handle") == 1, "after a journey there and back too")
#endregion


#region Death
func _death() -> void:
	for id in REGIONS:
		await _start(id)
		_empty()
		StoryKit.give(get_tree(), &"forklift_keys", 1)
		StoryKit.give(get_tree(), &"bandage", 2)
		# Some way from where he came in.
		var came := p.global_position
		var map := p.get_world_3d().navigation_map
		await wait_until(func(): return NavigationServer3D.map_get_closest_point(map, came).distance_to(came) < 3.0, 60.0)
		var fell := came
		for k in 16:
			var q := NavigationServer3D.map_get_closest_point(map, came + Vector3(60, 0, 0).rotated(Vector3.UP, TAU * k / 16.0))
			if q.distance_to(came) > 40.0 and absf(q.y - came.y) < 12.0:
				fell = q + Vector3(0, 1.0, 0)
				break
		place_player(p, fell, came)
		await seconds(0.5)
		fell = p.global_position
		var pd := p.get_node("PlayerDeath") as PlayerDeath
		var inf := StoryKit.infected(get_tree().current_scene, fell + Vector3(1.5, 0, 0))
		await _die()
		var text : String = pd.screen.safehouse_button.text
		var n := pd.return_to_safehouse()
		await seconds(1.0)
		var far := p.global_position.distance_to(fell)
		print("  %s: fell at %s, woke at %s (%.0f m), \"%s\"" % [id, fell, p.global_position, far, text])
		check(far > 15.0 and !p.is_dead and !get_tree().paused, "%s: he wakes somewhere else than where he was killed (%.0f m)" % [id, far])
		check(id == "taipei" or !("safehouse" in text.to_lower()), "%s: no promise of the safehouse where there is none (\"%s\")" % [id, text])
		check(p.is_on_floor() and await _walks() > 0.8, "%s: on his feet, and free to go" % id)
		check(_have(&"forklift_keys") == 1 and _have(&"bandage") == 0 and pd.bag != null, "%s: the story's things stay with him, the rest lies where he fell" % id)
		if is_instance_valid(inf):
			inf.queue_free()
		# Again, where he woke, before he fetched it: the story's things are still his, and what killed him does not stand over him.
		var pop := PopulationManager.find(get_tree())
		if id != "taipei" and pop and !pop.zone_state.is_empty():
			pop.spawn_at(p.global_position + Vector3(3, 0, 0), pop.zone_state.keys()[0])
		await _die()
		pd.return_to_safehouse()
		await get_tree().process_frame
		var near := EntityRegistry.get_in_radius(&"infected", p.global_position, 15.0).filter(func(i): return i.is_inside_tree() and i.visible and !i.is_dead and StringName(i.get_meta(&"spawn_zone", &"")) != &"")
		check(_have(&"forklift_keys") == 1, "%s: killed twice, he still has them" % id)
		check(id == "taipei" or near.is_empty(), "%s: killed where he came in, he does not wake among them (%d)" % [id, near.size()])
#endregion


#region While it loads
func _hurry() -> void:
	await _start("taipei")
	var at := 0
	var to : Array[StringName] = [&"songshan", &"taipei"]
	for what in ["the menu key", "the bag key", "killed", "going twice", "a save and a load at once", "load pressed twice"]:
		var scene := get_tree().current_scene.get_instance_id()
		var dest := to[at % 2]
		at += 1
		if what.begins_with("load") or what.begins_with("a save"):
			dest = RegionManager.current_id
			CogitoSceneManager.save_game(SLOT)
			CogitoSceneManager.load_game(SLOT)
			if what.begins_with("load"):
				CogitoSceneManager.load_game(SLOT)
			else:
				CogitoSceneManager.save_game(SLOT)
			at -= 1
		else:
			RegionManager.travel_to(dest)
		await frames(2)
		match what:
			"the menu key":
				await tap("menu")
			"the bag key":
				await tap("inventory")
			"killed":
				Damageable.god_mode = false
				p.damageable.apply_damage(DamageInfo.new(10000.0, DamageInfo.Type.BLUNT))
			"going twice":
				RegionManager.travel_to(dest)
		var ok := await wait_until(func(): return get_tree().current_scene != null and get_tree().current_scene.get_instance_id() != scene and RegionManager.current_id == dest and find_player() != null and !CogitoSceneManager.is_loading, 90.0)
		if !ok:
			check(false, "%s while it loads: he arrives (paused %s)" % [what, get_tree().paused])
			get_tree().paused = false
			await _start("taipei")
			at = 0
			continue
		await seconds(3.0)
		_bind()
		var screens := get_tree().root.find_children("*", "CanvasLayer", true, false).filter(func(c): return c.scene_file_path.to_lower().contains("loading") and !c.is_queued_for_deletion()).size()
		var held := get_tree().paused or p.is_movement_paused or p.is_dead or p.is_showing_ui
		check(!held and screens == 0 and p.get_attribute("health").value_current > 0.0 and await _walks() > 0.8 and get_tree().get_nodes_in_group(&"Player").size() == 1,
			"%s while it loads: he arrives alive and can go on (paused %s, still %s, dead %s, a screen up %s, loading screens %d, players %d)" % [what, get_tree().paused, p.is_movement_paused, p.is_dead, p.is_showing_ui, screens, get_tree().get_nodes_in_group(&"Player").size()])
		if held:
			get_tree().paused = false
#endregion
