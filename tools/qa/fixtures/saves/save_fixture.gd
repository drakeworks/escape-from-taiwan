class_name SaveFixture
extends RefCounted
## WP-097 stage 3a (D-172): save fixtures frozen at a checkpoint, so every later build proves it still loads the saves
## players made with an older one. A fixture is a slot's files (the player state and every scene state; not the
## screenshot) under res://tools/qa/fixtures/saves/<checkpoint>/<slot>/, with expect.json: the state as the game held
## it when it saved. make_save_fixtures.tscn writes a set; test_eft_save_fixtures loads every set there is.

const ROOT := "res://tools/qa/fixtures/saves"
const EXPECT := "expect.json"


## The state that must come back: region, position, flags, missions, inventory, equipment, attributes, factions,
## routes, the regions' scene states and the save version.
static func snapshot(tree: SceneTree, slot: String) -> Dictionary:
	var p := tree.get_first_node_in_group(&"Player") as EFTPlayer
	var mm := tree.root.get_node("MissionManager")
	var flags := {}
	for k in CogitoSceneManager.global_state:
		if String(k).begins_with("flag/") and typeof(CogitoSceneManager.global_state[k]) in [TYPE_BOOL, TYPE_INT, TYPE_STRING]:
			flags[String(k).trim_prefix("flag/")] = CogitoSceneManager.global_state[k]
	var missions := {}
	for id in mm.state:
		missions[String(id)] = int(mm.state[id].status)
	var inv := {}
	for s in p.inventory_data.inventory_slots:
		if s and EFTItemData.of(s.inventory_item):
			var id := String(EFTItemData.of(s.inventory_item).id)
			inv[id] = int(inv.get(id, 0)) + s.quantity
	var equip := {}
	for slot_name in [&"melee", &"long_gun", &"sidearm", &"backpack", &"body_armour", &"light"]:
		var it = p.equipment.data.get_item(slot_name)
		if it and EFTItemData.of(it):
			equip[String(slot_name)] = String(EFTItemData.of(it).id)
	var attrs := {}
	for a in ["health", "stamina", "hunger", "thirst", "fatigue", "serum"]:
		var at = p.get_attribute(a)
		if at:
			attrs[a] = at.value_current
	var fac := {}
	var factions := tree.root.get_node("Factions")
	for f in factions.ids():
		fac[String(f)] = factions.standing(f)
	var routes := tree.root.get_node("Routes")
	var known := []
	for r in routes.ids():
		if routes.is_known(r):
			known.append(String(r))
	return {
		"slot": slot,
		"scene": tree.current_scene.scene_file_path,
		"position": [p.global_position.x, p.global_position.y, p.global_position.z],
		"flags": flags, "missions": missions, "inventory": inv, "equipment": equip, "attributes": attrs,
		"factions": fac, "routes_known": known, "committed": String(routes.committed),
		"scene_states": Array(CogitoSceneManager.scene_states_in(slot)),
		"version": tree.root.get_node("EFTSave").VERSION,
		"engine": Engine.get_version_info().string,
	}


static func slot_files(slot: String) -> Array:
	var out := []
	var dir := DirAccess.open(CogitoSceneManager.cogito_state_dir)
	for f in dir.get_files():
		if f.ends_with(".res") and (f.begins_with(CogitoSceneManager.cogito_player_state_prefix + slot + ".") or f.begins_with(CogitoSceneManager.cogito_scene_state_prefix + slot + "_")):
			out.append(f)
	out.sort()
	return out


## The fixture sets there are: checkpoint folder -> [slot folders], sorted.
static func sets() -> Dictionary:
	var out := {}
	var d := DirAccess.open(ROOT)
	if d == null:
		return out
	var cps := Array(d.get_directories())
	cps.sort()
	for cp in cps:
		var sd := DirAccess.open(ROOT.path_join(cp))
		var slots := Array(sd.get_directories())
		slots.sort()
		out[cp] = slots
	return out


## Copies a fixture's files into user:// (its own slot name), replacing any there; returns the expected state.
static func install(cp: String, slot: String) -> Dictionary:
	CogitoSceneManager.delete_save_slot(slot)
	var src := ROOT.path_join(cp).path_join(slot)
	var d := DirAccess.open(src)
	for f in d.get_files():
		if f.ends_with(".res"):
			var bytes := FileAccess.get_file_as_bytes(src.path_join(f))
			var w := FileAccess.open(CogitoSceneManager.cogito_state_dir.path_join(f), FileAccess.WRITE)
			w.store_buffer(bytes)
			w.close()
	var e = JSON.parse_string(FileAccess.get_file_as_string(src.path_join(EXPECT)))
	return e if e is Dictionary else {}
