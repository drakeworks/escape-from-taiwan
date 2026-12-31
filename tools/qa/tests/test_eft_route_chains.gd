extends "res://tools/qa/test_case.gd"
## WP-097 stage 3c: chained playthroughs to every ending (D-173). For each of the five routes, from the same save a
## player made at the start of Act 4 (the 0159 fixture fx0159_act4: at Keelung, Act 3 over, every route known, the
## freighter chosen), loaded from the main menu:
## - the choice set back to none (the one step a player cannot make: a fixture holds one choice), then the route's
##   region reached by road (RegionManager, as its exit sends Zhen), its departure post found;
## - at the post: the choice offered and taken (the dialogue), then held back while its needs are unmet;
## - the needs met (each flag, item, standing and hour the route lists; the last night over), the post offers to
##   leave, "Leave" taken (and, with two or more aboard, the final choice's first offer): Zhen departs (Routes), the
##   end card shows the route's ending, the game paused; the card closed.
## - Twice per route: as the fixture stands (little kept: the bitter ending), and with the people kept and the
##   evidence with Lulu (the good ending): all ten endings from one save.
## Covers the route system, travel, the posts and the end card across a loaded save, which the separate stage tests
## only reach from a new game each.

const FIXTURE_SET := "0159"
const FIXTURE := "fx0159_act4"

## What a well-played run has kept by Act 4 (as test_eft_endings has it), and the evidence with Lulu: every route's
## good ending. The fixture itself (little kept) gives every route's bitter one.
const KEPT := ["a1_hui_met", "a1_hui_home", "a2_jun_found", "a2_jun_alive", "a1_kao", "a1_kao_pills_done", "a2_maya_joined", "a2_lin_protect",
	"a2_studio_met", "a3_amy_met", "a3_chen_joined", "a4_evidence_lulu"]

var r : Node
var mm : Node


func _use(d: RouteDeparture, choice := -1) -> bool:
	d.use()
	await frames(5)
	if DialogueBox.current(get_tree()) == null:
		return false
	if choice >= 0:
		DialogueBox.current(get_tree()).dialogue.choose(choice)
	await frames(10)
	return true


func _post(id: StringName) -> RouteDeparture:
	for n in get_tree().get_nodes_in_group(&"route_departure"):
		if n.route == id:
			return n
	return null


func _meet(def: RouteDefinition) -> void:
	var fa := get_node("/root/Factions")
	for q in def.requirements:
		match q.kind:
			RouteRequirement.Kind.FLAG:
				mm.set_flag(q.key.split("|")[0].strip_edges(), true)
			RouteRequirement.Kind.ITEM:
				var p := find_player() as EFTPlayer
				p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(StringName(q.key), maxi(1, int(q.value))))
			RouteRequirement.Kind.STANDING:
				fa.set_standing(StringName(q.key), maxi(fa.standing(StringName(q.key)), int(q.value)), "test")
			RouteRequirement.Kind.HOURS:
				var env := get_tree().get_first_node_in_group(&"environment_controller")
				env.set("time_of_day", fmod(float(q.value.split("-")[0]) + 0.5, 24.0))
	mm.set_flag("a4_last_night_done", true)


func run() -> void:
	LastNight.auto = false   # the strike is the last night's test; here the night is over
	r = get_node("/root/Routes")
	mm = get_node("/root/MissionManager")
	var titles_seen := []
	for run_ in r.ids().size() * 2:
		var id : StringName = r.ids()[run_ / 2]
		var good : bool = run_ % 2 == 1
		var def : RouteDefinition = r.definition(id)
		var e := SaveFixture.install(FIXTURE_SET, FIXTURE)
		await open_scene("res://demo/demo_main_menu.tscn")
		CogitoSceneManager.switch_active_slot_to(FIXTURE)
		CogitoSceneManager.load_game(FIXTURE)
		await wait_until(func(): return get_tree().current_scene != null and get_tree().current_scene.scene_file_path == e.scene and find_player() != null, 120.0)
		await frames(20)
		var loaded : bool = r.committed == &"freighter" and r.is_known(id) and r.can_choose()
		r.committed = &""
		var rdef : RegionDefinition = get_node("/root/RegionManager").get_definition(def.region)
		if get_tree().current_scene.scene_file_path != rdef.scene_path:
			var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
			get_node("/root/RegionManager").travel_to(def.region)
			await wait_until(func(): return _scene_id() != before and get_tree().current_scene != null and get_tree().current_scene.scene_file_path == rdef.scene_path and find_player() != null, 120.0)
			await frames(20)
		var pop := PopulationManager.find(get_tree())
		if pop:
			pop.kill_all()
			pop.set_process(false)
		var post := _post(id)
		var p := find_player() as EFTPlayer
		if post:
			place_player(p, post.global_position + Vector3(1.5, 0.9, 0), post.global_position + Vector3(0, 0.9, 0))
			await frames(5)
		var chose := false
		var held := false
		var left := false
		if post:
			chose = await _use(post, 0) and r.committed == id
			held = !(await _use(post)) and r.departed == &""
		_meet(def)
		if good:
			for f in KEPT:
				mm.set_flag(f, true)
		var gap : String = r.departure_gap(id)
		if post:
			left = await _use(post, 0)
		# One place too few (FinalChoice) when two or more go: take the first offer each time it asks.
		var t0 := Time.get_ticks_msec()
		# The voiced final choice and departure lines take about 20 s since the voice direction (WP-171, 0222);
		# the test waited 20 s until 0225.
		while EndCard.current == null and Time.get_ticks_msec() - t0 < 45000:
			var box := DialogueBox.current(get_tree())
			if box and !box.choice_texts().is_empty():
				box.dialogue.choose(0)
			await frames(5)
		print("ROUTE %s %s: the departure took %.1f s" % ["good" if good else "bitter", id, (Time.get_ticks_msec() - t0) / 1000.0])
		await frames(10)
		var card := EndCard.current
		var title : String = card.ending.title if card and card.ending else ""
		var ok_title : bool = title == (Ending.TITLES[id] as Array)[0 if good else 1]
		titles_seen.append(title)
		check(loaded and chose and held and gap == "" and left and r.departed == id and card != null and card.route == id and ok_title and get_tree().paused,
			"%s %s: from the Act 4 save (loaded %s) to %s; chosen at the post %s, held back while needs were unmet %s, needs met (gap '%s'), left: \"%s\""
				% ["good" if good else "bitter", id, loaded, String(rdef.scene_path).get_file(), chose, held, gap, title])
		if card:
			card.close()
		await frames(5)
		r.reset()
		get_tree().paused = false
		CogitoSceneManager.delete_save_slot(FIXTURE)
	var all_titles := []
	for id in Ending.TITLES:
		if id == Ending.NIGHT_SHIFT:
			continue   # "I stay" on the quay: test_eft_final_choice
		all_titles.append_array(Ending.TITLES[id])
	check(titles_seen.size() == 10 and all_titles.all(func(t): return titles_seen.has(t)), "five routes, all ten endings reached from one save: %s" % [titles_seen])
