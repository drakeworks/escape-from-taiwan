extends "res://tools/qa/test_case.gd"
## WP-088 stage 2: the departure points (RouteDeparture, EndCard; D-145).
## - Story mode places them: Keelung's two (the evacuation ship's landing, the Orient Star's quay), Tamsui's (by
##   the Golden Harvest, on the sand), the Nangang lab's (by the bioreactor); free roam places none.
## - At a post: a route not known offers nothing; a known one offers the choice ("Not yet" leaves it open); chosen,
##   another post offers nothing; the chosen post holds Zhen back while a need is unmet (the gangway's fever
##   check included), then offers to leave; leaving ends on the card (paused, the route's line).

const KEELUNG := "res://game/world/regions/keelung/keelung_region.tscn"
const TAMSUI := "res://game/world/regions/tamsui/tamsui_region.tscn"
const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"

var r : Node
var mm : Node


func _load(scene: String, root_name: String, story := true) -> Node:
	GameMode.set_mode(GameMode.Mode.STORY if story else GameMode.Mode.FREE_ROAM)
	CogitoSceneManager.start_new_game(scene)
	var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
	await wait_until(func(): return _scene_id() != before, 90.0)
	var root := await wait_for_scene(root_name, 90.0)
	await frames(20)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	return root


func _use(d: RouteDeparture, choice := -1) -> bool:
	d.use()
	await frames(5)
	if DialogueBox.current(get_tree()) == null:
		return false
	if choice >= 0:
		DialogueBox.current(get_tree()).dialogue.choose(choice)
	await frames(10)
	return true


func _posts() -> Array:
	return get_tree().get_nodes_in_group(&"route_departure").map(func(x): return String(x.route))


func run() -> void:
	EndFilm.enabled = false   # the pages are what is looked at here (the films: test_eft_end_film)
	LastNight.auto = false   # WP-082 stage 5a: no strike in this test
	r = get_node(^"/root/Routes")
	mm = get_node(^"/root/MissionManager")
	await _load(KEELUNG, "KeelungRegion")
	var k := get_tree().get_first_node_in_group(&"keelung_region") as KeelungRegion
	var p := find_player() as EFTPlayer
	var posts := _posts()
	var ship : RouteDeparture = k.departures[0]
	var freighter : RouteDeparture = k.departures[1]
	var on_ground := ship.global_position.distance_to(KeelungRegion.SHIP_DEPARTURE) < 0.1 and freighter.global_position.distance_to(KeelungRegion.FREIGHTER_DEPARTURE) < 0.1
	check(posts.has("ship") and posts.has("freighter") and on_ground, "Keelung in story mode: the ship's and the freighter's departures %s" % [posts])

	# WP-238: every route's name stays on the pale part of its board, below the band; the road's sign on its board.
	var over := []
	for d : RouteDeparture in k.departures:
		for l : Label3D in d.find_children("*", "Label3D", true, false):
			var box := l.get_aabb()
			if box.size.x > 0.96 or (l.position.y < 1.4 and l.position.y + box.end.y > 1.44) or l.position.y + box.position.y < 0.99:
				over.append("%s: %.2f wide, from %.2f to %.2f" % [l.text, box.size.x, l.position.y + box.position.y, l.position.y + box.end.y])
	for e in get_tree().root.find_children("*", "TravelExit", true, false):
		if e.label and (e.label.get_aabb().size.x > minf(7.0, e.size.z - 3.0) - 0.3 or e.label.get_aabb().size.y > 1.95):
			over.append("%s: %s" % [e.label.text, e.label.get_aabb().size])
	check(over.is_empty(), "the names stay on their boards %s" % [over])
	var offered_unknown := await _use(ship)
	mm.set_flag("a3_authority_done", true)
	mm.set_flag("a3_fei_met", true)
	var too_soon := await _use(ship)   # before Act 3 ends (WP-082)
	var still_open : bool = r.committed == &""
	mm.set_flag("a3_done", true)
	var offered := await _use(ship, 1)
	var after_no : StringName = r.committed
	await _use(ship, 0)
	check(!offered_unknown and !too_soon and still_open and offered and after_no == &"" and r.committed == &"ship", "a route not known: nothing offered; known but before Act 3 ends: nothing; then the choice ('Not yet' leaves it open), then chosen (%s)" % r.committed)
	var other := await _use(freighter)
	var held := await _use(ship)
	check(!other and !held and r.departed == &"", "chosen: the freighter's post offers nothing; the ship's holds Zhen back while its needs are unmet")
	get_node(^"/root/Factions").set_standing(&"port_authority", 30)
	mm.set_flag("a4_ship_papers", true)
	var inf := p.get_node(^"Infection") as Infection
	inf.add_exposure(60.0)
	var fever_gap : String = r.departure_gap(&"ship")
	var fever_offer := await _use(ship)
	inf.status_effects().add(&"suppressant", 600.0)
	mm.set_flag("a4_last_night_done", true)   # WP-082 stage 5a: the last night over
	var leave := await _use(ship, 0)
	await frames(10)
	var card := EndCard.current
	check(fever_gap.contains("gangway") and !fever_offer and leave and r.departed == &"ship" and card != null and get_tree().paused and card.route == &"ship",
		"a fever holds Zhen at the gangway (\"%s\"); with a suppressant he leaves: the end card (paused, %s)" % [fever_gap, card.route if card else &""])
	if card:
		card.close()
	await frames(5)
	r.reset()
	check(!get_tree().paused and EndCard.current == null, "the card closes and the game unpauses (to the menu in play)")

	await _load(TAMSUI, "TamsuiRegion")
	var tm := get_tree().get_first_node_in_group(&"tamsui_region") as TamsuiRegion
	var bd : RouteDeparture = tm.departure
	var space := bd.get_world_3d().direct_space_state
	var below := space.intersect_ray(PhysicsRayQueryParameters3D.create(bd.global_position + Vector3(0.6, 2.0, 0.6), bd.global_position + Vector3(0.6, -2.0, 0.6)))
	var sand_ok : bool = bd != null and !below.is_empty() and absf((below.position as Vector3).y - bd.global_position.y) < 0.4
	var free := await _load(TAMSUI, "TamsuiRegion", false)   # (bd is freed with the story load's scene)
	var free_posts := _posts()
	check(sand_ok and free_posts.is_empty(), "Tamsui: the Golden Harvest's post on the sand by her (%s); free roam places none %s" % [sand_ok, free_posts])

	await _load(TAIPEI, "TaipeiRegion")
	var stay_posts := get_tree().get_nodes_in_group(&"route_departure").filter(func(x): return x.route == &"stay")
	check(stay_posts.size() == 1 and (stay_posts[0] as Node3D).global_position.distance_to(NangangLab.PANEL) < 4.0, "Taipei: staying for the cure leaves from the Nangang lab, by the bioreactor")
	r.reset()
	GameMode.set_mode(GameMode.Mode.STORY)
	LastNight.auto = true
