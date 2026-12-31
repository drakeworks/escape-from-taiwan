class_name MeleeWieldable
extends Node3D
## The player's melee wieldable (WP-018, D-048): one node for every MeleeWeaponItemPD (claimed through
## accepts_item / set_item by the WieldablePlayerInteractionComponent). Shows the weapon's catalog model
## in a ViewmodelSpace and opts into the FPWeaponRig (fp_grip, fp_two_handed; no ADS).
## Input (from the interaction component): tap primary = light attack, hold >= heavy_hold and
## release = heavy attack; hold secondary = block (if the weapon can).
## Swing: code-driven arc; during the active window a sweep of spheres in front of the camera hits
## infected hit zones (areas, layer 4) and damageable world bodies (layer 1), one hit per target per
## swing, through Damageable.deal. Costs stamina, wears the weapon (breaks at 0), makes an impact noise.

signal swing_started(heavy: bool)
signal swing_hit(target: Node, info: DamageInfo)
signal swing_finished(hits: int)
signal blocked(info: DamageInfo)
signal weapon_broke(item: MeleeWeaponItemPD)
## Secondary SPRAY (WP-110): how many infected the cone stunned.
signal sprayed(stunned: int)

enum Mode { IDLE, CHARGING, SWINGING, BLOCKING }

const REST_POS := Vector3(0.32, -0.3, -0.45)
const REST_ROT := Vector3(deg_to_rad(65.0), deg_to_rad(10.0), 0.0)

@export var item_reference : WieldableItemPD
var wieldable_mesh : Node3D
var animation_player : AnimationPlayer
var player_interaction_component : Node
var item : MeleeWeaponItemPD
var def : WeaponDefinition
var visual : CatalogVisual
var state : Mode = Mode.IDLE
var heavy := false
var _t := 0.0
var _duration := 0.5
var _charge := 0.0
var _hit_targets := {}
var _hits := 0
## Bumped by every equip: a late unequip must not undo a newer equip of this same node (WP-019 fix).
var _equip_serial := 0


func _ready() -> void:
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
		a.length = 0.25
		var tr := a.add_track(Animation.TYPE_POSITION_3D)
		a.track_set_path(tr, NodePath("."))
		var low := REST_POS + Vector3(0, -0.35, 0.1)
		a.position_track_insert_key(tr, 0.0, low if n == "equip" else REST_POS)
		a.position_track_insert_key(tr, 0.25, REST_POS if n == "equip" else low)
		lib.add_animation(n, a)
	animation_player.add_animation_library("", lib)
	position = REST_POS
	rotation = REST_ROT
	set_meta(&"fp_grip", Vector3.ZERO)
	set_physics_process(false)


#region Wieldable interface (COGITO)
func accepts_item(it: InventoryItemPD) -> bool:
	return it is MeleeWeaponItemPD and (it as MeleeWeaponItemPD).weapon != null


func set_item(it: InventoryItemPD) -> void:
	item = it as MeleeWeaponItemPD
	item_reference = item
	def = item.weapon
	visual.catalog_id = def.catalog_model_id
	_set_open(false)
	set_meta(&"fp_two_handed", def.two_handed)
	var g := visual.socket(&"grip")
	set_meta(&"fp_grip", to_local(g.global_position) if g else Vector3.ZERO)


func equip(pic: Node) -> void:
	_equip_serial += 1
	player_interaction_component = pic
	state = Mode.IDLE
	wieldable_mesh.show()
	animation_player.play("equip")
	set_physics_process(true)


func unequip() -> void:
	var serial := _equip_serial
	state = Mode.IDLE
	_set_open(false)
	animation_player.play("unequip")
	await animation_player.animation_finished
	if serial != _equip_serial:
		return   # equipped again (another melee item) while the animation ran
	wieldable_mesh.hide()
	set_physics_process(false)


func action_primary(_it, is_released: bool) -> void:
	if def == null:
		return
	if !is_released:
		if state == Mode.IDLE:
			state = Mode.CHARGING
			_charge = 0.0
	elif state == Mode.CHARGING:
		start_swing(_charge >= def.heavy_hold)


func action_secondary(is_released: bool) -> void:
	if def == null:
		return
	if def.secondary == WeaponDefinition.Secondary.SPRAY:
		if !is_released and state == Mode.IDLE:
			spray()
		return
	if !def.can_block:
		return
	if !is_released and state == Mode.IDLE:
		state = Mode.BLOCKING
		_set_open(true)
	elif is_released and state == Mode.BLOCKING:
		state = Mode.IDLE
		_set_open(false)


## A model with "Open" / "Closed" children (the golf umbrella) shows Open while blocking (WP-110).
func _set_open(open: bool) -> void:
	if visual == null or visual.model == null:
		return
	var o := visual.model.find_child("Open", true, false) as Node3D
	var c := visual.model.find_child("Closed", true, false) as Node3D
	if o:
		o.visible = open
	if c:
		c.visible = !open


## Secondary SPRAY (fire extinguisher): one use stuns every infected in the cone in front of the camera
## (in line of sight) for spray_stun seconds. Returns how many it stunned, or -1 when empty.
func spray() -> int:
	if item == null or item.spray_left() <= 0:
		_hint("The extinguisher is empty.")
		return -1
	ItemInstances.warn_shared(item)   # WP-163
	item.secondary_charge = item.spray_left() - 1
	var cam := _camera()
	var p := _player()
	var origin := cam.global_position
	var fwd := -cam.global_transform.basis.z
	var space := cam.get_world_3d().direct_space_state
	var n := 0
	for e in EntityRegistry.get_entities(&"infected"):
		var inf := e as Infected
		if inf == null or inf.is_dead:
			continue
		var target := inf.global_position + Vector3(0, inf.body_height() * 0.6, 0)
		var to := target - origin
		if to.length() > def.spray_range or rad_to_deg(fwd.angle_to(to)) > def.spray_angle_deg:
			continue
		var q := PhysicsRayQueryParameters3D.create(origin, target, 1)
		if p:
			q.exclude = [p.get_rid()]
		if !space.intersect_ray(q).is_empty():
			continue
		inf.stun(def.spray_stun, p.global_position if p else origin)
		n += 1
	if p:
		NoiseSystem.emit_noise(p.global_position, def.spray_noise, 0.5, NoiseEvent.Type.OTHER, p)
	_spray_fx(origin + fwd * 0.6, fwd)
	sprayed.emit(n)
	return n


func _spray_fx(at: Vector3, dir: Vector3) -> void:
	var fx := CPUParticles3D.new()
	fx.one_shot = true
	fx.amount = 40
	fx.lifetime = 0.8
	fx.explosiveness = 0.6
	fx.direction = Vector3(0, 0, -1)
	fx.spread = def.spray_angle_deg
	fx.initial_velocity_min = def.spray_range * 1.2
	fx.initial_velocity_max = def.spray_range * 1.8
	fx.gravity = Vector3(0, -1.0, 0)
	fx.scale_amount_min = 0.3
	fx.scale_amount_max = 0.6
	var m := SphereMesh.new()
	m.radius = 0.12
	m.height = 0.24
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.95, 0.95, 0.95, 0.5)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.material = mat
	fx.mesh = m
	get_tree().current_scene.add_child(fx)
	fx.global_position = at
	fx.look_at(at + dir, Vector3.UP if absf(dir.y) < 0.95 else Vector3.FORWARD)
	fx.emitting = true
	get_tree().create_timer(1.2).timeout.connect(fx.queue_free)


func reload() -> void:
	pass
#endregion


func is_blocking() -> bool:
	return state == Mode.BLOCKING


func _player() -> PlayerController:
	return player_interaction_component.get_parent() as PlayerController if player_interaction_component else null


func _camera() -> Camera3D:
	var p := _player()
	return p.get_node("Neck/Head/Eyes/Camera") as Camera3D if p else get_viewport().get_camera_3d()


func _hint(t: String) -> void:
	if player_interaction_component:
		player_interaction_component.send_hint(null, t)


## Starts a swing now (input calls this; tests may too). Returns false without stamina.
func start_swing(is_heavy: bool) -> bool:
	var p := _player()
	var cost := def.heavy_stamina if is_heavy else def.light_stamina
	var st := p.get_attribute("stamina") if p else null
	if st and st.value_current < cost:
		state = Mode.IDLE
		_hint("Too exhausted to swing.")
		return false
	if st:
		st.subtract(cost)
	heavy = is_heavy
	state = Mode.SWINGING
	_t = 0.0
	_duration = def.heavy_time if heavy else def.light_time
	_hit_targets.clear()
	_hits = 0
	if p:
		NoiseSystem.emit_noise(p.global_position, 2.5, 0.1, NoiseEvent.Type.OTHER, p)
	swing_started.emit(heavy)
	return true


func _physics_process(delta: float) -> void:
	match state:
		Mode.CHARGING:
			_charge += delta
			var k := clampf(_charge / maxf(def.heavy_hold, 0.01), 0.0, 1.0)
			position = REST_POS + Vector3(0.08, 0.06, 0.08) * k
			rotation = REST_ROT + Vector3(deg_to_rad(15.0), deg_to_rad(25.0), 0) * k
		Mode.BLOCKING:
			position = position.lerp(Vector3(0.05, -0.2, -0.45), clampf(delta * 14.0, 0.0, 1.0))
			rotation = rotation.lerp(Vector3(0, 0, deg_to_rad(80.0)), clampf(delta * 14.0, 0.0, 1.0))
		Mode.SWINGING:
			_t += delta
			var f := clampf(_t / _duration, 0.0, 1.0)
			# Arc from upper right to lower left.
			var s := smoothstep(0.0, 1.0, f)
			position = REST_POS.lerp(Vector3(-0.3, -0.35, -0.55), s) + Vector3(0, sin(f * PI) * 0.08, 0)
			rotation = REST_ROT + Vector3(deg_to_rad(-70.0) * s, deg_to_rad(70.0) * s, deg_to_rad(-30.0) * s)
			if f >= def.active_start and f <= def.active_end:
				_sweep((f - def.active_start) / maxf(def.active_end - def.active_start, 0.01))
			if f >= 1.0:
				_end_swing()
		_:
			position = position.lerp(REST_POS, clampf(delta * 10.0, 0.0, 1.0))
			rotation = rotation.lerp(REST_ROT, clampf(delta * 10.0, 0.0, 1.0))


## One step of the hit sweep: spheres along the camera's forward axis at a lateral offset that moves
## from right to left across the active window.
func _sweep(progress: float) -> void:
	var cam := _camera()
	var p := _player()
	if cam == null:
		return
	var b := cam.global_transform.basis
	var space := cam.get_world_3d().direct_space_state
	var sphere := SphereShape3D.new()
	sphere.radius = def.sweep_radius
	var lateral := lerpf(0.45, -0.45, progress)
	for dist in [def.reach * 0.45, def.reach * 0.75, def.reach]:
		var center : Vector3 = cam.global_position + (-b.z) * dist + b.x * lateral * (dist / def.reach) + (-b.y) * 0.1
		for pass_areas in [true, false]:
			var q := PhysicsShapeQueryParameters3D.new()
			q.shape = sphere
			q.transform = Transform3D(Basis(), center)
			q.collide_with_areas = pass_areas
			q.collide_with_bodies = !pass_areas
			q.collision_mask = Infected.HIT_LAYER if pass_areas else 1
			if p:
				q.exclude = [p.get_rid()]
			for r in space.intersect_shape(q, 8):
				_try_hit(r.collider, center, -b.z)


func _try_hit(collider: Node, at: Vector3, dir: Vector3) -> void:
	var hz := HitZone.of(collider)
	var d : Damageable = hz.damageable() if hz else Damageable.on(collider)
	if d == null or _hit_targets.has(d) or d.is_dead:
		return
	_hit_targets[d] = true
	var info := DamageInfo.new((def.heavy_damage if heavy else def.light_damage) * Skills.bonus(&"melee") * Clothing.melee_factor(_player()), def.damage_type, _player()).at(at, dir)   # WP-090; WP-091 gloves
	info.stagger = def.heavy_stagger if heavy else def.light_stagger
	Damageable.deal(collider, info)
	_hits += 1
	Skills.gain(&"melee", Skills.XP.melee_hit)   # WP-090
	NoiseSystem.emit_noise(at, def.noise_radius, 0.35, NoiseEvent.Type.IMPACT, _player())
	ImpactFx.impact(get_tree(), collider, at, dir, false)   # WP-093: blood, splinters, sparks; a blow leaves no hole
	swing_hit.emit(collider, info)


func _end_swing() -> void:
	state = Mode.IDLE
	var hits := _hits
	if hits > 0:
		_wear(def.durability_per_hit * (1.5 if heavy else 1.0))
	swing_finished.emit(hits)


## Called by the player's damage filter when a hit is blocked.
func on_blocked(info: DamageInfo) -> void:
	var p := _player()
	var st := p.get_attribute("stamina") if p else null
	if st:
		st.subtract(def.block_stamina)
	blocked.emit(info)
	_wear(def.block_durability)


func _wear(amount: float) -> void:
	if item and item.wear(amount):
		_break()


func _break() -> void:
	var it := item
	state = Mode.IDLE
	_hint("%s broke." % it.name)
	weapon_broke.emit(it)
	var p := _player()
	var eq = p.get("equipment") if p else null
	if eq and eq.has_method("destroy_item"):
		eq.destroy_item(it)
	elif player_interaction_component:
		player_interaction_component.change_wieldable_to(null)
