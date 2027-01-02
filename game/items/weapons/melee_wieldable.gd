class_name MeleeWieldable
extends Node3D
## The player's melee wieldable (WP-018, D-048): one node for every MeleeWeaponItemPD (claimed through
## accepts_item / set_item by the WieldablePlayerInteractionComponent). Shows the weapon's catalog model
## in a ViewmodelSpace and opts into the FPWeaponRig (fp_grip, fp_two_handed; no ADS).
## Input (from the interaction component): tap primary = light attack, hold >= heavy_hold and
## release = heavy attack; hold secondary = block (if the weapon can).
## Swing: code-driven, each sort of weapon in its own way (MeleeMoves); during the active window a sweep of
## spheres in front of the camera hits infected hit zones (areas, layer 4) and damageable world bodies (layer 1),
## one hit per target per swing, through Damageable.deal. Costs stamina, wears the weapon (breaks at 0), makes an
## impact noise.
## WP-244 (D-311): pressing draws the weapon back at once; a press during a swing is kept and follows it (held on, it
## becomes a heavy blow); light blows come from one side and then the other. On contact weapon and victim stop for a
## moment (DamageInfo.hold). The part of the body under the crosshair is hit. Out of breath he still swings, slowly and weakly.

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
## From this part of a swing on the next one may begin.
const CHAIN := 0.88
## The other side is next if he strikes again within so many seconds.
const COMBO := 0.9
## Out of breath: how much longer a swing takes, and what is left of its damage.
const TIRED_TIME := 1.45
const TIRED_DAMAGE := 0.6
## WP-252: a light and a heavy blow on somebody who knows of nobody count this many times (the heavy one kills a walker with any
## weapon that is one; a brute takes two).
const UNAWARE := [2.0, 3.0]
const UNAWARE_BIG := 2.0
## How near the crosshair must pass a head's middle to hit it (m, of a body 1.75 m tall).
const HEAD_AIM := 0.19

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
var move_name : StringName = &"across"
## The swing he is in was made out of breath.
var tired := false
var _move := {}
var _from := Transform3D()
var _step := 0                 # which of the light blows is next
var _since := 10.0             # seconds since the last swing ended
var _t0 := 0.0                 # where in the swing it began
var _stop := 0.0               # the weapon stands still in what it met for so long
var _queued := false
var _queued_down := false      # that press is still held
var _queued_for := 0.0
var _block_down := false
var _pressed_at := -1
var _released_at := -1
var _told := -100.0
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
	_forget()
	wieldable_mesh.show()
	animation_player.play("equip")
	set_physics_process(true)


func unequip() -> void:
	var serial := _equip_serial
	state = Mode.IDLE
	_forget()
	_set_open(false)
	animation_player.play("unequip")
	await animation_player.animation_finished
	if serial != _equip_serial:
		return   # equipped again (another melee item) while the animation ran
	wieldable_mesh.hide()
	set_physics_process(false)


func _forget() -> void:
	_queued = false
	_block_down = false
	_stop = 0.0
	_step = 0
	_since = 10.0


## (The interaction component may say the same press several times in one frame: once for each event in it.)
func action_primary(_it, is_released: bool) -> void:
	if def == null:
		return
	var now := Engine.get_process_frames()
	if !is_released:
		if now == _pressed_at:
			return
		_pressed_at = now
		if state == Mode.IDLE or state == Mode.BLOCKING:
			_set_open(false)
			_draw_back(0.0)
		elif state == Mode.SWINGING:
			_queued = true
			_queued_down = true
			_queued_for = 0.0
	else:
		if now == _released_at:
			return
		_released_at = now
		if state == Mode.CHARGING:
			start_swing(_charge >= def.heavy_hold)
		else:
			_queued_down = false


func action_secondary(is_released: bool) -> void:
	if def == null:
		return
	if def.secondary == WeaponDefinition.Secondary.SPRAY:
		if !is_released and state == Mode.IDLE:
			spray()
		return
	if !def.can_block:
		return
	_block_down = !is_released
	if !is_released and (state == Mode.IDLE or state == Mode.CHARGING):
		state = Mode.BLOCKING
		_set_open(true)
	elif is_released and state == Mode.BLOCKING:
		state = Mode.IDLE
		_set_open(false)


## The button is down: the weapon goes back for a light blow, and on for a heavy one while it is held. [param already]: how long it has been held.
func _draw_back(already: float) -> void:
	state = Mode.CHARGING
	_charge = already
	_from = transform
	_move = MeleeMoves.move(_next_light())


func _next_light() -> StringName:
	var l : Array = MeleeMoves.style(def.style).light
	return l[(_step if _since < COMBO else 0) % l.size()]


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
	# WP-240: a cloud of powder from the nozzle, growing as it goes (before: white balls)
	var side := dir.cross(Vector3.UP).normalized()
	var fx := ImpactFx.burst(get_tree(), at + side * 0.10 - Vector3(0, 0.08, 0), dir, &"powder")
	if fx:
		fx.explosiveness = 0.45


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


## Starts a swing now (input calls this; tests may too). Out of breath it is a weak, slow one. Returns whether it began.
func start_swing(is_heavy: bool) -> bool:
	if def == null:
		return false
	var p := _player()
	var cost := def.heavy_stamina if is_heavy else def.light_stamina
	var st := p.get_attribute("stamina") if p else null
	tired = st != null and st.value_current < cost
	if tired:
		is_heavy = false
		if PlayClock.seconds() - _told > 12.0:
			_told = PlayClock.seconds()
			_hint("Out of breath: your blows are weak.")
	if st:
		cost = minf(cost, st.value_current)
		if cost > 0.0:
			st.subtract(cost)
	var drawn := _charge if state == Mode.CHARGING else 0.0
	if state != Mode.CHARGING:
		_from = transform
	heavy = is_heavy
	move_name = MeleeMoves.style(def.style).heavy if heavy else _next_light()
	_move = MeleeMoves.move(move_name)
	_step = 0 if heavy else (_step + 1 if _since < COMBO else 1)
	state = Mode.SWINGING
	_duration = (def.heavy_time if heavy else def.light_time) * (TIRED_TIME if tired else 1.0)
	# What he drew back already counts: the blow lands as long after the press as it takes, however short the click.
	_t = 0.0 if heavy or tired else minf(drawn, _begins() * _duration * 0.85)
	_t0 = _t
	if _t > 0.0:
		_from = transform
	_hit_targets.clear()
	_hits = 0
	_stop = 0.0
	if p:
		NoiseSystem.emit_noise(p.global_position, 2.5, 0.1, NoiseEvent.Type.OTHER, p)
	swing_started.emit(heavy)
	return true


func _begins() -> float:
	return def.heavy_active_start if heavy else def.active_start


func _ends() -> float:
	return def.heavy_active_end if heavy else def.active_end


static func _rest() -> Transform3D:
	return Transform3D(Basis.from_euler(REST_ROT), REST_POS)


func _physics_process(delta: float) -> void:
	_since += delta
	match state:
		Mode.CHARGING:
			_charge += delta
			# First back for a light blow, then on for the heavy one.
			var light := MeleeMoves.pose(_move, "from")
			var full := MeleeMoves.pose(MeleeMoves.move(MeleeMoves.style(def.style).heavy), "from")
			var k := clampf(_charge / maxf(def.light_time * def.active_start, 0.05), 0.0, 1.0)
			var h := clampf((_charge - 0.14) / maxf(def.heavy_hold - 0.14, 0.05), 0.0, 1.0)
			var at := MeleeMoves.between(MeleeMoves.between(_from, light, smoothstep(0.0, 1.0, k)), full, smoothstep(0.0, 1.0, h))
			if _charge > def.heavy_hold:      # ready: it trembles a little with his strength
				at.origin += Vector3(sin(_charge * 47.0), cos(_charge * 39.0), 0.0) * 0.0022
			transform = at
		Mode.BLOCKING:
			position = position.lerp(Vector3(0.05, -0.2, -0.45), clampf(delta * 14.0, 0.0, 1.0))
			rotation = rotation.lerp(Vector3(0, 0, deg_to_rad(80.0)), clampf(delta * 14.0, 0.0, 1.0))
		Mode.SWINGING:
			if _queued and _queued_down:
				_queued_for += delta
			if _stop > 0.0:
				_stop -= delta
				return
			_t += delta
			var f := clampf(_t / _duration, 0.0, 1.0)
			var a := _begins()
			var b := _ends()
			if f < a:
				transform = MeleeMoves.between(_from, MeleeMoves.pose(_move, "from"), smoothstep(0.0, 1.0, (_t - _t0) / maxf(a * _duration - _t0, 0.001)))
			elif f <= b:
				var k := (f - a) / maxf(b - a, 0.01)
				transform = MeleeMoves.along(_move, k)
				_sweep(k)
			else:      # it comes to rest, and back
				var g := (f - b) / maxf(1.0 - b, 0.01)
				transform = MeleeMoves.between(MeleeMoves.pose(_move, "to"), _rest(), smoothstep(0.25, 1.0, g) * 0.9)
			if f >= 1.0 or (_queued and f >= CHAIN):
				_end_swing()
		_:
			var rest := _rest()
			transform = MeleeMoves.between(transform, rest, clampf(delta * 10.0, 0.0, 1.0))


## Whoever stands closer than this (m) is met as well: the sweep begins here.
const NEAREST := 0.55


## One step of the hit sweep: spheres along the camera's forward axis, going over the view as the weapon does.
func _sweep(progress: float) -> void:
	var cam := _camera()
	var p := _player()
	if cam == null or _hit_targets.size() >= int(_move.most) or progress < float(_move.get("touch", MeleeMoves.TOUCH[0])) or progress > MeleeMoves.TOUCH[1]:
		return
	var b := cam.global_transform.basis
	var space := cam.get_world_3d().direct_space_state
	var sphere := SphereShape3D.new()
	sphere.radius = def.sweep_radius
	var off : Vector2 = (_move.a as Vector2).lerp(_move.b, progress)
	var out := def.reach
	var found := {}      # Damageable -> [collider, where]
	# From right before his face to the end of it, without a gap: with a long spear whoever had come close could not be hit.
	var steps := maxi(ceili((out - NEAREST) / (def.sweep_radius * 1.7)), 2)
	for i in steps + 1:
		var dist := lerpf(minf(NEAREST, out), out, float(i) / steps)
		var part := dist / out
		var center : Vector3 = cam.global_position + (-b.z) * dist + (b.x * off.x + b.y * (off.y - 0.08)) * part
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
				var hz := HitZone.of(r.collider)
				var d : Damageable = hz.damageable() if hz else Damageable.on(r.collider)
				if d and !found.has(d) and !_hit_targets.has(d) and !d.is_dead:
					found[d] = [r.collider, center]
	# Whoever is nearest to where he looks first.
	var who := found.keys()
	if who.size() > 1:
		who.sort_custom(func(x, y): return _beside(found[x][0]) < _beside(found[y][0]))
	for d in who:
		if _hit_targets.size() >= int(_move.most):
			break
		_hit(d, found[d][0], found[d][1])


## How far [param n] is from the line he looks along (m).
func _beside(n: Node3D) -> float:
	var cam := _camera()
	var to := n.global_position - cam.global_position
	var fwd := -cam.global_transform.basis.z
	return (to - fwd * maxf(to.dot(fwd), 0.0)).length()


## The part of [param d]'s body under the crosshair: the head only if he aims at it, else what is nearest. [param met]: what the weapon touched.
func aimed_zone(d: Damageable, met: Node3D) -> Node3D:
	var inf := d.get_parent() as Infected
	var zones : Array = inf.hit_zones if inf else []
	if zones.is_empty():
		return met
	var best : Node3D = met
	var best_d := INF
	for z in zones:
		if !is_instance_valid(z) or !z.is_inside_tree():
			continue
		var zone := HitZone.of(z).zone
		var size : float = inf.infected_settings().model_scale
		var off := _beside(z)
		if zone == HitZone.HEAD:
			if off <= HEAD_AIM * size:
				return z
			continue
		var score := off - (((z as Area3D).get_child(0) as CollisionShape3D).shape as SphereShape3D).radius * size + (0.10 if zone == HitZone.LIMB and inf.to_local((z as Node3D).global_position).y > 0.75 * size else 0.0)      # (an arm before the chest is not what he aims at)
		if score < best_d:
			best_d = score
			best = z
	return best


## Where on [param part] of [param d]'s body the weapon meets it, on the side it came from ([param near]: about where it was), not in the air beside it.
func _touches(d: Damageable, part: Node3D, near: Vector3) -> Vector3:
	var from := near.lerp(_camera().global_position, 0.35)
	var cs := part.get_child(0) as CollisionShape3D if part is Area3D and part.get_child_count() else null
	if cs and cs.shape is SphereShape3D:
		return cs.global_position + (from - cs.global_position).limit_length((cs.shape as SphereShape3D).radius * cs.global_transform.basis.get_scale().x * 0.85)
	var body := d.get_parent() as CharacterBody3D
	if body:      # no zones: about the middle of it, at that height
		var axis := Vector3(body.global_position.x, near.y, body.global_position.z)
		return axis + Vector3(from.x - axis.x, 0.0, from.z - axis.z).limit_length(0.2)
	return near


func _hit(d: Damageable, met: Node3D, at: Vector3) -> void:
	_hit_targets[d] = true
	var collider := aimed_zone(d, met)
	at = _touches(d, collider, at)
	var b := _camera().global_transform.basis
	var way := (b * (_move.way as Vector3)).normalized()
	var amount := (def.heavy_damage if heavy else def.light_damage) * (TIRED_DAMAGE if tired else 1.0)
	var info := DamageInfo.new(amount * Skills.bonus(&"melee") * Clothing.melee_factor(_player()), def.damage_type, _player()).at(at, way)   # WP-090; WP-091 gloves
	info.stagger = !tired and (def.heavy_stagger if heavy else def.light_stagger)
	info.quick = !heavy
	var inf := d.get_parent() as Infected
	if inf and !inf.is_dead and inf.perception.is_unaware():      # WP-252: sneaking up on somebody is worth it
		info.amount *= UNAWARE_BIG if inf.health.value_max > 200.0 else UNAWARE[1 if heavy else 0]
		info.stagger = true
	info.hold = stop_time()
	info.push = (0.6 if heavy else 0.14) * clampf(def.light_time / 0.6, 0.6, 1.2) * (0.5 if tired else 1.0) * (0.35 if _move.get("thrust", false) else 1.0)      # (a point goes in; it does not push)
	Damageable.deal(collider, info)
	_hits += 1
	_stop = maxf(_stop, info.hold * (1.3 if d.is_dead else 1.0) if _hits == 1 else 0.02)
	Skills.gain(&"melee", Skills.XP.melee_hit)   # WP-090
	NoiseSystem.emit_noise(at, def.noise_radius, 0.35, NoiseEvent.Type.IMPACT, _player())
	_show_hit(collider, at, way)
	swing_hit.emit(collider, info)


## WP-093: blood, splinters, sparks; a blow leaves no hole.
func _show_hit(collider: Node, at: Vector3, way: Vector3) -> void:
	ImpactFx.impact(get_tree(), collider, at, way, false)


## Something else is wanted of his hands (a shove): a blow he only drew back for is given up. False while one is under way and has not met its end.
func let_go() -> bool:
	if state == Mode.SWINGING and _t < _ends() * _duration:
		return false
	if state == Mode.CHARGING:
		state = Mode.IDLE
	return true


## How long weapon and victim stand still when they meet (s): the heavier the weapon the longer.
func stop_time() -> float:
	return clampf(def.light_time * 0.09, 0.03, 0.07) * (1.9 if heavy else 1.0)


func _end_swing() -> void:
	var hits := _hits
	var serial := _equip_serial
	state = Mode.IDLE
	_since = 0.0
	if hits > 0:
		_wear(def.durability_per_hit * (1.5 if heavy else 1.0))
	swing_finished.emit(hits)
	if serial != _equip_serial or state != Mode.IDLE or (item and item.charge_current <= 0.0):
		_queued = false
		return   # it broke, or something else came into his hand
	if _queued:
		_queued = false
		if _queued_down:
			_draw_back(_queued_for)
		else:
			start_swing(false)
	elif _block_down and def.can_block:
		state = Mode.BLOCKING
		_set_open(true)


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
