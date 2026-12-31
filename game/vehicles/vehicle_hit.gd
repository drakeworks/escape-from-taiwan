class_name VehicleHit
extends Damageable
## The car's "Damageable" (WP-058 stage 2, D-161): weapons that hit a vehicle damage it through the usual pipeline
## (Damageable.deal finds this child by name). It has no health of its own: [method apply_damage] hands the hit
## to [method DrivableCar.take_hit]. Not in the "damageable" group (nothing should hunt cars).


func _ready() -> void:
	pass


func apply_damage(info: DamageInfo) -> float:
	var car := get_parent() as DrivableCar
	info.applied = car.take_hit(info) if car else 0.0
	return info.applied
