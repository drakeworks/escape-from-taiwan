class_name DamageInfo
extends RefCounted
## One hit (WP-016, D-039): everything that hurts the player, infected, survivors or objects is described
## by a DamageInfo and applied through [Damageable].

enum Type { BLUNT, SHARP, BULLET, EXPLOSION, FALL, BITE, ENVIRONMENTAL }

## Raw amount before hit-zone and armour multipliers.
var amount : float
var type : Type
## Who or what caused it (player, infected, hazard, weapon...); may be null.
var source : Node
var hit_position := Vector3.ZERO
## Direction of travel of the hit (attacker → target), normalised or zero.
var direction := Vector3.ZERO
## Set from the [HitZone] that was hit (&"" = no zone: body hit).
var hit_zone : StringName = &""
## Forces a stagger reaction regardless of the amount (heavy melee, WP-018).
var stagger := false
## A quick blow by hand (WP-244): some need more of these to be thrown out of their stride ([member InfectedSettings.stagger_quick_damage]).
var quick := false
## A blow's weight (WP-244): the moment both stop dead on contact (s), and how far it drives whoever it meets (m; one of 100 health).
var hold := 0.0
var push := 0.0
var zone_multiplier := 1.0
## Set by [Damageable.apply_damage]: the health actually removed (0 when ignored).
var applied := 0.0


func _init(p_amount := 0.0, p_type := Type.BLUNT, p_source : Node = null) -> void:
	amount = p_amount
	type = p_type
	source = p_source


func at(position: Vector3, dir := Vector3.ZERO) -> DamageInfo:
	hit_position = position
	direction = dir.normalized() if dir != Vector3.ZERO else Vector3.ZERO
	return self


static func type_name(t: Type) -> String:
	return String(Type.keys()[t]).to_lower()


## Continuous or non-hit damage: not limited by the invulnerability window.
static func is_continuous(t: Type) -> bool:
	return t == Type.FALL or t == Type.ENVIRONMENTAL
