extends "res://tools/qa/test_case.gd"
## WP-022: infected perception. Sight on a timer: sees the player in the cone with line of sight, not
## behind a wall, not behind its back, not beyond range, but up close from any side; crouching in the
## dark raises awareness much more slowly; awareness decays and the state steps down; hearing sets an
## investigate target (gunshot at range), ignores quiet far noises and infected sources, and cannot
## alert on its own; debug overlay; off when dead.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-40.5, 0.3, 128.0)

var p : EFTPlayer
var inf : Infected
var per : Perception


func _put_player(offset: Vector3) -> void:
	place_player(p, SPOT + offset + Vector3(0, 0.9, 0), SPOT + Vector3(0, 1.0, 0))
	await frames(3)


func _fresh() -> void:
	per.reset()
	per.target = null


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	var scene := get_tree().current_scene
	p = find_player() as EFTPlayer
	var s := (load("res://game/characters/infected/walker.tres") as InfectedSettings).duplicate() as InfectedSettings
	s.awareness_decay = 0.4
	inf = (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
	inf.settings = s
	scene.add_child(inf)
	inf.global_position = SPOT
	await seconds(0.8)
	inf.get_node("StateMachine").process_mode = Node.PROCESS_MODE_DISABLED
	inf.stop()
	inf.facing_node.rotation.y = 0.0   # faces north (-Z)
	per = inf.perception
	per.light_override = 1.0
	var states := []
	per.state_changed.connect(func(a, b): states.append(b))
	var spotted := []
	per.target_spotted.connect(func(t): spotted.append(t))

	# In front, 8 m, daylight: alerted.
	await _put_player(Vector3(0, 0, -8))
	_fresh()
	var c0 := per.checks
	await seconds(1.0)
	var checks_per_s := per.checks - c0
	await wait_until(func(): return per.state == Perception.Alert.ALERTED, 3.0)
	check(per.state == Perception.Alert.ALERTED and spotted == [p] and per.has_last_known and per.last_known_position.distance_to(p.global_position) < 1.0
		and states.slice(-2) == [Perception.Alert.SUSPICIOUS, Perception.Alert.ALERTED],
		"sees the player 8 m ahead in daylight: calm -> suspicious -> alerted, last known position set (awareness %.2f)" % per.awareness)
	check(checks_per_s >= 3 and checks_per_s <= 7, "sight runs on a timer, not every frame (%d checks in 1 s at %.1f s)" % [checks_per_s, s.perception_interval])

	# Not seen: behind its back, behind a wall, out of range. Seen up close from behind.
	var unseen := {}
	for c in [["behind", Vector3(0, 0, 8)], ["out of range", Vector3(0, 0, -(s.sight_range + 3.0))]]:
		await _put_player(c[1])
		_fresh()
		await seconds(1.0)
		unseen[c[0]] = per.awareness
	var wall := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(5, 4, 0.3)
	cs.shape = bs
	wall.add_child(cs)
	scene.add_child(wall)
	wall.global_position = SPOT + Vector3(0, 2, -4)
	await _put_player(Vector3(0, 0, -8))
	_fresh()
	await seconds(1.0)
	unseen["behind a wall"] = per.awareness
	wall.queue_free()
	await _put_player(Vector3(0.3, 0, 1.0))
	_fresh()
	await seconds(0.6)
	var close := per.awareness
	check(unseen.values().all(func(a): return a == 0.0) and close > 0.2,
		"not seen behind its back, behind a wall or beyond %.0f m %s; noticed 1 m behind it (%.2f)" % [s.sight_range, unseen, close])

	# Crouching in the dark: much slower.
	await _put_player(Vector3(0, 0, -8))
	_fresh()
	await seconds(0.6)
	var a_stand_day := per.awareness
	var v_stand_day := per.last_visibility
	press("crouch")
	await seconds(0.5)
	per.light_override = 0.0
	_fresh()
	await seconds(0.6)
	var a_crouch_dark := per.awareness
	var v_crouch_dark := per.last_visibility
	release("crouch")
	per.light_override = 1.0
	await seconds(0.5)
	check(a_crouch_dark > 0.0 and a_crouch_dark < a_stand_day * 0.3 and absf(v_crouch_dark / v_stand_day - s.crouch_visibility * s.dark_visibility) < 0.05,
		"crouching in the dark: visibility x%.2f, awareness after 0.6 s %.2f vs %.2f standing in daylight" % [v_crouch_dark / v_stand_day, a_crouch_dark, a_stand_day])

	# Decay: alerted, then hidden -> awareness falls and the state steps down.
	_fresh()
	await wait_until(func(): return per.state == Perception.Alert.ALERTED, 3.0)
	await _put_player(Vector3(0, 0, 10))
	states.clear()
	await wait_until(func(): return per.state == Perception.Alert.CALM, 5.0)
	check(states == [Perception.Alert.SUSPICIOUS, Perception.Alert.CALM] and per.awareness < s.suspicious_threshold and per.has_last_known,
		"unseen, awareness decays: alerted -> suspicious -> calm; the last known position is kept")

	# Hearing.
	_fresh()
	var heard := []
	per.noise_heard.connect(func(e, c): if e.type == NoiseEvent.Type.GUNSHOT or e.source == inf or e.position.distance_to(SPOT + Vector3(0, 0, -15)) < 0.1: heard.append([e, c]))
	var shot := SPOT + Vector3(0, 0, -30)   # straight up Lane A: nothing in between
	NoiseSystem.emit_noise(shot, 60.0, 1.0, NoiseEvent.Type.GUNSHOT, p)
	await frames(2)
	var shot_ok := heard.size() == 1 and per.has_investigate and per.investigate_target.distance_to(shot) <= 3.0 * (1.0 - per.investigate_confidence) * sqrt(2.0) + 0.01
	var after_shot := per.awareness
	var shot_spread := per.investigate_target.distance_to(shot)
	NoiseSystem.emit_noise(SPOT + Vector3(0, 0, -15), 6.0, 0.3, NoiseEvent.Type.FOOTSTEP, p)
	NoiseSystem.emit_noise(SPOT + Vector3(0, 0, -3), 8.0, 0.8, NoiseEvent.Type.VOICE, inf)
	await frames(2)
	for i in 6:
		NoiseSystem.emit_noise(SPOT + Vector3(0, 0, -5), 30.0, 1.0, NoiseEvent.Type.GUNSHOT, p)
	await frames(2)
	check(shot_ok and heard.size() == 7 and after_shot > 0.0 and per.state != Perception.Alert.ALERTED and per.awareness < s.alerted_threshold,
		"a gunshot %.0f m away is heard (confidence %.2f, investigate within %.1f m); a quiet far step and its own noise are not; noise alone never alerts (%.2f)" % [shot.distance_to(SPOT), heard[0][1] if heard.size() else 0.0, shot_spread, per.awareness])

	# Debug overlay.
	NoiseSystem.set_overlay(true)
	await seconds(s.perception_interval * 2.0)
	var lbl := inf.find_children("*", "Label3D", true, false)
	var shown : bool = lbl.size() == 1 and lbl[0].visible and String(lbl[0].text).contains(Perception.STATE_NAMES[per.state])
	NoiseSystem.set_overlay(false)
	await seconds(s.perception_interval * 2.0)
	check(shown and !lbl[0].visible, "the F11 AI overlay shows the awareness label and cone; off hides them")

	# Dead infected perceive nothing.
	inf.damageable.apply_damage(DamageInfo.new(500, DamageInfo.Type.BLUNT))
	await frames(2)
	var c1 := per.checks
	await _put_player(Vector3(0, 0, -6))
	await seconds(0.8)
	var n_heard := heard.size()
	NoiseSystem.emit_noise(SPOT, 30.0, 1.0, NoiseEvent.Type.GUNSHOT, p)
	check(per.checks == c1 and !per.active and heard.size() == n_heard, "a dead infected stops seeing and hearing")
	inf.queue_free()
