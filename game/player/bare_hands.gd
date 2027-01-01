class_name BareHands
extends MeleeWieldable
## WP-245 (D-312, KI-117): what Zhen can do with nothing but his hands. A child of the player's Wieldables, always there; no item belongs to it.
## - The shove (action "melee": V, right stick click), whatever he holds: whoever is right before him loses its footing and about SHOVE_BACK metres of ground, and Zhen can squeeze
##   past it meanwhile. It does no harm and costs breath; out of breath it is a weak one. It is a way out, not a way to fight: for some seconds after it a walker has braced itself
##   (Infected.shove). A brute only gives a little. With empty hands both palms push, with something in his
##   hand the left one does (PowerHands "push", "push_off").
## - The fists, when nothing is in his hand: the blows of MeleeWieldable (clicks that wait their turn, aim, tired blows) with style "fists": left, right, and a wide one from the
##   shoulder when the button is held. Weaker than anything he can pick up.
## His hands are the ones that do the powers (PowerHands); a power or a throw has them first.

signal shove_started(with_weapon: bool)
signal shoved(count: int)

const DEF := preload("res://game/player/bare_hands.tres")
## From one shove to the next, and from the key to the palms on its chest (s).
const SHOVE_TIME := 0.55
const SHOVE_LANDS := 0.11
## From his middle to theirs (m), to either side (degrees), and how many at once.
const SHOVE_REACH := 1.7
const SHOVE_SIDE := 58.0
const SHOVE_MOST := 3
const SHOVE_BACK := 1.5
const SHOVE_BREATH := 6.0
## How long a walker has lost its footing (s).
const SHOVE_STUN := 1.1
## A key pressed in the middle of a blow is kept for so long (s).
const KEPT := 0.4
## The fists come down when nothing has happened for so long (s).
const REST := 1.1

var _shove_t := 10.0           # since the last shove began
var _landed := true
var _weak := false
var _wanted := 0.0
var _past := {}                # infected he can brush past -> until when (PlayClock)
var _v_at := -1


func _ready() -> void:
	def = DEF
	position = REST_POS
	rotation = REST_ROT
	swing_hit.connect(func(_t, _i): if hands(): hands().still = _stop)
	var n := get_parent()
	while n and !(n is PlayerController):
		n = n.get_parent()
	if n:
		_find.call_deferred(n)


func _find(p: Node) -> void:
	player_interaction_component = p.get("player_interaction_component")


func accepts_item(_it: InventoryItemPD) -> bool:
	return false


func hands() -> PowerHands:
	var p := _player()
	var c := p.get_node_or_null(^"PowerCaster") if p else null
	return c.get("hands") as PowerHands if c else null


## Nothing else has his hands, and he is on his own feet.
func able() -> bool:
	var p := _player()
	if p == null or p.is_movement_paused or bool(p.get("is_showing_ui")) or p.has_meta(&"in_vehicle") or get_tree().paused:
		return false
	var d := Damageable.on(p)
	if d and d.is_dead:
		return false
	var h := hands()
	return h != null and h.is_inside_tree() and h.is_free() and p.get_node(^"PowerCaster").get("casting") == null


func can_punch() -> bool:
	var pic := player_interaction_component
	return able() and !pic.is_wielding and !pic.is_changing_wieldables and !pic.is_carrying and get_tree().get_first_node_in_group(&"hands_full") == null


func _input(_event: InputEvent) -> void:
	if player_interaction_component == null:
		return
	if Input.is_action_just_pressed(&"melee") and _v_at != Engine.get_process_frames():
		_v_at = Engine.get_process_frames()
		if !shove() and able():
			_wanted = KEPT
	if Input.is_action_just_pressed(&"action_primary") and can_punch():
		action_primary(null, false)
	if Input.is_action_just_released(&"action_primary"):
		action_primary(null, true)


func action_secondary(_is_released: bool) -> void:
	pass


#region The shove
## Pushes whoever is right before him (the key calls this; tests may too). Returns whether it began.
func shove() -> bool:
	var pic := player_interaction_component
	if !able() or _shove_t < SHOVE_TIME or pic.is_changing_wieldables:
		return false
	var w : Node = pic.equipped_wieldable_node if pic.is_wielding else null
	if (w is MeleeWieldable and !(w as MeleeWieldable).let_go()) or !let_go():
		return false      # in the middle of a blow: right after it
	if w is RangedWieldable:
		(w as RangedWieldable).break_off_reload()
	for n in get_tree().get_nodes_in_group(&"hands_full"):      # what he carries or pushes is set down first
		n.call(&"set_down")
	var p := _player()
	var st := p.get_attribute("stamina")
	_weak = st != null and st.value_current < SHOVE_BREATH
	if st:
		st.subtract(minf(SHOVE_BREATH, st.value_current))
	_shove_t = 0.0
	_landed = false
	_wanted = 0.0
	hands().play(&"push" if w == null else &"push_off")
	shove_started.emit(w != null)
	return true


func _shove_lands() -> void:
	_landed = true
	var p := _player()
	var fwd := -p.global_basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var found := []
	for e in EntityRegistry.get_entities(&"infected") + get_tree().get_nodes_in_group(&"penglai_guard"):
		var b := e as CharacterBody3D
		if b == null or bool(b.get("is_dead")):
			continue
		var to := b.global_position - (p.global_position - Vector3(0, 1.0, 0))
		if absf(to.y) > 1.3:
			continue
		to.y = 0.0
		if to.length() > SHOVE_REACH or (to.length() > 0.35 and rad_to_deg(fwd.angle_to(to)) > SHOVE_SIDE) or !_clear_to(b, p):
			continue
		found.append([to.length(), b, to])
	found.sort_custom(func(x, y): return x[0] < y[0])
	var n := 0
	for f in found.slice(0, SHOVE_MOST):
		var away := ((f[2] as Vector3).normalized() * 0.6 + fwd * 0.6).normalized()
		if f[1] is Infected:
			if (f[1] as Infected).shove(away, SHOVE_BACK * (0.35 if _weak else 1.0), 0.0 if _weak else SHOVE_STUN, p.global_position):
				p.add_collision_exception_with(f[1])
				_past[f[1]] = PlayClock.seconds() + SHOVE_STUN
		else:      # a guard takes it as an attack
			var info := DamageInfo.new(1.0, DamageInfo.Type.BLUNT, p).at((f[1] as Node3D).global_position + Vector3(0, 1.2, 0), away)
			info.stagger = true
			Damageable.deal(f[1], info)
		n += 1
	NoiseSystem.emit_noise(p.global_position, 4.0 if n > 0 else 2.0, 0.15, NoiseEvent.Type.OTHER, p)
	shoved.emit(n)


func _clear_to(b: Node3D, p: Node3D) -> bool:
	var q := PhysicsRayQueryParameters3D.create(p.global_position, Vector3(b.global_position.x, p.global_position.y, b.global_position.z), 1, [(p as CollisionObject3D).get_rid(), (b as CollisionObject3D).get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()


## Whoever has its footing back stands in his way again, once he is not in the middle of it.
func _let_stand() -> void:
	for b in _past.keys():
		if !is_instance_valid(b):
			_past.erase(b)
			continue
		var d : Vector3 = b.global_position - _player().global_position
		if PlayClock.seconds() > _past[b] and Vector2(d.x, d.z).length() > 0.75:
			_player().remove_collision_exception_with(b)
			_past.erase(b)
#endregion


#region The fists
func _draw_back(already: float) -> void:
	super(already)
	if able():
		hands().play(StringName("fist_draw_" + String(_next_light())))
		hands().t = already


func start_swing(is_heavy: bool) -> bool:
	if !can_punch() or !super(is_heavy):
		state = Mode.IDLE
		return false
	hands().play(StringName("fist_" + String(move_name)), def.light_time / _duration if tired else 1.0)
	hands().t = _t
	return true


## A fist draws blood only with his whole weight behind it.
func _show_hit(collider: Node, at: Vector3, way: Vector3) -> void:
	if heavy or !ImpactFx.is_flesh(collider):
		super(collider, at, way)
	else:
		ImpactFx.burst(get_tree(), at, way, &"dust")


func _physics_process(delta: float) -> void:
	if player_interaction_component == null:
		return
	_shove_t += delta
	if !_landed and _shove_t >= SHOVE_LANDS:
		_shove_lands()
	if _wanted > 0.0:
		_wanted -= delta
		shove()
	if !_past.is_empty():
		_let_stand()
	if state != Mode.IDLE and !can_punch():      # something came into his hand, or a screen opened
		state = Mode.IDLE
		_forget()
	if state != Mode.IDLE or _since < 10.0:
		super(delta)
	var h := hands()
	if h and state == Mode.IDLE and String(h.move).begins_with("fist_") and h.move != &"fist_down" and (_since > REST or !can_punch()):
		h.play(&"fist_down")
#endregion
