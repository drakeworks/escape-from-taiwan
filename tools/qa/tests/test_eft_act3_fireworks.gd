extends "res://tools/qa/test_case.gd"
## WP-078 stage 3: the night of the fireworks (Act3Director, TempleRaid; D-134).
## - Once Zhen is in (a3_temple_in), mission a3_fireworks starts. By day it waits for dusk (18:00-05:00):
##   sleeping until evening brings it. Flag a3_dusk; Wang walks out between the hives.
## - Zhen at the hives: a3_temple.04; both hives fire across the plaza from the racks already built (no rack
##   of their own); a3_temple.05; Beehive Blast unlocked; flag a3_hives_lit.
## QA_TIMEOUT: 600
## - The raid: waves from Zhulin and Yonghe Roads, heading for the gate. WP-212: after the first one A-Ming falls and gets
##   up; "Show us your arms": Zhen owns up (a3_bite_told) or Ting says it for him (a3_bite_outed) and he holds the lane alone
##   outside the shut gate. Held, flag a3_night_held; the blue band (a3_blue_band).
## - Amy Lo in the camp: a3_temple.07-10 in order; flag a3_amy_met; the mission done (a3_fireworks_done).
## - The lines are voiced. On a load: mid-raid, the raid starts again (no lines); done, Amy in the camp and
##   nothing said. Free roam: no Amy.

const SCENE := "res://game/world/regions/new_taipei/new_taipei_landing.tscn"
const IN := ["a1_done", "a2_done", "a3_wang_met", "a3_has_incense", "a3_incense", "a3_gate_open", "a3_rested", "a3_temple_in", "a3_first_trade", "a3_trade_done"]
const LINES := ["a3_temple.04", "a3_temple.05", "a3_temple.07", "a3_temple.08", "a3_temple.09", "a3_temple.10"]


func _load_story(flags: Array) -> Act3Director:
	CogitoSceneManager.start_new_game(SCENE)
	var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
	await wait_until(func(): return _scene_id() != before, 90.0)
	var root := await wait_for_scene("NewTaipeiLanding", 90.0)
	if root == null:
		return null
	await frames(20)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
	var mm := get_node("/root/MissionManager")
	for f in flags:
		mm.set_flag(f, true)
	return get_tree().get_first_node_in_group(&"act3_director") as Act3Director


## Kills the raid's wave by wave until [param until] is true, or it is over.
func _clear_raid(d: Act3Director, until := func(): return false) -> void:
	d.raid.fast = true
	var t0 := Time.get_ticks_msec()
	while d.raid.state == &"running" and Time.get_ticks_msec() - t0 < 60000 and !until.call():
		for i in d.raid.alive:
			if is_instance_valid(i) and !i.get("is_dead"):
				i.damageable.apply_damage(DamageInfo.new(100000.0, DamageInfo.Type.ENVIRONMENTAL))
		await frames(10)


## The first wave down: A-Ming, and then the question, answered [param way] ("true", "lie"). What was seen on the way.
func _fall_and_sleeves(d: Act3Director, way: String) -> Dictionary:
	var out := {"alive": false, "spawned": 0, "asked": false}
	await _clear_raid(d, func(): return d.raid.wave == 0 and d.raid.alive.is_empty())
	await wait_until(func(): return d.night.turned != null and is_instance_valid(d.night.turned), 20.0)
	out.spawned = d.raid.spawned_total
	var t := d.night.turned
	if t == null:
		return out
	out.look = t.humanoid.catalog_id
	await wait_until(func(): return t.is_physics_processing(), 8.0)
	out.alive = !t.is_dead and t.is_physics_processing()
	await wait_until(func(): return t.current_state() in [&"Chase", &"Attack", &"Investigate"], 6.0)
	out.state = t.current_state()
	t.damageable.apply_damage(DamageInfo.new(100000.0, DamageInfo.Type.ENVIRONMENTAL))
	await wait_until(func(): return d.night.box != null and DialogueBox.current(get_tree()) != null, 25.0)
	await frames(4)
	var b := DialogueBox.current(get_tree())
	if b == null:
		return out
	var id := b.get_instance_id()
	b.dialogue.end()   # Escape: not an answer
	await wait_until(func(): return DialogueBox.current(get_tree()) != null and DialogueBox.current(get_tree()).get_instance_id() != id, 8.0)
	await frames(4)
	b = DialogueBox.current(get_tree())
	out.asked = b != null and !d.flag("a3_sleeve")
	if b:
		b.dialogue.choose(["true", "lie"].find(way))
	await wait_until(func(): return d.flag("a3_sleeve"), 15.0)
	return out


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	Damageable.god_mode = true
	check(!Act3Director.is_dusk(17.9) and Act3Director.is_dusk(18.0) and Act3Director.is_dusk(23.5) and Act3Director.is_dusk(4.9) and !Act3Director.is_dusk(5.0),
		"dusk is 18:00 to 05:00")
	var d := await _load_story(IN)
	check(d != null, "New Taipei loads in story mode, Zhen inside the walls")
	if d == null:
		return
	var mm := get_node("/root/MissionManager")
	var p := StoryKit.player(get_tree())
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	env.set_time_of_day(10.0)
	p.global_position = Act3Director.COT + Vector3(1.2, 0.5, 0)
	d.evaluate()
	await wait_until(func(): return d.stage == "dusk_wait", 15.0)
	await frames(30)
	check(d.stage == "dusk_wait" and mm.is_active(Act3Director.MISSION_FIREWORKS) and !mm.get_flag("a3_dusk", false),
		"10:00: 'The Night of the Fireworks' begun, waiting for dusk")

	# Sleep until evening.
	TimeSkip.skip(get_tree(), TimeSkip.hours_until(d.clock(), 18.0))
	await wait_until(func(): return d.stage == "dusk", 5.0)
	await wait_until(func(): return d.wang.global_position.distance_to(Act3Director.WANG_HIVES) < 1.5, 40.0)
	check(mm.get_flag("a3_dusk", false) and d.wang.global_position.distance_to(Act3Director.WANG_HIVES) < 1.5,
		"sleeping until evening brings dusk (%.1f h); Wang walks out between the hives" % d.clock())

	# The hives.
	p.global_position = Act3Director.HIVES_AREA + Vector3(0, 0.5, -2.0)
	await wait_until(func(): return d.stage == "hives" and d.hive_effects.size() == 2, 10.0)
	var fx0 = d.hive_effects[0] if d.hive_effects.size() > 0 else null
	var own_rack : bool = fx0 != null and fx0.rack != null and fx0.rack.find_children("*", "MeshInstance3D", false, false).size() > 0
	var at_rack : bool = fx0 != null and fx0.rack.global_position.distance_to((YongheTown.RACKS[0] as Vector3) + Act3Director.HIVE_MUZZLE) < 0.1
	var stood := BeehiveRack.at_place(get_tree(), YongheTown.RACKS[0], 0.5)
	var full : bool = stood != null and stood.left() > 200
	check(d.spoken.slice(0, 2) == ["a3_ming.04", "a3_temple.04"] and d.hive_effects.size() == 2 and at_rack and !own_rack and full,
		"Zhen joins Wang and A-Ming (ten days and not a sneeze): a3_temple.04; both hives fire from the racks in the plaza (no rack built of their own)")
	var fired := {"n": 0, "far": 0.0}   # a lambda captures locals by value: count in a dictionary
	await wait_until(func():
		var n := 0
		for f in d.hive_effects:
			if is_instance_valid(f):
				n += int(f.rockets_fired)
		fired.n = maxi(fired.n, n)
		return fired.n >= 80, 10.0)
	await wait_until(func():
		for f in d.hive_effects:
			if is_instance_valid(f):
				fired.far = maxf(fired.far, f.farthest)
		return stood.left() == 0 and fired.far > 8.0, 4.0)
	check(fired.n >= 80 and stood.left() == 0 and fired.far > 8.0,
		"the hives fire across the plaza (%d rockets, the farthest burst %.1f m off), and the racks in it are empty afterwards" % [fired.n, fired.far])
	var caster = p.get_node_or_null(^"PowerCaster")
	await wait_until(func(): return mm.get_flag("a3_hives_lit", false), 15.0)
	check(d.spoken.has("a3_temple.05") and caster != null and caster.is_unlocked(&"beehive_blast") and mm.get_flag("a3_hives_lit", false),
		"a3_temple.05; Beehive Blast unlocked (flag a3_hives_lit)")

	# The raid.
	await wait_until(func(): return d.raid != null and d.raid.alive.size() > 0, 10.0)
	var start := {}
	for i in d.raid.alive:
		start[i] = (i as Node3D).global_position.distance_to(TempleRaid.GOAL)
	check(d.stage == "raid" and d.raid.state == &"running" and d.raid.alive.size() == TempleRaid.WAVES[0],
		"the noise carried: the first wave (%d) comes" % d.raid.alive.size())
	await get_tree().create_timer(8.0).timeout
	var closer := 0
	for i in start.keys():
		if is_instance_valid(i) and !i.is_dead and (i as Node3D).global_position.distance_to(TempleRaid.GOAL) < float(start[i]) - 4.0:
			closer += 1
	check(closer >= 3, "they head for the gate (%d of %d at least 4 m nearer in 8 s)" % [closer, start.size()])
	var near := {"d": 999.0, "t": 0.0}
	var t_run := Time.get_ticks_msec()
	await wait_until(func():
		for i in d.raid.alive:
			if is_instance_valid(i) and !i.is_dead:
				near.d = minf(near.d, (i as Node3D).global_position.distance_to(TempleRaid.GOAL))
		near.t = (Time.get_ticks_msec() - t_run) / 1000.0
		return near.d < 6.0, 90.0)
	check(near.d < 6.0, "through the paifang and down the lane: one reaches the gate (%.1f m from inside it, %.0f s)" % [near.d, near.t])
	# WP-212: the first wave down, A-Ming falls and gets up; whoever has something under his sleeve.
	p.global_position = Act3Director.HOLD_AREA + Vector3(-1.0, 0.6, -1.5)
	var seen := await _fall_and_sleeves(d, "true")
	check(seen.get("look", &"") == &"character.infected_ming" and seen.alive and seen.get("state", &"") in [&"Chase", &"Attack", &"Investigate"] and seen.spawned == TempleRaid.WAVES[0]
			and d.spoken.has("a3_ming.05") and d.spoken.has("a3_fall.wang_1") and mm.get_flag("a3_ming_dead", false),
		"the first wave down, and no other yet: A-Ming breaks off, falls, and gets up as something else (%s)" % [seen])
	check(seen.asked and mm.get_flag("a3_bite_told", false) and !mm.get_flag("a3_bite_outed", false) and d.spoken.has("a3_fall.zhen_1") and d.spoken.has("a3_fall.wang_true") and d.spoken.has("a3_fall.auntie_2"),
		"no fever, no bite, ten days. 'Show us your arms.' It cannot be put off; Zhen owns up")
	await _clear_raid(d)
	await wait_until(func(): return d.stage == "after", 10.0)
	check(d.night.shroud != null and !mm.get_flag("a3_night_held", false), "the lane is quiet; somebody has covered him")
	await wait_until(func(): return d.wang.global_position.distance_to(TempleNight.WANG_RAID) < 1.5, 12.0)
	p.global_position = d.wang.global_position + Vector3(1.5, 0.5, 1.0)
	await wait_until(func(): return d.stage == "held", 20.0)
	check(d.spoken.has("a3_fall.wang_in") and !d.spoken.has("a3_fall.wang_out") and d.spoken.has("a3_fall.wang_4") and mm.get_flag("a3_blue_band", false) and d.night.place != null,
		"'How many people did they give this to?' Master Wang gives him the band; incense by the gate")
	check(d.raid.state == &"won" and d.raid.spawned_total == 18 and mm.get_flag("a3_night_held", false) and d.amy != null
			and d.amy.global_position.distance_to(Act3Director.AMY) < 1.0,
		"three waves (%d) held (flag a3_night_held); Amy Lo in the camp" % d.raid.spawned_total)

	# Amy Lo.
	p.global_position = Act3Director.AMY + Vector3(1.6, 0.5, 0.8)
	await wait_until(func(): return mm.is_completed(Act3Director.MISSION_FIREWORKS), 20.0)
	await wait_until(func(): return d.stage == "fireworks_done", 5.0)
	check(d.spoken.slice(d.spoken.find("a3_temple.07"), d.spoken.find("a3_temple.07") + 4) == ["a3_temple.07", "a3_temple.08", "a3_temple.09", "a3_temple.10"]
			and mm.get_flag("a3_amy_met", false) and mm.get_flag("a3_fireworks_done", false) and d.stage == "fireworks_done",
		"Amy Lo: a3_temple.07-10 (Songshan; four seats); 'The Night of the Fireworks' is done")
	var voiced := true
	for id in LINES:
		if VoiceLibrary.stream(id) == null:
			voiced = false
	check(voiced, "the six lines are voiced")

	# On a load mid-raid: the raid again, nothing said.
	var d2 := await _load_story(IN + ["a3_dusk", "a3_hives_lit"])
	var p2 := StoryKit.player(get_tree())
	p2.global_position = Act3Director.HOLD_AREA + Vector3(-1.0, 0.6, -1.5)
	d2.evaluate()
	await wait_until(func(): return d2.stage == "raid" and d2.raid != null and d2.raid.state == &"running", 15.0)
	check(d2.stage == "raid" and d2.spoken.is_empty() and d2.amy == null, "a load mid-raid: the raid comes again, nothing said, no Amy yet")
	# This time he keeps his sleeve down: Ting says it, and he holds the lane alone.
	var seen2 := await _fall_and_sleeves(d2, "lie")
	await wait_until(func(): return d2.stage == "raid", 8.0)
	check(seen2.asked and mm.get_flag("a3_bite_outed", false) and !mm.get_flag("a3_bite_told", false) and d2.spoken.has("a3_fall.ting_2") and d2.spoken.has("a3_fall.wang_lie")
			and d2.gate.global_position.distance_to(Act3Director.GATE_SHUT) < 0.1 and !YongheTown.inside_walls(p2.global_position),
		"he keeps his sleeve down: Ting says it for him; out, and the gate shut behind him")
	await _clear_raid(d2)
	await wait_until(func(): return d2.stage == "after" and d2.wang.global_position.distance_to(Vector3(-188.0, YongheTown.G, 48.4)) < 1.5, 20.0)
	p2.global_position = Vector3(-184.2, 0.8, 48.2)
	await wait_until(func(): return d2.stage == "held", 20.0)
	check(d2.raid.spawned_total == 18 and d2.spoken.has("a3_fall.wang_out") and mm.get_flag("a3_gate_back", false) and d2.gate.global_position.distance_to(Act3Director.GATE_OPEN) < 0.1
			and mm.get_flag("a3_night_held", false) and d2.amy != null, "the lane held alone: 'My son would have had this gate open by now.' He is let in; Amy appears")

	# On a load after the question, sent out: outside the shut gate, the second wave, no A-Ming.
	var d4 := await _load_story(IN + ["a3_dusk", "a3_hives_lit", "a3_ming_dead", "a3_bite_outed", "a3_sleeve"])
	StoryKit.player(get_tree()).global_position = Act3Director.PLAZA_AREA + Vector3(0, 0.6, 0)
	d4.evaluate()
	await wait_until(func(): return d4.raid != null and d4.raid.state == &"running", 15.0)
	check(d4.raid.wave == 1 and d4.night.ming == null and !YongheTown.inside_walls(StoryKit.player(get_tree()).global_position) and d4.gate.global_position.distance_to(Act3Director.GATE_SHUT) < 0.1,
		"a load after the question: the second wave, he is outside the shut gate")
	d4.raid.stop()

	# A save from before WP-212 between the night and the pilot: it can still be finished.
	var d5 := await _load_story(IN + ["a3_dusk", "a3_hives_lit", "a3_night_held"])
	d5.evaluate()
	await wait_until(func(): return d5.amy != null, 10.0)
	StoryKit.player(get_tree()).global_position = Act3Director.AMY + Vector3(1.6, 0.5, 0.8)
	await wait_until(func(): return mm.is_completed(Act3Director.MISSION_FIREWORKS), 20.0)
	check(mm.is_completed(Act3Director.MISSION_FIREWORKS) and !mm.get_flag("a3_bite_told", false), "an older save, the night already held: the pilot, and the mission is done")

	# On a load when done.
	var d3 := await _load_story(IN + ["a3_dusk", "a3_hives_lit", "a3_night_held", "a3_amy_met", "a3_fireworks_done"])
	d3.evaluate()
	await wait_until(func(): return d3.stage == "fireworks_done", 15.0)
	check(d3.stage == "fireworks_done" and d3.spoken.is_empty() and d3.raid == null and d3.amy != null
			and d3.amy.global_position.distance_to(Act3Director.AMY) < 1.0,
		"a load after the night: Amy in the camp, no raid, nothing said")

	# Free roam.
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	await _load_story([])
	check(get_tree().get_first_node_in_group(&"act3_director") == null and get_tree().current_scene.find_child("AmyLo", true, false) == null,
		"free roam: no director, no Amy Lo")
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = false
	StorySequence.fast = false
