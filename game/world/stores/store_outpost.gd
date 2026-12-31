class_name StoreOutpost
extends SafehouseBed
## A store claimed as an outpost (WP-118 stage 1, D-162). A logbook on the store's counter.
## - Before: "Claim this store as an outpost". It needs no infected inside, the power on (StorePower) and the
##   front secure (its doors whole, or the smashed front boarded up: 2 wood planks, offered here when they are
##   the only thing missing). Interacting says what is missing, boards the front, or claims the store.
## - After (flag "outpost_<store id>", saved with the game): a safe zone over the store's floor and back room (no
##   spawns, the player counts as safe), and the logbook works as a safehouse bed: F rests and saves, E sleeps.
##   A FamiWay's seating rests better: sleep there gives a quarter more rest.
## Not in the "safehouse_bed" group (the safehouse's bed is the one).
## WP-118 stage 2 (D-163): a claimed outpost also has a route map on the counter (fast travel: OutpostTravel)
## and a storage locker in the back room that shares the safehouse storage chest's contents (one inventory:
## what goes in at one is there at the other). Both are built with the store (containers made later are not
## known to the HUD, KI-029) and appear when it is claimed.

signal claimed(store_id: String)

const FLAG_PREFIX := "outpost_"
const PLANKS := &"wood_planks"
const PLANKS_NEEDED := 2
const SEATING_BONUS := 0.25
const CLAIM_TEXT := "Claim this store as an outpost"

var store : StoreInstance
var zone : SafeZone
var sign_label : Label3D
var map : RouteMap
var locker : LootContainer
const SAFEHOUSE_STORAGE := "safehouse/storage"


## Puts an outpost logbook on [param s]'s counter.
static func attach(s: StoreInstance) -> StoreOutpost:
	var o := StoreOutpost.new()
	o.name = "Outpost"
	o.store = s
	s.add_child(o)
	var r : Rect2 = s.areas.get(&"counter", Rect2(0, -3, 1, 1))
	# On the counter top (the counter is the area's sales-floor side; its top is at 1.0 m), toward one end, in front of
	# the register.
	o.position = Vector3(r.position.x + 0.18, 1.0, r.get_center().y + StoreBuilder.COUNTER.x * 0.3)   # at the customer's edge
	# Stage 2: the route map beside it; the locker against the middle of the back room's back wall (the stock
	# racks stand to its left, boxes and the generator to its right).
	o.map = RouteMap.new()
	o.map.name = "RouteMap"
	o.map.visible = false
	o.map.position = Vector3(0.0, 0.0, -0.55)
	o.add_child(o.map)
	var back : Rect2 = s.areas.get(&"back_room", Rect2())
	o.locker = (load("res://game/world/safehouse/storage_chest.tscn") as PackedScene).instantiate() as LootContainer
	o.locker.name = "OutpostLocker"
	o.locker.container_id = "outpost/%s/locker" % o.store_id()
	o.locker.position = Vector3(back.position.x + back.size.x * 0.5, 0.0, back.position.y + 0.4)
	s.add_child(o.locker)
	o._show_parts(false)
	return o


func _ready() -> void:
	add_to_group("interactable")
	add_to_group(&"store_outpost")
	var mi := StreetKit.single("binder_shop", Color.WHITE, -0.3)   # the shop's own shift log
	mi.rotation.y = PI * 0.5
	add_child(mi)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.5, 0.3, 0.5)
	cs.shape = bs
	cs.position = Vector3(0, 0.15, 0)
	add_child(cs)
	sign_label = Label3D.new()
	sign_label.text = "OUTPOST"
	sign_label.font_size = 72
	sign_label.pixel_size = 0.004
	sign_label.modulate = Color(0.95, 0.85, 0.3)
	sign_label.position = Vector3(0, 1.15, 0)
	sign_label.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sign_label.visible = false
	add_child(sign_label)
	var bi : Node = load("res://framework/interaction/components/BasicInteraction.tscn").instantiate()
	add_child(bi)
	interaction_nodes.append(bi)
	var alt := AltInteraction.new()
	alt.name = "SleepInteraction"
	add_child(alt)
	interaction_nodes.append(alt)
	_sync()
	_restore.call_deferred()
	CogitoSceneManager.scene_changed.connect(func(_s): _relink_later())
	CogitoSceneManager.game_loaded.connect(func(_slot): _relink_later())


func _relink_later() -> void:
	if !is_inside_tree():
		return
	await get_tree().process_frame
	if is_inside_tree():
		_restore()


func title() -> String:
	return store.brand.display_name if store and store.brand and store.brand.display_name != "" else store_id()


## Where fast travel puts Zhen: on the sales floor in front of the counter, facing it.
func arrival() -> Vector3:
	return store.to_global(Vector3(position.x - 1.3, 0.95, position.z))


func arrival_yaw() -> float:
	var f := store.global_transform.basis * Vector3(1, 0, 0)   # toward the counter (+x in the store's frame)
	return atan2(-f.x, -f.z)


## The map and the locker show (and work) once the store is claimed.
func _show_parts(on: bool) -> void:
	if map:
		map.visible = on
		map.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
		map.collision_layer = 3 if on else 0
		if map.is_inside_tree():
			map._sync()
	if locker:
		locker.visible = on
		locker.collision_layer = 1 if on else 0
		if on:
			locker.add_to_group("interactable")
		else:
			locker.remove_from_group("interactable")


## The locker shares the safehouse storage chest's inventory (after every load the scene state gave each its own).
func link_storage() -> void:
	if locker == null or !is_claimed():
		return
	for c in get_tree().get_nodes_in_group(&"player_storage"):
		if c is LootContainer and (c as LootContainer).get_container_id() == SAFEHOUSE_STORAGE:
			locker.inventory_data = (c as LootContainer).inventory_data
			return


func store_id() -> String:
	return store.layout.store_id if store and store.layout else String(name)


func is_claimed() -> bool:
	var mm := get_node_or_null(^"/root/MissionManager")
	return mm != null and bool(mm.get_flag(FLAG_PREFIX + store_id(), false))


func _power() -> StorePower:
	return store.get_node_or_null(^"Power") as StorePower if store else null


## The store's floor and back room in its own coordinates (x across, z inside negative).
func interior() -> AABB:
	var a : Rect2 = store.areas.get(&"sales_floor", Rect2())
	var b : Rect2 = store.areas.get(&"back_room", a)
	var r := a.merge(b)
	return AABB(Vector3(r.position.x, 0.0, r.position.y), Vector3(r.size.x, 3.2, r.size.y))


## Living infected inside the store.
func infected_inside() -> int:
	var box := interior().grow(0.3)
	var n := 0
	for inf in EntityRegistry.get_entities(&"infected"):
		if inf is Node3D and !inf.get("is_dead") and box.has_point(store.to_local((inf as Node3D).global_position)):
			n += 1
	return n


func front_secure() -> bool:
	var p := _power()
	return p == null or p.door_state != StorePower.DOOR_SMASHED


## What the claim still needs, in words (empty: it can be claimed).
func missing() -> PackedStringArray:
	var out := PackedStringArray()
	var n := infected_inside()
	if n > 0:
		out.append("%d infected inside" % n)
	if !store.power_on:
		out.append("the power on")
	if !front_secure():
		out.append("the smashed front boarded up (%d wood planks)" % PLANKS_NEEDED)
	return out


func interact(pic) -> void:
	if is_claimed():
		super(pic)
		return
	var need := missing()
	if need.is_empty():
		claim()
		_say(pic, "The store is yours: an outpost. Rest and save at the counter; nothing gets in while the doors hold.")
		return
	if need.size() == 1 and !front_secure() and StoryKit.count(get_tree(), PLANKS) >= PLANKS_NEEDED:
		StoryKit.take(get_tree(), PLANKS, PLANKS_NEEDED)
		_power().board_up()
		_say(pic, "You board up the smashed front. The doors still slide, heavy with planks.")
		_sync()
		return
	_say(pic, "Not yet. To hold this store you need: %s." % ", ".join(need))


func claim() -> void:
	var mm := get_node_or_null(^"/root/MissionManager")
	if mm:
		mm.set_flag(FLAG_PREFIX + store_id(), true)
	_apply_claimed()
	claimed.emit(store_id())


func _restore() -> void:
	if is_claimed():
		_apply_claimed()
	else:
		_show_parts(false)   # after the locker's own _ready (it joins "interactable" there)


func _apply_claimed() -> void:
	if zone == null:
		zone = SafeZone.new()
		zone.name = "OutpostZone"
		zone.zone_name = "Outpost"
		var box := interior()
		zone.size = box.size
		zone.position = box.get_center() - position   # in the store's frame (this node sits on the counter)
		zone.position.y = box.get_center().y - position.y
		add_child(zone)
	sign_label.visible = true
	_show_parts(true)
	link_storage()
	_sync()


func _sync() -> void:
	var c := is_claimed()
	interaction_text = "Rest (save game)" if c else CLAIM_TEXT
	alt_text = "Sleep" if c else ""
	object_state_updated.emit(interaction_text)


func _say(pic, text: String) -> void:
	if pic and pic.has_method("send_hint"):
		pic.send_hint(null, text)
	else:
		StoryKit.hint(get_tree(), text)


## Sleeping here; a FamiWay's seating rests better.
func sleep(hours: float, pic = null) -> Dictionary:
	if !is_claimed():
		return {"ok": false, "reason": "This store is not an outpost yet.", "hours": 0.0, "saved": false}
	var r := super(hours, pic)
	if r.ok and has_seating():
		var p := CogitoSceneManager._current_player_node
		var f = p.get_node_or_null("Fatigue") if p else null
		if f and f.has_method("rest"):
			f.rest(hours * SEATING_BONUS)
	return r


func has_seating() -> bool:
	return store and store.brand and String(store.brand.id).begins_with("famiway") and store.areas.has(&"seating") and (store.areas[&"seating"] as Rect2).size.x > 0.5
