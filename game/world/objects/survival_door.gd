extends CogitoDoor
class_name SurvivalDoor
## A door for survival play (WP-010, D-065), on the COGITO door (same save keys plus a few):
## - locked doors open with their key, or are forced with a pry tool (item tag "pry": crowbar), loudly;
## - the player nails planks across a closed door (up to [member max_barricade], item "wood_planks") and
##   pulls them off again (the plank comes back); a barricaded door does not open from either side;
## - health (door + planks) through a [Damageable]: infected (and the player's weapons) can break it;
##   planks go first; at zero the door is broken: open for good, no collision, path open;
## - every action makes noise (NoiseSystem); state is saved (open, locked, barricade, health, broken).
## Primary interaction (F) is the COGITO door's (open / close / unlock), or "Remove plank" on a
## barricaded door; the alternative interaction (E, [DoorActionInteraction]) nails a plank or forces a
## locked door.

signal barricade_changed(level: int)
signal forced_open
signal broken

const PLANK_ID := &"wood_planks"
const PRY_TAG := &"pry"

## False: infected cannot break it and it takes no damage (the safehouse flat door).
@export var breakable := true
## False: a pry tool cannot force it (the bolted safehouse door).
@export var forceable := true
@export var max_door_health := 120.0
## Health each plank adds; planks are lost first.
@export var plank_health := 60.0
@export var max_barricade := 3
@export var force_noise_radius := 16.0
@export var hit_noise_radius := 14.0
@export var plank_noise_radius := 10.0

## Saved with the COGITO keys (CogitoSceneState sets these by name, then calls set_state()).
var barricade_level := 0
var is_broken := false
var door_health := 120.0
## Text of the alternative interaction ("" = none right now).
var alt_text := ""
var health : CogitoHealthAttribute
var damageable : Damageable
var _planks : Node3D
var _syncing := false


func _ready() -> void:
	super()
	add_to_group(&"survival_door")
	door_health = max_door_health
	health = CogitoHealthAttribute.new()
	health.name = "DoorHealth"
	health.attribute_name = "health"
	health.value_max = max_door_health
	health.value_start = max_door_health
	add_child(health)
	damageable = Damageable.new()
	damageable.name = "Damageable"
	add_child(damageable)
	damageable.damage_filter = func(_i): return 1.0 if breakable and !is_broken else 0.0
	damageable.damaged.connect(_on_damaged)
	damageable.died.connect(func(_i): _break())
	_planks = Node3D.new()
	_planks.name = "Planks"
	add_child(_planks)
	_refresh()


#region Queries
func is_barricaded() -> bool:
	return barricade_level > 0 and !is_broken


func total_health() -> float:
	return health.value_current if health else door_health


static func pry_tool_of(inv) -> InventorySlotPD:
	if inv == null:
		return null
	for s in inv.inventory_slots:
		if s and s.inventory_item and EFTItemData.of(s.inventory_item) and PRY_TAG in EFTItemData.of(s.inventory_item).tags:
			return s
	return null


static func _inventory_of(interactor) -> InventoryPD:
	var p = interactor.get("player") if interactor else null
	if p == null and interactor:
		p = interactor.get_parent()
	return p.get("inventory_data") as InventoryPD if p else null
#endregion


#region Interaction
func interact(interactor: Node3D) -> void:
	if is_broken:
		_hint(interactor, "The door is smashed.")
		return
	if is_barricaded():
		remove_plank(interactor)
		return
	super(interactor)


## E: nail a plank across a closed door, or force a locked one with a pry tool.
func interact_alt(interactor) -> void:
	if is_broken:
		return
	var inv := _inventory_of(interactor)
	if is_locked and !is_barricaded():
		if !forceable:
			_hint(interactor, "It will not give.")
			return
		if pry_tool_of(inv) == null:
			_hint(interactor, "It is locked. A crowbar could force it.")
			return
		force_open(interactor)
		return
	if is_open:
		_hint(interactor, "Close the door first.")
		return
	if barricade_level >= max_barricade:
		_hint(interactor, "It cannot take more planks.")
		return
	if inv == null or !_take_item(inv, PLANK_ID):
		_hint(interactor, "You need planks to barricade it.")
		return
	add_plank()
	_hint(interactor, "You nailed a plank across the door (%d/%d)." % [barricade_level, max_barricade])


## Adds a plank (no item check: tests, scripted scenes).
func add_plank() -> bool:
	if is_broken or is_open or barricade_level >= max_barricade:
		return false
	barricade_level += 1
	health.value_max += plank_health
	health.set_attribute(health.value_current + plank_health, health.value_max)
	_noise(plank_noise_radius, 0.6)
	barricade_changed.emit(barricade_level)
	_refresh()
	return true


## Pulls one plank off; the player gets it back.
func remove_plank(interactor = null) -> bool:
	if !is_barricaded():
		return false
	barricade_level -= 1
	var over := health.value_current - (max_door_health + barricade_level * plank_health)
	health.value_max = max_door_health + barricade_level * plank_health
	health.set_attribute(health.value_current - maxf(over, 0.0), health.value_max)
	var inv := _inventory_of(interactor)
	if inv and !inv.pick_up_slot_data(ItemDatabase.make_slot(PLANK_ID, 1)):
		StoryKit.put_down(get_tree(), PLANK_ID, 1)
	_noise(plank_noise_radius * 0.6, 0.4)
	barricade_changed.emit(barricade_level)
	if interactor:
		_hint(interactor, "You pulled a plank off." if barricade_level > 0 else "You pulled the last plank off.")
	_refresh()
	return true


## Forces a locked door open with a pry tool: unlocked, opened, damaged, loud.
func force_open(interactor = null) -> void:
	is_locked = false
	if breakable and health.value_current > 1.0:
		health.subtract(minf(max_door_health * 0.25, health.value_current - 1.0))
	_noise(force_noise_radius, 0.9)
	open_door(interactor if interactor is Node3D else self)
	forced_open.emit()
	if interactor:
		_hint(interactor, "You forced the door open. That was loud.")
	_refresh()


func open_door(interactor: Node3D = null) -> void:
	if is_barricaded():
		return
	super(interactor if interactor else self)


func close_door(interactor: Node3D = null) -> void:
	if is_broken:
		return
	super(interactor)
#endregion


#region Damage
func _on_damaged(info: DamageInfo) -> void:
	_noise(hit_noise_radius, 0.8)
	var lost := 0
	while barricade_level > 0 and health.value_current <= max_door_health + (barricade_level - 1) * plank_health:
		barricade_level -= 1
		lost += 1
	if lost > 0:
		health.value_max = max_door_health + barricade_level * plank_health
		barricade_changed.emit(barricade_level)
	_refresh()


func _break() -> void:
	if is_broken:
		return
	is_broken = true
	barricade_level = 0
	is_locked = false
	_noise(force_noise_radius, 1.0)
	if !is_open:
		is_open = true
		door_state_changed.emit(true)
	broken.emit()
	_refresh()
#endregion


#region State and visuals
func set_state() -> void:
	super()
	if health == null:
		return
	health.value_max = max_door_health + barricade_level * plank_health
	health.set_attribute(clampf(door_health, 0.0, health.value_max), health.value_max)
	damageable.is_dead = is_broken
	_refresh()


func save() -> Dictionary:
	var d : Dictionary = super()
	d["barricade_level"] = barricade_level
	d["is_broken"] = is_broken
	d["door_health"] = health.value_current if health else door_health
	return d


func _refresh() -> void:
	if health:
		door_health = health.value_current
	for c in get_children():
		if c is CollisionShape3D:
			(c as CollisionShape3D).disabled = is_broken
		elif c is MeshInstance3D:
			(c as MeshInstance3D).visible = !is_broken
	_build_planks()
	if is_broken:
		interaction_text = ""
		alt_text = ""
		for n in interaction_nodes:
			n.is_disabled = true
	else:
		for n in interaction_nodes:
			n.is_disabled = false
		if is_barricaded():
			interaction_text = "Remove plank"
		elif is_open:
			interaction_text = interaction_text_when_open
		elif is_locked:
			interaction_text = interaction_text_when_locked
		else:
			interaction_text = interaction_text_when_closed
		if is_locked and !is_barricaded():
			alt_text = "Force open" if forceable else ""
		elif !is_open and barricade_level < max_barricade:
			alt_text = "Barricade"
		else:
			alt_text = ""
	object_state_updated.emit(interaction_text)


func _build_planks() -> void:
	if _planks == null:
		return
	for c in _planks.get_children():
		_planks.remove_child(c)
		c.queue_free()
	if barricade_level <= 0 or is_broken:
		return
	var width := 1.0
	var height := 2.1
	for c in get_children():
		if c is CollisionShape3D and (c as CollisionShape3D).shape is BoxShape3D:
			var sz := ((c as CollisionShape3D).shape as BoxShape3D).size
			width = sz.z + 0.04
			height = sz.y + 0.02
	for i in barricade_level:
		var mi := StreetKit.single("plank_nailed", Color.WHITE, -0.7)   # a board along x: turned along the door, its nails outward
		mi.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(8.0 if i % 2 == 0 else -8.0)) * Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(width + 0.3, 1.0, 1.2)),
			Vector3(0.06, height * (0.3 + 0.22 * i), width * 0.5))
		_planks.add_child(mi)
#endregion


func _noise(radius: float, loudness: float) -> void:
	if is_inside_tree():
		NoiseSystem.emit_noise(global_position + Vector3(0, 1.0, 0), radius, loudness, NoiseEvent.Type.DOOR, self)


func _take_item(inv: InventoryPD, id: StringName) -> bool:
	for i in inv.inventory_slots.size():
		var s : InventorySlotPD = inv.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			s.quantity -= 1
			if s.quantity <= 0:
				inv.inventory_slots[i] = null
			inv.inventory_updated.emit(inv)
			return true
	return false


func _hint(interactor, text: String) -> void:
	if interactor and interactor.has_method("send_hint"):
		interactor.send_hint(null, text)
