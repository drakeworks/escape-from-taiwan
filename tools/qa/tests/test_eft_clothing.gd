extends "res://tools/qa/test_case.gd"
## WP-091 (D-210): clothing and the first-person look (Clothing, the "top" and "gloves" slots, FPWeaponRig).
## - Items: three tops and two pairs of gloves, equipment in the clothing category; they turn up in bedrooms,
##   car boots, medicine cabinets and industrial stores.
## - Bare arms first: a dark T-shirt sleeve, skin forearm and hands. A leather jacket colours sleeve and forearm;
##   work gloves the hands; the inventory slots refuse the wrong item.
## - Stats: the leather jacket's armour adds to a vest's (12% + 35%); the field jacket adds 2 slots and 2 kg;
##   work gloves make a melee blow 15% harder; nitrile gloves make a bandage heal 20% more.
## - The clothes, the look and the stats survive a save and load.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
var SLOT := "qa_eft_clothing_%d" % OS.get_process_id()

var p : EFTPlayer


func _idx(id: StringName) -> int:
	for i in p.inventory_data.inventory_slots.size():
		var s = p.inventory_data.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			return i
	return -1


func _wear(id: StringName) -> bool:
	Money.give(p.inventory_data, id, 1)
	return p.equipment.equip_from_inventory(_idx(id))


func _rig() -> FPWeaponRig:
	return p.find_children("*", "FPWeaponRig", true, false)[0] as FPWeaponRig


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = false
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Fatigue", "Infection", "StatusEffects"]:
		p.get_node(n).enabled = false
	var pop := PopulationManager.find(get_tree())
	pop.kill_all()
	pop.set_process(false)

	var ids : Array = Clothing.LOOKS.keys()
	var ok_items := ids.all(func(i): return ItemDatabase.has_item(i) and EFTItemData.of(ItemDatabase.get_item(i)).category == &"clothing")
	var seen := {}
	for t in ["apartment_bedroom", "medicine_cabinet", "industrial"]:
		var lt := load("res://game/items/loot_tables/%s.tres" % t) as LootTable
		var rng := RandomNumberGenerator.new()   # one stream: consecutive seeds' first draws are correlated
		rng.seed = 91
		for s in 1500:
			for pair in lt.roll(rng):
				seen[pair[0]] = true
	var found := ids.filter(func(i): return seen.has(i)).size()
	check(ids.size() == 5 and ok_items and found == 5, "3 tops and 2 pairs of gloves (clothing); all turn up in loot (%d of 5 seen; not %s)" % [found, ids.filter(func(i): return !seen.has(i))])

	var rig := _rig()
	rig.apply_clothing()
	var bare := rig.arm_colours()
	var jacket_ok := _wear(&"leather_jacket")
	var gloves_ok := _wear(&"work_gloves")
	await frames(2)
	var dressed := rig.arm_colours()
	check(bare == [Clothing.SHIRT, Clothing.SKIN, Clothing.SKIN] and jacket_ok and gloves_ok and Clothing.worn(p, &"top") == &"leather_jacket"
		and Clothing.worn(p, &"gloves") == &"work_gloves" and dressed == [Clothing.LOOKS[&"leather_jacket"].color, Clothing.LOOKS[&"leather_jacket"].color, Clothing.LOOKS[&"work_gloves"].color],
		"bare arms (a T-shirt sleeve, skin); in the leather jacket and work gloves the sleeves, forearms and hands take their colours")
	check(EquipmentPD.slot_for_item(ItemDatabase.get_item(&"work_gloves")) == &"gloves" and EquipmentPD.slot_for_item(ItemDatabase.get_item(&"hoodie")) == &"top"
		and EquipmentPD.slot_for_item(ItemDatabase.get_item(&"nitrile_gloves")) == &"gloves", "gloves go to the gloves slot, tops (a hoodie) to the top slot")

	# Stats.
	Money.give(p.inventory_data, &"stab_vest", 1)
	p.equipment.equip_from_inventory(_idx(&"stab_vest"))
	var armour := p._armour_for(DamageInfo.new(10.0, DamageInfo.Type.BLUNT))
	var melee := Clothing.melee_factor(p)
	p.equipment.unequip(&"top")
	var slots0 := p.inventory_data.inventory_slots.size()
	var limit0 : float = p.carry.limit_kg()
	_wear(&"field_jacket")
	var slots1 := p.inventory_data.inventory_slots.size()
	var limit1 : float = p.carry.limit_kg()
	p.equipment.unequip(&"gloves")
	_wear(&"nitrile_gloves")
	var hp := p.get_attribute("health")
	hp.set_attribute(40.0, 100.0)
	Money.give(p.inventory_data, &"bandage", 2)
	var bandage := ItemDatabase.get_item(&"bandage") as MedicalItemPD
	var heal_plain := bandage.attribute_change_amount
	bandage.use(p)
	var healed := hp.value_current - 40.0
	check(is_equal_approx(armour, 0.47) and is_equal_approx(melee, 1.15) and slots1 == slots0 + 2 and is_equal_approx(limit1, limit0 + 2.0)
		and absf(healed - heal_plain * 1.2 * Skills.bonus(&"medical")) < 0.5,
		"stats: vest and leather jacket %.2f armour; work gloves x%.2f melee; field jacket +2 slots, +2 kg; nitrile gloves: a bandage heals %.0f (not %.0f)" % [armour, melee, healed, heal_plain])

	# Save and load.
	CogitoSceneManager.save_game(SLOT)
	await seconds(0.5)
	CogitoSceneManager.load_game(SLOT)
	await seconds(1.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(10)
	p = find_player() as EFTPlayer
	await frames(3)
	var after := _rig().arm_colours()
	check(Clothing.worn(p, &"top") == &"field_jacket" and Clothing.worn(p, &"gloves") == &"nitrile_gloves"
		and after == [Clothing.LOOKS[&"field_jacket"].color, Clothing.LOOKS[&"field_jacket"].color, Clothing.LOOKS[&"nitrile_gloves"].color]
		and is_equal_approx(Clothing.medical_factor(p), 1.2),
		"the field jacket and nitrile gloves, their look and their stats survive a save and load")
	CogitoSceneManager.delete_save_slot(SLOT)
