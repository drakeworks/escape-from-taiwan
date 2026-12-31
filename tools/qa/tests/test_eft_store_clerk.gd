extends "res://tools/qa/test_case.gd"
## WP-120 (D-197): a store run by its clerk (StoreClerk: Ah-Bing in Xinyi South's 7GO).
## - He stands behind the 7GO's counter; "Talk to Ah-Bing" opens a dialogue: trade, news, a favour, goodbye.
## - Choosing to trade closes the dialogue and opens his trader; the news changes by the day.
## - A favour: refused while Zhen lacks the items, met when he has them (items given, the reward taken), the next
##   one the day after.
## - The store follows the world: the day's restock, a supply drop's share, the shutter down after a horde.
## - Kept in the saved global state.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"


func _choices(c: StoreClerk) -> Array:
	var d := c._build_dialogue()
	var n := d.node(&"start")
	return n.choices.map(func(ch): return ch.text) if n else []


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.start_new_game(TAIPEI)
	await wait_for_scene("TaipeiRegion", 90.0)
	await frames(30)
	var p := find_player() as EFTPlayer
	var pop := PopulationManager.find(get_tree())
	pop.kill_all()
	pop.set_process(false)
	var found := get_tree().current_scene.find_children("Clerk", "StoreClerk", true, false)
	var c : StoreClerk = found[0] if found.size() > 0 else null
	var store : StoreInstance = c.store if c else null
	var r : Rect2 = store.areas.get(&"counter") if store else Rect2()
	var local := store.to_local(c.global_position) if c else Vector3.ZERO
	var behind := local.x > r.position.x + StoreBuilder.COUNTER.z and local.x < r.end.x and r.has_point(Vector2(local.x, local.z))
	check(c != null and store.name == "SevenGoStore" and behind and c.interaction_text == "Talk to Ah-Bing" and !c.is_dead,
		"Ah-Bing stands behind the 7GO's counter (%.2f, %.2f in its counter area); 'Talk to Ah-Bing'" % [local.x, local.z])

	# Talking, trading, news.
	var choices := _choices(c)
	c.interact(null)
	await frames(3)
	var box := DialogueBox.current(get_tree())
	var on_screen : Array = box.choice_texts() if box else []
	if box:
		box.dialogue.choose(0)   # "Let's trade."
	await frames(6)
	var trading : bool = c.trade_menu != null and c.trade_menu.is_open and c.trade_menu.trader == c.trader
	if c.trade_menu:
		c.trade_menu.close()
	var news1 := c.rumour()
	var st := WorldEvents.state()
	st.next = float(st.hours) + 1000.0   # no scheduled event during the test
	st.hours = float(st.hours) + 24.0
	var news2 := c.rumour()
	check(choices == ["Let's trade.", "Any news?", "You need something?", "See you."] and on_screen.size() == 4 and trading
		and DialogueBox.current(get_tree()) == null and news1 != news2,
		"talking: %s; choosing to trade closes the dialogue and opens his trader; the news changes by the day" % [choices])

	# A favour.
	var inv := p.inventory_data
	var req := c.request()
	var fav_no := c._build_dialogue().node(&"favour").choices.map(func(ch): return ch.text)
	inv.pick_up_slot_data(ItemDatabase.make_slot(&"batteries", 2))
	var tins := Crafting.count(&"canned_food", [inv])
	var fav_yes := c._build_dialogue().node(&"favour").choices.map(func(ch): return ch.text)
	c.give_request()
	var paid := Crafting.count(&"batteries", [inv]) == 0 and Crafting.count(&"canned_food", [inv]) == tins + 3
	var none_today := c.request().is_empty() and !_choices(c).has("You need something?")
	st.hours = float(st.hours) + 24.0
	var next : Array = c.request()
	check(req[0] == {&"batteries": 2} and fav_no == ["I'll keep an eye out."] and fav_yes == ["Here.", "Later."] and paid and none_today
		and !next.is_empty() and next[0] == {&"bandage": 2},
		"a favour: two batteries asked; met for three tins; none more today; the next (two bandages) the day after")

	# The store follows the world.
	var stock := c.trader.stock()
	stock[&"bottled_water"] = 2
	c.trader._save_stock(stock)
	c.catch_up()
	var restocked := int(c.trader.stock().get(&"bottled_water", 0))
	var we := p.get_node("WorldEvents") as WorldEvents
	var drop_id := we.trigger(&"supply_drop")
	c.catch_up()
	var after_drop := int(c.trader.stock().get(&"bottled_water", 0))
	c.catch_up()
	var once := int(c.trader.stock().get(&"bottled_water", 0))
	we.trigger(&"horde")
	var shut := c.shut_reason()
	var shut_text := c._build_dialogue().node(&"start").text
	st.hours = float(st.hours) + StoreClerk.SHUT_HOURS + 1.0
	var reopened := c.shut_reason()
	var saved = CogitoSceneManager.get_global("clerk/seven_go")
	check(restocked == 3 and drop_id != &"" and after_drop == 5 and once == 5 and shut_text.begins_with("\"Not today") and shut != "" and reopened == ""
		and saved is Dictionary and int(saved.request) == 1,
		"the world: restocked (2 -> %d water), a supply drop's share (-> %d, once), the shutter down after a horde, up again after %d hours; saved" % [restocked, after_drop, int(StoreClerk.SHUT_HOURS)])
