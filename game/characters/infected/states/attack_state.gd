class_name InfectedAttackState
extends InfectedState
## Melee attack on the target (WP-024, D-046). Entered from Chase at attack range with the target in
## sight. Cycle: wind-up (attack clip, facing the target) → one hit check at the impact time (sphere in
## front of the body; leaving reach during the wind-up dodges it) → recovery → cooldown (keeps facing,
## attacks again if still in reach) – back to Chase when the target leaves reach or sight.
## A bite does bite damage and emits Infected.exposure when it hurts.

enum Phase { WINDUP, RECOVERY, COOLDOWN }

var phase : Phase = Phase.COOLDOWN
var kind : StringName = &"swipe"
var _t := 0.0
var _cooldown_left := 0.0
var attacks := 0


func enter(_previous: StringName, _data: Dictionary) -> void:
	var inf := infected()
	inf.stop()
	inf.velocity.x = 0.0
	inf.velocity.z = 0.0
	inf.current_speed = 0.0
	if _cooldown_left <= 0.0:
		_start_attack()
	else:
		phase = Phase.COOLDOWN


func exit(_next: StringName) -> void:
	# An interrupted wind-up never lands; the cooldown keeps running from where it was.
	if phase == Phase.WINDUP:
		_cooldown_left = settings().attack_cooldown * 0.5
	phase = Phase.COOLDOWN


func _in_reach() -> bool:
	var per := perception()
	if per.target == null or !per.can_see_target:
		return false
	var d := per.target.global_position - infected().global_position
	d.y = 0.0
	return d.length() <= settings().attack_range + 0.3


func _start_attack() -> void:
	var s := settings()
	kind = &"bite" if randf() < s.bite_chance else &"swipe"
	phase = Phase.WINDUP
	_t = s.attack_windup
	attacks += 1
	infected().humanoid.play_action(&"attack_2" if kind == &"bite" else &"attack_1", s.attack_windup)
	infected().attack_started.emit(kind)


func physics_update(delta: float) -> void:
	var per := perception()
	var s := settings()
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)
	if per.target and phase != Phase.RECOVERY and !infected().is_spent():
		face(per.target.global_position, delta)
	match phase:
		Phase.WINDUP:
			_t -= delta
			if _t <= 0.0:
				_impact()
				infected().spend()
				phase = Phase.RECOVERY
				_t = s.attack_recovery
				_cooldown_left = s.attack_cooldown
		Phase.RECOVERY:
			_t -= delta
			if _t <= 0.0:
				phase = Phase.COOLDOWN
		Phase.COOLDOWN:
			if !_in_reach():
				transition_to(&"Chase")
			elif _cooldown_left <= 0.0:
				_start_attack()


## The hit check: bodies in a sphere in front of the infected; the first with a Damageable that is
## not this infected is hit.
func _impact() -> void:
	var inf := infected()
	var s := settings()
	var fwd := perception().forward()
	var center := inf.global_position + fwd * s.attack_reach + Vector3(0, s.attack_height, 0)
	var shape := SphereShape3D.new()
	shape.radius = s.attack_hit_radius
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = shape
	q.transform = Transform3D(Basis(), center)
	q.collision_mask = 1 | 4 | 8   # Environment (the player's body), Player, and AI (WP-144: Penglai's guards)
	q.exclude = [inf.get_rid()]
	for r in inf.get_world_3d().direct_space_state.intersect_shape(q, 8):
		var body := r.collider as Node
		var d := Damageable.on(body)
		if d == null or body == inf or (body is Infected and !inf.has_meta(&"puppet") and !(body as Infected).has_meta(&"puppet")):
			continue   # never another infected, except a Puppet's (WP-108) and those it fights
		var bite := kind == &"bite"
		var info := DamageInfo.new(s.bite_damage if bite else s.attack_damage, DamageInfo.Type.BITE if bite else DamageInfo.Type.BLUNT, inf)
		info.at(center, fwd)
		d.apply_damage(info)
		if !bite and s.attack_knockback > 0.0 and info.applied > 0.0 and body.has_method("push"):
			var away := Vector3(fwd.x, 0.0, fwd.z).normalized()
			body.push(away * s.attack_knockback + Vector3.UP * s.attack_knockback * 0.25)
		inf.attack_landed.emit(body as Node3D, info)
		if bite and info.applied > 0.0:
			inf.exposure.emit(body as Node3D, s.bite_exposure)
		return
	inf.attack_missed.emit()
