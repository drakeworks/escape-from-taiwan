extends "res://tools/qa/test_case.gd"
## WP-024: infected melee attacks. In reach: Attack state, wind-up, damage to the player through its
## Damageable (source = infected); cooldown between hits; stepping out of reach during the wind-up
## dodges (attack_missed, back to Chase); bites do bite damage and emit exposure, swipes do not; a
## stagger during the wind-up cancels the hit; god mode: no damage, no exposure.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-40.5, 0.3, 128.0)

var p : EFTPlayer
var inf : Infected
var hp : CogitoHealthAttribute
var hits := []


func _engage(dist := 1.2) -> void:
	hp.set_attribute(100, 100)
	inf.stop()
	inf.global_position = SPOT
	inf.facing_node.rotation.y = 0.0
	place_player(p, SPOT + Vector3(0, 0.9, -dist), SPOT + Vector3(0, 1.0, 0))
	inf.perception.reset()
	inf.perception.awareness = 1.0
	inf.perception.last_known_position = p.global_position
	inf.perception.has_last_known = true
	inf.state_machine.transition_to(&"Chase")
	await frames(3)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	var scene := get_tree().current_scene
	p = find_player() as EFTPlayer
	hp = p.get_attribute("health") as CogitoHealthAttribute
	var s := (load("res://game/characters/infected/walker.tres") as InfectedSettings).duplicate() as InfectedSettings
	s.bite_chance = 0.0
	inf = (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
	inf.settings = s
	scene.add_child(inf)
	inf.global_position = SPOT
	await seconds(1.0)
	inf.perception.light_override = 1.0
	p.damageable.damaged.connect(func(i): if i.source == inf: hits.append([Time.get_ticks_msec() / 1000.0, i]))
	var started := []
	inf.attack_started.connect(func(k): started.append(k))
	var missed := []
	inf.attack_missed.connect(func(): missed.append(true))
	var exposures := []
	inf.exposure.connect(func(t, a): exposures.append([t, a]))

	# In reach: Attack, wind-up, swipe damage through the player's Damageable.
	await _engage()
	await wait_until(func(): return inf.current_state() == &"Attack", 3.0)
	var t0 := Time.get_ticks_msec() / 1000.0
	await wait_until(func(): return hits.size() >= 1, 3.0)
	var delay : float = hits[0][0] - t0 if hits.size() else -1.0
	check(hits.size() == 1 and hits[0][1].type == DamageInfo.Type.BLUNT and is_equal_approx(hits[0][1].applied, s.attack_damage)
		and is_equal_approx(hp.value_current, 100.0 - s.attack_damage) and delay >= s.attack_windup - 0.1 and started == [&"swipe"]
		and inf.humanoid.current_action == &"attack_1" and exposures.is_empty(),
		"in reach it attacks: swipe after a %.2f s wind-up does %.0f blunt damage to the player (health %.0f), attack clip played, no exposure" % [delay, s.attack_damage, hp.value_current])

	# Cooldown between hits.
	hits.clear()
	hp.set_attribute(100, 100)
	await seconds(5.0)
	var gaps := []
	for i in range(1, hits.size()):
		gaps.append(snappedf(hits[i][0] - hits[i - 1][0], 0.01))
	check(hits.size() >= 2 and hits.size() <= 4 and gaps.all(func(g): return g >= s.attack_cooldown + s.attack_windup - 0.15),
		"cooldown respected: %d hits in 5 s, %s s apart (cooldown %.1f + wind-up %.1f)" % [hits.size(), gaps, s.attack_cooldown, s.attack_windup])

	# Dodge: step out of reach during the wind-up.
	await wait_until(func(): return (inf.state_machine.current_state as InfectedAttackState).phase == InfectedAttackState.Phase.COOLDOWN, 3.0)
	hits.clear()
	missed.clear()
	var n0 := started.size()
	await wait_until(func(): return started.size() > n0, 4.0)
	place_player(p, SPOT + Vector3(0, 0.9, -4.0), SPOT + Vector3(0, 1.0, 0))
	await seconds(s.attack_windup + 0.2)
	check(hits.is_empty() and missed.size() == 1, "stepping back 4 m during the wind-up dodges the hit (attack_missed)")
	await seconds(s.attack_recovery + 0.3)
	check(inf.current_state() == &"Chase" or inf.current_state() == &"Attack", "after the miss it chases again (%s)" % inf.current_state())

	# Bites: bite damage and exposure.
	s.bite_chance = 1.0
	await _engage()
	hits.clear()
	exposures.clear()
	await wait_until(func(): return hits.size() >= 1, 4.0)
	check(hits.size() == 1 and hits[0][1].type == DamageInfo.Type.BITE and is_equal_approx(hits[0][1].applied, s.bite_damage)
		and exposures.size() == 1 and exposures[0][0] == p and is_equal_approx(exposures[0][1], s.bite_exposure) and inf.humanoid.current_action == &"attack_2",
		"a bite does %.0f bite damage and emits exposure %.2f for the player" % [s.bite_damage, s.bite_exposure])

	# A stagger during the wind-up cancels the hit.
	await wait_until(func(): return (inf.state_machine.current_state as InfectedAttackState).phase == InfectedAttackState.Phase.COOLDOWN, 3.0)
	hits.clear()
	var n1 := started.size()
	await wait_until(func(): return started.size() > n1, 4.0)
	inf.damageable.apply_damage(DamageInfo.new(30, DamageInfo.Type.BLUNT, p))
	await seconds(s.attack_windup + 0.2)
	check(hits.is_empty() and inf.current_state() == &"Stunned", "a heavy hit during the wind-up staggers it and cancels the attack")
	inf.health.set_attribute(100, 100)

	# God mode: no damage, no exposure.
	await seconds(s.stun_time + 0.3)
	Damageable.god_mode = true
	await _engage()
	hits.clear()
	exposures.clear()
	var landed := []
	inf.attack_landed.connect(func(t, i): landed.append(i))
	await wait_until(func(): return landed.size() >= 1, 4.0)
	Damageable.god_mode = false
	check(landed.size() >= 1 and landed[0].applied == 0.0 and exposures.is_empty() and is_equal_approx(hp.value_current, 100.0),
		"in god mode a bite lands but does no damage and no exposure")
	inf.queue_free()
