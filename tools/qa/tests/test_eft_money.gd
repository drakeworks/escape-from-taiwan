extends "res://tools/qa/test_case.gd"
## WP-119 (D-199): ATM, cash, loyalty points and collectibles (Money, StoreATM, the kiosk's points and album).
## - Items: NT$100 notes (cash), bank card, receipts, two collectible sets of four; they turn up in loot.
## - Traders take and give cash at face value, whatever their markup; a trade paid in notes goes through.
## - ATM: without power or tools it refuses; a crowbar forces it (NT$3000, loud); with power and a bank card it
##   pays NT$2000 quietly (the card is kept); each pays once, then it is empty.
## - Kiosk: receipts scan into points; points buy rewards (not more than the balance); Back returns.
## - Album: pieces are filed, a complete set pays its reward once; duplicates stay in the inventory.
## - Cash, points, the album and the ATMs survive a save and load.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"
var SLOT := "qa_eft_money_%d" % OS.get_process_id()

var p : EFTPlayer
var pic
var noises : Array = []


func _n(id: StringName) -> int:
	return Money.count(p.inventory_data, id)


func _atm(store: StoreInstance) -> StoreAppliance:
	return store.appliances().filter(func(a): return a.kind == &"atm")[0]


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(TAIPEI)
	await wait_for_scene("TaipeiRegion", 90.0)
	await frames(30)
	p = find_player() as EFTPlayer
	pic = p.player_interaction_component
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	NoiseSystem.noise_emitted.connect(func(e: NoiseEvent): noises.append(e))
	var hints : Array = []
	pic.hint_prompt.connect(func(_i, t): hints.append(String(t)))

	# Items and loot.
	var ids := [&"cash", &"bank_card", &"receipt"]
	for k in Money.SETS:
		ids.append_array(Money.SETS[k]["pieces"])
	var missing := ids.filter(func(i): return !ItemDatabase.has_item(i))
	var counter := load("res://game/items/loot_tables/store_counter.tres") as LootTable
	var seen := {}
	for s in 400:
		var rng := RandomNumberGenerator.new()
		rng.seed = s
		for pair in counter.roll(rng):
			seen[pair[0]] = true
	var col_seen := ids.slice(3).filter(func(i): return seen.has(i)).size()
	check(missing.is_empty() and ids.size() == 11 and seen.has(&"receipt") and seen.has(&"cash") and col_seen >= 4,
		"11 items (cash, bank card, receipt, 8 collectibles; missing %s); store counters give receipts, notes and collectibles (%d kinds)" % [missing, col_seen])

	# Traders: cash at face value.
	var def := load("res://game/systems/trade/traders/seven_go_clerk.tres") as TraderDefinition
	var t := Trader.new(def)
	var goods : Array = t.stock().keys().filter(func(k): return t.has_in_stock(k) > 0 and !Trader.is_cash(k))
	var want : StringName = goods[0]
	var price := t.sell_price(want)
	var notes := ceili(price / 100.0)
	Money.give(p.inventory_data, Money.CASH, notes)
	var why := t.trade(get_tree(), {Money.CASH: notes}, {want: 1})
	check(t.buy_price(Money.CASH) == 100 and t.sell_price(Money.CASH) == 100 and why == "" and _n(Money.CASH) == 0 and _n(want) >= 1
		and t.has_in_stock(Money.CASH) == notes,
		"a trader takes NT$100 notes at face value (markup %.2f): %d notes for %s (NT$%d); they become his change" % [def.sell_markup, notes, want, price])

	# ATMs.
	var xs := get_tree().current_scene.find_children("*", "XinyiSouth", true, false)[0] as XinyiSouth
	var fw_power := xs.store.get_node("Power") as StorePower
	var go_power := xs.store_7go.get_node("Power") as StorePower
	var fw_atm := _atm(xs.store)
	var go_atm := _atm(xs.store_7go)
	fw_atm.interact(pic)
	var refused : String = hints.back() if hints.size() else ""
	Money.give(p.inventory_data, &"crowbar", 1)
	noises.clear()
	fw_atm.interact(pic)
	var loud := noises.filter(func(e): return e.radius >= StoreATM.FORCE_NOISE_RADIUS).size()
	var forced_cash := _n(Money.CASH)
	fw_atm.interact(pic)
	check(refused.contains("no power") and forced_cash == StoreATM.FORCED_NOTES and loud == 1 and StoreATM.state(fw_power) == "forced"
		and fw_atm.interaction_text == "ATM (empty)" and hints.back() == "The ATM is empty." and _n(Money.CASH) == forced_cash,
		"ATM: refused without power ('%s'); a crowbar forces it: NT$%d, loud; then empty" % [refused, forced_cash * 100])
	StoryKit.take(get_tree(), &"crowbar", 1)
	go_power.fuel_hours = 4.0
	go_power.set_generator(true)
	go_atm.interact(pic)
	var no_card : String = hints.back()
	Money.give(p.inventory_data, Money.BANK_CARD, 1)
	noises.clear()
	go_atm.interact(pic)
	var loud2 := noises.filter(func(e): return e.radius >= 10.0).size()
	check(no_card.contains("insert a bank card") and _n(Money.CASH) == forced_cash + StoreATM.WITHDRAW_NOTES and loud2 == 0
		and _n(Money.BANK_CARD) == 1 and StoreATM.state(go_power) == "withdrawn" and go_atm.interaction_text == "ATM (empty)",
		"ATM with power and a bank card: NT$%d, quietly; the card is kept; then empty" % (StoreATM.WITHDRAW_NOTES * 100))

	# Kiosk: loyalty points.
	var gk := go_power.kiosk
	var kiosk_app : StoreAppliance = xs.store_7go.appliances().filter(func(a): return a.kind == &"kiosk")[0]
	kiosk_app.interact(pic)
	await frames(2)
	Money.give(p.inventory_data, Money.RECEIPT, 4)
	var pts_text := gk.use(&"points")
	var buttons := gk.button_names()
	var coffee0 := _n(&"canned_coffee")
	var red := gk.use(&"redeem_canned_coffee")
	var too_much := gk.use(&"redeem_painkillers")
	check(pts_text.contains("+60 points") and _n(Money.RECEIPT) == 0 and Money.points() == 30 and _n(&"canned_coffee") == coffee0 + 1
		and red.begins_with("Redeemed: Canned Coffee") and too_much.begins_with("Not enough points") and buttons.has("Service_redeem_painkillers")
		and buttons[-2] == "Service_back" and buttons[-1] == "Close",
		"kiosk: 4 receipts scan to 60 points; a coffee costs 30; painkillers (120) are refused; rewards listed with Back")
	gk.use(&"back")
	var back_buttons := gk.button_names()

	# Album.
	for piece in Money.SETS[&"magnets"]["pieces"]:
		Money.give(p.inventory_data, piece, 1)
	Money.give(p.inventory_data, &"magnet_tower", 1)
	Money.give(p.inventory_data, &"sticker_tofu", 1)
	Money.give(p.inventory_data, &"sticker_noodles", 1)
	var kits0 := _n(&"first_aid_kit")
	var alb := gk.use(&"album")
	var alb2 := gk.use(&"album")
	check(back_buttons.has("Service_album") and alb.contains("Landmark Magnets complete!") and _n(&"first_aid_kit") == kits0 + 1 and Money.points() == 230
		and _n(&"magnet_tower") == 1 and _n(&"magnet_jiufen") == 0 and _n(&"sticker_tofu") == 0 and alb.contains("Night Market Stickers 2/4")
		and !alb2.contains("complete!") and Money.rewarded(&"magnets") and !Money.rewarded(&"stickers"),
		"album: the four magnets file and pay a first aid kit and 200 points once; the duplicate stays; stickers 2/4")
	gk.close()
	await frames(2)

	# Save and load.
	var cash_before := _n(Money.CASH)
	CogitoSceneManager.save_game(SLOT)
	await seconds(0.5)
	CogitoSceneManager.set_global(Money.LOYALTY_KEY, {})
	CogitoSceneManager.set_global(Money.ALBUM_KEY, {})
	CogitoSceneManager.load_game(SLOT)
	await seconds(1.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(10)
	p = find_player() as EFTPlayer
	xs = get_tree().current_scene.find_children("*", "XinyiSouth", true, false)[0] as XinyiSouth
	var fw2 := xs.store.get_node("Power") as StorePower
	check(Money.points() == 230 and Money.filed(&"magnets").size() == 4 and Money.filed(&"stickers").size() == 2 and _n(Money.CASH) == cash_before
		and StoreATM.state(fw2) == "forced" and _atm(xs.store).interaction_text == "ATM (empty)",
		"points (%d), the album, the cash (%d notes) and the emptied ATMs survive a save and load" % [Money.points(), _n(Money.CASH)])
	Damageable.god_mode = false
	CogitoSceneManager.delete_save_slot(SLOT)
