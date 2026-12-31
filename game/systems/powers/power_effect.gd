class_name PowerEffect
extends Node3D
## Base of a power's effect (WP-105): instanced by the PowerCaster at the end of the wind-up, placed at
## the caster's feet facing its view. Subclasses implement begin() and free themselves when done.
## Shared helpers: infected in a radius, damage, and the knockback arc (Infected.fling).

signal finished

var caster : Node3D
var definition : PowerDefinition
## View direction (flat) at the moment of casting.
var forward := Vector3.FORWARD
## The power's upgrade tier when cast (WP-109): 0 base, 1 Refined, 2 Potent.
var tier := 0
const WORLD_MASK := 1   # the world collision layer


#region What it is made of (WP-218)
## The caster's own hands, while he uses a power (PowerHands); null for what the world itself sets off.
func hands() -> PowerHands:
	var pc := caster.get_node_or_null(^"PowerCaster") as PowerCaster if caster and is_instance_valid(caster) else null
	return pc.hands if pc else null


## Whether the picture is seen through his own eyes (his sight is not the third-person camera's).
func _own_eyes() -> bool:
	var h := hands()
	return h == null or !h.outside


func particles() -> PowerParticles:
	return PowerParticles.of(get_tree())


func sound(n: StringName, at: Vector3, db := 0.0, pitch := 1.0, reach := 9.0) -> AudioStreamPlayer3D:
	return PowerFx.sound(get_tree(), n, at, db, pitch, reach)


## The view shakes by [param amount] m for [param sec] (CombatFeedback, which knows whether the player wants that).
func shake(amount: float, sec: float) -> void:
	var cf := caster.get_node_or_null(^"CombatFeedback") if caster and is_instance_valid(caster) else null
	if cf and cf.has_method("quake"):
		cf.quake(amount, sec)


## The ground under [param p].
func ground(p: Vector3) -> Vector3:
	var h := clip_to_world(p + Vector3(0, 0.4, 0), p - Vector3(0, 3.0, 0), 0.0)
	return h if h.y > p.y - 2.9 else Vector3(p.x, global_position.y - 0.9, p.z)
#endregion


## How much stronger the power's signature number is at this tier (1.0, or 1.3 when Potent; WP-109).
func potency() -> float:
	return PowerUpgrades.potency(tier)


func begin() -> void:
	end()


func end() -> void:
	finished.emit()
	queue_free()


## Living infected within [param radius] of [param center] (flat distance, within 3 m in height).
func infected_in(center: Vector3, radius: float) -> Array[Infected]:
	var out : Array[Infected] = []
	for e in EntityRegistry.get_entities(&"infected"):
		var inf := e as Infected
		if inf == null or inf.is_dead or !inf.is_inside_tree():
			continue
		var d := inf.global_position - center
		if absf(d.y) < 3.0 and Vector2(d.x, d.z).length() <= radius:
			out.append(inf)
	return out


## True if no world geometry stands between [param from] and [param inf]'s chest: powers never reach
## through walls (WP-128).
func clear_to(inf: Infected, from: Vector3) -> bool:
	return get_world_3d().direct_space_state.intersect_ray(_world_ray(from, inf.global_position + Vector3(0, 1.0, 0))).is_empty()


## The first world surface on the way from [param from] to [param to], pulled back [param margin] m
## towards [param from]; [param to] itself when the way is clear.
func clip_to_world(from: Vector3, to: Vector3, margin := 0.3) -> Vector3:
	var hit_info := get_world_3d().direct_space_state.intersect_ray(_world_ray(from, to))
	if hit_info.is_empty():
		return to
	return (hit_info.position as Vector3) - (to - from).normalized() * margin


## A world-layer ray that ignores the caster (the player's own body is on the world layer).
func _world_ray(from: Vector3, to: Vector3) -> PhysicsRayQueryParameters3D:
	var q := PhysicsRayQueryParameters3D.create(from, to, WORLD_MASK)
	if caster is CollisionObject3D:
		q.exclude = [(caster as CollisionObject3D).get_rid()]
	return q


## Damages [param inf] and throws it along a knockback arc away from [param from] (D-083).
func hit(inf: Infected, damage: float, from: Vector3, speed := 7.0, up := 4.5, type := DamageInfo.Type.EXPLOSION) -> float:
	var dir := inf.global_position - from
	dir.y = 0.0
	if dir.length() < 0.05:
		dir = forward
	dir = dir.normalized()
	var info := DamageInfo.new(damage, type, caster).at(inf.global_position + Vector3(0, 1.0, 0), dir)
	var applied := inf.damageable.apply_damage(info)
	inf.fling(dir * speed + Vector3.UP * up)
	return applied
