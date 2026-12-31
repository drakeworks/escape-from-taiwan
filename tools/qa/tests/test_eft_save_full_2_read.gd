extends "res://tools/qa/test_case.gd"
## WP-041, part 2 of 2: a fresh process (nothing in memory) loads "qa_save_full" from a menu scene and
## compares every system with part 1's expectations.

const SLOT := "qa_save_full"
const EXPECT := "user://qa_save_full_expect.json"

var p : EFTPlayer


## JSON turns counts into floats; compare as ints.
func _same(a: Dictionary, b: Dictionary) -> bool:
	if a.size() != b.size():
		return false
	for k in a:
		if !b.has(k) or int(a[k]) != int(b[k]):
			return false
	return true


func _close(a: float, b: float, tol := 0.6) -> bool:
	return absf(a - b) <= tol


func run() -> void:
	check(CogitoSceneManager.slot_exists(SLOT) and FileAccess.file_exists(EXPECT), "slot and expectations from part 1 exist")
	var e : Dictionary = JSON.parse_string(FileAccess.get_file_as_string(EXPECT))
	GameMode.set_mode(GameMode.Mode.STORY)
	XinyiSouth.auto_start_missions = true
	var mm := get_node("/root/MissionManager")
	check(mm.state.is_empty() and CogitoSceneManager._scene_state == null, "fresh session: no mission or scene state in memory")
	await open_scene("res://demo/demo_main_menu.tscn")
	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.load_game(SLOT)
	await wait_until(func(): return get_tree().current_scene != null and get_tree().current_scene.name == "TaipeiRegion", 90.0)
	var since := Engine.get_physics_frames()
	await wait_for_scene("TaipeiRegion", 90.0)
	await frames(30)
	p = find_player() as EFTPlayer
	var gone := float(Engine.get_physics_frames() - since) / Engine.physics_ticks_per_second   # (he bleeds on while the walking surface is made)
	var xs := get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
	var counts := preload("res://tools/qa/tests/test_eft_save_full_1_write.gd").inventory_counts(p.inventory_data)
	check(_same(counts, e.inventory), "inventory restored %s" % [counts])
	var bat := p.equipment.data.get_item(&"melee") as MeleeWeaponItemPD
	var vest := EFTItemData.of(p.equipment.data.get_item(&"body_armour"))
	check(vest != null and String(vest.id) == e.body_armour and bat != null and EFTItemData.of(bat).id == StringName(e.melee) and p.equipment.quick_key(2) == e.quick_2,
		"equipment (vest, bat) and quick slot restored")
	var pipe : MeleeWeaponItemPD = null
	for s in p.inventory_data.inventory_slots:
		if s and s.inventory_item is MeleeWeaponItemPD and EFTItemData.of(s.inventory_item).id == &"metal_pipe":
			pipe = s.inventory_item
	check(pipe != null and _close(pipe.charge_current, e.pipe_durability, 0.01), "durability of a weapon in the inventory restored (%.1f)" % (pipe.charge_current if pipe else -1.0))
	check(bat != null and _close(bat.charge_current, e.bat_durability, 0.01), "durability of the equipped weapon restored (%.1f, expected %.1f)" % [bat.charge_current if bat else -1.0, e.bat_durability])
	check(_close(p.get_attribute("health").value_current, e.health) and _close(p.get_attribute("hunger").value_current, e.hunger) and _close(p.get_attribute("thirst").value_current, e.thirst),
		"health, hunger and thirst restored")
	var se := p.get_node("StatusEffects") as StatusEffects
	check(se.has(&"bleeding") and se.has(&"limp") and _close(se.remaining(&"bleeding"), e.effects.bleeding - gone, 2.0) and _close(se.remaining(&"limp"), e.effects.limp - gone, 2.0),
		"status effects and their time left restored (bleeding %.1f of %.1f, limp %.1f of %.1f, %.1f s on)" % [se.remaining(&"bleeding"), e.effects.bleeding, se.remaining(&"limp"), e.effects.limp, gone])
	var infc := p.get_node("Infection") as Infection
	check(_close(infc.exposure, e.infection, 1.0) and infc.stage == 1, "infection exposure restored (%.1f)" % infc.exposure)
	var fat := p.get_node("Fatigue") as Fatigue
	check(_close(p.get_attribute("fatigue").value_current, e.fatigue, 1.0) and fat.state == Fatigue.State.TIRED and _close(p.get_attribute("stamina").value_max, fat.base_stamina_max * 0.75, 0.1),
		"rest bar and tired max-stamina penalty restored")
	check(mm.is_active(&"supply_run") == e.mission_active and mm.is_objective_done(&"supply_run", &"drinks") == e.drinks_done and mm.has_flag("qa_save_flag") and mm._watchers.has(&"supply_run"),
		"mission progress, flags and objective listeners restored")
	var by := {}
	for c in xs.find_children("*", "LootContainer", true, false):
		by[(c as LootContainer).get_container_id()] = c
	var fridge : LootContainer = by["famiway_xinyi_south/drinks/0"]
	var fc := preload("res://tools/qa/tests/test_eft_save_full_1_write.gd").inventory_counts(fridge.inventory_data)
	check(fridge.searched and _same(fc, e.fridge_contents) and !(by["famiway_xinyi_south/drinks/3"] as LootContainer).searched == e.fridge_unsearched,
		"a looted container stays searched with what was left in it %s" % [fc])
	var chest := preload("res://tools/qa/tests/test_eft_save_full_1_write.gd").inventory_counts((by["safehouse/storage"] as LootContainer).inventory_data)
	check(_same(chest, e.chest), "safehouse storage restored %s" % [chest])
	var gate := xs.apartment.find_child("StreetGate", true, false)
	check(xs.safehouse.doors["flat"].is_locked == e.bolted and gate.is_open == e.gate_open, "doors restored (safehouse bolted, apartment gate open)")
	check(xs.population.is_cleared(&"xs_alley_c") == e.alley_cleared, "cleared spawn zone restored")
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	check(_close(env.time_of_day, e.time_of_day, 0.2), "time of day restored (%.2f)" % env.time_of_day)
	check(xs.survivor != null and String(xs.survivor.mode) == e.get("survivor_mode", "") and _close(xs.survivor.health.value_current, float(e.get("survivor_health", -1.0)), 0.5),
		"survivor mode and health restored (%s, %.0f)" % [xs.survivor.mode, xs.survivor.health.value_current])
	var pc := p.get_node("PowerCaster") as PowerCaster
	check(pc.unlocked.has(StringName(e.get("power", "-"))) and String(pc.equipped) == e.get("power", "") and _close(p.get_attribute("serum").value_current, float(e.get("serum", -1.0)), 0.5),
		"unlocked power, equipped power and serum restored")
	var ec : Array = e.get("car", [0, 0, 0])
	check(xs.car != null and Vector2(xs.car.position.x - ec[0], xs.car.position.z - ec[1]).length() < 0.6 and absf(wrapf(xs.car.rotation.y - ec[2], -PI, PI)) < 0.1,
		"car position and heading restored")
	var acc := T101Access.find(get_tree())
	check(acc != null and acc.power == bool(e.get("t101_power", false)), "Taipei 101 building power restored")
	var pos := Vector3(e.pos[0], e.pos[1], e.pos[2])
	check(p.global_position.distance_to(pos) < 0.5 and CogitoSceneManager.get_global(LootContainer.SALT_KEY) == e.loot_salt, "player position and the loot salt restored")
	var info = CogitoSceneManager._player_state.extension_data.get("eft_save", {})
	check(typeof(info) == TYPE_DICTIONARY and int(info.get("version", 0)) == get_node("/root/EFTSave").VERSION, "the save carries the game save version (%s)" % [info])
	CogitoSceneManager.delete_save_slot(SLOT)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(EXPECT))
