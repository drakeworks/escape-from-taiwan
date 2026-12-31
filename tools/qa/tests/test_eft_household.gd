extends "res://tools/qa/test_case.gd"
## WP-054 (D-196): the household (Household, HouseholdMenu).
## - The flat's whiteboard is the household board; before anyone joins it says no one lives here.
## - The story's companions become residents with their starting roles; a role is changed on the board.
## - Food: each eats one thing a day from the flat's storage; a day without leaves them hungry, two stop their work.
## - Roles: the cook's breakfast and the medic's healing after sleep here, the guard's watch, the crafter's speed,
##   the scavenger's finds, the mechanic's repairs, the informant's map.
## - Kept in the saved global state.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"


func _items(h: Household) -> int:
	var n := 0
	for inv in h.storages():
		for s in (inv as InventoryPD).inventory_slots:
			if s and s.inventory_item:
				n += s.quantity
	return n


func _empty_food(h: Household) -> void:
	for food in Household.FOODS:
		var c := Crafting.count(food, h.storages())
		for inv in h.storages():
			c -= Crafting._take(inv, food, c)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.start_new_game(TAIPEI)
	await wait_for_scene("TaipeiRegion", 90.0)
	await frames(30)
	var p := find_player() as EFTPlayer
	var pop := PopulationManager.find(get_tree())
	pop.kill_all()
	pop.set_process(false)
	var found := get_tree().current_scene.find_children("*", "SafehouseInterior", true, false)
	var interior : SafehouseInterior = found[0]
	var h : Household = interior.household
	var mm := get_node("/root/MissionManager")
	h.open_menu()
	await frames(2)
	var nobody : bool = Household.residents().is_empty() and (h.menu._rows.get_child(0) as Label).text.begins_with("No one")
	h.menu.close_menu()
	check(h.board != null and String(h.board.get("interaction_text")) == "Household: who does what" and nobody,
		"the whiteboard is the household board; no one lives here yet")

	# Residents and roles.
	for f in ["a1_hui_home", "a1_kao", "a2_maya_joined"]:
		mm.set_flag(f, true)
	var people := Household.residents()
	var starts := [Household.role_of(&"hui"), Household.role_of(&"kao"), Household.role_of(&"maya")]
	h.open_menu()
	await frames(2)
	var rows : int = h.menu._rows.get_child_count()
	h.menu.choose(&"kao", &"mechanic")
	await frames(2)
	var kao_text := String((h.menu._rows.get_node("Row_kao/What") as Label).text)
	h.menu.close_menu()
	check(people == [&"hui", &"kao", &"maya"] and starts == [&"cook", &"guard", &"medic"] and rows == 3 and Household.role_of(&"kao") == &"mechanic"
		and kao_text.begins_with("Mends"),
		"residents %s start as %s; Uncle Kao made the mechanic on the board ('%s')" % [people, starts, kao_text])

	# Food.
	_empty_food(h)
	var fridge := interior.get("storage")[0] as LootContainer
	fridge.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"canned_food", 2))
	var st := Household.state()
	st.hours = float(st.day) * Household.DAY_HOURS
	h.advance(Household.DAY_HOURS)
	var day1 := [int(st.hungry.get("hui", 0)), int(st.hungry.get("kao", 0)), int(st.hungry.get("maya", 0))]
	h.advance(Household.DAY_HOURS)
	var maya_stopped := Household.too_hungry(&"maya") and !Household.has_role(&"medic") and is_equal_approx(Household.heal_factor(), 1.0)
	check(day1 == [0, 0, 1] and h.food_left() == 0 and maya_stopped,
		"food: two tins fed two, Maya went hungry (%s); after a second day without, the medic stopped working" % [day1])

	# Roles at work.
	fridge.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"canned_food", 12))
	mm.set_flag("a2_jun_alive", true)
	mm.set_flag("a2_hospital_done", true)
	Household.set_role(&"kao", &"mechanic")
	var car := get_tree().current_scene.find_children("Car", "DrivableCar", true, false)[0] as DrivableCar
	car.engine = 40.0
	var before_items := _items(h)
	h.advance(Household.DAY_HOURS)
	var after_items := _items(h)
	check(!Household.too_hungry(&"maya") and is_equal_approx(car.engine, 60.0) and after_items == before_items - 4 + 2,
		"a fed day: Jun brought two things home (%d -> %d with four eaten), Uncle Kao mended the car (40 -> %.0f)" % [before_items, after_items, car.engine])
	Household.set_role(&"jun", &"informant")
	mm.set_flag("map/xinyi_south", false)
	h.advance(Household.DAY_HOURS)
	var informed : bool = bool(mm.get_flag("map/xinyi_south", false))
	Household.set_role(&"jun", &"crafter")
	check(informed and is_equal_approx(Household.craft_factor(), Household.CRAFTER_TIME) and is_equal_approx(Household.heal_factor(), Household.MEDIC_HEAL),
		"Jun as informant marked the district's stores; as crafter the bench works x%.2f; Maya heals x%.1f" % [Household.craft_factor(), Household.heal_factor()])

	# Sleep here: the cook and the guard.
	var bed := interior.get("bed") as SafehouseBed
	var door = interior.get("doors").get("flat")
	door.is_open = false
	door.is_locked = true
	p.global_position = bed.global_position + Vector3(0, 0.5, 0.8)
	await frames(3)
	var hunger = p.get_attribute("hunger")
	hunger.subtract(50.0)
	var low : float = hunger.value_current
	h.woke(p)
	var fed : float = hunger.value_current - low
	Household.set_role(&"kao", &"guard")
	var outside := pop.spawn_at(bed.global_position + Vector3(0, -9.0, -14.0))
	outside.set_physics_process(false)
	await frames(2)
	var guarded := bed.sleep_refusal()
	Household.set_role(&"kao", &"none")
	var unguarded := bed.sleep_refusal()
	outside.global_position = Vector3(0, -500, 0)
	var saved = CogitoSceneManager.get_global(Household.KEY)
	check(absf(fed - Household.COOK_MEAL) < 0.5 and !guarded.contains("infected") and unguarded.contains("infected")
		and saved is Dictionary and String(saved.roles.kao) == "none",
		"waking here: Ah-Hui's breakfast (+%.0f hunger); with Uncle Kao on guard an infected in the street does not keep Zhen awake, without him it does; kept in the global state" % fed)
