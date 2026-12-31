extends "res://tools/qa/test_case.gd"
## WP-082 stage 3: the boat's and staying's needs (D-148).
## - Routes begins each known route's Act 4 mission once Act 3 is over, in story mode only; not staying's if Dr.
##   Lin was given up; not one already done.
## - New Taipei: the spares crate in the Zhonghe depot's pump house gives a fuel pump (once while carried); the
##   first time, three infected come for it.
## - Tamsui: Zhen near Captain Chen with the pump: Chen looks it over; "The Fuel Pump" completes; the boat ready
##   (with diesel), the pump kept.
## - Taipei, the Nangang lab: the bioreactor runs before Act 4 (green); after, no power (red); the terminal copies
##   Dr. Lin's research; the generator wants a fuel can; the panel restarts the bioreactor (green); "Staying for the
##   Cure" completes and the route is ready. Given up, Dr. Lin's research is only numbers.

const LANDING := "res://game/world/regions/new_taipei/new_taipei_landing.tscn"
const TAMSUI := "res://game/world/regions/tamsui/tamsui_region.tscn"
const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"
const NEW_TAIPEI := ["a1_done", "a2_done", "a3_wang_met", "a3_has_incense", "a3_incense", "a3_gate_open", "a3_rested", "a3_temple_in",
	"a3_first_trade", "a3_trade_done", "a3_dusk", "a3_hives_lit", "a3_night_held", "a3_amy_met", "a3_fireworks_done", "a3_park_seen",
	"a3_truck_diesel", "a3_truck_parts", "a3_truck_battery", "a3_truck_ready", "a3_truck_started", "a3_industrial_done"]
const BOAT := ["a3_chen_met", "a3_chen_diesel", "a3_tamsui_done", "a3_chen_joined", "a3_route_boat"]
const KEELUNG := ["a3_authority_done", "a3_fei_met", "a3_crew_done", "a3_ho_announce", "a3_fei_price", "a3_chen_pump", "a3_amy_runway", "a3_done"]
const LAB := ["a2_lab_done", "a2_lin_decided", "a2_lin_home"]

var mm : Node
var routes : Node


func _load(scene: String, root_name: String, flags: Array, story := true) -> Node:
	GameMode.set_mode(GameMode.Mode.STORY if story else GameMode.Mode.FREE_ROAM)
	CogitoSceneManager.start_new_game(scene)
	var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
	await wait_until(func(): return _scene_id() != before, 90.0)
	var root := await wait_for_scene(root_name, 90.0)
	await frames(20)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
	for f in flags:
		mm.set_flag(f, true)
	return root


func run() -> void:
	mm = get_node("/root/MissionManager")
	routes = get_node("/root/Routes")
	StorySequence.fast = true
	Damageable.god_mode = true

	# Routes begins the Act 4 missions.
	await _load(TAMSUI, "TamsuiRegion", [], false)
	for f in NEW_TAIPEI + BOAT + KEELUNG + LAB + ["a2_lin_protect"]:
		mm.set_flag(f, true)
	var free_begun : Array = routes.begin_missions()
	GameMode.set_mode(GameMode.Mode.STORY)
	var begun : Array = routes.begin_missions().map(func(x): return String(x))
	begun.sort()
	var again : Array = routes.begin_missions()
	check(free_begun.is_empty() and begun == ["a4_freighter", "a4_papers", "a4_plane", "a4_pump", "a4_stay"] and again.is_empty(),
		"Act 3 over: the ship's, freighter's, plane's (0137), boat's and staying's missions begun once, in story mode only %s" % [begun])
	await _load(TAMSUI, "TamsuiRegion", NEW_TAIPEI + BOAT + KEELUNG + LAB + ["a2_lin_given", "a4_papers_done"])
	var b2 : Array = routes.begin_missions().map(func(x): return String(x))
	b2.sort()
	check(b2 == ["a4_freighter", "a4_plane", "a4_pump"], "Dr. Lin given up: no 'Staying for the Cure'; a mission already done not begun again %s" % [b2])

	# New Taipei: the spares crate.
	await _load(LANDING, "NewTaipeiLanding", NEW_TAIPEI + BOAT + KEELUNG)
	var d := get_tree().get_first_node_in_group(&"act3_director") as Act3Director
	d.evaluate()
	await wait_until(func(): return is_instance_valid(d.spares), 20.0)
	await wait_until(func(): return mm.is_active(&"a4_pump"), 5.0)   # Routes, on its own (every second)
	check(is_instance_valid(d.spares) and mm.is_active(&"a4_pump"), "New Taipei, Act 3 over: the spares crate in the pump house; 'The Fuel Pump' running")
	d.open_spares()
	var first : bool = StoryKit.count(get_tree(), &"fuel_pump") == 1 and mm.get_flag("a4_pump_found", false)
	var came := d.pump_infected.size()
	d.open_spares()
	var still_one : bool = StoryKit.count(get_tree(), &"fuel_pump") == 1
	StoryKit.take(get_tree(), &"fuel_pump", 1)
	d.open_spares()
	check(first and came == 3 and still_one and StoryKit.count(get_tree(), &"fuel_pump") == 1 and d.pump_infected.size() == 3,
		"the crate: a fuel pump; its lid brings three infected (%d); one at a time; another later, quietly" % came)

	# Tamsui: Chen looks it over.
	await _load(TAMSUI, "TamsuiRegion", NEW_TAIPEI + BOAT + KEELUNG + ["a4_pump_found"])
	var t := get_tree().get_first_node_in_group(&"act3_tamsui") as Act3Tamsui
	t.evaluate()
	await wait_until(func(): return t.stage == "done", 20.0)
	routes.begin_missions()
	var p := StoryKit.player(get_tree()) as Node3D
	place_player(p, t.chen.global_position + Vector3(2.0, 0.5, 1.5), t.chen.global_position + Vector3(0, 1.4, 0))
	await seconds(1.5)
	var not_without : bool = !mm.get_flag("a4_pump_shown", false)
	StoryKit.give(get_tree(), &"fuel_pump", 1)
	StoryKit.give(get_tree(), &"diesel_can", 1)
	await wait_until(func(): return mm.get_flag("a4_pump_shown", false), 5.0)
	await frames(5)
	check(not_without and mm.is_completed(&"a4_pump") and StoryKit.count(get_tree(), &"fuel_pump") == 1 and routes.is_ready(&"boat"),
		"Tamsui: nothing without the pump; with it, Captain Chen looks it over; 'The Fuel Pump' done, the pump kept, the boat ready")

	# Taipei: the lab before Act 4.
	await _load(TAIPEI, "TaipeiRegion", ["a1_done", "a2_done"] + LAB + ["a2_lin_protect"])
	var lab := get_tree().get_first_node_in_group(&"nangang_lab") as NangangLab
	await frames(5)
	var green_before : bool = lab.bioreactor_running() and lab.status_light.light_color.g > 0.8
	lab._read_panel()
	check(green_before and mm.get_flag("a2_pb7c_seen", false) and !mm.get_flag("a4_bioreactor_power", false),
		"before Act 4: the bioreactor runs (green) and its panel reads as in Act 2")
	for f in NEW_TAIPEI + KEELUNG:
		mm.set_flag(f, true)
	await frames(5)
	routes.begin_missions()
	var red : bool = !lab.bioreactor_running() and lab.status_light.light_color.r > 0.8 and lab.status_light.light_color.g < 0.3
	check(red and mm.is_active(&"a4_stay") and String(lab.terminal.get("interaction_text")).contains("research"),
		"Act 3 over: no power (red); 'Staying for the Cure' running; the terminal offers Dr. Lin's research")
	lab.copy_research()
	var copied : bool = StoryKit.count(get_tree(), &"lin_research") == 1 and mm.get_flag("a4_research_copied", false)
	lab._read_panel()
	var no_power : bool = !mm.get_flag("a4_bioreactor_power", false)
	lab.fuel_generator()
	var dry : bool = !mm.get_flag("a4_generator_fuelled", false)
	StoryKit.give(get_tree(), &"fuel_can", 1)
	lab.fuel_generator()
	var fuelled : bool = mm.get_flag("a4_generator_fuelled", false) and StoryKit.count(get_tree(), &"fuel_can") == 0
	lab._read_panel()
	await frames(5)
	check(copied and no_power and dry and fuelled and mm.get_flag("a4_bioreactor_power", false) and lab.status_light.light_color.g > 0.8
			and mm.is_completed(&"a4_stay") and routes.is_ready(&"stay"),
		"the research copied; the panel without power refuses; the generator takes a fuel can; restarted (green); the mission done, staying ready")

	await _load(TAIPEI, "TaipeiRegion", ["a1_done", "a2_done"] + LAB + ["a2_lin_given"] + NEW_TAIPEI + KEELUNG)
	var lab2 := get_tree().get_first_node_in_group(&"nangang_lab") as NangangLab
	lab2.copy_research()
	check(StoryKit.count(get_tree(), &"lin_research") == 0 and !mm.is_active(&"a4_stay"), "Dr. Lin given up: no mission, and her research is only numbers")
	Damageable.god_mode = false
	StorySequence.fast = false
