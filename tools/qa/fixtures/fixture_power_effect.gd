extends PowerEffect
## Test power (WP-105, tools/qa/fixtures, not shipped): one burst 3 m ahead of the caster, radius 4 m,
## 30 damage and a knockback arc for every infected in it.

const RADIUS := 4.0
const DAMAGE := 30.0

var hits := 0


func begin() -> void:
	var center := global_position + forward * 3.0
	for inf in infected_in(center, RADIUS):
		hit(inf, DAMAGE, center)
		hits += 1
	NoiseSystem.emit_noise(center, 20.0, 0.8, NoiseEvent.Type.IMPACT, caster)
	await get_tree().create_timer(0.5).timeout
	end()
