class_name Throwing
extends Node3D
## Throwing for the EFT player (WP-111, D-072). Hold `throw` (G) to aim: a dotted arc shows where the
## selected throwable will land; release to throw one. The throwable is a simulated point under
## THROW_GRAVITY, stepped with Aim.cast segments like the slingshot's projectiles (no physics bodies);
## the preview and the throw use the same simulation, so it lands where previewed. On landing:
## ThrowableItemPD.Kind decides (noise, firecrackers, a butane canister, a fire). The selection is the
## item last "used" from the inventory, else the first throwable carried.

signal thrown(item_id: StringName, velocity: Vector3)
signal landed(item_id: StringName, position: Vector3)

const THROW_GRAVITY := 9.8
const STEP := 1.0 / 30.0
const MAX_TIME := 4.0
const PREVIEW_DOTS := 28

var player : Node3D
var camera : Node3D
var selected : StringName = &""
var aiming := false
## In flight: {id, pos, vel, t, node}.
var flying : Array = []
var _dots : MultiMeshInstance3D


func _ready() -> void:
	player = get_parent() as Node3D
	camera = player.get_node_or_null(^"Neck/Head/Eyes/Camera") as Node3D
	_dots = MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var s := SphereMesh.new()
	s.radius = 0.04
	s.height = 0.08
	s.radial_segments = 6
	s.rings = 3
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1, 1, 1, 0.8)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	s.material = m
	mm.mesh = s
	mm.instance_count = PREVIEW_DOTS
	_dots.multimesh = mm
	_dots.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_dots.top_level = true
	_dots.visible = false
	add_child(_dots)


#region Selection
func select(id: StringName) -> void:
	selected = id
	var it := ItemDatabase.get_item(id)
	_hint("%s ready: hold G to aim, release to throw." % (it.name if it else String(id)))


## The throwable that G would throw now ("" if none carried).
func current() -> StringName:
	if selected != &"" and _count(selected) > 0:
		return selected
	for s in _inv().inventory_slots if _inv() else []:
		if s and s.inventory_item is ThrowableItemPD and EFTItemData.of(s.inventory_item):
			return EFTItemData.of(s.inventory_item).id
	return &""


func _inv() -> InventoryPD:
	return player.get("inventory_data") as InventoryPD if player else null


func _count(id: StringName) -> int:
	var inv := _inv()
	var n := 0
	if inv:
		for s in inv.inventory_slots:
			if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
				n += s.quantity
	return n
#endregion


#region Aim and throw
func _process(_delta: float) -> void:
	if !is_instance_valid(player) or bool(player.get("is_showing_ui")) or get_tree().paused:
		if aiming:
			cancel()
		return
	if Input.is_action_just_pressed(&"throw"):
		begin_aim()
	elif aiming and Input.is_action_just_released(&"throw"):
		release()
	if aiming:
		_update_preview()


func begin_aim() -> bool:
	if current() == &"":
		_hint("Nothing to throw.")
		return false
	aiming = true
	_dots.visible = true
	_update_preview()
	return true


func cancel() -> void:
	aiming = false
	_dots.visible = false


## Start point and velocity of a throw from the current view.
func launch() -> Array:
	var it := ItemDatabase.get_item(current()) as ThrowableItemPD
	var speed := it.throw_speed if it else 12.0
	var basis := camera.global_transform.basis if camera else player.global_transform.basis
	var dir := (-basis.z + Vector3(0, 0.12, 0)).normalized()   # a little loft
	var from := (camera.global_position if camera else player.global_position + Vector3(0, 1.5, 0)) + dir * 0.4 - basis.x * 0.15
	return [from, dir * speed]


## The arc from [param from] with [param vel]: points every STEP until it hits something (or MAX_TIME).
## Returns {points, hit, position, collider}.
func simulate(from: Vector3, vel: Vector3) -> Dictionary:
	var space := get_world_3d().direct_space_state
	var ex : Array[RID] = []
	if player is CollisionObject3D:
		ex.append(player.get_rid())
	var pts : Array[Vector3] = [from]
	var pos := from
	var t := 0.0
	while t < MAX_TIME:
		var v2 := vel + Vector3(0, -THROW_GRAVITY * STEP, 0)
		var to := pos + (vel + v2) * 0.5 * STEP
		var r := Aim.cast(space, pos, to, ex)
		pts.append(r.position)
		if r.hit:
			return {"points": pts, "hit": true, "position": r.position, "collider": r.collider}
		pos = to
		vel = v2
		t += STEP
	return {"points": pts, "hit": false, "position": pos, "collider": null}


func predicted_landing() -> Vector3:
	var l := launch()
	return simulate(l[0], l[1]).position


func _update_preview() -> void:
	var l := launch()
	var arc := simulate(l[0], l[1])
	var pts : Array = arc.points
	var mm := _dots.multimesh
	for i in PREVIEW_DOTS:
		var idx := int(float(i) / float(PREVIEW_DOTS - 1) * float(pts.size() - 1))
		mm.set_instance_transform(i, Transform3D(Basis(), pts[idx]))


## Throws one of the current throwable. Returns its id ("" if nothing).
func release() -> StringName:
	cancel()
	var id := current()
	if id == &"" or !_take(id):
		return &""
	var l := launch()
	var node := MeshInstance3D.new()
	node.mesh = ItemModels.mesh(id)
	if node.mesh == null:
		node.mesh = BoxMesh.new()
		(node.mesh as BoxMesh).size = Vector3(0.08, 0.08, 0.14)
	node.top_level = true
	add_child(node)
	node.global_position = l[0]
	flying.append({"id": id, "pos": l[0], "vel": l[1], "t": 0.0, "node": node})
	NoiseSystem.emit_noise(player.global_position, 3.0, 0.2, NoiseEvent.Type.OTHER, player)   # the swing
	thrown.emit(id, l[1])
	return id


func _physics_process(_delta: float) -> void:
	if flying.is_empty():
		return
	var space := get_world_3d().direct_space_state
	var ex : Array[RID] = []
	if player is CollisionObject3D:
		ex.append(player.get_rid())
	var i := flying.size() - 1
	while i >= 0:
		var f : Dictionary = flying[i]
		var vel : Vector3 = f.vel
		var v2 := vel + Vector3(0, -THROW_GRAVITY * STEP, 0)
		var to : Vector3 = f.pos + (vel + v2) * 0.5 * STEP
		var r := Aim.cast(space, f.pos, to, ex)
		f.pos = r.position
		f.vel = v2
		f.t = float(f.t) + STEP
		if is_instance_valid(f.node):
			# It turns over as it flies, about its own middle.
			var spin := Basis(Vector3(0.9, 0.2, 0.4).normalized(), float(f.t) * 9.0)
			f.node.global_transform = Transform3D(spin, r.position - spin * (f.node as MeshInstance3D).get_aabb().get_center())
		if r.hit or float(f.t) >= MAX_TIME:
			if is_instance_valid(f.node):
				f.node.queue_free()
			flying.remove_at(i)
			_land(f.id, r.position, r.collider)
		i -= 1


func _land(id: StringName, pos: Vector3, collider) -> void:
	var it := ItemDatabase.get_item(id) as ThrowableItemPD
	if it == null:
		return
	var tree := get_tree()
	match it.kind:
		ThrowableItemPD.Kind.IMPACT:
			NoiseSystem.emit_noise(pos, it.noise_radius, 0.8, NoiseEvent.Type.IMPACT, player)
			if collider:
				var info := DamageInfo.new(it.effect_damage, DamageInfo.Type.BLUNT, player)
				Damageable.deal(collider, info)
		ThrowableItemPD.Kind.FIRECRACKER:
			ThrowEffects.firecracker(tree, pos, it.duration, it.noise_radius, player)
		ThrowableItemPD.Kind.BLAST:
			NoiseSystem.emit_noise(pos, 6.0, 0.4, NoiseEvent.Type.IMPACT, player)
			ThrowEffects.butane(tree, pos, it.effect_radius, it.effect_damage)
		ThrowableItemPD.Kind.FIRE:
			NoiseSystem.emit_noise(pos, 12.0, 0.7, NoiseEvent.Type.IMPACT, player)   # glass breaking
			ThrowEffects.fire(tree, pos, it.effect_radius, it.duration, it.effect_damage, player)
	landed.emit(id, pos)


func _take(id: StringName) -> bool:
	var inv := _inv()
	if inv == null:
		return false
	for i in inv.inventory_slots.size():
		var s : InventorySlotPD = inv.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			s.quantity -= 1
			if s.quantity <= 0:
				inv.inventory_slots[i] = null
			inv.inventory_updated.emit(inv)
			return true
	return false
#endregion


func _hint(text: String) -> void:
	var pic = player.get("player_interaction_component") if player else null
	if pic and pic.has_method("send_hint"):
		pic.send_hint(null, text)
