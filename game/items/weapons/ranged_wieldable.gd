class_name RangedWieldable
extends Node3D
## The player's ranged wieldable (WP-019, D-057): one node for every RangedWeaponItemPD (claimed through
## accepts_item / set_item, like the MeleeWieldable). Shows the catalog model and opts into the FP rig
## (fp_grip; fp_ads_fov when the weapon aims down sights).
## Primary = fire (semi-automatic), secondary = aim (the rig), reload = load from the inventory's ammo.
## Hitscan: two physics rays from the camera along the shot with spread (world + infected hit zones),
## never hitting the shooter. Projectile: no bodies; a simulated point under gravity, ray-cast segment
## by segment each physics frame. Damage falls off with distance; hit zones apply their multipliers
## (head). Noise at the muzzle and at the impact; camera recoil; flame and smoke (GunFx), tracer, impact.

## What burns at each gun's barrel (GunFx.KINDS); the others throw nothing out.
const FLASHES := {"gang_pistol": &"pistol", "police_pistol": &"pistol", "police_shotgun": &"shotgun", "pvc_cannon": &"cannon", "flare_gun": &"flare", "nail_gun": &"air"}

signal fired(shot: Dictionary)
signal dry_fired
signal reload_started
signal reloaded(rounds: int)
signal projectile_launched(projectile: Dictionary)
signal projectile_moved(position: Vector3)
signal impact(position: Vector3, collider: Node, info: DamageInfo)

enum Mode { IDLE, RELOADING }

const REST_POS := Vector3(0.22, -0.2, -0.42)
const REST_ROT := Vector3(0.0, 0.0, 0.0)

@export var item_reference : WieldableItemPD
var wieldable_mesh : Node3D
var animation_player : AnimationPlayer
var player_interaction_component : Node
var item : RangedWeaponItemPD
var def : WeaponDefinition
var visual : CatalogVisual
var state : Mode = Mode.IDLE
var rng := RandomNumberGenerator.new()
## Spread multiplier (tests set 0 for exact shots).
var spread_scale := 1.0
## In-flight projectiles: {pos, vel, travelled, node}.
var projectiles : Array = []
var _cooldown := 0.0
var _reload_t := 0.0
var _reload_whole := 1.0
var _reload_rounds := 1
var _fx : Array = []   # [node, time left]
## Bumped by every equip: a late unequip (its animation still running) must not undo a newer equip of
## this same node (switching between two ranged items).
var _equip_serial := 0


func _ready() -> void:
	rng.randomize()
	wieldable_mesh = (load("res://modules/wieldables/viewmodel/ViewmodelSpace.gd") as Script).new() as Node3D
	wieldable_mesh.name = "Model"
	visual = (load("res://game/assets/weapon_visual.tscn") as PackedScene).instantiate() as CatalogVisual
	visual.model_changed.connect(InHand.dress)
	wieldable_mesh.add_child(visual)
	add_child(wieldable_mesh)
	wieldable_mesh.hide()
	animation_player = AnimationPlayer.new()
	add_child(animation_player)
	var lib := AnimationLibrary.new()
	for n in ["equip", "unequip"]:
		var a := Animation.new()
		a.length = 0.2
		var tr := a.add_track(Animation.TYPE_POSITION_3D)
		a.track_set_path(tr, NodePath("."))
		var low := REST_POS + Vector3(0, -0.3, 0.1)
		a.position_track_insert_key(tr, 0.0, low if n == "equip" else REST_POS)
		a.position_track_insert_key(tr, 0.2, REST_POS if n == "equip" else low)
		lib.add_animation(n, a)
	animation_player.add_animation_library("", lib)
	position = REST_POS
	rotation = REST_ROT
	set_meta(&"fp_grip", Vector3.ZERO)
	set_physics_process(false)


#region Wieldable interface (COGITO)
func accepts_item(it: InventoryItemPD) -> bool:
	return it is RangedWeaponItemPD and (it as RangedWeaponItemPD).weapon != null


func set_item(it: InventoryItemPD) -> void:
	item = it as RangedWeaponItemPD
	item_reference = item
	def = item.weapon
	visual.catalog_id = def.catalog_model_id
	set_meta(&"fp_two_handed", def.two_handed)
	var g := visual.socket(&"grip")
	set_meta(&"fp_grip", to_local(g.global_position) if g else Vector3.ZERO)
	if def.ads_fov > 0.0:
		set_meta(&"fp_ads_fov", def.ads_fov)
	elif has_meta(&"fp_ads_fov"):
		remove_meta(&"fp_ads_fov")


func equip(pic: Node) -> void:
	_equip_serial += 1
	player_interaction_component = pic
	state = Mode.IDLE
	wieldable_mesh.show()
	animation_player.play("equip")
	set_physics_process(true)
	_update_hud.call_deferred()


func unequip() -> void:
	var serial := _equip_serial
	state = Mode.IDLE
	animation_player.play("unequip")
	await animation_player.animation_finished
	if serial != _equip_serial:
		return   # equipped again (another ranged item) while the animation ran
	wieldable_mesh.hide()
	set_physics_process(!projectiles.is_empty())


func action_primary(_it, is_released: bool) -> void:
	if !is_released:
		fire()


func action_secondary(_is_released: bool) -> void:
	pass   # aiming down sights is the FPWeaponRig's (fp_ads_fov)


func reload() -> void:
	start_reload()
#endregion


func _player() -> PlayerController:
	return player_interaction_component.get_parent() as PlayerController if player_interaction_component else null


func _camera() -> Camera3D:
	var p := _player()
	return p.get_node("Neck/Head/Eyes/Camera") as Camera3D if p else get_viewport().get_camera_3d()


func _rig() -> Node:
	var p := _player()
	return p.get_node_or_null("Neck/Head/FPRig") if p else null


## Refreshes COGITO's wieldable HUD (magazine and carried ammo).
func _update_hud() -> void:
	if item and player_interaction_component and item.has_method("update_wieldable_data") and item.get("is_being_wielded"):
		item.update_wieldable_data(player_interaction_component)


func _hint(t: String) -> void:
	if player_interaction_component:
		player_interaction_component.send_hint(null, t)


func is_aiming() -> bool:
	var r := _rig()
	return r != null and bool(r.get("aiming"))


func _muzzle() -> Vector3:
	var m := visual.socket(&"muzzle") if visual else null
	return InHand.seen_at(_camera(), m.global_position) if m and wieldable_mesh.visible else _camera().global_position


#region Firing
## Fires one shot now (input calls this; tests may too). Returns false when it cannot fire.
func fire() -> bool:
	if def == null or item == null or state == Mode.RELOADING or _cooldown > 0.0:
		return false
	if item.rounds() <= 0:
		dry_fired.emit()
		_hint("Click. Empty.")
		if def.auto_reload:
			start_reload()
		return false
	ItemInstances.warn_shared(item)   # WP-160
	item.charge_current = item.rounds() - 1
	_cooldown = def.fire_interval
	Skills.gain(&"weapons", Skills.XP.shot)   # WP-090
	var cam := _camera()
	var shooter := _player()
	var shot := {}
	var pellets : Array = []
	for k in maxi(def.pellets, 1):
		var dir := _spread_dir(-cam.global_transform.basis.z, (def.spread_ads_deg if is_aiming() else def.spread_hip_deg) * spread_scale)
		var one := {"dir": dir, "from": cam.global_position}
		if def.fire_mode == WeaponDefinition.FireMode.HITSCAN:
			var ex : Array[RID] = []
			if shooter:
				ex.append(shooter.get_rid())
			var r := Aim.cast(cam.get_world_3d().direct_space_state, cam.global_position, cam.global_position + dir * def.max_range, ex)
			one.merge(r)
			_tracer(_muzzle(), r.position)
			if r.hit:
				one.info = _hit(r.collider, r.position, dir, r.distance)
		else:
			var p := {"pos": cam.global_position + dir * 0.3, "vel": dir * def.projectile_speed, "travelled": 0.0, "node": _projectile_mesh()}
			projectiles.append(p)
			projectile_launched.emit(p)
			set_physics_process(true)
		pellets.append(one)
	shot = pellets[0].duplicate()
	shot.pellets = pellets
	if def.shot_noise_radius > 0.0:
		NoiseSystem.emit_noise(_muzzle(), def.shot_noise_radius, 1.0, NoiseEvent.Type.GUNSHOT, shooter)
	var look := String(def.catalog_model_id).get_slice(".", 1)
	if FLASHES.has(look) and is_inside_tree():   # WP-206
		GunFx.of(self, FLASHES[look]).shot(_muzzle(), -cam.global_transform.basis.z, _breech())
	var rig := _rig()
	if rig and rig.has_method("add_recoil"):
		rig.add_recoil(def.recoil_deg)
	fired.emit(shot)
	_update_hud()
	if item.rounds() == 0 and def.auto_reload:
		start_reload()
	return true


func _spread_dir(fwd: Vector3, deg: float) -> Vector3:
	if deg <= 0.0:
		return fwd.normalized()
	var side := fwd.cross(Vector3.UP)
	if side.length() < 0.01:
		side = Vector3.RIGHT
	side = side.normalized()
	var up := side.cross(fwd).normalized()
	var a := deg_to_rad(deg) * sqrt(rng.randf())
	var t := rng.randf() * TAU
	return (fwd.normalized() * cos(a) + (side * cos(t) + up * sin(t)) * sin(a)).normalized()


## Damage at distance [param dist]: full up to falloff_start, then linearly down to falloff_min at max_range.
func damage_at(dist: float) -> float:
	if dist <= def.falloff_start or def.max_range <= def.falloff_start:
		return def.ranged_damage
	var k := clampf((dist - def.falloff_start) / (def.max_range - def.falloff_start), 0.0, 1.0)
	return def.ranged_damage * lerpf(1.0, def.falloff_min, k)


func _hit(collider: Node, pos: Vector3, dir: Vector3, dist: float) -> DamageInfo:
	var info := DamageInfo.new(damage_at(dist), def.damage_type, _player()).at(pos, dir)
	Damageable.deal(collider, info)
	if def.impact_noise_radius > 0.0:
		NoiseSystem.emit_noise(pos, def.impact_noise_radius, 0.5, NoiseEvent.Type.IMPACT, _player())
	ImpactFx.impact(get_tree(), collider, pos, dir)   # WP-093: a burst by what was struck, a hole or blood
	if def.pin_time > 0.0:
		var hz := HitZone.of(collider)
		var d : Damageable = hz.damageable() if hz else Damageable.on(collider)
		var inf := d.get_parent() as Infected if d else null
		if inf and !inf.is_dead and inf.health.value_max <= def.pin_max_health:
			inf.stun(def.pin_time, pos - dir * 3.0)
	_landed(pos, dir)
	impact.emit(pos, collider, info)
	return info


## Impact effects that need no target (WP-122): fire or flare, and a recoverable projectile.
func _landed(pos: Vector3, dir: Vector3) -> void:
	if def.impact_fire_radius > 0.0:
		var f := ThrowEffects.fire(get_tree(), pos, def.impact_fire_radius, def.impact_fire_time, def.impact_fire_dps, _player())
		if def.impact_flare and f:
			f.make_flare()
	if def.recover_item_id != &"" and ItemDatabase.has_item(def.recover_item_id):
		var at := pos - dir.normalized() * 0.15
		ItemDatabase.spawn_pickup(def.recover_item_id, 1, get_tree().current_scene, at + Vector3(0, 0.05, 0))


func _physics_process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)
	if state == Mode.RELOADING:
		_reload_t -= delta
		if _reload_t <= 0.0:
			_finish_reload()
	_step_projectiles(delta)
	var i := _fx.size() - 1
	while i >= 0:
		_fx[i][1] -= delta
		if _fx[i][1] <= 0.0:
			if is_instance_valid(_fx[i][0]):
				_fx[i][0].queue_free()
			_fx.remove_at(i)
		i -= 1
	if !wieldable_mesh.visible and projectiles.is_empty() and _fx.is_empty():
		set_physics_process(false)


func _step_projectiles(delta: float) -> void:
	if projectiles.is_empty():
		return
	var space := get_world_3d().direct_space_state
	var shooter := _player()
	var ex : Array[RID] = []
	if shooter:
		ex.append(shooter.get_rid())
	var i := projectiles.size() - 1
	while i >= 0:
		var p : Dictionary = projectiles[i]
		var from : Vector3 = p.pos
		var vel : Vector3 = p.vel
		vel.y -= def.projectile_gravity * delta
		var to := from + vel * delta
		var r := Aim.cast(space, from, to, ex)
		p.travelled = float(p.travelled) + from.distance_to(r.position)
		p.vel = vel
		p.pos = r.position
		if is_instance_valid(p.node):
			p.node.global_position = r.position
			_point(p.node, p.vel)
		projectile_moved.emit(r.position)
		if r.hit or float(p.travelled) >= def.max_range:
			if r.hit:
				_hit(r.collider, r.position, vel.normalized(), float(p.travelled))
			if is_instance_valid(p.node):
				p.node.queue_free()
			projectiles.remove_at(i)
		i -= 1
#endregion


#region Reloading
## Rounds of this weapon's ammo the player carries.
func carried_ammo() -> int:
	var p := _player()
	if p == null or def == null:
		return 0
	var n := 0
	for s in p.inventory_data.inventory_slots:
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == def.ammo_item_id:
			n += s.quantity
	return n


func start_reload() -> bool:
	if def == null or item == null or state == Mode.RELOADING:
		return false
	if item.rounds() >= item.magazine():
		return false
	if carried_ammo() <= 0:
		_hint("No %s." % (ItemDatabase.get_item(def.ammo_item_id).name if ItemDatabase.has_item(def.ammo_item_id) else "ammo"))
		return false
	state = Mode.RELOADING
	_reload_t = def.reload_time * Skills.time_factor(&"weapons")   # WP-090
	_reload_whole = maxf(_reload_t, 0.05)
	_reload_rounds = mini(item.magazine() - item.rounds(), carried_ammo())
	set_physics_process(true)
	reload_started.emit()
	return true


## His left hand is wanted for something else (a shove): nothing was loaded yet.
func break_off_reload() -> void:
	if state == Mode.RELOADING:
		_reload_t = 0.0
		state = Mode.IDLE


## WP-240: how far the reload is, 0..1; -1 while it is not being reloaded (the hands show it: FPWeaponRig).
func reload_progress() -> float:
	return clampf(1.0 - _reload_t / _reload_whole, 0.0, 1.0) if state == Mode.RELOADING else -1.0


## How often the left hand goes to the gun: once for a magazine, a spear or a ball, once a shell for the shotgun.
func reload_motions() -> int:
	return clampi(_reload_rounds, 1, 5) if def and def.ammo_item_id == &"ammo_12gauge" else 1


func _finish_reload() -> void:
	state = Mode.IDLE
	var need := item.magazine() - item.rounds()
	var took := 0
	var inv = _player().inventory_data
	for i in inv.inventory_slots.size():
		if took >= need:
			break
		var s : InventorySlotPD = inv.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == def.ammo_item_id:
			var t := mini(s.quantity, need - took)
			s.quantity -= t
			took += t
			if s.quantity <= 0:
				inv.inventory_slots[i] = null
	inv.inventory_updated.emit(inv)
	ItemInstances.warn_shared(item)   # WP-160
	item.charge_current = item.rounds() + took
	reloaded.emit(item.rounds())
	_update_hud()
#endregion


#region Placeholder effects
func _fx_add(n: Node3D, at: Vector3, life: float) -> void:
	get_tree().current_scene.add_child(n)
	n.global_position = at
	_fx.append([n, life])
	set_physics_process(true)


func _tracer(a: Vector3, b: Vector3) -> void:
	var im := ImmediateMesh.new()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.85, 0.5)
	im.surface_begin(Mesh.PRIMITIVE_LINES, mat)
	im.surface_add_vertex(Vector3.ZERO)
	im.surface_add_vertex(b - a)
	im.surface_end()
	var mi := MeshInstance3D.new()
	mi.mesh = im
	mi.name = "Tracer"
	_fx_add(mi, a, 0.06)


## Where the case leaves the gun: a little up and right of the grip.
func _breech() -> Vector3:
	var g := visual.socket(&"grip") if visual else null
	var b := _camera().global_transform.basis
	return InHand.seen_at(_camera(), g.global_position + b.y * 0.05 + b.x * 0.02 - b.z * 0.05) if g and wieldable_mesh.visible else _muzzle()


## Turns what flies along its path (the models point to -z).
func _point(n: Node3D, vel: Vector3) -> void:
	if vel.length_squared() > 0.01:
		n.global_basis = Basis.looking_at(vel, Vector3.UP if absf(vel.normalized().y) < 0.98 else Vector3.RIGHT)


func _projectile_mesh() -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = ItemModels.shot(def.ammo_item_id)
	if def.ammo_item_id == &"flare_cartridge":
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.25, 0.12)
		l.light_energy = 2.0
		l.omni_range = 7.0
		mi.add_child(l)
		mi.set_instance_shader_parameter(&"lit", 4.0)
	mi.name = "Projectile"
	get_tree().current_scene.add_child(mi)
	return mi
#endregion
