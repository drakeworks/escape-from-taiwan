extends "res://tools/qa/test_case.gd"
## WP-056 (D-187): trading by standing, and the Harbour Crew's storekeeper.
## - Prices follow the standing with the trader's faction: wary and neutral pay the list price; friends 10 % less and
##   are paid 10 % more; the trusted 20 % (Sister Hsu: canned food NT$75 -> 68 -> 60; a bandage NT$40 -> 44 -> 48).
## - The trade menu says so under the trader's note.
## - Keelung: Ah-Kuan's stores beside the Crew's office. Before Boss Fei has met Zhen he sends Zhen to Fei; after,
##   his menu opens. He wants food and medicine (canned food bought at its full NT$60) and sells rounds and batteries.
## - A trade with him still balances by value and adds standing with the Crew.

const SCENE := "res://game/world/regions/keelung/keelung_region.tscn"
const ROAD := ["a1_done", "a2_done", "a3_road_seen", "a3_road_harbour", "a3_road_done", "a3_keelung_reached"]
const HSU := preload("res://game/systems/trade/traders/temple_watch.tres")

var mm : Node
var f : Node


func run() -> void:
	mm = get_node("/root/MissionManager")
	f = get_node("/root/Factions")
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	Damageable.god_mode = true
	CogitoSceneManager.start_new_game(SCENE)
	var root := await wait_for_scene("KeelungRegion", 90.0)
	await frames(20)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)

	# Prices by standing (Sister Hsu's).
	var hsu := Trader.new(HSU)
	var rows := []
	for st in [-15, 0, 30, 70]:
		f.set_standing(&"temple_watch", st)
		rows.append([hsu.tier(), hsu.sell_price(&"canned_food"), hsu.buy_price(&"bandage")])
	check(rows[0].slice(1) == [75, 40] and rows[1].slice(1) == [75, 40] and rows[2].slice(1) == [68, 44] and rows[3].slice(1) == [60, 48],
		"Sister Hsu's prices by standing (wary, neutral, friendly, trusted): %s" % [rows])
	f.set_standing(&"temple_watch", 30)
	var line := TraderMenu.standing_line(hsu)
	f.set_standing(&"temple_watch", 0)
	var plain := TraderMenu.standing_line(hsu)
	check(line.contains("Friendly") and line.contains("10% lower") and plain.contains("Ordinary prices"),
		"the menu says so: '%s' / '%s'" % [line.strip_edges(), plain.strip_edges()])

	# Keelung: the Crew's stores.
	for fl in ROAD:
		mm.set_flag(fl, true)
	var d := get_tree().get_first_node_in_group(&"act3_keelung") as Act3Keelung
	d.evaluate()
	await wait_until(func(): return d.crew_stores != null, 15.0)
	await frames(5)
	var at := d.crew_stores.global_position if d.crew_stores else Vector3.ZERO
	d.open_crew_trade(null)
	var before_menu := d.crew_trade_menu == null
	mm.set_flag("a3_fei_met", true)
	d.open_crew_trade(null)
	await frames(3)
	var menu := d.crew_trade_menu
	var opened : bool = menu != null and menu.visible
	if menu and menu.has_method("close"):
		menu.close()
	var ak := d.crew_trader
	check(at.distance_to(Act3Keelung.CREW_STORES) < 0.1 and before_menu and opened and ak.definition.faction == &"harbour_crew"
		and ak.wants(&"canned_food") and ak.wants(&"bandage") and !ak.wants(&"metal_pipe") and ak.buy_price(&"canned_food") == 60
		and ak.has_in_stock(&"ammo_9mm") > 0 and ak.has_in_stock(&"ammo_12gauge") > 0,
		"Ah-Kuan's stores by the Crew's office: shut until Fei knows Zhen, then open; he wants food and medicine (canned food NT$%d) and sells rounds and batteries" % ak.buy_price(&"canned_food"))

	# A trade with him.
	var p := StoryKit.player(get_tree())
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"canned_food", 2))
	var s0 : int = f.standing(&"harbour_crew")
	var bad := ak.trade(get_tree(), {&"canned_food": 1}, {&"ammo_12gauge": 1})
	var ok := ak.trade(get_tree(), {&"canned_food": 2}, {&"batteries": 1})
	check(bad != "" and ok == "" and f.standing(&"harbour_crew") > s0,
		"his trades balance by value (one tin for shotgun shells refused: '%s'; two for batteries taken) and add standing with the Crew" % bad)
