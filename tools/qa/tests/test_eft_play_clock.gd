extends "res://tools/qa/test_case.gd"
## QA_ARGS: --fixed-fps 60
## WP-243 (KI-121): the game's own clock. This test runs faster than the computer's clock, and the infected must be
## exactly as sharp as in play: before, they noticed by the computer's clock and were nearly blind in such a run.
## - Noticing at 8 m takes the time the settings say, in steps played.
## - An infected's healing and the moment after a hit go by it too, and all of it stands still in a pause.
## - Nothing that decides a fight asks the computer's clock.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-40.5, 0.3, 128.0)
## Where a fight is decided; a file that may ask the computer's clock there says why.
const PLACES := ["res://game/characters", "res://game/systems/combat", "res://game/systems/powers", "res://game/systems/noise",
	"res://game/items", "res://game/vehicles", "res://game/player"]
const MAY := {"res://game/player/fp_arms/zhen_arms.gd": "the beat of the watch's display"}


func _scripts(dir: String, out: Array) -> void:
	for d in DirAccess.get_directories_at(dir):
		_scripts(dir.path_join(d), out)
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir.path_join(f))


func run() -> void:
	var files := []
	for d in PLACES:
		_scripts(d, files)
	var bad := files.filter(func(f): return !MAY.has(f) and FileAccess.get_file_as_string(f).contains("Time.get_ticks"))
	check(files.size() > 60 and bad.is_empty(), "nothing that decides a fight asks the computer's clock (%d scripts; %s)" % [files.size(), bad])

	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	var t0 := PlayClock.msec()
	await frames(120)
	var ran := PlayClock.msec() - t0
	get_tree().paused = true
	t0 = PlayClock.msec()
	for i in 60:
		await get_tree().process_frame
	var stood := PlayClock.msec() - t0
	get_tree().paused = false
	var clock := get_node_or_null(^"/root/Clock") as PlayClock
	check(clock != null and clock.process_mode == Node.PROCESS_MODE_PAUSABLE and absi(ran - 2000) < 60 and stood == 0, "120 steps are 2 s on the game's clock (%d ms), and a pause is none (%d ms)" % [ran, stood])

	var p := find_player() as EFTPlayer
	var inf := (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
	var s := (load("res://game/characters/infected/walker.tres") as InfectedSettings).duplicate() as InfectedSettings
	s.regen_per_sec = 10.0
	s.regen_delay = 2.0
	inf.settings = s
	get_tree().current_scene.add_child(inf)
	inf.global_position = SPOT
	await frames(48)
	inf.get_node("StateMachine").process_mode = Node.PROCESS_MODE_DISABLED
	inf.stop()
	inf.facing_node.rotation.y = 0.0
	var per := inf.perception
	per.light_override = 1.0
	place_player(p, SPOT + Vector3(0, 0.9, -8), SPOT + Vector3(0, 1.0, 0))
	await frames(3)
	per.reset()
	per.target = null
	var seen := per.visibility_of(p)
	var steps := 0
	while per.state != Perception.Alert.ALERTED and steps < 900:
		await get_tree().physics_frame
		steps += 1
	var should := s.alerted_threshold / (seen * s.awareness_gain)
	check(seen > 0.0 and absf(steps / 60.0 - should) <= s.perception_interval + 0.1,
		"at 8 m an infected knows him after %.2f s of play, as its settings say (%.2f s; a look every %.1f s)" % [steps / 60.0, should, s.perception_interval])

	# Healing: not for regen_delay s of play after a hit, then it does.
	inf.damageable.apply_damage(DamageInfo.new(20.0, DamageInfo.Type.BLUNT, p))
	var hurt : float = inf.health.value_current
	await frames(108)
	var waited : float = inf.health.value_current
	await frames(72)
	var healed : float = inf.health.value_current
	check(is_equal_approx(hurt, waited) and healed > hurt + 5.0, "left alone it heals after 2 s of play, not before (%.0f, %.0f, %.0f)" % [hurt, waited, healed])

	# The moment after a hit in which nothing else hurts.
	var d := p.damageable
	var window := d.invulnerability_window
	d.invulnerability_window = 0.5
	var first := d.apply_damage(DamageInfo.new(2.0, DamageInfo.Type.BLUNT, inf))
	await frames(24)
	var second := d.apply_damage(DamageInfo.new(2.0, DamageInfo.Type.BLUNT, inf))
	await frames(12)
	var third := d.apply_damage(DamageInfo.new(2.0, DamageInfo.Type.BLUNT, inf))
	d.invulnerability_window = window
	check(first > 0.0 and second == 0.0 and third > 0.0, "the moment of grace after a hit is counted in play too (%.1f, %.1f, %.1f)" % [first, second, third])
	inf.queue_free()
