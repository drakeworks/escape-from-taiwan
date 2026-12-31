extends "res://tools/qa/test_case.gd"
## WP-088 stage 1: the escape route system (Routes, RouteDefinition, RouteRequirement; D-144).
## - The bible's five routes (the ship, the freighter, the boat, the plane, staying for the cure) in order, with
##   their needs; the new quest items (fuel pump, aviation fuel, Dr. Lin's research).
## - Known from the story's flags, with a hint; none at a new game.
## - Needs: flags (one of several), items, standing, no fever (or trust), the hour; "ready" leaves out the
##   departure-time checks.
## - Committing (once, to a known route) and departing (the chosen route, every need met, fuel taken).
## - Saved and loaded; an old save does not repeat the hints; a new game resets.
## - The journal: J turns from Standing to Routes, which lists the routes known.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SLOT := "test_routes"

var r : Node
var mm : Node
var f : Node


func run() -> void:
	LastNight.auto = false   # WP-082 stage 5a: no strike in this test
	r = get_node(^"/root/Routes")
	mm = get_node(^"/root/MissionManager")
	f = get_node(^"/root/Factions")
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	var p := find_player() as EFTPlayer
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var env := get_tree().get_first_node_in_group(&"environment_controller")

	var ids : Array = r.ids().map(func(x): return String(x))
	var counts : Array = r.ids().map(func(x): return r.definition(x).requirements.size())
	var items := [&"fuel_pump", &"avgas_drum", &"lin_research"].filter(func(i): return ItemDatabase.get_item(i) == null)
	check(ids == ["ship", "freighter", "boat", "plane", "stay"] and counts == [3, 3, 4, 4, 3] and items.is_empty() and r.definition(&"plane").seats == 4,
		"five routes in the bible's order %s with their needs %s; the new items exist (missing %s)" % [ids, counts, items])
	var known_at_start : Array = r.ids().filter(func(x): return r.is_known(x))
	var seen := {"known": [], "ready": [], "committed": [], "departed": []}
	r.route_known.connect(func(x): seen.known.append(x))
	r.route_ready.connect(func(x): seen.ready.append(x))
	r.route_committed.connect(func(x): seen.committed.append(x))
	r.route_departed.connect(func(x): seen.departed.append(x))

	# The boat: Chen, diesel, the fuel pump; the tide at the departure.
	mm.set_flag("a3_route_boat", true)
	await seconds(1.5)
	var boat_known : bool = r.is_known(&"boat") and seen.known.has(&"boat")
	var before_needs : bool = r.is_ready(&"boat")
	mm.set_flag("a3_chen_joined", true)
	StoryKit.give(get_tree(), &"diesel_can", 1)
	StoryKit.give(get_tree(), &"fuel_pump", 1)
	await seconds(1.5)
	var met : Array = r.status(&"boat").map(func(s): return s[1])
	check(known_at_start.is_empty() and boat_known and !before_needs and r.is_ready(&"boat") and seen.ready.has(&"boat"),
		"known from the story (none at a new game; the boat once Chen's route opens, with a hint); ready with Chen, diesel and the pump %s" % [met])
	var hours := [r.in_hours("4-7", 5.0), r.in_hours("4-7", 8.0), r.in_hours("22-4", 23.0), r.in_hours("22-4", 3.0), r.in_hours("22-4", 12.0)]
	check(hours == [true, false, true, true, false], "the hours: 04-07 at 05 and 08; 22-04 at 23, 03 and 12 %s" % [hours])

	# The ship: standing, papers, the check at the gangway.
	mm.set_flag("a3_authority_done", true)
	var st0 := r.status(&"ship")[0][1] as bool
	f.set_standing(&"port_authority", 30)
	mm.set_flag("a4_ship_papers", true)
	var inf := p.get_node(^"Infection") as Infection
	inf.add_exposure(60.0)
	var fever : bool = r.status(&"ship")[2][1]
	inf.status_effects().add(&"suppressant", 600.0)
	var dosed : bool = r.status(&"ship")[2][1]
	check(!st0 and r.is_ready(&"ship") and !fever and dosed, "the ship: neutral standing not enough, friendly is; papers; at the gangway a fever fails (%s), a suppressant passes (%s)" % [!fever, dosed])
	inf.status_effects().remove(&"suppressant")
	f.set_standing(&"port_authority", 65)
	var trusted : bool = r.clean(&"port_authority")
	f.set_standing(&"port_authority", 30)

	# Staying: Dr. Lin with the coast guard counts (one of two flags).
	mm.set_flag("a2_lab_done", true)
	mm.set_flag("a2_lin_witness", true)
	var lin : bool = r.status(&"stay")[0][1]
	check(trusted and lin and !r.is_ready(&"stay"), "Colonel Ho's trust waives the check (%s); Dr. Lin with the coast guard counts (%s); staying not ready without her research and power" % [trusted, lin])

	# Committing and departing (not before Act 3 ends, WP-082).
	var early : String = r.commit(&"boat")
	mm.set_flag("a3_done", true)
	var c0 : String = r.commit(&"freighter")
	var c1 : String = r.commit(&"boat")
	var c2 : String = r.commit(&"ship")
	var d0 : String = r.depart(&"ship")
	env.set_time_of_day(12.0)
	var d1 : String = r.depart(&"boat")
	env.set_time_of_day(5.0)
	var night_gap : String = r.depart(&"boat")   # WP-082 stage 5a: every need met, the last night still to come
	mm.set_flag("a4_last_night_done", true)
	var d2 : String = r.depart(&"boat")
	check(early.contains("too soon") and c0 != "" and c1 == "" and c2.contains("chosen") and d0 != "" and d1.contains("high tide") and night_gap.contains("last night") and d2 == "" and r.departed == &"boat"
			and StoryKit.count(get_tree(), &"diesel_can") == 0 and StoryKit.count(get_tree(), &"fuel_pump") == 0 and seen.committed == [&"boat"] and seen.departed == [&"boat"],
		"commit: not before Act 3 ends; an unknown route refused (\"%s\"), the boat chosen, then no other (\"%s\"); depart: not the ship (\"%s\"), not at noon (\"%s\"), at dawn (fuel and pump used)" % [c0, c2, d0, d1])

	# Save and load; an old save; a new game.
	CogitoSceneManager.save_game(SLOT)
	r.reset()
	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.load_game(SLOT)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	var loaded := [r.committed, r.departed, r.told_known.has(&"boat")]
	r.reset_save_data()
	var quiet : bool = r.told_known.has(&"boat") and r.told_known.has(&"ship") and r.told_known.has(&"stay")
	var connected : bool = CogitoSceneManager.new_game_started.is_connected(r.reset)
	check(loaded == [&"boat", &"boat", true] and quiet and connected, "save: %s loaded back; an old save marks the routes it knows as told (%s); a new game resets (%s)" % [loaded, quiet, connected])
	CogitoSceneManager.delete_save_slot(SLOT)

	# The journal's Routes page.
	p = find_player() as EFTPlayer
	var standing := p.find_child("StandingPanel", true, false) as StandingPanel
	var routes := p.find_child("RoutesPanel", true, false) as RoutesPanel
	var ev := InputEventAction.new()
	ev.action = &"journal"
	ev.pressed = true
	standing._unhandled_input(ev)
	await frames(2)
	var page1 := standing.is_open() and !routes.is_open()
	standing._unhandled_input(ev)
	await frames(3)
	var page2 := !standing.is_open() and routes.is_open()
	var rows := routes.rows()
	standing._unhandled_input(ev)
	await frames(2)
	var known_now : int = r.ids().filter(func(x): return r.is_known(x)).size()
	check(page1 and page2 and rows == known_now and rows >= 3 and !standing.is_open() and !routes.is_open(),
		"the journal: J Standing (%s), J Routes (%s) with the %d routes known (%d rows), J closed" % [page1, page2, known_now, rows])
	r.reset()
	GameMode.set_mode(GameMode.Mode.STORY)
	LastNight.auto = true
