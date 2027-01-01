extends Node
## Vehicles autoload (WP-065 stage 2, D-159): vehicles go where they are driven, across regions.
## - A region builds its own vehicles (DrivableCar). A vehicle's id is its [member DrivableCar.vehicle_id], or
##   "<region>/<node name>" for one a region placed.
## - Driving one out of a region (Travel, by car) records it: the region it went to and the connector it
##   arrived at. A record then decides where the vehicle is: in the region left it is stowed (hidden, no
##   collision, not saved by the scene); in the region reached it is parked by the arrival, beside the player.
## - Stand-ins: Keelung and Tamsui place "the car Zhen came in" ([member DrivableCar.stand_in]) for a player
##   who arrives with nothing recorded (a direct load). A vehicle that arrives takes the stand-in's place: the
##   stand-in itself if it has the same body, else the new vehicle parks where it stood and it is stowed.
## - In its region a recorded vehicle is placed from its record (position and heading, saved with the game,
##   provider "vehicles"); vehicles never driven out stay with the scene's own state.

const SAVE_KEY := "vehicles"
## Parking spots tried beside an arrival connector, in its frame (x right, z behind the player).
const PARKING := [Vector2(4.0, 1.0), Vector2(-4.0, 1.0), Vector2(4.0, 6.0), Vector2(-4.0, 6.0), Vector2(0.0, 8.0),
	Vector2(4.0, -5.0), Vector2(-4.0, -5.0), Vector2(8.0, 2.0), Vector2(-8.0, 2.0), Vector2(0.0, -9.0)]

## id -> {"region": String, "kind": String, "arrival": String, "pos": [x, y, z] (empty until parked), "rot": float,
##   "fuel": float (WP-058), "boot": [[slot index, item id, quantity, charge], ...] (WP-059)}
var records : Dictionary = {}
## The last sync's outcome per vehicle id ("parked", "adopted", "spawned", "placed", "stowed"), for tests.
var last_sync : Dictionary = {}
var _syncing := false
## Emitted after the vehicles of a region were placed.
signal synced(region_id: StringName)


func _ready() -> void:
	CogitoSceneManager.register_save_provider(self)
	CogitoSceneManager.scene_changed.connect(func(_s): _sync_later())
	CogitoSceneManager.game_loaded.connect(_on_game_loaded)
	CogitoSceneManager.new_game_started.connect(func(): records.clear())


## The id of [param car]: its vehicle_id, or "<region>/<node name>" (set on it the first time).
func id_of(car: DrivableCar) -> StringName:
	if car.vehicle_id == &"":
		car.vehicle_id = StringName("%s/%s" % [RegionManager.current_id, car.name])
	return car.vehicle_id


## [param car] is driven out to [param region], arriving at [param connector].
func depart(car: DrivableCar, region: StringName, connector: StringName) -> void:
	records[id_of(car)] = {"region": String(region), "kind": String(car.body_kind), "arrival": String(connector), "pos": [], "rot": 0.0, "fuel": car.fuel, "engine": car.engine, "flats": car.flats.duplicate(), "boot": boot_data(car)}


## WP-059 (D-185): the boot's contents as plain data: [[slot index, item id, quantity, charge], ...].
static func boot_data(car: DrivableCar) -> Array:
	var out := []
	if car == null or car.boot == null or car.boot.inventory_data == null:
		return out
	var slots : Array = car.boot.inventory_data.inventory_slots
	for i in slots.size():
		var sl = slots[i]
		if sl == null or sl.inventory_item == null:
			continue
		var d := EFTItemData.of(sl.inventory_item)
		if d == null:
			continue
		var charge = sl.inventory_item.get("charge_current")
		out.append([i, String(d.id), int(sl.quantity), float(charge) if charge != null else -1.0])
	return out


## WP-059: a recorded car's boot keeps its record current as things go in and out (leaving the region on foot
## and coming back finds what was left in it).
func _follow_boot(id: StringName, car: DrivableCar) -> void:
	if car.boot == null or car.boot.inventory_data == null:
		return
	var inv : InventoryPD = car.boot.inventory_data
	if inv.has_meta(&"boot_follow"):
		return
	inv.set_meta(&"boot_follow", true)
	inv.inventory_updated.connect(func(_i):
		if records.has(id) and is_instance_valid(car):
			records[id].boot = boot_data(car))


## WP-059: fills [param car]'s boot from [param data] (boot_data's form); what was in it goes.
static func apply_boot(car: DrivableCar, data: Array) -> void:
	if car == null or car.boot == null:
		return
	var inv : InventoryPD = car.boot.inventory_data
	for i in inv.inventory_slots.size():
		inv.inventory_slots[i] = null
	for e in data:
		var i := int(e[0])
		var slot := ItemDatabase.make_slot(StringName(e[1]), int(e[2]))
		if slot == null or i < 0 or i >= inv.inventory_slots.size():
			continue
		if float(e[3]) >= 0.0 and slot.inventory_item.get("charge_current") != null:
			slot.inventory_item.set("charge_current", float(e[3]))
		inv.inventory_slots[i] = slot
	inv.inventory_updated.emit(inv)


## The vehicles in the current scene (stowed ones included).
func in_scene() -> Array[DrivableCar]:
	var out : Array[DrivableCar] = []
	var cs := get_tree().current_scene
	if cs:
		for n in cs.find_children("*", "DrivableCar", true, false):
			out.append(n as DrivableCar)
	return out


## The vehicle with id [param id] in the current scene, or null.
func find(id: StringName) -> DrivableCar:
	for c in in_scene():
		if c.vehicle_id == id or (c.vehicle_id == &"" and StringName("%s/%s" % [RegionManager.current_id, c.name]) == id):
			return c
	return null


func _sync_later() -> void:
	if _syncing:
		return
	_syncing = true
	# After the scene's own state and the move to the connector (a few physics frames: shape queries).
	for i in 3:
		await get_tree().physics_frame
	_syncing = false
	sync()
	_seat()


#region Saved at the wheel (WP-241)
## Who drives when the game is saved: {"id": the car's, "beside": [x, y, z] where he would get out, if anywhere}; {} on foot. A save made at the wheel set him down in
## the middle of the car: pushed out of it, he came to stand on its roof or fell through the ground.
var _driving := {}
## The player held still since the load, till the cars stand: [player, layer, mask]; [] nobody.
var _held := []


func _driver_now() -> Dictionary:
	for c in in_scene():
		if c.is_driving():
			var out := {"id": String(_implicit_id(c)), "beside": []}
			var spot := c.free_exit()
			if spot != Vector3.INF:
				out.beside = [spot.x, spot.y, spot.z]
			return out
	return {}


func _on_game_loaded(_slot: String) -> void:
	_held = []
	var p := get_tree().get_first_node_in_group(&"Player") as CharacterBody3D
	if p and !p.has_meta(&"in_vehicle") and (!_driving.is_empty() or _car_round(p) != null):
		_held = [p, p.collision_layer, p.collision_mask]
		p.collision_layer = 0
		p.collision_mask = 0
		p.set_physics_process(false)
	_sync_later()


## The car whose body [param p] is in the middle of (a save made at the wheel before WP-241).
func _car_round(p: Node3D) -> DrivableCar:
	for c in in_scene():
		if c.stowed:
			continue
		var size : Vector3 = DrivableCar.BODIES.get(c.body_kind, DrivableCar.BODIES[&"sedan"])["size"]
		var at := c.global_transform.affine_inverse() * p.global_position
		if absf(at.x) < size.x * 0.5 and absf(at.z) < size.z * 0.5 and at.y > -0.8 and at.y < size.y:
			return c
	return null


## Back to the wheel, or beside the car when that cannot be.
func _seat() -> void:
	if _held.is_empty():
		return
	var p = _held[0]
	var layers := [_held[1], _held[2]]
	_held = []
	var was := _driving
	_driving = {}
	if !is_instance_valid(p):
		return
	p.collision_layer = layers[0]
	p.collision_mask = layers[1]
	p.set_physics_process(true)
	var car := find(StringName(was.id)) if !was.is_empty() else null
	if car == null or car.stowed:
		car = _car_round(p)
	if car and car.enter(p):
		return
	if (was.get("beside", []) as Array).size() == 3:
		p.global_position = Vector3(was.beside[0], was.beside[1], was.beside[2])
		p.velocity = Vector3.ZERO
#endregion


## Places the current region's vehicles from the records (see the class description).
func sync() -> void:
	last_sync.clear()
	var region := String(RegionManager.current_id)
	if region == "":
		return
	var cars := in_scene()
	# Vehicles that have gone elsewhere are stowed.
	for c in cars:
		var r = records.get(_implicit_id(c))
		if r and r.region != region:
			c.stow()
			last_sync[_implicit_id(c)] = "stowed"
	var here := []
	for id in records:
		if records[id].region == region:
			here.append(id)
	var free_stand_ins : Array[DrivableCar] = []
	for c in cars:
		if c.stand_in and !records.has(_implicit_id(c)):
			free_stand_ins.append(c)
	for id in here:
		var r : Dictionary = records[id]
		var car := find(StringName(id))
		var spot = null   # [position, yaw] when parked at a stand-in's place
		if car:
			car.unstow()
			last_sync[id] = "placed"
		else:
			var same := free_stand_ins.filter(func(s): return String(s.body_kind) == r.kind)
			if !same.is_empty():
				car = same[0]
				free_stand_ins.erase(car)
				car.vehicle_id = StringName(id)
				last_sync[id] = "adopted"
			else:
				if !free_stand_ins.is_empty():
					var s : DrivableCar = free_stand_ins.pop_front()
					spot = [s.global_position, s.global_rotation.y]
					s.stow()
				car = _spawn(StringName(id), StringName(r.kind))
				last_sync[id] = "spawned"
		if r.has("boot"):
			apply_boot(car, r.boot)   # WP-059: the boot's contents go where the car goes
		_follow_boot(StringName(id), car)
		if r.has("fuel"):
			car.fuel = float(r.fuel)
		if r.has("engine"):
			car.engine = float(r.engine)
			car.flats = (r.flats as Array).duplicate()
			car._apply_damage_look()
		if (r.pos as Array).size() == 3:
			_put(car, Vector3(r.pos[0], r.pos[1], r.pos[2]), float(r.rot))
		elif spot != null:
			_put(car, spot[0], spot[1])
		elif last_sync[id] != "adopted":
			var at = park(StringName(r.arrival), car)
			if at != null:
				_put(car, at[0], at[1])
				last_sync[id] = "parked" if last_sync[id] == "placed" else last_sync[id]
		r.pos = [car.global_position.x, car.global_position.y, car.global_position.z]
		r.rot = car.global_rotation.y
	# A vehicle arrived: the stand-ins it did not replace go.
	if !here.is_empty():
		for s in free_stand_ins:
			s.stow()
	synced.emit(RegionManager.current_id)


func _implicit_id(c: DrivableCar) -> StringName:
	return c.vehicle_id if c.vehicle_id != &"" else StringName("%s/%s" % [RegionManager.current_id, c.name])


func _spawn(id: StringName, kind: StringName) -> DrivableCar:
	var car := DrivableCar.new()
	car.name = "Vehicle_" + String(id).replace("/", "_")
	car.body_kind = kind
	car.vehicle_id = id
	get_tree().current_scene.add_child(car)
	car.remove_from_group("save_object_state")   # not in the scene file: its record places it
	return car


func _put(car: DrivableCar, at: Vector3, yaw: float) -> void:
	car.global_position = at
	car.global_rotation = Vector3(0, yaw, 0)
	car.linear_velocity = Vector3.ZERO
	car.angular_velocity = Vector3.ZERO


## A free spot for [param car] beside connector [param connector] of the current scene: [position, yaw], or
## null. The car faces the way the player arrives facing.
func park(connector: StringName, car: DrivableCar) -> Variant:
	var cs := get_tree().current_scene
	var mark : Node3D = null
	for n in cs.get("connectors") if cs and "connectors" in cs else []:
		if n and n.name == connector:
			mark = n
	if mark == null:
		return null
	var basis := mark.global_transform.basis
	var right := basis.x.normalized()
	var back := basis.z.normalized()
	var yaw := atan2(-back.x, -back.z)   # the car's front (+Z) along the player's facing (-Z)
	var size : Vector3 = DrivableCar.BODIES.get(car.body_kind, DrivableCar.BODIES[&"sedan"])["size"]
	var box := BoxShape3D.new()
	box.size = size + Vector3(0.6, 0.0, 0.8)
	var space := car.get_world_3d().direct_space_state
	var player := get_tree().get_first_node_in_group(&"Player") as CollisionObject3D
	var ex : Array[RID] = [car.get_rid()]
	if player:
		ex.append(player.get_rid())
	for o in PARKING:
		var at := mark.global_position + right * (o as Vector2).x + back * (o as Vector2).y
		var down := PhysicsRayQueryParameters3D.create(at + Vector3(0, 3.0, 0), at + Vector3(0, -6.0, 0), 1, ex)
		var hit := space.intersect_ray(down)
		if hit.is_empty() or (hit.normal as Vector3).y < 0.9:
			continue
		var ground : Vector3 = hit.position
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = box
		q.transform = Transform3D(Basis(Vector3.UP, yaw), ground + Vector3(0, size.y * 0.5 + 0.25, 0))
		q.collision_mask = 1 | 2 | 4 | 8
		q.exclude = ex
		if space.intersect_shape(q, 1).is_empty():
			return [ground + Vector3(0, 0.6, 0), yaw]
	return null


#region Save provider
func get_save_key() -> String:
	return SAVE_KEY


func get_save_data() -> Variant:
	# The recorded vehicles in this region, where they stand now.
	var region := String(RegionManager.current_id)
	for id in records:
		if records[id].region == region:
			var c := find(StringName(id))
			if c and !c.stowed:
				records[id].pos = [c.global_position.x, c.global_position.y, c.global_position.z]
				records[id].rot = c.global_rotation.y
				records[id].fuel = c.fuel
				records[id].engine = c.engine
				records[id].flats = c.flats.duplicate()
				records[id].boot = boot_data(c)
	var out := records.duplicate(true)
	var driving := _driver_now()
	if !driving.is_empty():
		out["_driving"] = driving
	return out


func apply_save_data(data: Variant) -> void:
	records = (data as Dictionary).duplicate(true) if typeof(data) == TYPE_DICTIONARY else {}
	_driving = records.get("_driving", {})
	records.erase("_driving")


func reset_save_data() -> void:
	records.clear()
	_driving = {}
#endregion
