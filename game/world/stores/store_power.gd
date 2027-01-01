class_name StorePower
extends Node
## Power and appliances of one convenience store (WP-115, D-068). A child of the StoreInstance.
## - Supply: the district grid (global flag "power_grid", set by later missions) or the back-room
##   generator (fuel cans: FUEL_PER_CAN in-game hours each; it hums, and infected hear it). The breaker in
##   the back room switches the store; lights, the sign and the appliances follow.
## - Spoilage: while the store has no power the fridges warm up; after SPOIL_HOURS in-game hours the
##   perishable food (tag "fresh") found in its drinks and fresh fridges is spoiled when searched.
## - Microwave: heats a meal (tag "hot_meal" with a hot version) in MICROWAVE_SECONDS; it ends with a
##   loud beep. Coffee machine: a hot coffee (rest and thirst; limited cups), or hot water for instant
##   noodles. Automatic doors: powered, they open for the player with a chime; unpowered they stay stuck
##   and can be pried open (crowbar, quiet) or smashed (loud).
## Time runs in story mode only (not paused, not in free roam). Saved per store.

signal supply_changed(powered: bool)
signal microwave_done(item_id: StringName)
signal door_forced(how: StringName)

const GRID_FLAG := "power_grid"
const FUEL_ITEM := &"fuel_can"
const FUEL_PER_CAN := 8.0
const SPOIL_HOURS := 72.0
const SPOILED_ITEM := &"spoiled_food"
const MICROWAVE_SECONDS := 30.0
const HOT := {&"bento": &"hot_bento"}
const NOODLES := &"instant_noodles"
const HOT_NOODLES := &"hot_noodles"
const COFFEE_REST := 25.0
const COFFEE_THIRST := 10.0
const HUM_INTERVAL := 6.0
const DOOR_RANGE := 2.6
const DOOR_STUCK := 0
const DOOR_PRIED := 1
const DOOR_SMASHED := 2

var store : StoreInstance
## A store built outside the outbreak (kit tests, showcase) is on the mains.
var mains := false
var breaker_on := true
var fuel_hours := 0.0
var generator_running := false
var hours_unpowered := 0.0
var door_state := DOOR_STUCK
var coffee_cups := 6
## The smashed front boarded up (WP-118): its leaves back as plank panels, sliding as pried doors do.
var boarded := false
## Microwave: item being heated, seconds left; a finished meal waits in it until taken.
var microwave_item : StringName = &""
var microwave_left := 0.0
var microwave_ready : StringName = &""
var breaker : StaticBody3D
var generator : StaticBody3D
## The kiosk screen (WP-116), if the store has a kiosk.
var kiosk : StoreKiosk
var _hum := 0.0
var _door_target := 0.0
var _door_close_wait := 0.0
var _dead_wait := 0.0
var _look_wait := 0.0
var _somebody := false


static func attach(s: StoreInstance) -> StorePower:
	var p := StorePower.new()
	p.name = "Power"
	p.store = s
	p.mains = !s.outbreak
	s.add_child(p)
	return p


func _ready() -> void:
	if store == null:
		store = get_parent() as StoreInstance
	_build_controls()
	for c in store.containers(&"fresh") + store.containers(&"drinks"):
		(c as LootContainer).search_finished.connect(_on_fridge_searched)
	for a in store.appliances():
		(a as StoreAppliance).power = self
		if a.kind == &"kiosk" and kiosk == null:
			kiosk = StoreKiosk.attach(self)
	for leaf in store.door_leaves:
		if leaf is StoreDoorLeaf:
			(leaf as StoreDoorLeaf).power = self
	CogitoSceneManager.register_save_provider(self)
	add_to_group(TimeSkip.GROUP)
	refresh()


func _exit_tree() -> void:
	CogitoSceneManager.unregister_save_provider(self)


#region Supply
func has_supply() -> bool:
	return mains or MissionManager.has_flag(GRID_FLAG) or (generator_running and fuel_hours > 0.0)


func is_powered() -> bool:
	return breaker_on and has_supply()


## Applies the supply to the store (lights, sign, emergency light).
func refresh() -> void:
	var on := is_powered()
	if store.power_on != on:
		store.set_power(on)
		supply_changed.emit(on)
	_update_texts()


func toggle_breaker() -> void:
	breaker_on = !breaker_on
	refresh()


func refuel(inv: InventoryPD) -> bool:
	if inv == null or !_take(inv, FUEL_ITEM):
		return false
	fuel_hours += FUEL_PER_CAN
	refresh()
	return true


func set_generator(on: bool) -> bool:
	if on and fuel_hours <= 0.0:
		return false
	generator_running = on
	_hum = 0.0
	refresh()
	return true
#endregion


#region Time
func _process(delta: float) -> void:
	_update_door(delta)
	if !GameTime.running(get_tree()):
		return
	delta = minf(delta, 0.25)
	advance(delta * GameTime.hours_per_second(get_tree()), delta)


## Advances fuel, spoilage, the microwave and the hum by [param hours] in-game / [param real_seconds].
func advance(hours: float, real_seconds: float) -> void:
	if generator_running:
		fuel_hours = maxf(0.0, fuel_hours - hours)
		if fuel_hours <= 0.0:
			generator_running = false
			refresh()
		else:
			_hum -= real_seconds
			if _hum <= 0.0:
				_hum = HUM_INTERVAL
				_noise(generator.global_position if generator else store.global_position, 12.0, 0.45, NoiseEvent.Type.OTHER)
	if !store.power_on:
		hours_unpowered += hours
	if microwave_item != &"":
		if !store.power_on:
			return   # stopped until the power comes back
		microwave_left -= real_seconds
		if microwave_left <= 0.0:
			microwave_ready = HOT.get(microwave_item, microwave_item)
			microwave_item = &""
			_noise(_appliance(&"microwave").global_position, 16.0, 0.8, NoiseEvent.Type.ALARM)   # the beep
			microwave_done.emit(microwave_ready)
			_update_texts()


func is_spoiled() -> bool:
	return hours_unpowered >= SPOIL_HOURS


func _on_fridge_searched(c) -> void:
	if !is_spoiled():
		return
	var inv : InventoryPD = (c as LootContainer).inventory_data
	for i in inv.inventory_slots.size():
		var s : InventorySlotPD = inv.inventory_slots[i]
		var data := EFTItemData.of(s.inventory_item) if s else null
		if data and &"fresh" in data.tags:
			inv.inventory_slots[i] = ItemDatabase.make_slot(SPOILED_ITEM, s.quantity)
	inv.inventory_updated.emit(inv)
#endregion


#region Appliances (called by StoreAppliance.interact)
## Returns true if handled (the appliance then sends no default hint).
func use_appliance(a: StoreAppliance, pic) -> bool:
	match a.kind:
		&"microwave":
			_use_microwave(pic)
			return true
		&"coffee":
			_use_coffee(pic)
			return true
		&"kiosk":
			if kiosk:
				kiosk.open(pic)
				return true
		&"atm":
			StoreATM.use(self, pic)
			return true
	return false


func _use_microwave(pic) -> void:
	var inv := _inv(pic)
	if microwave_ready != &"":
		if inv and inv.pick_up_slot_data(ItemDatabase.make_slot(microwave_ready, 1)):
			_hint(pic, "You took the hot %s." % ItemDatabase.get_item(microwave_ready).name.to_lower())
			microwave_ready = &""
			_update_texts()
		return
	if !store.power_on:
		_hint(pic, "Microwave: no power.")
		return
	if microwave_item != &"":
		_hint(pic, "Microwave: %d s left." % ceili(microwave_left))
		return
	for id in HOT:
		if inv and _take(inv, id):
			microwave_item = id
			microwave_left = MICROWAVE_SECONDS
			_hint(pic, "Heating it up. It will beep when it is done.")
			_update_texts()
			return
	_hint(pic, "Nothing to heat.")


func _use_coffee(pic) -> void:
	if !store.power_on:
		_hint(pic, "Coffee machine: no power.")
		return
	var inv := _inv(pic)
	if inv and _take(inv, NOODLES):
		StoryKit.give(get_tree(), HOT_NOODLES, 1)
		_hint(pic, "You filled the noodles with hot water.")
		return
	if coffee_cups <= 0:
		_hint(pic, "Coffee machine: out of beans.")
		return
	var player = pic.get_parent() if pic else null
	if player and player.has_method("get_attribute"):
		var rest := player.get_attribute("fatigue") as CogitoAttribute
		var thirst := player.get_attribute("thirst") as CogitoAttribute
		if rest:
			rest.add(COFFEE_REST)
		if thirst:
			thirst.add(COFFEE_THIRST)
	coffee_cups -= 1
	_noise(_appliance(&"coffee").global_position, 6.0, 0.3, NoiseEvent.Type.OTHER)   # grinder
	_hint(pic, "A hot coffee. You feel more awake. (%d cups left)" % coffee_cups)
	_update_texts()
#endregion


#region Doors
func door_interact(pic) -> void:
	if door_state == DOOR_SMASHED:
		return
	if store.power_on:
		_hint(pic, "The door opens by itself when you step up to it.")
		return
	if door_state == DOOR_PRIED:
		return
	var inv := _inv(pic)
	if SurvivalDoor.pry_tool_of(inv):
		door_state = DOOR_PRIED
		store.set_door_open(1.0)
		_noise(store.global_position, 6.0, 0.4, NoiseEvent.Type.DOOR)
		_hint(pic, "You pried the doors apart.")
		door_forced.emit(&"pried")
	else:
		door_state = DOOR_SMASHED
		store.set_door_open(1.0)
		for leaf in store.door_leaves:
			(leaf as Node3D).visible = false
			for c in leaf.get_children():
				if c is CollisionShape3D:
					(c as CollisionShape3D).disabled = true
		_noise(store.global_position, 18.0, 1.0, NoiseEvent.Type.IMPACT)
		_hint(pic, "You smashed the glass. That was loud.")
		door_forced.emit(&"smashed")
	_update_texts()


## Boards up a smashed front (WP-118, StoreOutpost): the leaves come back as plank panels and work as pried
## doors (they slide by themselves while the store has power).
func board_up() -> void:
	if door_state != DOOR_SMASHED:
		return
	boarded = true
	door_state = DOOR_PRIED
	_board_look()
	_update_texts()


func _board_look() -> void:
	for leaf : Node3D in store.door_leaves:
		leaf.visible = true
		var size := Vector2(0.9, 2.1)
		var mid := Vector3(0, 1.2, 0)
		for c in leaf.get_children():
			if c is CollisionShape3D:
				(c as CollisionShape3D).disabled = false
				mid = (c as CollisionShape3D).position
				if (c as CollisionShape3D).shape is BoxShape3D:
					size = Vector2(((c as CollisionShape3D).shape as BoxShape3D).size.x, ((c as CollisionShape3D).shape as BoxShape3D).size.y)
			elif c is MeshInstance3D:
				(c as MeshInstance3D).visible = false
		if leaf.get_node_or_null(^"Boards") == null:
			var boards := _boards(size)
			boards.position = mid
			leaf.add_child(boards)


## A leaf made of whatever boards were at hand (WP-204: it was a plain brown sheet): two uprights, rough boards nailed across them,
## none quite level, chinks between. [param size]: the leaf's.
static func _boards(size: Vector2) -> Node3D:
	var out := Node3D.new()
	out.name = "Boards"
	var list := []
	var put := func(xf: Transform3D, old: float) -> void:
		list.append([xf, Color.WHITE, Color(1, 1, 1, old)])
	for sx : float in [-1.0, 1.0]:
		put.call(Transform3D(Basis(Vector3.BACK, PI * 0.5) * Basis.from_scale(Vector3(size.y, 0.6, 1.2)), Vector3(sx * (size.x * 0.5 - 0.07), 0, -0.022)), 0.55)
	var n := maxi(1, int(size.y / 0.17))
	for k in n:
		var tilt := 0.022 * sin(k * 4.3 + size.x) if k > 0 and k < n - 1 else 0.0
		put.call(Transform3D(Basis(Vector3.BACK, tilt) * Basis.from_scale(Vector3(size.x - 0.03 * (k % 2), 1.04 - 0.10 * absf(sin(k * 1.9)), 1.0)), Vector3(0.012 * sin(k * 3.1), -size.y * 0.5 + (k + 0.5) * size.y / n, 0.012 + 0.006 * (k % 2))),
			0.45 + 0.35 * absf(sin(k * 2.7)))
	StreetKit._copies(out, "Board", StreetKit.part_mesh("plank_nailed"), list, 60.0, true, 0.0, Vector2.ZERO, false, 100.0)
	return out


func door_text() -> String:
	if door_state == DOOR_SMASHED or store.power_on or door_state == DOOR_PRIED:
		return ""
	return "Pry open / smash"


func _update_door(delta: float) -> void:
	if !store.power_on or door_state == DOOR_SMASHED:
		return
	var player := EntityRegistry.get_entities(&"player")
	var near := false
	if player.size() and player[0] is Node3D:
		near = store.to_global(Vector3(store.layout.door_x, 1, 0)).distance_to((player[0] as Node3D).global_position) < DOOR_RANGE
	_look_wait -= delta
	if _look_wait <= 0.0:
		_look_wait = 0.2
		_somebody = _living_customer()
	near = near or _somebody
	_dead_wait -= delta
	var dead : Node = null
	if !near and _dead_wait <= 0.0:
		_dead_wait = 0.4
		dead = _dead_customer(player[0] as Node3D if player.size() else null)
		if dead:
			_dead_wait = 12.0
	if near or dead:
		_door_close_wait = 2.0
		if _door_target < 1.0:
			_door_target = 1.0
			if store.brand and store.brand.get("chime"):
				Audio.play_sound_3d(store.brand.chime).global_position = store.global_position
			_noise(store.global_position, 10.0, 0.5, NoiseEvent.Type.DOOR)   # the chime
			get_tree().call_group(&"shop_bell", &"on_shop_bell", store, dead)
	else:
		_door_close_wait -= delta
		if _door_close_wait <= 0.0:
			_door_target = 0.0
	var f := move_toward(store.door_open, _door_target, delta * 2.5)
	if !is_equal_approx(f, store.door_open):
		store.set_door_open(f)
#endregion


#region Controls (breaker, generator)
## Whoever lives and walks up to the doors, from either side (WP-247: they opened for Zhen alone, so Auntie Hui and the porter of the first scene
## never got in and ran up and down before the glass).
func _living_customer() -> bool:
	var at := store.to_global(Vector3(store.layout.door_x, 0.5, 0.0))
	for who : StringName in [&"survivor", &"penglai"]:
		for e in EntityRegistry.get_in_radius(who, at, 2.0):
			if !e.get("is_dead") and e.get("is_moving") == true:
				return true
	return false


## The doors open for whoever stands before them: for one of the dead too, when somebody is inside to be found (WP-215). Not where people live
## behind them (a claimed outpost).
func _dead_customer(p: Node3D) -> Node:
	if p == null or !store.has_customer(p) or store.is_safe():
		return null
	for e in EntityRegistry.get_in_radius(&"infected", store.to_global(Vector3(store.layout.door_x, 0.5, 0.6)), 1.7):
		if !e.get("is_dead"):
			return e
	return null


func _build_controls() -> void:
	var l := store.layout
	if l == null:
		return
	var hw := l.width * 0.5
	var d := l.depth
	breaker = _control("Breaker", "Breaker Box", Vector3(-hw + StoreBuilder.WALL_T + 0.08, 1.5, -d + StoreBuilder.WALL_T + 1.4), Vector3(0.12, 0.5, 0.4), "breaker_box", PI * 0.5)
	generator = _control("Generator", "Generator", Vector3(hw - StoreBuilder.WALL_T - 0.5, 0.35, -d + StoreBuilder.WALL_T + 0.4), Vector3(0.8, 0.7, 0.6), "up_generator", 0.0)


func _control(n: String, label: String, pos: Vector3, size: Vector3, look: String, yaw: float) -> StaticBody3D:
	var b := StoreControl.new()
	b.name = n
	b.power = self
	b.label = label
	b.collision_layer = StoreBuilder.CONTAINER_LAYER
	b.position = pos
	var mi := StreetKit.single(look, Color.WHITE, -0.4)
	mi.position.y = -size.y * 0.5
	mi.rotation.y = yaw
	mi.visibility_range_end = 80.0   # WP-190: in the back room, like the store's fixtures (InteriorCull)
	RangeFade.mark(mi, 4.0)
	b.add_child(mi)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	b.add_child(cs)
	b.add_child(load("res://framework/interaction/components/BasicInteraction.tscn").instantiate())
	store.add_child.call_deferred(b)   # the store may still be adding its own children
	return b


## Breaker: toggles. Generator: refuel (with a fuel can), then start / stop.
func control_interact(c: StoreControl, pic) -> void:
	if c == breaker:
		toggle_breaker()
		_hint(pic, "Breaker %s.%s" % ["on" if breaker_on else "off", "" if has_supply() or !breaker_on else " Nothing comes through: no grid, no generator."])
	elif c == generator:
		var inv := _inv(pic)
		if generator_running:
			set_generator(false)
			_hint(pic, "You stopped the generator (%.0f h of fuel left)." % fuel_hours)
		elif fuel_hours <= 0.0:
			if refuel(inv):
				_hint(pic, "You filled the generator (%.0f h). Start it with another press." % fuel_hours)
			else:
				_hint(pic, "The generator is dry. It needs a fuel can.")
		else:
			set_generator(true)
			_hint(pic, "The generator roars to life. Anything nearby will hear it.")
	_update_texts()


func control_text(c: StoreControl) -> String:
	if c == breaker:
		return "Breaker: switch %s" % ("off" if breaker_on else "on")
	if generator_running:
		return "Generator: stop (%.0f h fuel)" % fuel_hours
	return "Generator: start (%.0f h fuel)" % fuel_hours if fuel_hours > 0.0 else "Generator: refuel"
#endregion


#region Helpers and save
func _update_texts() -> void:
	for n in [breaker, generator]:
		if n:
			(n as StoreControl).sync()
	for a in store.appliances():
		(a as StoreAppliance).sync()
	for leaf in store.door_leaves:
		if leaf is StoreDoorLeaf:
			(leaf as StoreDoorLeaf).sync()


func _appliance(kind: StringName) -> Node3D:
	for a in store.appliances():
		if a.kind == kind:
			return a
	return store


func _noise(pos: Vector3, radius: float, loudness: float, type: NoiseEvent.Type) -> void:
	if is_inside_tree():
		NoiseSystem.emit_noise(pos, radius, loudness, type, store)


static func _inv(pic) -> InventoryPD:
	var p = pic.get_parent() if pic else null
	return p.get("inventory_data") as InventoryPD if p else null


static func _take(inv: InventoryPD, id: StringName) -> bool:
	for i in inv.inventory_slots.size():
		var s : InventorySlotPD = inv.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			s.quantity -= 1
			if s.quantity <= 0:
				inv.inventory_slots[i] = null
			inv.inventory_updated.emit(inv)
			return true
	return false


func _hint(pic, text: String) -> void:
	if pic and pic.has_method("send_hint"):
		pic.send_hint(null, text)


func get_save_key() -> String:
	return "store_power/" + (store.layout.store_id if store and store.layout else String(name))


func get_save_priority() -> int:
	return 0


func get_save_data() -> Variant:
	return {"breaker": breaker_on, "fuel": fuel_hours, "running": generator_running, "unpowered": hours_unpowered,
		"door": door_state, "boarded": boarded, "cups": coffee_cups, "map_printed": kiosk.map_printed if kiosk else false, "pass_printed": kiosk.pass_printed if kiosk else false, "mw_item": String(microwave_item), "mw_left": microwave_left, "mw_ready": String(microwave_ready)}


func apply_save_data(data: Variant) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	breaker_on = bool(data.get("breaker", true))
	fuel_hours = float(data.get("fuel", 0.0))
	generator_running = bool(data.get("running", false))
	hours_unpowered = float(data.get("unpowered", 0.0))
	coffee_cups = int(data.get("cups", 6))
	if kiosk:
		kiosk.map_printed = bool(data.get("map_printed", false))
		kiosk.pass_printed = bool(data.get("pass_printed", false))
	microwave_item = StringName(data.get("mw_item", ""))
	microwave_left = float(data.get("mw_left", 0.0))
	microwave_ready = StringName(data.get("mw_ready", ""))
	var ds := int(data.get("door", DOOR_STUCK))
	if ds != door_state and ds == DOOR_PRIED:
		store.set_door_open(1.0)
	elif ds == DOOR_SMASHED and door_state != DOOR_SMASHED:
		store.set_door_open(1.0)
		for leaf in store.door_leaves:
			(leaf as Node3D).visible = false
			for c in leaf.get_children():
				if c is CollisionShape3D:
					(c as CollisionShape3D).disabled = true
	door_state = ds
	boarded = bool(data.get("boarded", false))
	if boarded:
		_board_look()
	refresh()


func reset_save_data() -> void:
	breaker_on = true
	fuel_hours = 0.0
	generator_running = false
	hours_unpowered = 0.0
	coffee_cups = 6
	boarded = false
	microwave_item = &""
	microwave_ready = &""
	if kiosk:
		kiosk.map_printed = false
		kiosk.pass_printed = false
	refresh()
#endregion


## Sleep (WP-044): fuel burns and the fridges warm up over the skipped hours (no noise is replayed).
func on_time_skip(hours: float, _real_seconds: float) -> void:
	if GameTime.running(get_tree()):
		advance(hours, 0.0)
