extends State
## Survivor fights an infected in melee (WP-052): closes in and strikes every HIT_INTERVAL seconds.
## Back to the commanded mode when it dies or gets away; flees when badly hurt.

var enemy : Infected
var _cool := 0.0
var _repath := 0.0
var hits := 0


func enter(_previous: StringName, data: Dictionary) -> void:
	enemy = data.get("enemy", null)
	_cool = 0.3
	_repath = 0.0


func physics_update(delta: float) -> void:
	var s := target as Survivor
	if s.health_fraction() < Survivor.FLEE_HEALTH:
		transition_to(&"Flee")
		return
	if !is_instance_valid(enemy) or enemy.is_dead or enemy.global_position.distance_to(s.global_position) > Survivor.FIGHT_RANGE * 1.6:
		s.resume()
		return
	var d := enemy.global_position.distance_to(s.global_position)
	_cool -= delta
	if d > Survivor.HIT_RANGE:
		_repath -= delta
		if _repath <= 0.0:
			_repath = 0.4
			s.move_to(enemy.global_position, true)
		return
	s.stop()
	var to := enemy.global_position - s.global_position
	if s.facing_node and Vector2(to.x, to.z).length() > 0.05:
		s.facing_node.rotation.y = atan2(-to.x, -to.z)
	if _cool <= 0.0:
		_cool = Survivor.HIT_INTERVAL
		s.humanoid.play_action(&"attack_1")
		var info := DamageInfo.new(Survivor.HIT_DAMAGE, DamageInfo.Type.BLUNT, s).at(enemy.global_position + Vector3(0, 1.2, 0), to.normalized())
		enemy.damageable.apply_damage(info)
		hits += 1
