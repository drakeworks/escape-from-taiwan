extends "res://tools/qa/test_case.gd"
## WP-082 stage 4b: the plane's needs at Songshan (Act4Songshan, mission a4_plane; D-150).
## - Before Act 3 is over: no Amy at the hangar. After: Amy by the plane, the pump, the cage, the engine; "The Light
##   Aircraft" begun (Routes); in Yonghe she is gone from the Temple Watch's camp.
## - Near Amy: what the plane needs (a4_amy_hangar).
## - The hand pump: a drum at a time, two at most; with two, a4_avgas.
## - The cage: refused without a crowbar; the hangar's tool cabinet always has one; forced with it.
## - The engine: before the cage, refused; after, the run-up brings five infected; once they are down, repaired;
##   the mission done. The plane route then lacks only the runway.
## - Loads: a run-up cut short starts again; after the repair, nothing again.

const SONGSHAN := "res://game/world/regions/songshan/songshan_region.tscn"
const LANDING := "res://game/world/regions/new_taipei/new_taipei_landing.tscn"
const ACT3 := ["a1_done", "a2_done", "a3_wang_met", "a3_has_incense", "a3_incense", "a3_gate_open", "a3_rested", "a3_temple_in",
	"a3_first_trade", "a3_trade_done", "a3_dusk", "a3_hives_lit", "a3_night_held", "a3_amy_met", "a3_fireworks_done", "a3_industrial_done",
	"a3_authority_done", "a3_fei_met", "a3_crew_done", "a3_ho_announce", "a3_fei_price", "a3_chen_pump", "a3_amy_runway"]

var mm : Node


func _load(scene: String, root_name: String, flags: Array) -> Node:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(scene)
	var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
	await wait_until(func(): return _scene_id() != before, 90.0)
	var root := await wait_for_scene(root_name, 120.0)
	await frames(20)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	for f in flags:
		mm.set_flag(f, true)
	return root


func _director() -> Act4Songshan:
	var d := get_tree().get_first_node_in_group(&"act4_songshan") as Act4Songshan
	d.evaluate()
	return d


func run() -> void:
	mm = get_node("/root/MissionManager")
	StorySequence.fast = true
	Damageable.god_mode = true
	Act4Songshan.auto_run = false

	await _load(SONGSHAN, "SongshanRegion", ACT3)
	var d0 := _director()
	await seconds(1.5)
	check(d0.stage == "" and d0.amy == null, "before Act 3 is over: no Amy at the hangar")
	mm.set_flag("a3_done", true)
	await wait_until(func(): return d0.amy != null, 5.0)
	await wait_until(func(): return mm.is_active(&"a4_plane"), 5.0)
	check(is_instance_valid(d0.amy) and is_instance_valid(d0.pump) and is_instance_valid(d0.cage) and is_instance_valid(d0.engine) and mm.is_active(&"a4_plane"),
		"Act 3 over: Amy by the plane, the pump, the cage, the engine; 'The Light Aircraft' begun")
	var p := StoryKit.player(get_tree()) as Node3D
	place_player(p, d0.amy.global_position + Vector3(-3.0, 0.5, -1.0), d0.amy.global_position + Vector3(0, 1.4, 0))
	await wait_until(func(): return mm.get_flag("a4_amy_hangar", false), 5.0)
	check(mm.get_flag("a4_amy_hangar", false) and d0.stage == "met", "near Amy: what the plane needs")

	d0.fill_drum()
	var one : bool = StoryKit.count(get_tree(), &"avgas_drum") == 1 and !mm.get_flag("a4_avgas", false)
	d0.fill_drum()
	d0.fill_drum()
	check(one and StoryKit.count(get_tree(), &"avgas_drum") == 2 and mm.get_flag("a4_avgas", false), "the hand pump: a drum at a time, two at most; two: the fuel")

	d0.repair()
	var not_yet : bool = d0.stage == "met" and d0.runup.is_empty()
	d0.open_cage()
	var refused : bool = !mm.get_flag("a4_cage_open", false)
	var s := get_tree().get_first_node_in_group(&"songshan_region") as SongshanRegion
	var tools : LootContainer = null
	for c in s.containers:
		if c.container_id == "ss_hangar_tools":
			tools = c
	var has_bar : bool = tools != null and (tools.guaranteed_items as Array).has(&"crowbar")
	StoryKit.give(get_tree(), &"crowbar", 1)
	d0.open_cage()
	check(not_yet and refused and has_bar and mm.get_flag("a4_cage_open", false) and String(d0.cage.get("interaction_text")).contains("open"),
		"the engine waits for the parts; the cage refuses bare hands; the tool cabinet always has a crowbar; forced open")

	d0.repair()
	await frames(10)
	var wave := d0.runup.size()
	var running : bool = d0.stage == "runup" and !mm.get_flag("a4_plane_repaired", false)
	await seconds(1.0)
	var still : bool = !mm.get_flag("a4_plane_repaired", false)
	for inf in d0.runup:
		if is_instance_valid(inf) and !inf.is_dead:
			inf.damageable.apply_damage(DamageInfo.new(100000.0, DamageInfo.Type.ENVIRONMENTAL))
	await wait_until(func(): return mm.get_flag("a4_plane_repaired", false), 5.0)
	await frames(5)
	var routes := get_node("/root/Routes")
	var unmet := []
	for st in routes.status(&"plane"):
		if !st[1]:
			unmet.append(st[0])
	check(wave == 5 and running and still and mm.get_flag("a4_plane_repaired", false) and mm.is_completed(&"a4_plane") and unmet.size() == 1
			and String(unmet[0]).contains("runway"),
		"the run-up: five infected come; held, the plane is repaired; the mission done; the plane route lacks only the runway %s" % [unmet])

	# A run-up cut short by a load starts again.
	await _load(SONGSHAN, "SongshanRegion", ACT3 + ["a3_done", "a4_amy_hangar", "a4_avgas", "a4_cage_open"])
	var d1 := _director()
	await wait_until(func(): return d1.stage == "met", 5.0)
	d1.repair()
	await frames(10)
	check(d1.stage == "runup" and d1.runup.size() == 5, "a load before the repair: the run-up starts again")

	await _load(SONGSHAN, "SongshanRegion", ACT3 + ["a3_done", "a4_amy_hangar", "a4_avgas", "a4_cage_open", "a4_plane_repaired", "a4_plane_done"])
	var d2 := _director()
	await wait_until(func(): return d2.stage == "repaired", 5.0)
	d2.repair()
	await frames(5)
	check(d2.stage == "repaired" and d2.runup.is_empty() and !mm.is_active(&"a4_plane"), "a load after the repair: nothing again")

	# Yonghe: Amy has left the camp.
	await _load(LANDING, "NewTaipeiLanding", ACT3 + ["a3_done"])
	var y := get_tree().get_first_node_in_group(&"act3_director") as Act3Director
	y.evaluate()
	await seconds(3.0)
	check(y.amy == null and get_tree().current_scene.find_child("AmyLo", true, false) == null, "Yonghe, Act 3 over: Amy is no longer in the Temple Watch's camp")
	Act4Songshan.auto_run = true
	Damageable.god_mode = false
	StorySequence.fast = false
