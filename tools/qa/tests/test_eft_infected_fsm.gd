extends "res://tools/qa/test_case.gd"
## WP-023: infected behaviour. Each transition on Lane A: noise -> Investigate -> (look around) ->
## Return -> Idle; sight -> Chase (runs, repaths, holds at attack range); lose sight -> Search ->
## Return; re-alert while searching -> Chase; heavy hit -> Stunned -> investigates where it came from;
## light hit while calm -> Investigate; leash; death -> Dead.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-40.5, 0.3, 128.0)
const FAR := Vector3(-18.0, 10.3, 156.05)   # the safehouse balcony: out of sight

var p : EFTPlayer
var inf : Infected
var per : Perception
var log := []


func _state() -> StringName:
	return inf.current_state()


func _wait_state(name: StringName, timeout: float) -> bool:
	return await wait_until(func(): return _state() == name, timeout)


func _player_to(pos: Vector3) -> void:
	place_player(p, pos, pos + Vector3(0, 0, -5))
	await frames(3)


func _calm() -> void:
	await _player_to(FAR)
	per.reset()
	inf.state_machine.transition_to(&"Idle")
	await frames(2)
	log.clear()


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	var scene := get_tree().current_scene
	p = find_player() as EFTPlayer
	var s := (load("res://game/characters/infected/walker.tres") as InfectedSettings).duplicate() as InfectedSettings
	s.awareness_decay = 0.5
	s.search_time = 3.0
	s.investigate_linger = 1.5
	s.wander_radius = 2.0
	inf = (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
	inf.settings = s
	scene.add_child(inf)
	inf.global_position = SPOT
	await seconds(1.0)
	per = inf.perception
	per.light_override = 1.0
	inf.state_machine.state_changed.connect(func(a, b): log.append(b))
	var names := inf.state_machine.states.keys()
	check([&"Idle", &"Wander", &"Investigate", &"Chase", &"Search", &"Return", &"Stunned", &"Dead"].all(func(n): return names.has(n))
		and _state() in Infected.CALM_STATES,
		"the infected has the framework Idle/Wander and the WP-023 states, and starts calm (%s)" % _state())

	# Noise -> Investigate -> Return -> Idle.
	await _calm()
	var noise_at := SPOT + Vector3(0, 0, -10)
	NoiseSystem.emit_noise(noise_at, 20.0, 0.6, NoiseEvent.Type.IMPACT, p)
	await frames(2)
	var investigating := _state() == &"Investigate"
	await wait_until(func(): return inf.global_position.distance_to(noise_at) < 3.0, 20.0)
	var reached := inf.global_position.distance_to(noise_at)
	await _wait_state(&"Idle", 30.0)
	check(investigating and reached < 3.0 and log.slice(0, 3) == [&"Investigate", &"Return", &"Idle"] and inf.global_position.distance_to(inf.home_position) < 1.5,
		"a noise 10 m away: Investigate (got within %.1f m), looks around, Return, Idle at home %s" % [reached, log])

	# Sight -> Chase: runs at the player, holds at attack range.
	await _calm()
	inf.facing_node.rotation.y = 0.0
	await _player_to(SPOT + Vector3(0, 0.9, -12))
	var chased := await _wait_state(&"Chase", 4.0)
	var top := [0.0]
	await wait_until(func():
		top[0] = maxf(top[0], inf.current_speed)
		return top[0] > s.run_speed * 0.8, 4.0)
	var run_speed : float = top[0]
	await wait_until(func(): return Vector2(inf.global_position.x - p.global_position.x, inf.global_position.z - p.global_position.z).length() <= s.attack_range + 0.3, 10.0)
	await seconds(0.6)
	var gap := Vector2(inf.global_position.x - p.global_position.x, inf.global_position.z - p.global_position.z).length()
	check(chased and run_speed > s.run_speed * 0.8 and gap <= s.attack_range + 0.3 and gap > s.attack_range - 0.4 and inf.current_speed < 0.3 and _state() in [&"Chase", &"Attack"],
		"seen 12 m ahead: Chase at %.1f m/s, stops %.2f m from the player (attack range %.1f) and attacks" % [run_speed, gap, s.attack_range])

	# The player backs off further up the lane (still in view): it repaths.
	var target2 := p.global_position + Vector3(0, 0, -6)
	await _player_to(target2)
	await seconds(2.5)
	var gap2 := Vector2(inf.global_position.x - p.global_position.x, inf.global_position.z - p.global_position.z).length()
	check(_state() in [&"Chase", &"Attack"] and gap2 < 2.5, "it follows the player to a new spot (%.1f m)" % gap2)

	# Lose sight -> Search -> Return.
	var last_seen := p.global_position
	await _player_to(FAR)
	var searched := await _wait_state(&"Search", 12.0)
	var searched_near := inf.global_position.distance_to(last_seen) < s.search_radius + 2.5
	var returned := await _wait_state(&"Return", s.search_time + 3.0)
	check(searched and searched_near and returned and per.state != Perception.Alert.ALERTED,
		"out of sight: it reaches the last known position, Search, then Return %s" % [log.slice(-4)])

	# Re-alert while searching -> Chase.
	await _calm()
	per.last_known_position = SPOT + Vector3(0, 0, -4)
	per.has_last_known = true
	inf.state_machine.transition_to(&"Search")
	await seconds(0.5)
	inf.facing_node.rotation.y = 0.0
	await _player_to(SPOT + Vector3(0, 0.9, -9))
	inf.stop()
	inf.facing_node.rotation.y = 0.0
	check(await _wait_state(&"Chase", 5.0), "seen again while searching: back to Chase")

	# Heavy hit -> Stunned -> investigate where it came from; light hit while calm -> Investigate.
	await _calm()
	var from := SPOT + Vector3(6, 0, 0)
	var src := Node3D.new()
	scene.add_child(src)
	src.global_position = from
	inf.damageable.apply_damage(DamageInfo.new(30, DamageInfo.Type.BLUNT, src))
	await frames(2)
	var stunned := _state() == &"Stunned"
	var suspicious_after_hit := per.state == Perception.Alert.SUSPICIOUS
	var still := inf.current_speed < 0.1
	await _wait_state(&"Investigate", s.stun_time + 1.0)
	var inv_point := (inf.state_machine.current_state as InfectedInvestigateState).point if _state() == &"Investigate" else Vector3.INF
	check(stunned and still and inv_point.distance_to(from) < 0.1 and suspicious_after_hit,
		"a heavy hit makes it suspicious and stuns it (%.1f s), then it investigates where the hit came from" % s.stun_time)
	await _calm()
	inf.damageable.apply_damage(DamageInfo.new(5, DamageInfo.Type.BLUNT, src))
	await frames(2)
	check(_state() == &"Investigate", "a light hit while calm: Investigate (no stun)")
	src.queue_free()

	# Leash: chasing far from home gives up.
	await _calm()
	inf.home_position = inf.global_position + Vector3(0, 0, 60)
	s.leash_distance = 45.0
	per.awareness = 1.0
	per.last_known_position = inf.global_position
	inf.state_machine.transition_to(&"Chase")
	await frames(3)
	check(_state() == &"Return", "beyond the leash (%.0f m from home) it gives up and returns" % s.leash_distance)
	inf.home_position = inf.global_position

	# Death -> Dead.
	await _calm()
	inf.damageable.apply_damage(DamageInfo.new(500, DamageInfo.Type.BLUNT))
	await frames(2)
	NoiseSystem.emit_noise(inf.global_position + Vector3(0, 0, -3), 20.0, 1.0, NoiseEvent.Type.GUNSHOT, p)
	await frames(2)
	check(_state() == &"Dead" and inf.state_machine.process_mode == Node.PROCESS_MODE_DISABLED, "death: Dead state, the machine stops, noises change nothing")
	inf.queue_free()
