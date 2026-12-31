extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 2400
## Save round trip (the post-polish bug hunt): in every region, a story game is played a little (items picked up,
## the player moved, a container opened), saved to slot A, loaded from A, and saved straight away to slot B.
## A and B must hold the same game: the player state (position, attributes, every system's extension data, the
## global state) and the scene state (every persistent node and object state), compared field by field. Whatever
## a load does not restore shows up as a difference, with its path; only the clock is allowed to move (the hour,
## play time, timers and the save's own time and screenshot). Then the same for the four story fixtures (one save
## per act): missions, factions, routes and the safehouse in play.

const REGIONS := [&"taipei", &"keelung", &"new_taipei", &"tamsui", &"songshan"]
var SLOT_A := "qa_roundtrip_a_%d" % OS.get_process_id()
var SLOT_B := "qa_roundtrip_b_%d" % OS.get_process_id()

## Bodies settle a little after a load (the scooter rises 0.12 m onto its wheels); within POS_TOL counts as kept.
## Keys whose values move with the clock between the two saves; compared loosely (or not at all).
const CLOCK_KEYS := ["time_of_day", "hour", "play_time", "playtime", "saved_unix", "player_state_savetime",
	"player_state_screenshot_file", "player_state_slot_name", "elapsed", "t", "time", "cooldowns", "timer", "next_change",
	"weather_left", "left", "unpowered", "since", "age", "clock", "minutes", "seconds", "until", "at", "cleared_at", "last_seen"]
const POS_TOL := 0.35
const NUM_TOL := 0.02


## Loose mode compares a 0159 fixture with its first save here: the fields and formats added since then pass
## (new keys and slots, an item saved by its path then and as an instance now, nodes since renamed).
var loose := false


func _diff(a, b, path: String, out: Array) -> void:
	if out.size() > 40:
		return
	var key := path.get_slice("/", path.get_slice_count("/") - 1)
	if CLOCK_KEYS.has(key):
		return
	if (a is float or a is int) and (b is float or b is int):
		var tol := POS_TOL if key.begins_with("pos_") else maxf(NUM_TOL, absf(float(a)) * 0.001)
		if absf(float(a) - float(b)) > tol:
			out.append("%s: %s -> %s" % [path, a, b])
		return
	if loose and a is String and b is Dictionary and str(b).contains(String(a).get_file().get_basename() + "."):
		return
	if a is Vector2 and b is Vector2:   # an attribute (value, max): the needs drain over the frames between saves
		if (a as Vector2).distance_to(b) > (0.5 if loose else 0.1):
			out.append("%s: %s -> %s" % [path, a, b])
		return
	if a is Vector3 and b is Vector3:
		if (a as Vector3).distance_to(b) > POS_TOL:
			out.append("%s: %s -> %s" % [path, a, b])
		return
	if a is Resource and b is Resource:
		_diff(_res(a, 0), _res(b, 0), path, out)
		return
	if a is Dictionary and b is Dictionary:
		for k in a:
			if !b.has(k):
				out.append("%s/%s: only in A (%s)" % [path, k, str(a[k]).left(60)])
			else:
				_diff(a[k], b[k], "%s/%s" % [path, k], out)
		for k in b:
			if !a.has(k):
				out.append("%s/%s: only in B (%s)" % [path, k, str(b[k]).left(60)])
		return
	if a is Array and b is Array:
		if loose and a.size() < b.size():
			for i in a.size():
				_diff(a[i], b[i], "%s[%d]" % [path, i], out)
			return
		if a.size() != b.size():
			out.append("%s: %d entries -> %d" % [path, a.size(), b.size()])
			return
		for i in a.size():
			_diff(a[i], b[i], "%s[%d]" % [path, i], out)
		return
	if typeof(a) != typeof(b) or a != b:
		out.append("%s: %s -> %s" % [path, str(a).left(60), str(b).left(60)])


## A resource as data: a saved resource (an item definition) by its path, an embedded one (an inventory, its slots)
## by its stored properties.
func _res(r: Resource, depth: int) -> Variant:
	if r == null:
		return null
	if r.resource_path != "" and !r.resource_path.contains("::") and !r.resource_path.begins_with("user://"):
		return r.resource_path
	if depth > 4:
		return str(r.get_class())
	var d := {}
	for prop in r.get_property_list():
		if !(prop.usage & PROPERTY_USAGE_STORAGE) or prop.name in ["script", "resource_path", "resource_name", "resource_local_to_scene"]:
			continue
		var v = r.get(prop.name)
		if v is Resource:
			v = _res(v, depth + 1)
		elif v is Array:
			v = v.map(func(x): return _res(x, depth + 1) if x is Resource else x)
		d[prop.name] = v
	return d


## A scene state's nodes keyed by their path (the order is the tree's, which a load may change).
func _by_path(list: Array) -> Dictionary:
	var d := {}
	for e in list:
		if e is Dictionary:
			var k := str(e.get("node_path", e.get("path", e.get("name", d.size()))))
			if d.has(k):
				k += "#%d" % d.size()
			d[k] = e
	return d


func _player_dict(slot: String) -> Dictionary:
	var st := CogitoPlayerState.load_from_slot(slot)
	if st == null:
		return {}
	return {"position": st.player_position, "rotation_y": st.player_rotation.y, "attributes": st.player_attribute_values,
		"extension": st.extension_data, "global": st.global_state, "scene": st.player_current_scene}


func _scene_dict(slot: String, scene_name: String) -> Dictionary:
	var st := CogitoSceneState.load_from_slot(slot, scene_name)
	if st == null:
		return {}
	return {"nodes": _by_path(st.saved_nodes), "states": _by_path(st.saved_states)}


func _play_a_little(p: EFTPlayer) -> void:
	for id in [&"bandage", &"painkillers"]:
		if ItemDatabase.has_item(id):
			p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(id, 2))
	p.rotate_y(0.6)   # turned, not moved: a step could walk off a balcony (the safehouse spawns upstairs)
	await seconds(1.0)
	# Open the nearest container, if one is close.
	var best : Node3D = null
	for c in get_tree().get_nodes_in_group(&"save_object_state"):
		if c is LootContainer and (best == null or (c as Node3D).global_position.distance_to(p.global_position) < best.global_position.distance_to(p.global_position)):
			best = c
	if best and best.has_method("fill"):
		best.fill()
		if best.inventory_data:
			best.inventory_data.take_all_items(p.inventory_data)   # the container emptied into the player's bag
	# A faction's standing and a story flag moved (a load that skipped them would bring back the defaults).
	var fa := get_node("/root/Factions")
	var f : StringName = fa.ids()[0]
	fa.set_standing(f, fa.standing(f) + 7, "qa round trip")
	MissionManager.set_flag("qa_round_trip", true)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	EFTSave.autosave_on_region_change = false
	LastNight.auto = false   # the strike would start on its own in the Act 4 fixture
	for id in REGIONS:
		var def := RegionManager.get_definition(id)
		CogitoSceneManager.delete_save_slot(SLOT_A)
		CogitoSceneManager.delete_save_slot(SLOT_B)
		CogitoSceneManager.switch_active_slot_to(SLOT_A)
		var before := _scene_id()
		CogitoSceneManager.start_new_game(def.scene_path)
		await wait_until(func(): return _scene_id() != before and get_tree().current_scene.scene_file_path == def.scene_path and find_player() != null, 120.0)
		await seconds(4.0)
		var p := find_player() as EFTPlayer
		await _play_a_little(p)
		await _round_trip(def.title if def.title != "" else String(id), String(id))
	# The four story fixtures (one save per act, 0159): a rich state (missions, factions, routes, the safehouse).
	for fx in ["fx0159_act1", "fx0159_act2", "fx0159_act3", "fx0159_act4"]:
		var e := SaveFixture.install("0159", fx)
		await open_scene("res://demo/demo_main_menu.tscn")
		CogitoSceneManager.switch_active_slot_to(fx)
		CogitoSceneManager.load_game(fx)
		await wait_until(func(): return get_tree().current_scene != null and get_tree().current_scene.scene_file_path == e.scene and find_player() != null, 120.0)
		await seconds(3.0)
		CogitoSceneManager.switch_active_slot_to(SLOT_A)
		# The fixture against its first save here: what the load kept of a save made by build 0159 (fields added
		# since then are allowed in the new save only).
		var scene_name := String(get_tree().current_scene.name)
		CogitoSceneManager.save_game(SLOT_A)
		await frames(5)
		var kept := []
		loose = true
		_diff(_player_dict(fx), _player_dict(SLOT_A), "player", kept)
		_diff(_scene_dict(fx, scene_name), _scene_dict(SLOT_A, scene_name), "scene", kept)
		loose = false
		kept = kept.filter(func(x): return !x.contains(": only in B") and !(x.begins_with("scene/") and x.contains(": only in A")))
		for d in kept:
			print("FIXTURE %s %s" % [fx, d])
		check(kept.is_empty(), "the %s fixture loads whole: its first save here holds what it held%s" % [fx,
			"" if kept.is_empty() else " — %d differences, first: %s" % [kept.size(), "; ".join(kept.slice(0, 4))]])
		await _round_trip("the %s fixture" % fx, fx)
		CogitoSceneManager.delete_save_slot(fx)
	CogitoSceneManager.delete_save_slot(SLOT_A)
	CogitoSceneManager.delete_save_slot(SLOT_B)


func _round_trip(label: String, tag: String) -> void:
	var scene_name := String(get_tree().current_scene.name)
	CogitoSceneManager.save_game(SLOT_A)
	await frames(5)
	# A save from the scene the game is in loads in place (no scene change): wait for game_loaded.
	var loaded := [false]
	var on_loaded := func(_slot): loaded[0] = true
	CogitoSceneManager.game_loaded.connect(on_loaded)
	CogitoSceneManager.load_game(SLOT_A)
	await wait_until(func(): return loaded[0] and find_player() != null, 120.0)
	CogitoSceneManager.game_loaded.disconnect(on_loaded)
	await frames(10)
	CogitoSceneManager.save_game(SLOT_B)
	await frames(5)
	var diffs := []
	_diff(_player_dict(SLOT_A), _player_dict(SLOT_B), "player", diffs)
	_diff(_scene_dict(SLOT_A, scene_name), _scene_dict(SLOT_B, scene_name), "scene", diffs)
	var a_has := !_player_dict(SLOT_A).is_empty() and !_scene_dict(SLOT_A, scene_name).is_empty()
	for d in diffs:
		print("ROUNDTRIP %s %s" % [tag, d])
	check(loaded[0] and a_has and diffs.is_empty(), "%s: saved, loaded and saved again, the two saves match%s" % [label,
		"" if diffs.is_empty() else " — %d differences, first: %s" % [diffs.size(), "; ".join(diffs.slice(0, 4))]])
