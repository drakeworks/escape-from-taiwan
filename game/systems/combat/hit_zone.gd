class_name HitZone
extends Node
## Tags its parent collider (a body or Area3D under a character) as a hit zone (WP-016): head, torso,
## limbs... Weapons call [method Damageable.deal] with the collider they hit; the zone sets the
## multiplier and finds the Damageable.

const HEAD := &"head"
const TORSO := &"torso"
const LIMB := &"limb"

@export var zone : StringName = TORSO
@export var multiplier := 1.0
## Per damage type, replaces [member multiplier] (type name → multiplier, e.g. {"bullet": 2.5}).
@export var type_multipliers := {}
## Empty: the first Damageable found among the ancestors' children.
@export var damageable_path : NodePath


func _ready() -> void:
	add_to_group(&"hit_zone")


func multiplier_for(type: DamageInfo.Type) -> float:
	return float(type_multipliers.get(DamageInfo.type_name(type), multiplier))


func damageable() -> Damageable:
	if !damageable_path.is_empty():
		return get_node_or_null(damageable_path) as Damageable
	var n := get_parent()
	while n:
		var d := Damageable.on(n)
		if d:
			return d
		n = n.get_parent()
	return null


## The HitZone tagging [param collider], or null.
static func of(collider: Node) -> HitZone:
	if collider == null:
		return null
	if collider is HitZone:
		return collider
	for c in collider.get_children():
		if c is HitZone:
			return c
	return null
