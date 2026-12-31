extends "res://tools/qa/test_case.gd"
## WP-059 (D-185): the car's boot (DrivableCar.boot, Vehicles' records).
## - Every car has a boot at its back: player storage (opens without a search, 12 slots in a sedan), interactable,
##   never in the car's own way.
## - Things left in it travel with the car: a pistol with 5 rounds and 3 bottles of water put in at Taipei are in it
##   when the car arrives in New Taipei.
## - Something added there is in it after walking to Taipei and back, and in the save: loaded, the boot holds all of
##   it.
## - A car that is not here (stowed) has no boot to open.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"
const SLOT := "qa_vehicle_boot"
const ID := &"taipei/Car"


func _drive_into(car: DrivableCar, exit: TravelExit, p: Node3D) -> bool:
	car.global_position = exit.global_position + Vector3(0, -0.6, 0)
	await frames(5)
	if car.driver == null:
		car.enter(p)
	await frames(5)
	car.global_position = exit.global_position + Vector3(0, -0.6, 0)
	car.linear_velocity = Vector3.ZERO
	return await wait_until(func(): return DialogueBox.current(get_tree()) != null, 4.0)


func _arrive(scene_name: String) -> Node:
	var done := [false]
	var cb := func(_r): done[0] = true
	Vehicles.synced.connect(cb)
	var s := await wait_for_scene(scene_name, 120.0)
	await wait_until(func(): return done[0], 10.0)
	Vehicles.synced.disconnect(cb)
	await frames(10)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	return s


## The boot's contents as {item id: [quantity, charge]}.
func _contents(car: DrivableCar) -> Dictionary:
	var out := {}
	for e in Vehicles.boot_data(car):
		out[e[1]] = [e[2], e[3]]
	return out


func _put(car: DrivableCar, slot: int, id: StringName, qty: int, charge := -1.0) -> void:
	var s := ItemDatabase.make_slot(id, qty)
	if charge >= 0.0:
		s.inventory_item.set("charge_current", charge)
	car.boot.inventory_data.inventory_slots[slot] = s
	car.boot.inventory_data.inventory_updated.emit(car.boot.inventory_data)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	Travel.force_event = "quiet"
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.start_new_game(TAIPEI)
	var region := await _arrive("TaipeiRegion") as TaipeiRegion
	get_node("/root/MissionManager").set_flag("a2_done", true)
	var p := StoryKit.player(get_tree())
	var xs := region.find_child("XinyiSouth", true, false) as XinyiSouth
	var car := xs.car
	var boot := car.boot
	var local : Vector3 = car.to_local(boot.global_position) if boot else Vector3.ZERO
	check(boot != null and boot.persistent_storage and boot.searched and boot.is_in_group(&"player_storage") and boot.inventory_data.inventory_slots.size() == 12
		and boot.collision_layer == 2 and local.z < -1.5 and car.get_collision_exceptions().has(boot),
		"Taipei's car has a boot at its back (z %.1f): storage that opens without a search, 12 slots, not in the car's way" % local.z)

	# Loaded at Taipei, driven west.
	_put(car, 0, &"gang_pistol", 1, 5.0)
	var water_id := &"bottled_water"
	_put(car, 3, water_id, 3)
	var west : TravelExit = region.get_node("ExitWestXinyiRd")
	region.get_node("Lighting").call("set_time_of_day", 10.0)
	var offered := await _drive_into(car, west, p)
	if !offered:
		check(false, "the road west was offered")
		return
	DialogueBox.current(get_tree()).dialogue.choose(0)
	await _arrive("NewTaipeiLanding")
	car = Vehicles.find(ID)
	var c1 := _contents(car) if car else {}
	check(car != null and c1.get("gang_pistol", [0, 0])[0] == 1 and is_equal_approx(float(c1.get("gang_pistol", [0, 0])[1]), 5.0)
		and c1.get(String(water_id), [0])[0] == 3 and car.boot.inventory_data.inventory_slots[3] != null,
		"in New Taipei the boot holds what was put in at Taipei: %s" % [c1])

	# Something added there; on foot to Taipei and back; the save.
	_put(car, 5, &"bandage", 2)
	car.exit()
	await frames(3)
	RegionManager.travel_to(&"taipei", &"WestXinyiRd")
	region = await _arrive("TaipeiRegion") as TaipeiRegion
	xs = region.find_child("XinyiSouth", true, false) as XinyiSouth
	var stowed_closed : bool = xs.car.stowed and xs.car.boot.collision_layer == 0
	RegionManager.travel_to(&"new_taipei", &"FuheBridgeEnd")
	await _arrive("NewTaipeiLanding")
	car = Vehicles.find(ID)
	var c2 := _contents(car) if car else {}
	check(stowed_closed and c2.get("bandage", [0])[0] == 2 and c2.has("gang_pistol") and c2.has(String(water_id)),
		"what was added at the bridge is still in the boot after walking to Taipei and back (%s); the stowed car's boot cannot be opened" % [c2])
	CogitoSceneManager.save_game(SLOT)
	_put(car, 5, &"bandage", 1)   # changed after the save
	CogitoSceneManager.load_game(SLOT)
	await _arrive("NewTaipeiLanding")
	car = Vehicles.find(ID)
	var c3 := _contents(car) if car else {}
	check(c3 == c2, "the save loaded: the boot as saved (%s)" % [c3])
	CogitoSceneManager.delete_save_slot(SLOT)
