extends "res://tools/qa/test_case.gd"
## WP-078 stage 2: the trading outpost (Trader, TraderDefinition, TraderMenu; the Temple Watch's
## quartermaster; D-133).
## - Prices: the trader sells at 1.25 x value (rounded up), pays 0.6 x value (rounded down) and full value
##   for what it wants (medicine, fuel, batteries, tape); quest items are not traded, incense (tagged) is.
## - A trade: refused when the player gives too little, has too few, or the trader has too few; otherwise
##   the items change hands, the trader keeps what it bought, no change is given.
## - The stock is saved in the game's global state: a new Trader reads it back.
## - A taken stack too heavy to carry drops at the player's feet.
## - The menu: rows for both sides, the Trade button off until the trade balances, a trade through it.
## - The story: once a3_temple_in, Sister Hsu at her stall, the trade prop, mission a3_trade; the first trade
##   completes it. Free roam: no trader.

const SCENE := "res://game/world/regions/new_taipei/new_taipei_landing.tscn"
const DEF := preload("res://game/systems/trade/traders/temple_watch.tres")


func _inv_clear(p: Node) -> void:
	var inv = p.get("inventory_data")
	for i in inv.inventory_slots.size():
		inv.inventory_slots[i] = null
	inv.inventory_updated.emit(inv)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	CogitoSceneManager.start_new_game(SCENE)
	var root := await wait_for_scene("NewTaipeiLanding", 90.0)
	check(root != null, "New Taipei loads")
	if root == null:
		return
	await frames(20)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var mm := get_node("/root/MissionManager")
	var p := StoryKit.player(get_tree())
	_inv_clear(p)
	CogitoSceneManager.set_global(Trader.KEY + "temple_watch", null)
	var t := Trader.new(DEF)

	# Prices.
	check(t.sell_price(&"canned_food") == 75 and t.buy_price(&"chef_cleaver") == 27 and t.buy_price(&"bandage") == 40
			and t.buy_price(&"fuel_can") == 150 and t.wants(&"painkillers") and !t.wants(&"canned_food"),
		"prices: sells canned food at NT$75 (60 x 1.25); pays NT$27 for a cleaver (45 x 0.6), full value for medicine and fuel")
	check(!Trader.tradeable(&"jun_badge") and !Trader.tradeable(&"syringe_beehive") and Trader.tradeable(&"incense_sticks")
			and !Trader.tradeable(&"spoiled_food") and Trader.tradeable(&"metal_pipe"),
		"quest items and worthless things are not traded; incense (tagged 'trade') is")
	check(t.has_in_stock(&"canned_food") == 6 and t.has_in_stock(&"incense_sticks") == 10 and t.has_in_stock(&"fuel_can") == 0,
		"the Watch's starting stock: food, water, incense, firecrackers, a little medicine")

	# Trades.
	StoryKit.give(get_tree(), &"bandage", 3)
	StoryKit.give(get_tree(), &"chef_cleaver", 1)
	var too_little := t.trade(get_tree(), {&"bandage": 1}, {&"canned_food": 1})
	var too_many := t.refusal(get_tree(), {&"bandage": 5}, {})
	var none_left := t.refusal(get_tree(), {&"bandage": 3}, {&"fuel_can": 1})
	check(too_little.begins_with("Not enough") and too_many == "You do not have that many." and none_left == "They do not have that many."
			and StoryKit.count(get_tree(), &"bandage") == 3,
		"refused: too little given (%s), more than Zhen has, more than they have; nothing changed hands" % too_little)
	var ok := t.trade(get_tree(), {&"bandage": 2}, {&"canned_food": 1})
	check(ok == "" and StoryKit.count(get_tree(), &"bandage") == 1 and StoryKit.count(get_tree(), &"canned_food") == 1
			and t.has_in_stock(&"canned_food") == 5 and t.has_in_stock(&"bandage") == 6,
		"two bandages (NT$80) for a can (NT$75): done, no change given; the Watch keeps the bandages")
	var t2 := Trader.new(DEF)
	check(t2.has_in_stock(&"canned_food") == 5 and t2.has_in_stock(&"bandage") == 6 and CogitoSceneManager.get_global(Trader.KEY + "temple_watch", null) is Dictionary,
		"the stock is in the saved global state: a new Trader reads it back")

	# A stack too heavy to carry drops at the feet.
	var carry = p.get("carry")
	var bonus : float = carry.carry_bonus_kg
	StoryKit.give(get_tree(), &"metal_pipe", 1)
	carry.carry_bonus_kg = -carry.settings.base_limit_kg + 0.01   # a limit of ~0 kg: anything given is refused
	carry.refresh()
	get_node(^"/root/Accessibility").remarks = "never"   # (his remark brings the subtitles into the scene: one node more)
	var before := p.get_parent().get_child_count()
	var water_before := StoryKit.count(get_tree(), &"bottled_water")
	var dropped := t.trade(get_tree(), {&"metal_pipe": 1, &"chef_cleaver": 1}, {&"bottled_water": 1})
	await frames(3)
	var after := p.get_parent().get_child_count()
	var water_after := StoryKit.count(get_tree(), &"bottled_water")
	carry.carry_bonus_kg = bonus
	carry.refresh()
	get_node(^"/root/Accessibility").remarks = "often"
	check(dropped == "" and after == before + 1 and water_after == water_before and t.has_in_stock(&"bottled_water") == 9,
		"too heavy to carry: the water drops at Zhen's feet, not into the pack (%d nodes by Zhen, were %d; water carried %d, was %d; '%s')"
			% [after, before, water_after, water_before, dropped])

	# The menu.
	_inv_clear(p)
	StoryKit.give(get_tree(), &"painkillers", 2)
	var menu := TraderMenu.new()
	get_tree().current_scene.add_child(menu)
	menu.open(t, null)
	await frames(2)
	var btn := menu.find_child("Trade", true, false) as Button
	check(menu.is_open and menu._theirs.get_child_count() >= 10 and menu._mine.get_child_count() == 1 and btn.disabled,
		"the menu: their goods in rows (%d), Zhen's painkillers, Trade off with nothing chosen" % menu._theirs.get_child_count())
	menu.set_take(&"incense_sticks", 3)   # 3 x 50 = 150
	menu.set_give(&"painkillers", 1)      # 80 (wanted)
	var off_short := btn.disabled
	menu.set_give(&"painkillers", 2)      # 160
	var on_enough := !btn.disabled
	menu.confirm()
	await frames(2)
	check(off_short and on_enough and StoryKit.count(get_tree(), &"incense_sticks") == 3 and StoryKit.count(get_tree(), &"painkillers") == 0
			and menu.take.is_empty() and menu._message.text == "Done.",
		"through the menu: Trade off at NT$80 for NT$150, on at NT$160; two painkillers for three sticks of incense")
	menu.close()
	check(!menu.is_open and !menu.visible, "the menu closes")
	menu.queue_free()

	# The story: Sister Hsu once Zhen is in; the mission; the first trade.
	CogitoSceneManager.set_global(Trader.KEY + "temple_watch", null)
	for f in ["a1_done", "a2_done", "a3_wang_met", "a3_has_incense", "a3_incense", "a3_gate_open", "a3_rested", "a3_temple_in"]:
		mm.set_flag(f, true)
	var d := get_tree().get_first_node_in_group(&"act3_director") as Act3Director
	d.evaluate()
	await wait_until(func(): return d.trade_prop != null, 10.0)   # then on to stage 3 (0121)
	check(d.hsu != null and d.hsu.global_position.distance_to(Act3Director.HSU) < 1.0 and d.trade_prop != null and mm.is_active(Act3Director.MISSION_TRADE),
		"once Zhen is in: Sister Hsu at her stall, 'Trade with Sister Hsu', 'The Watch's Stores' begun")
	StoryKit.give(get_tree(), &"batteries", 1)
	d.trade_prop.interact(null)
	await frames(2)
	check(d.trade_menu != null and d.trade_menu.is_open, "the stall opens the trade menu")
	d.trade_menu.set_give(&"batteries", 1)    # 60 (wanted)
	d.trade_menu.set_take(&"tea_egg", 3)      # 3 x 17 = 51
	d.trade_menu.confirm()
	await wait_until(func(): return mm.is_completed(Act3Director.MISSION_TRADE), 5.0)
	check(mm.get_flag("a3_first_trade", false) and mm.is_completed(Act3Director.MISSION_TRADE) and mm.get_flag("a3_trade_done", false)
			and StoryKit.count(get_tree(), &"tea_egg") == 3,
		"the first trade (a battery for three tea eggs): 'The Watch's Stores' is done")
	d.trade_menu.close()

	# Free roam: no trader.
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	CogitoSceneManager.start_new_game(SCENE)
	var root_id := root.get_instance_id()
	await wait_until(func(): return _scene_id() != root_id, 90.0)
	await wait_for_scene("NewTaipeiLanding", 90.0)
	await frames(20)
	check(get_tree().get_first_node_in_group(&"act3_director") == null and get_tree().current_scene.find_child("SisterHsu", true, false) == null,
		"free roam: no director, no Sister Hsu")
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = false
