extends Node
class_name CombatFeedback
## Combat feedback for the EFT player (WP-020, D-062), driven only by signals:
## - hits dealt: the wieldables' `swing_hit` (melee) and `impact` (ranged, projectiles) signals become a
##   hit marker (body / head / kill) and its sound (made for it, WP-187: tools/audio/make_hits.py); other damage sources (throwables, powers)
##   call [method report_hit] with the same DamageInfo;
## - hits taken: the player's Damageable `damaged` signal becomes a direction indicator pointing at the
##   attacker, a short camera shake (accessibility setting escape_from_taiwan/accessibility/camera_shake)
##   and the hurt sound. Damage over time (bleeding, hunger) and falls get no indicator or shake.
## - the view goes with his own blows (WP-244): a little with the swing, a short kick when it meets somebody; not with
##   reduced motion or without camera shake;
## - blood at the edges of the view (WP-206): with each wound, and steadily while Zhen has little health left.
## The infected's stagger on heavy hits is theirs (Infected._on_damaged -> Stunned, WP-023/024).

signal hit_confirmed(target: Node, info: DamageInfo, kind: StringName)
signal hurt(info: DamageInfo, angle: float)

const SHAKE_SETTING := "escape_from_taiwan/accessibility/camera_shake"
const SOUNDS := {
	&"body": preload("res://assets/Audio/Combat/hit_body.ogg"),
	&"head": preload("res://assets/Audio/Combat/hit_head.ogg"),
	&"kill": preload("res://assets/Audio/Combat/hit_kill.ogg"),
	&"hurt": preload("res://assets/Audio/Combat/hurt.ogg"),
}
## They lie over the blow itself (WeaponAudio): quieter than it, but for the last one.
const CUE_DB := {&"body": -5.0, &"head": -1.0, &"kill": 0.0, &"hurt": -1.0}
## Camera offset (m) per point of damage taken, and its cap.
const SHAKE_PER_DAMAGE := 0.006
const SHAKE_MAX := 0.08
const SHAKE_TIME := 0.3

@export var sounds_enabled := true

var player : Node3D
var hud : CombatFeedbackHUD
var camera : Camera3D
var last_kind : StringName = &""
var _hp : CogitoAttribute
var _look_in := 0.0
var _cued := {}                  # kind -> when it was heard last (ms)
var _shake := 0.0
var _shake_left := 0.0
## The kick now and how fast it changes (radians: pitch, yaw, roll); what of it is in the camera's rotation already.
var _kick := Vector3.ZERO
var _kick_v := Vector3.ZERO
var _kicked := Vector3.ZERO


func _ready() -> void:
	player = get_parent() as Node3D
	hud = CombatFeedbackHUD.new()
	add_child(hud)
	_bind.call_deferred()


func _bind() -> void:
	var d := Damageable.on(player)
	if d:
		d.damaged.connect(_on_hurt)
	camera = player.get_node_or_null(^"Neck/Head/Eyes/Camera") as Camera3D
	var w := player.get_node_or_null(^"Neck/Head/Wieldables")
	if w:
		for n in w.get_children():
			if n.has_signal(&"swing_hit"):
				n.swing_hit.connect(func(target, info): report_hit(target, info))
			if n is MeleeWieldable:
				var m := n as MeleeWieldable
				m.swing_started.connect(func(_heavy): kick(MeleeMoves.move(m.move_name).lean * 0.45))
				m.swing_hit.connect(func(_target, _info): kick(MeleeMoves.move(m.move_name).lean * (1.0 + (1.8 * m.def.light_time if m.def else 1.0)) * (1.7 if m.heavy else 0.8)))
			if n is BareHands:
				(n as BareHands).shoved.connect(func(many): kick(Vector3(-0.6 if many > 0 else -0.2, 0.0, 0.0)))
			if n.has_signal(&"impact"):
				n.impact.connect(func(_pos, collider, info): report_hit(collider, info))


## Kind of a confirmed hit: &"kill" if the target died, &"head" for a head-zone hit, else &"body".
static func kind_of(target: Node, info: DamageInfo) -> StringName:
	var hz := HitZone.of(target) if target else null
	var d : Damageable = hz.damageable() if hz else Damageable.on(target)
	if d and d.is_dead:
		return &"kill"
	if info.hit_zone == HitZone.HEAD:
		return &"head"
	return &"body"


## A hit the player dealt (any weapon or effect). Ignored if it did no damage.
func report_hit(target: Node, info: DamageInfo) -> void:
	if info == null or info.applied <= 0.0:
		return
	var kind := kind_of(target, info)
	last_kind = kind
	hud.show_hit(kind)
	_sound(kind)
	hit_confirmed.emit(target, info, kind)


## Screen angle (radians, 0 = ahead, positive = to the right) from the player's view to [param world_pos].
func angle_to(world_pos: Vector3) -> float:
	var view := camera.global_transform.basis if camera else player.global_transform.basis
	var to := world_pos - player.global_position
	var fwd := -view.z
	var right := view.x
	fwd.y = 0.0
	right.y = 0.0
	return atan2(to.dot(right.normalized()), to.dot(fwd.normalized()))


func _on_hurt(info: DamageInfo) -> void:
	if info.applied <= 0.0 or DamageInfo.is_continuous(info.type) or info.type == DamageInfo.Type.FALL or info.type == DamageInfo.Type.ENVIRONMENTAL:
		return
	var angle := 0.0
	var has_dir := false
	if info.source is Node3D and info.source != player and (info.source as Node3D).is_inside_tree():
		angle = angle_to((info.source as Node3D).global_position)
		has_dir = true
	elif info.direction != Vector3.ZERO:
		angle = angle_to(player.global_position - info.direction)
		has_dir = true
	if has_dir:
		hud.show_hurt(angle)
	if shake_enabled():
		_shake = minf(SHAKE_MAX, info.applied * SHAKE_PER_DAMAGE)
		_shake_left = SHAKE_TIME
	hud.show_wound(info.applied)
	_sound(&"hurt")
	hurt.emit(info, angle)


const KICK_PULL := 260.0      ## the spring that brings the view back (1/s2), and how soon it is still
const KICK_REST := 27.0


## Turns the view for a moment: [param degrees] (pitch, yaw, roll) at the furthest.
func kick(degrees: Vector3) -> void:
	var acc := get_node_or_null(^"/root/Accessibility")
	if !shake_enabled() or (acc and float(acc.motion()) <= 0.0):
		return
	_kick_v += degrees * (PI / 180.0) * sqrt(KICK_PULL) * 2.3


func _spring(delta: float) -> void:
	if _kick == Vector3.ZERO and _kick_v == Vector3.ZERO:
		return
	var left := minf(delta, 0.1)
	while left > 0.0:
		var dt := minf(left, 1.0 / 120.0)
		_kick_v += (-_kick * KICK_PULL - _kick_v * KICK_REST) * dt
		_kick += _kick_v * dt
		left -= dt
	if _kick.length() < 0.0002 and _kick_v.length() < 0.003:
		_kick = Vector3.ZERO
		_kick_v = Vector3.ZERO
	camera.rotation += _kick - _kicked      # (added and taken away again: where he looks stays his own)
	_kicked = _kick


static func shake_enabled() -> bool:
	return bool(ProjectSettings.get_setting(SHAKE_SETTING, true))


## The ground shakes for [param seconds], by [param amount] metres of the view (WP-215).
func quake(amount: float, seconds: float) -> void:
	if shake_enabled():
		_shake = amount * SHAKE_TIME / seconds
		_shake_left = seconds


## Current shake amplitude (m; tests).
func shake_amount() -> float:
	return _shake * (_shake_left / SHAKE_TIME) if _shake_left > 0.0 else 0.0


func _process(delta: float) -> void:
	_look_in -= delta
	if _look_in <= 0.0:
		_look_in = 0.25
		if _hp == null and player.get("player_attributes") is Array:
			for a in player.player_attributes:
				if a and a.attribute_name == "health":
					_hp = a
		hud.health = clampf(_hp.value_current / maxf(_hp.value_max, 1.0), 0.0, 1.0) if is_instance_valid(_hp) else 1.0
	if camera == null:
		return
	_spring(delta)
	if _shake_left <= 0.0:
		if camera.h_offset != 0.0 or camera.v_offset != 0.0:
			camera.h_offset = 0.0
			camera.v_offset = 0.0
		return
	var a := shake_amount()
	camera.h_offset = randf_range(-a, a)
	camera.v_offset = randf_range(-a, a)
	_shake_left -= delta


func _sound(kind: StringName) -> void:
	var now := Time.get_ticks_msec()
	if now - int(_cued.get(kind, -1000)) < 50:      # eight pellets, one hit (WP-249: eight times the same sound at once is 18 dB louder)
		return
	_cued[kind] = now
	if sounds_enabled and SOUNDS.has(kind):
		Audio.play_sound(SOUNDS[kind]).volume_db = float(CUE_DB.get(kind, 0.0))
