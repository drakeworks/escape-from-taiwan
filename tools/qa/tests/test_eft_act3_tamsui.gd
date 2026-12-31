extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 420
## Captain Chen and the Golden Harvest (Act3Tamsui; WP-079 stage 3, D-137; written anew in WP-210).
## 1. The plank: solid from the gap in the bulwark to the sand. Chen by the bow, hammer in hand; the hatch lashed shut, the
##    crew's boots and bowls on deck; the mission begun.
## 2. The errands: nothing before he is met; diesel, the chandler's rope, and when he takes it, three knocks. He hammers
##    by day, with the knocking in his rests, and sings by night, never the last line, and nothing knocks.
## 3. The radio, and what he answers. The hold told; Escape puts the answer off; the bite shown; opened together.
## 4. The three come up one by one onto the deck and fight; A-Hai is his father's; dusk, lanterns, the last line, the spear gun.
##    The mission's rewards. Afterwards no hammer, no knocking, the whole song.
## 5. Loads: after the meeting, with the answer due, with the hold open, when done, and one from before WP-210 (done, the
##    hold never spoken of): there the hatch can still be listened at, without the radio, and left shut.
## 6. What it changes: his last part, the pump, the ending. Free roam: a boat with a shut hatch, no Chen.

const SCENE := "res://game/world/regions/tamsui/tamsui_region.tscn"
const AFTER_ACT2 := ["a1_done", "a2_done"]
const ERRANDS := ["a3_chen_met", "a3_chen_diesel", "a3_chen_rope_taken", "a3_chen_rope"]

var t : TamsuiRegion
var d : Act3Tamsui
var p : Node3D
var mm : Node


func _load(flags: Array, hour := 11.0) -> bool:
	CogitoSceneManager.start_new_game(SCENE)
	var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
	await wait_until(func(): return _scene_id() != before, 90.0)
	if await wait_for_scene("TamsuiRegion", 90.0) == null:
		return false
	await frames(20)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	for f in flags:
		mm.set_flag(f, true)
	t = get_tree().get_first_node_in_group(&"tamsui_region") as TamsuiRegion
	d = get_tree().get_first_node_in_group(&"act3_tamsui") as Act3Tamsui
	p = StoryKit.player(get_tree())
	_clock(hour)
	return true


func _clock(hour: float) -> void:
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	env.set("day_night_cycle", false)
	env.set_time_of_day(hour)


func _by_chen() -> void:
	p.global_position = d.chen.global_position + Vector3(2.0, 0.6, 1.5)


## Answers the choice at the hold ("open", "shut", "arm", or "" for Escape). False if it was not asked.
func _answer(way: String) -> bool:
	if !await wait_until(func(): return d.box != null and DialogueBox.current(get_tree()) != null, 20.0):
		return false
	await frames(4)
	var b := DialogueBox.current(get_tree())
	var id := b.get_instance_id()
	if way == "":
		b.dialogue.end()
	else:
		var ways := ["open", "shut", "arm"]
		b.dialogue.choose(ways.find(way))
	return await wait_until(func(): return DialogueBox.current(get_tree()) == null or DialogueBox.current(get_tree()).get_instance_id() != id, 10.0)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	Damageable.god_mode = true
	Act3Tamsui.auto_run = false
	mm = get_node("/root/MissionManager")
	if !await _load(AFTER_ACT2):
		check(false, "Tamsui loads in story mode")
		return
	await _plank()
	await _errands()
	await _day_and_night()
	await _tell_and_open()
	await _the_crew()
	await _loads()
	await _shut()
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	await _load([])
	check(d == null and get_tree().current_scene.find_child("CaptainChen", true, false) == null and t.hold.boots.visible and !t.hold.opened,
		"free roam: no Captain Chen; the boat with her hatch shut")
	GameMode.set_mode(GameMode.Mode.STORY)
	Act3Tamsui.auto_run = true
	Damageable.god_mode = false
	StorySequence.fast = false


func _plank() -> void:
	var space := p.get_world_3d().direct_space_state
	var bad := []
	for f in [0.2, 0.5, 0.8]:
		var at := t.plank_top.lerp(t.plank_foot, f)
		var q := PhysicsRayQueryParameters3D.create(at + Vector3(0, 2.0, 0), at + Vector3(0, -2.0, 0))
		q.exclude = [p.get_rid()]
		var h := space.intersect_ray(q)
		if h.is_empty() or absf((h.position as Vector3).y - at.y) > 0.15:
			bad.append("%.1f: %s" % [f, (h.position as Vector3).y if !h.is_empty() else "none"])
	var rise := t.plank_top.y - t.plank_foot.y
	var slope := rad_to_deg(atan2(rise, Vector2(t.plank_top.x - t.plank_foot.x, t.plank_top.z - t.plank_foot.z).length()))
	var map := t.get_world_3d().navigation_map
	var hatch := t.boat.to_global(Vector3(3.3, 1.5, 1.75))
	var up := await wait_until(func():   # (the ground is baked a moment after the region is there)
		var way := NavigationServer3D.map_get_path(map, t.plank_foot + Vector3(0, 0, 3.0), hatch, true)
		return way.size() > 1 and way[way.size() - 1].distance_to(hatch) < 0.8, 20.0)
	check(up, "one can walk from the sand up the plank to the hatch (WP-210: the deck was not walkable ground for anybody but the player)")
	check(bad.is_empty() and rise > 1.2 and slope < 38.0, "the plank up to the deck: solid along it, %.1f m up at %.0f° %s" % [rise, slope, bad])


func _errands() -> void:
	check(d != null, "the director is there in story mode")
	d.evaluate()
	await wait_until(func(): return d.stage == "waiting", 10.0)
	var hand := (d.chen.get("humanoid") as HumanoidCharacter).visual.socket(&"hand_r")
	check(d.chen != null and d.chen.global_position.distance_to(d.chen_spot()) < 1.0 and d.toolbox != null and mm.is_active(Act3Tamsui.MISSION)
			and d.chen.global_position.distance_to(TamsuiRegion.BOAT) < 9.0 and hand.get_node_or_null(^"Hammer") != null,
		"Captain Chen by the Golden Harvest's bow, a hammer in his hand; 'The Golden Harvest' begun")
	check(t.hold.boots.visible and t.hold.bowls.visible and !t.hold.opened and t.hold.beams.visible, "on deck: the hatch lashed shut, four pairs of boots, four bowls")
	StoryKit.give(get_tree(), &"diesel_can", 1)
	d.use_toolbox()
	d.take_rope()
	d.take_radio()
	d.use_hatch()
	await frames(3)
	check(!d.flag("a3_chen_diesel") and !d.flag("a3_chen_rope_taken") and !d.flag("a3_chen_radio_taken") and !d.flag("a3_chen_told")
			and StoryKit.count(get_tree(), &"diesel_can") == 1 and d.hatch.interaction_text == "The hold is lashed shut", "before he is met: nothing is taken, and the hold says nothing")
	StoryKit.take(get_tree(), &"diesel_can", 1)
	_by_chen()
	await wait_until(func(): return d.flag("a3_chen_met"), 15.0)
	check(d.spoken == ["a3_tamsui.01", "a3_tamsui.zhen_1", "a3_tamsui.06", "a3_tamsui.02", "a3_tamsui.zhen_2", "a3_tamsui.03", "a3_tamsui.04"]
			and mm.is_objective_done(Act3Tamsui.MISSION, &"meet"), "Zhen close: the noise, the boat, the crew, the deal")
	d.use_toolbox()
	check(!d.flag("a3_chen_diesel"), "without diesel: nothing")
	await wait_until(func(): return !d._talking(), 5.0)
	StoryKit.give(get_tree(), &"diesel_can", 1)
	d.use_toolbox()
	await wait_until(func(): return d.stage == "rope" and !d._talking(), 10.0)
	check(StoryKit.count(get_tree(), &"diesel_can") == 0 and d.flag("a3_chen_diesel") and !mm.is_completed(Act3Tamsui.MISSION) and d.spoken.has("a3_tamsui.07")
			and d.spoken.has("chen_song.2") and !d.spoken.has("chen_song.3") and !d.flag("a3_route_boat"), "the diesel is not enough: now a rope; he sings, and stops before the last line")
	check(d.rope.interaction_text == "Take the coil of rope" and d.rope.global_position.distance_to(Act3Tamsui.ROPE_AT) < 0.1
			and TamsuiRegion.WHARF_HALL.has_point(Vector2(d.rope.global_position.x, d.rope.global_position.z)), "the rope lies at the ship chandler's, in the wharf hall")
	d.take_rope()
	await frames(2)
	check(d.flag("a3_chen_rope_taken") and d.rope == null and d.toolbox.interaction_text == "Give Captain Chen the rope", "Zhen has the rope")
	var k := t.hold.knocks
	d.use_toolbox()
	await wait_until(func(): return d.stage == "radio", 10.0)
	check(d.flag("a3_chen_rope") and t.hold.knocks == k + 1 and d.spoken.has("a3_tamsui.zhen_4") and d.spoken.has("a3_tamsui.11") and d.hatch.interaction_text == "Listen at the hold",
		"he takes it with both hands: three knocks from the hold; what was that? A radio!")


## His hammer, the knocking in his rests, and his song.
func _day_and_night() -> void:
	_by_chen()
	d._blows = 0
	var k := t.hold.knocks
	for i in 8:
		d._work()
	check(d._blows == 0 and d._beat > 3.0, "by day: seven blows, then a rest")
	await wait_until(func(): return t.hold.knocks > k, 6.0)
	check(t.hold.knocks > k, "in the rest something knocks")
	_clock(22.0)
	k = t.hold.knocks
	d._work()
	var first := d._voice != null and d._voice.playing and d._voice.stream == VoiceLibrary.stream(["chen_song.1", "chen_song.2"][(d._blows + 1) % 2])
	d._work()
	check(first and d._voice.stream != VoiceLibrary.stream("chen_song.3") and d._voice.stream != VoiceLibrary.stream("chen_song.all"), "by night he sings, and never the last line")
	await seconds(2.0)
	check(t.hold.knocks == k, "and while he sings nothing knocks")
	_clock(11.0)


func _tell_and_open() -> void:
	d.take_radio()
	d.use_toolbox()
	await wait_until(func(): return d.flag("a3_chen_radio"), 10.0)
	check(d.radio == null and d.spoken.has("a3_tamsui.zhen_6") and d.spoken.has("a3_tamsui.14") and !d.flag("a3_chen_told") and d.errand.get_parent().global_position.distance_to(t.hold.to_global(HarvestHold.HATCH)) < 0.1,
		"the radio: he has run out of things to need. What's in the hold? Fish. The marker shows the hatch")
	p.global_position = d.deck(3.3, 1.7) + Vector3(0, 1.0, 0)
	await frames(20)
	d.use_hatch()
	var asked := await _answer("")
	check(asked and d.flag("a3_chen_told") and !d.flag("a3_chen_decided") and d.chen.global_position.distance_to(t.hold.to_global(HarvestHold.HATCH)) < 3.5
			and !d.spoken.has("a3_hold.01") and d.spoken.has("a3_hold.04") and d.spoken.has("a3_hold.08"), "at the hatch he tells him: the crew, A-Hai, the hammer; Escape puts the answer off")
	await wait_until(func(): return !d._scene_on, 5.0)
	check(d.hatch.interaction_text == "Talk to Captain Chen about the hold", "he waits by the hatch")
	d.use_hatch()
	await _answer("arm")
	check(d.flag("a3_chen_knows") and !d.flag("a3_chen_decided"), "Zhen shows him the bite")
	var again := await _answer("open")
	await wait_until(func(): return d.flag("a3_chen_decided"), 8.0)
	check(again and d.spoken.has("a3_hold.12") and d.flag("a3_chen_hold_open") and !d.flag("a3_chen_hold_shut") and !mm.is_completed(Act3Tamsui.MISSION), "\"Tell them.\" Then: we open it, together")


func _the_crew() -> void:
	await wait_until(func(): return d.hatch.interaction_text == "Open the hold", 8.0)
	await wait_until(func(): return d.chen.global_position.distance_to(d.deck(-2.35, 0.9)) < 1.2, 8.0)
	check(!t.hold.opened and d.chen.global_position.distance_to(d.deck(-2.35, 0.9)) < 1.2, "it stays shut until Zhen is ready; Chen steps back to the wheelhouse")
	d.use_hatch()
	await wait_until(func(): return d.crew.size() == 1, 12.0)
	check(t.hold.opened and d.is_in_group(&"story_sequence"), "the beams off, the cover aside; nobody jokes now")
	# He looks down into it: the rail that keeps him from falling in must not be in the way of his look (0257).
	p.global_position = d.deck(3.3, 1.45) + Vector3(0, 1.0, 0)
	await frames(8)
	var ray : RayCast3D = p.player_interaction_component.interaction_raycast
	var was := ray.global_transform
	ray.look_at_from_position(ray.global_position, d.hatch.global_position, Vector3.UP) if ray.global_position.distance_to(d.hatch.global_position) > 0.1 else null
	ray.force_raycast_update()
	var seen : Object = ray.get_collider() if ray.is_colliding() else null
	check(seen != t.hold._guard and (seen == d.hatch or seen == null), "the invisible rail is not in the way of his look (%s)" % seen)
	ray.global_transform = was
	var up := await wait_until(func(): return d.crew[0].is_physics_processing(), 8.0)
	await seconds(1.2)
	var a := d.crew[0]
	var floor_y := d.deck(1.75, 0.0).y
	check(up and a.global_position.y > floor_y - 0.4 and a.global_position.y < floor_y + 0.6 and a.name == "AhFu", "Ah-Fu comes up the ladder and stands on the deck (%.2f over it)" % (a.global_position.y - floor_y))
	await wait_until(func(): return a.current_state() in [&"Chase", &"Attack", &"Investigate"], 6.0)
	check(a.current_state() in [&"Chase", &"Attack", &"Investigate"], "and comes for them: %s" % a.current_state())
	for i in 3:
		await wait_until(func(): return d.crew.size() > i and is_instance_valid(d.crew[i]) and d.crew[i].is_physics_processing(), 16.0)
		d.crew[i].damageable.apply_damage(DamageInfo.new(5000.0, DamageInfo.Type.BLUNT, p))
		await frames(5)
	check(d.crew.all(func(c): return !is_instance_valid(c) or c.is_dead) and d.spoken.has("a3_hold.fu") and d.spoken.has("a3_hold.rico"), "three of them, each named")
	await wait_until(func(): return d.spoken.has("a3_hold.14"), 20.0)
	check(d.flag("a3_chen_crew_out") and t.hold.son != null and d.spoken.has("a3_hold.13") and d.chen.visible, "the fourth one waits for his father, who sings to him")
	await wait_until(func(): return d.stage == "burial", 15.0)
	await wait_until(func(): return get_tree().current_scene.find_child("Shrouds", true, false) != null or t.get_node_or_null(^"Shrouds") != null, 6.0)
	var s := t.get_node_or_null(^"Shrouds")
	var hour := RadioSchedule.hour(get_tree())
	check(s != null and s.get_child_count() == 4 and absf(hour - Act3Tamsui.DUSK) < 0.3 and d.lanterns.size() == 4 and !t.hold.opened and t.hold.son == null
			and p.global_position.distance_to(s.get_child(1).global_position) < 9.0, "dusk (%.1f h) at the river mouth: four of them in sailcloth, four lanterns, Zhen beside him" % hour)
	await wait_until(func(): return d.stage == "done", 25.0)
	check(mm.is_completed(Act3Tamsui.MISSION) and d.flag("a3_tamsui_done") and d.flag("a3_chen_joined") and d.flag("a3_route_boat") and d.flag("a3_chen_buried") and d.flag("a3_chen_hold_done"),
		"the mission is done; he joins; the fishing-boat route opens")
	check(d.spoken.has("chen_song.3") and d.spoken.find("a3_burial.03") < d.spoken.find("chen_song.3") and StoryKit.count(get_tree(), &"speargun") == 1 and StoryKit.count(get_tree(), &"speargun_spear") == 4
			and !d.is_in_group(&"story_sequence"), "the last line of the song; A-Hai's spear gun")
	check(d.shore != null and !t.hold.boots.visible and d.chen.visible and !(d.chen.get("humanoid") as HumanoidCharacter).visual.socket(&"hand_r").get_node_or_null(^"Hammer"), "the boots and the bowls stay at the water; he has put the hammer down")
	var k := t.hold.knocks
	_by_chen()
	_clock(11.0)
	d._blows = 0
	for i in 9:
		d._work()
	await seconds(1.8)
	check(t.hold.knocks == k and d._blows == 0, "no hammer and no knocking any more")
	_clock(22.0)
	d._work()
	check(d._voice != null and d._voice.stream == VoiceLibrary.stream("chen_song.all"), "at night he sings all of it")
	_clock(11.0)
	# Act 3's last part, said by somebody who can laugh at himself; the pump.
	mm.start(Act3LastShip.MISSION)
	var pump_flag := await wait_until(func(): return d.flag("a3_chen_pump"), 10.0)
	check(!mm.is_active(Act3LastShip.MISSION) or (pump_flag and d.spoken.has("a3_lastship.chen_open") and !d.spoken.has("a3_lastship.03")), "one more thing, and this time it is true: the fuel pump")
	var e := Ending.evaluate(get_tree(), &"boat")
	check(!e.reasons.has("bitter: a3_chen_hold_shut") and e.title != "The Hold", "the boat's way out: his good end is open")


func _loads() -> void:
	await _load(AFTER_ACT2 + ["a3_chen_met"])
	d.evaluate()
	await wait_until(func(): return d.stage == "met", 10.0)
	check(d.stage == "met" and d.chen != null and d.spoken.is_empty() and mm.is_active(Act3Tamsui.MISSION), "a load after the meeting: Chen there, nothing said, waiting for the diesel")
	await _load(AFTER_ACT2 + ERRANDS + ["a3_chen_told"])
	d.evaluate()
	await wait_until(func(): return d.stage == "told", 10.0)
	check(d.stage == "told" and d.spoken.is_empty() and d.chen.global_position.distance_to(t.hold.to_global(HarvestHold.HATCH)) < 3.5, "a load with the answer due: he is up there, waiting for it")
	await _load(AFTER_ACT2 + ERRANDS + ["a3_chen_told", "a3_chen_hold_open", "a3_chen_decided", "a3_chen_crew_out"])
	d.evaluate()
	p.global_position = d.deck(-1.0, 1.5) + Vector3(0, 1.0, 0)
	await wait_until(func(): return d.stage == "done", 40.0)
	check(d.stage == "done" and d.flag("a3_chen_buried") and mm.get_flag("a3_tamsui_done", false) and d.crew.is_empty(), "a load after the fight: only A-Hai is left; it goes on to the end")
	await _load(AFTER_ACT2 + ERRANDS + ["a3_chen_told", "a3_chen_hold_open", "a3_chen_decided", "a3_chen_crew_out", "a3_chen_buried", "a3_chen_hold_done", "a3_tamsui_done", "a3_chen_joined", "a3_route_boat"])
	d.evaluate()
	await wait_until(func(): return d.stage == "done", 10.0)
	check(d.stage == "done" and d.chen != null and d.spoken.is_empty() and !mm.is_active(Act3Tamsui.MISSION) and d.shore != null and !t.hold.boots.visible and d.lanterns.is_empty(),
		"a load after: Chen by his boat, nothing said; the boots at the water")


## A save from before WP-210: the mission done, the hold never spoken of.
func _shut() -> void:
	await _load(AFTER_ACT2 + ["a3_chen_met", "a3_chen_diesel", "a3_tamsui_done", "a3_chen_joined", "a3_route_boat"])
	d.evaluate()
	await wait_until(func(): return d.stage == "done", 10.0)
	check(d.stage == "done" and d.spoken.is_empty() and !mm.is_active(Act3Tamsui.MISSION) and d.hatch.interaction_text == "Listen at the hold", "an older save, done: nothing begins again, but one can listen at the hatch")
	p.global_position = d.deck(3.3, 1.7) + Vector3(0, 1.0, 0)
	await frames(10)
	d.use_hatch()
	await _answer("shut")
	await wait_until(func(): return d.flag("a3_chen_hold_done") and !d._scene_on, 12.0)
	check(d.spoken.has("a3_hold.01") and d.spoken.has("a3_hold.16") and d.flag("a3_chen_hold_shut") and !d.flag("a3_chen_hold_open") and !t.hold.opened, "without the radio: \"Get away from there.\" Left shut")
	await wait_until(func(): return d.chen.global_position.distance_to(d.chen_spot()) < 1.0, 6.0)
	check(d.chen.global_position.distance_to(d.chen_spot()) < 1.0 and (d.chen.get("humanoid") as HumanoidCharacter).visual.socket(&"hand_r").get_node_or_null(^"Hammer") != null, "he is back at his hammer")
	StoryKit.give(get_tree(), &"fuel_pump", 1)
	mm.start(&"a4_pump")
	var k := t.hold.knocks
	_by_chen()
	await wait_until(func(): return d.spoken.has("a4_pump.chen_shut"), 12.0)
	check(!mm.is_active(&"a4_pump") or (d.spoken.has("a4_pump.chen_shut") and t.hold.knocks > k), "the pump: it knocks. \"Talk louder, when you stand there.\"")
	var e := Ending.evaluate(get_tree(), &"boat")
	check(!e.good and e.title == "The Hold" and e.lines.has("a4_endings.boat_shut") and !e.lines.has("a4_endings.boat"), "the boat's way out ends with the hold")
	check(FinalChoice.offer_of(get_tree(), FinalChoice.PEOPLE[4]) == "a4_final_choice.chen_shut" and FinalChoice.PEOPLE[4][0] == "chen", "and why he would stay behind")
