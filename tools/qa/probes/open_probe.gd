extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 6000
## Exploration: the opening as somebody new plays it. NEW=hands: only clicks; NEW=umbrella: presses 1 first, then clicks.
##   NEW=hands|umbrella <godot> --headless --audio-driver Dummy --path . res://tools/qa/test_runner.tscn -- res://tools/qa/probes/open_probe.gd
## At true speed (no --fixed-fps): until KI-121 is put right, infected are nearly blind in faster runs. FIRST_PLAYTHROUGH_PLAN.md.
var clock := 0.0
func _physics_process(d: float) -> void: clock += d
func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = false
	FamiWayPrologue.auto_run = true
	CogitoSceneManager.start_new_game("res://game/story/prologue/famiway_prologue.tscn")
	var t0 := Time.get_ticks_msec()
	while !(get_tree().current_scene is FamiWayPrologue and find_player() != null and !CogitoSceneManager.is_loading) and Time.get_ticks_msec() - t0 < 60000:
		OS.delay_msec(16); await get_tree().process_frame
	clock = 0.0
	var s := get_tree().current_scene as FamiWayPrologue
	var p := find_player() as EFTPlayer
	var last := ""
	var fight := -1.0
	var inside := p.player_interaction_component
	while clock < 125.0:
		if s.stage != last:
			print("PROBE open %s at %5.1f s: %s; lines spoken %d; in his hand: %s; bag %s" % [OS.get_environment("NEW"), clock, s.stage, s.spoken.size(), inside.equipped_wieldable_item.name if inside.equipped_wieldable_item else "nothing",
				p.inventory_data.inventory_slots.filter(func(x): return x != null).map(func(x): return x.inventory_item.name)])
			last = s.stage
			if last == "fight": fight = clock
		if fight >= 0.0 and is_instance_valid(s.porter_infected):
			if OS.get_environment("NEW") == "umbrella" and inside.equipped_wieldable_item == null and int(clock * 60) % 60 == 0: tap("quickslot_1")
			var q : Vector3 = s.porter_infected.global_position
			p.look_at(Vector3(q.x, p.global_position.y, q.z))
			if int(clock * 60.0) % 30 == 0: press("action_primary")
			elif int(clock * 60.0) % 30 == 6: release("action_primary")
		if p.get_attribute("health").value_current <= 0.0:
			print("PROBE open %s: dead %.1f s into the first fight" % [OS.get_environment("NEW"), clock - fight]); break
		if fight >= 0.0 and s.porter_infected is Infected and s.porter_infected.is_dead:
			print("PROBE open %s: porter down %.1f s into the fight, health %.0f" % [OS.get_environment("NEW"), clock - fight, p.get_attribute("health").value_current]); break
		if fight >= 0.0 and int(clock * 60.0) % 300 == 0 and is_instance_valid(s.porter_infected):
			print("PROBE open %s  +%.0f s: in hand %s, his health %.0f, porter %.1f m off, %s, health %.0f, stage %s" % [OS.get_environment("NEW"), clock - fight, inside.equipped_wieldable_item.name if inside.equipped_wieldable_item else "nothing", p.get_attribute("health").value_current, s.porter_infected.global_position.distance_to(p.global_position), s.porter_infected.current_state(), s.porter_infected.health.value_current, s.stage])
		await get_tree().physics_frame
	check(true, "done")
