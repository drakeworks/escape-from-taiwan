extends "res://tools/qa/test_case.gd"
## WP-115: store power and appliances (the FamiWay in Xinyi South, outbreak state). No supply: dark,
## breaker on but nothing comes through; a fuel can fills the generator, starting it powers the store
## (lights, sign) and it hums (noise) and burns fuel; the breaker switches it off; the microwave heats a
## bento in 30 s and beeps (noise), the meal waits in it; coffee restores rest and thirst, hot water
## makes noodles; powered doors open for the player with a chime; unpowered doors are pried (crowbar) or
## smashed (loud); without power for 3 days the fridges' fresh food is spoiled when searched; state is
## saved; free roam stops the clock.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
var SLOT := "qa_eft_store_power_%d" % OS.get_process_id()

var p : EFTPlayer
var pic
var fw : StoreInstance
var power : StorePower
var noises := []


func _count(id: StringName) -> int:
	var n := 0
	for s in p.inventory_data.inventory_slots:
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			n += s.quantity
	return n


func _give(id: StringName, n := 1) -> void:
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(id, n))


func _store_noises(type: NoiseEvent.Type) -> Array:
	return noises.filter(func(e): return e.type == type and e.source == fw)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	p = find_player() as EFTPlayer
	pic = p.player_interaction_component
	for n in ["SurvivalNeeds", "Infection", "Fatigue", "StatusEffects"]:
		p.get_node(n).enabled = false
	var xs := get_tree().current_scene.find_children("*", "XinyiSouth", true, false)[0] as XinyiSouth
	fw = xs.store
	power = fw.get_node_or_null("Power") as StorePower
	power.set_process(false)   # time is driven by advance() below
	NoiseSystem.noise_emitted.connect(func(e: NoiseEvent): noises.append(e))
	check(power != null and !fw.power_on and power.breaker_on and !power.has_supply() and power.breaker != null and power.generator != null
		and power.breaker.is_inside_tree() and power.generator.is_inside_tree() and power.generator.get_parent() == fw
		and xs.store_7go.get_node_or_null("Power") != null,
		"both stores have power controls (breaker, generator); the outbreak FamiWay has no supply and is dark")

	# Generator: refuel, start, power on; hum; fuel burns; runs dry.
	power.control_interact(power.generator, pic)
	var dry_refused := power.fuel_hours == 0.0
	_give(&"fuel_can", 1)
	power.control_interact(power.generator, pic)
	var filled := power.fuel_hours
	power.control_interact(power.generator, pic)
	await frames(2)
	var lit := fw.power_on and fw.lights.all(func(l): return l.visible) and _count(&"fuel_can") == 0
	noises.clear()
	power.advance(1.0, 7.0)
	var hums := noises.filter(func(e): return e.source == fw and e.radius >= 12.0).size()
	check(dry_refused and is_equal_approx(filled, StorePower.FUEL_PER_CAN) and lit and hums >= 1 and is_equal_approx(power.fuel_hours, StorePower.FUEL_PER_CAN - 1.0),
		"a fuel can fills the generator (%.0f h); started, the store lights up; it hums (a 12 m noise) and burns an hour of fuel per in-game hour" % filled)
	power.control_interact(power.breaker, pic)
	var breaker_off := !fw.power_on
	power.control_interact(power.breaker, pic)
	check(breaker_off and fw.power_on, "the breaker switches the store off and on again")

	# Microwave: 30 s, beep, the meal waits in it.
	_give(&"bento", 1)
	var micro : StoreAppliance = fw.appliances().filter(func(a): return a.kind == &"microwave")[0]
	micro.interact(pic)
	var heating := power.microwave_item == &"bento" and _count(&"bento") == 0
	noises.clear()
	power.advance(0.0, 29.0)
	var early := power.microwave_ready == &""
	power.advance(0.0, 2.0)
	var beeps := noises.filter(func(e): return e.type == NoiseEvent.Type.ALARM and e.radius >= 16.0).size()
	micro.interact(pic)
	check(heating and early and beeps == 1 and _count(&"hot_bento") == 1 and power.microwave_ready == &"",
		"the microwave heats a bento for 30 s, beeps (16 m alarm noise), and the hot bento is taken out")

	# Coffee and hot water.
	var rest := p.get_attribute("fatigue") as CogitoAttribute
	rest.set_attribute(50.0, 100.0)
	var coffee : StoreAppliance = fw.appliances().filter(func(a): return a.kind == &"coffee")[0]
	coffee.interact(pic)
	var after_coffee := rest.value_current
	_give(&"instant_noodles", 1)
	coffee.interact(pic)
	check(is_equal_approx(after_coffee, 75.0) and power.coffee_cups == 5 and _count(&"hot_noodles") == 1 and _count(&"instant_noodles") == 0,
		"a coffee restores 25 rest (cups left 5); with instant noodles the machine gives hot water instead")

	# Powered doors open for the player, with a chime.
	noises.clear()
	place_player(p, fw.to_global(Vector3(0, 1.0, 1.2)), fw.to_global(Vector3(0, 1.0, -3.0)))
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 3000 and fw.door_open < 0.95:
		power._update_door(0.1)
		await frames(1)
	var opened := fw.door_open
	place_player(p, fw.to_global(Vector3(0, 1.0, 8.0)), fw.to_global(Vector3(0, 1.0, 0.0)))
	for i in 40:
		power._update_door(0.1)
	check(opened > 0.95 and fw.door_open < 0.05 and _store_noises(NoiseEvent.Type.DOOR).size() >= 1,
		"powered, the doors slide open when the player steps up (chime noise) and close again (%.2f -> %.2f)" % [opened, fw.door_open])

	# Out of fuel: the power goes; spoilage clock runs; doors stuck; pry with a crowbar.
	power.advance(10.0, 0.0)
	var dark_again := !fw.power_on and !power.generator_running
	var leaf := fw.door_leaves[0] as StoreDoorLeaf
	check(dark_again and leaf.interaction_text == "Pry open / smash", "the generator runs dry and the store goes dark; the stuck doors offer 'pry open / smash'")

	# Spoilage: three days without power; searching a fresh fridge gives spoiled food.
	power.hours_unpowered = 0.0
	power.advance(StorePower.SPOIL_HOURS + 1.0, 0.0)
	var fridge : LootContainer
	for c in fw.containers(&"fresh"):
		if !c.searched:
			fridge = c
	fridge.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"onigiri", 2))
	fridge._finish_search()
	var spoiled := 0
	var fresh_left := 0
	for s in fridge.inventory_data.inventory_slots:
		var data := EFTItemData.of(s.inventory_item) if s else null
		if data and data.id == &"spoiled_food":
			spoiled += s.quantity
		elif data and &"fresh" in data.tags:
			fresh_left += 1
	var hud := p.get_node(p.player_hud)
	if hud.inventory_interface.is_inventory_open:
		hud.toggle_inventory_interface(fridge)
		await frames(2)
	check(power.is_spoiled() and spoiled >= 2 and fresh_left == 0, "after 3 days without power the fresh food in a searched fridge is spoiled (%d spoiled)" % spoiled)

	# Doors: pry with a crowbar (quiet); the 7GO's are smashed without one (loud).
	_give(&"crowbar", 1)
	noises.clear()
	leaf.interact(pic)
	var pried := power.door_state == StorePower.DOOR_PRIED and fw.door_open >= 0.99 and _store_noises(NoiseEvent.Type.DOOR).all(func(e): return e.radius <= 6.0)
	var p7 := xs.store_7go.get_node("Power") as StorePower
	var leaf7 := xs.store_7go.door_leaves[0] as StoreDoorLeaf
	for i in p.inventory_data.inventory_slots.size():
		var sl : InventorySlotPD = p.inventory_data.inventory_slots[i]
		if sl and EFTItemData.of(sl.inventory_item) and EFTItemData.of(sl.inventory_item).id == &"crowbar":
			p.inventory_data.inventory_slots[i] = null
	noises.clear()
	leaf7.interact(pic)
	var smashed := p7.door_state == StorePower.DOOR_SMASHED and !leaf7.visible and noises.any(func(e): return e.type == NoiseEvent.Type.IMPACT and e.radius >= 18.0)
	check(pried and smashed, "with a crowbar the doors are pried apart quietly; without one they are smashed (18 m noise)")

	# Save / load.
	power.fuel_hours = 3.0
	power.coffee_cups = 2
	CogitoSceneManager.save_game(SLOT)
	await seconds(0.5)
	power.fuel_hours = 0.0
	CogitoSceneManager.load_game(SLOT)
	await wait_until(func():
		var x = get_tree().current_scene.find_children("*", "XinyiSouth", true, false) if get_tree().current_scene else []
		if x.is_empty():
			return false
		var pw = (x[0] as XinyiSouth).store.get_node_or_null("Power")
		return pw != null and is_equal_approx(pw.fuel_hours, 3.0), 30.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(3)
	xs = get_tree().current_scene.find_children("*", "XinyiSouth", true, false)[0] as XinyiSouth
	var pw2 := xs.store.get_node("Power") as StorePower
	var p72 := xs.store_7go.get_node("Power") as StorePower
	check(is_equal_approx(pw2.fuel_hours, 3.0) and pw2.coffee_cups == 2 and pw2.is_spoiled() and pw2.door_state == StorePower.DOOR_PRIED and p72.door_state == StorePower.DOOR_SMASHED
		and !(xs.store_7go.door_leaves[0] as Node3D).visible,
		"fuel, coffee, spoilage and forced doors are restored on load")

	# Free roam: the store clock stops.
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	var h := pw2.hours_unpowered
	pw2.set_process(true)
	await seconds(1.0)
	var still := is_equal_approx(pw2.hours_unpowered, h)
	GameMode.set_mode(GameMode.Mode.STORY)
	check(still, "free roam: no store time passes (spoilage, fuel)")
	Damageable.god_mode = false
	CogitoSceneManager.delete_save_slot(SLOT)
