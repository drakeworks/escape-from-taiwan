extends "res://tools/qa/test_case.gd"
## WP-092 stage 3: the infected's voices and steps (InfectedVoice; D-177).
## - The sounds: groans, screams, snarls, pain and death, each a no-repeat set of takes; the variants' pitches put
##   the brute below the walker and the runner above.
## - A walker near the player groans when its time comes while calm, not while it chases; a scream cuts in; an
##   attack snarls; a hit cries out, a second hit within 0.6 s does not; its death rattles, at the walker's pitch; a
##   brute's voice is deeper.
## - It steps as it walks Lane A: footsteps on asphalt every step_length; out of earshot (over 25 m from the camera)
##   it walks in silence, and over 45 m it says nothing.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-40.5, 0.3, 128.0)

var p : EFTPlayer
var map : RID


func _spawn(id: String, pos: Vector3) -> Infected:
	var inf := (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
	inf.settings = load("res://game/characters/infected/%s.tres" % ("walker" if id == "walker" else "variants/" + id))
	get_tree().current_scene.add_child(inf)
	inf.global_position = NavigationServer3D.map_get_closest_point(map, pos)
	return inf


func run() -> void:
	# WP-172: whose voice it is.
	var wrong := []
	for w in InfectedVoice.PEOPLE:
		for kind in InfectedVoice.TAKES:
			var takes : Array = InfectedVoice.PEOPLE[w].get(kind, [])
			if takes.is_empty() or takes.any(func(t): return t >= InfectedVoice.TAKES[kind]) or InfectedVoice.stream(kind, w).streams_count != takes.size():
				wrong.append([w, kind])
	var used := {}
	for kind in InfectedVoice.TAKES:
		for w in InfectedVoice.PEOPLE:
			for t in InfectedVoice.PEOPLE[w][kind]:
				used["%s_%d" % [kind, t]] = true
	var all := 0
	for kind in InfectedVoice.TAKES:
		all += InfectedVoice.TAKES[kind]
	check(wrong.is_empty() and used.size() == all, "five people's voices, every take somebody's (%d of %d; wrong %s)" % [used.size(), all, wrong])
	var kinds := InfectedVoice.TAKES.keys().filter(func(k): return InfectedVoice.stream(k).streams_count == InfectedVoice.TAKES[k])
	var brute := load("res://game/characters/infected/variants/brute.tres") as InfectedSettings
	var runner := load("res://game/characters/infected/variants/runner.tres") as InfectedSettings
	var walker := load("res://game/characters/infected/walker.tres") as InfectedSettings
	check(kinds.size() == 5 and brute.voice_pitch < walker.voice_pitch and walker.voice_pitch < runner.voice_pitch,
		"five kinds of sound with their takes; pitches brute %.2f < walker %.2f < runner %.2f" % [brute.voice_pitch, walker.voice_pitch, runner.voice_pitch])

	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	map = get_tree().current_scene.get_world_3d().navigation_map
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	place_player(p, SPOT + Vector3(0, 0.9, -6.0), SPOT + Vector3(0, 0.9, -20.0))   # facing away
	var w := _spawn("walker", SPOT)
	await frames(10)
	var v := w.voice
	w.stop()
	w.perception.reset()
	v._next_groan = 0.0
	await physics_frames(3)
	var groaned : bool = v.counts.get(&"groan", 0) == 1 and v.mouth.playing and is_equal_approx(v.mouth.pitch_scale, 1.0)
	v.mouth.stop()
	w._go(&"Chase", {"target": p})
	await physics_frames(2)
	v._next_groan = 0.0
	await physics_frames(3)
	var quiet_chasing : bool = v.counts.get(&"groan", 0) == 1
	w.stop()
	w.perception.reset()
	w._go(&"Search")
	check(groaned and quiet_chasing, "a calm walker groans when its time comes (pitch %.2f); a chasing one does not (%d groans)" % [v.mouth.pitch_scale, v.counts.get(&"groan", 0)])
	v.say(&"groan")
	w.screamed.emit()
	var scream_cut : bool = v.last_kind == &"scream" and v.mouth.playing
	v.mouth.stop()
	w.attack_started.emit(&"swipe")
	var snarl : bool = v.last_kind == &"snarl"
	v.mouth.stop()
	Damageable.deal(w.damageable, DamageInfo.new(5, DamageInfo.Type.BLUNT))
	var hurt1 : int = v.counts.get(&"hurt", 0)
	Damageable.deal(w.damageable, DamageInfo.new(5, DamageInfo.Type.BLUNT))
	var hurt2 : int = v.counts.get(&"hurt", 0)
	check(scream_cut and snarl and hurt1 == 1 and hurt2 == 1, "a scream cuts in over a groan; an attack snarls; a hit cries out once in 0.6 s (%d, %d)" % [hurt1, hurt2])
	Damageable.deal(w.damageable, DamageInfo.new(500, DamageInfo.Type.SHARP))
	await frames(2)
	check(w.is_dead and v.last_kind == &"death" and v.mouth.playing, "its death rattles (%s)" % [v.last_kind])
	var b := _spawn("brute", SPOT + Vector3(2.0, 0, 0))
	await frames(5)
	b.voice.say(&"groan")
	check(b.voice.mouth.playing and is_equal_approx(b.voice.mouth.pitch_scale, brute.voice_pitch), "a brute's groan is deeper (pitch %.2f)" % b.voice.mouth.pitch_scale)
	b.queue_free()

	# Steps on Lane A, and silence out of earshot.
	var s := _spawn("walker", SPOT + Vector3(0, 0, 6.0))
	await frames(5)
	s.move_to(SPOT + Vector3(0, 0, 18.0))
	await wait_until(func(): return s.voice.steps_played >= 6, 15.0)
	var near_steps : int = s.voice.steps_played
	var surface : StringName = s.voice.last_step_surface
	s.stop()
	place_player(p, SPOT + Vector3(0, 0.9, -40.0), SPOT + Vector3(0, 0.9, -60.0))
	await frames(5)
	var before : int = s.voice.steps_played
	s.move_to(SPOT + Vector3(0, 0, 6.0))
	await seconds(4.0)
	var far_steps : int = s.voice.steps_played - before
	place_player(p, SPOT + Vector3(0, 0.9, -80.0), SPOT + Vector3(0, 0.9, -100.0))
	await frames(5)
	var far_say : bool = s.voice.say(&"groan")
	check(near_steps >= 6 and surface == &"asphalt" and far_steps == 0 and !far_say,
		"a walker on Lane A steps on asphalt (%d steps, %s); beyond 25 m it walks in silence (%d); beyond 45 m it says nothing" % [near_steps, surface, far_steps])


func physics_frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame
