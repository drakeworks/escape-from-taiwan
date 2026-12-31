class_name Trader
extends RefCounted
## A trader's prices, stock and trades (WP-078 stage 2, D-133). The stock lives in the game's global state
## (CogitoSceneManager, key "trade/<id>"), so it is saved and loaded with the game; until the first trade it
## is the definition's starting stock.
## A trade: the player gives items (id -> count) and takes items (id -> count). It goes through when the
## player has what they give, the trader has what they take, and what they give is worth at least what they
## take (no change is given). Taken items go into the inventory, or drop at the player's feet if they do not
## fit.
## WP-055: a trader of a faction (TraderDefinition.faction) refuses while the faction is hostile, and each trade
## adds a little standing with it.
## WP-119: cash (NT$100 notes) is taken and given at face value; notes paid in become the trader's change.

const KEY := "trade/"

var definition : TraderDefinition


func _init(def: TraderDefinition) -> void:
	definition = def


static func worth(item_id: StringName) -> int:
	var item := ItemDatabase.get_item(item_id)
	var d := EFTItemData.of(item) if item else null
	return d.value if d else 0


## Worth something, and not a quest item unless it is tagged "trade" (incense).
static func tradeable(item_id: StringName) -> bool:
	var item := ItemDatabase.get_item(item_id)
	var d := EFTItemData.of(item) if item else null
	if d == null or d.value <= 0:
		return false
	return d.category != &"quest" or d.tags.has(&"trade")


func wants(item_id: StringName) -> bool:
	if definition.wanted_ids.has(item_id):
		return true
	var item := ItemDatabase.get_item(item_id)
	var d := EFTItemData.of(item) if item else null
	return d != null and definition.wanted_categories.has(d.category)


## WP-056 (D-187): standing with the trader's faction moves its prices: tier -> [sell factor, buy factor].
## Friends pay less and are paid more; wary and neutral trade at the definition's prices (hostile: no trade).
const TIER_PRICES := {3: [0.9, 1.1], 4: [0.8, 1.2]}   # FactionManager.Tier.FRIENDLY, TRUSTED


## The faction tier the prices follow (FactionManager.Tier; neutral without a faction).
func tier() -> int:
	var tree := Engine.get_main_loop() as SceneTree
	var f := tree.root.get_node_or_null(^"Factions") if tree else null
	if f == null or definition.faction == &"":
		return 2
	return int(f.tier(definition.faction))


## [sell factor, buy factor] at the current standing.
func price_factors() -> Array:
	return TIER_PRICES.get(tier(), [1.0, 1.0])


## Cash (WP-119, tag "cash") changes hands at face value, whatever the markup, rates or standing.
static func is_cash(item_id: StringName) -> bool:
	var item := ItemDatabase.get_item(item_id)
	var d := EFTItemData.of(item) if item else null
	return d != null and d.tags.has(&"cash")


## What the trader asks for one (NT$, rounded up).
func sell_price(item_id: StringName) -> int:
	if is_cash(item_id):
		return worth(item_id)
	return ceili(worth(item_id) * definition.sell_markup * float(price_factors()[0]) - 0.0001)


## What the trader gives for one (NT$, rounded down).
func buy_price(item_id: StringName) -> int:
	if is_cash(item_id):
		return worth(item_id)
	return floori(worth(item_id) * (definition.wanted_rate if wants(item_id) else definition.buy_rate) * float(price_factors()[1]) + 0.0001)


func stock() -> Dictionary:
	var s = CogitoSceneManager.get_global(KEY + String(definition.id), null)
	if s is Dictionary:
		return s
	var start := {}
	for k in definition.stock:
		start[StringName(k)] = int(definition.stock[k])
	return start


func has_in_stock(item_id: StringName) -> int:
	return int(stock().get(item_id, 0))


func _save_stock(s: Dictionary) -> void:
	var clean := {}
	for k in s:
		if int(s[k]) > 0:
			clean[StringName(k)] = int(s[k])
	CogitoSceneManager.set_global(KEY + String(definition.id), clean)


## The player's tradeable items: id -> count (the backpack's slots; equipped gear is not offered).
static func player_goods(tree: SceneTree) -> Dictionary:
	var out := {}
	var p := StoryKit.player(tree)
	var inv = p.get("inventory_data") if p else null
	if inv == null:
		return out
	for s in inv.inventory_slots:
		if s and s.inventory_item:
			var d := EFTItemData.of(s.inventory_item)
			if d and tradeable(d.id):
				out[d.id] = int(out.get(d.id, 0)) + int(s.quantity)
	return out


func give_value(give: Dictionary) -> int:
	var v := 0
	for k in give:
		v += buy_price(k) * int(give[k])
	return v


func take_value(take: Dictionary) -> int:
	var v := 0
	for k in take:
		v += sell_price(k) * int(take[k])
	return v


## Why a trade cannot go through ("" if it can).
func refusal(tree: SceneTree, give: Dictionary, take: Dictionary) -> String:
	var g := 0
	var t := 0
	for k in give:
		g += int(give[k])
	for k in take:
		t += int(take[k])
	var factions := tree.root.get_node_or_null(^"Factions")
	if factions and definition.faction != &"" and factions.is_hostile(definition.faction):
		return "%s will not trade with you." % factions.definition(definition.faction).display_name
	if g == 0 and t == 0:
		return "Choose what to give and what to take."
	var mine := player_goods(tree)
	for k in give:
		if !tradeable(k):
			return "They will not take that."
		if int(give[k]) > int(mine.get(k, 0)):
			return "You do not have that many."
	var theirs := stock()
	for k in take:
		if int(take[k]) > int(theirs.get(k, 0)):
			return "They do not have that many."
	if give_value(give) < take_value(take):
		return "Not enough: they want NT$%d more." % (take_value(take) - give_value(give))
	return ""


## Carries out a trade; returns "" or the reason it was refused.
func trade(tree: SceneTree, give: Dictionary, take: Dictionary) -> String:
	var why := refusal(tree, give, take)
	if why != "":
		return why
	var s := stock()
	for k in give:
		var n := StoryKit.take(tree, k, int(give[k]))
		s[StringName(k)] = int(s.get(StringName(k), 0)) + n
	for k in take:
		s[StringName(k)] = int(s.get(StringName(k), 0)) - int(take[k])
		for i in int(take[k]):   # one at a time: a stack too heavy to carry drops at the feet
			StoryKit.give(tree, k, 1)
	_save_stock(s)
	var factions := tree.root.get_node_or_null(^"Factions")
	if factions and definition.faction != &"":
		var fd : FactionDefinition = factions.definition(definition.faction)
		if fd:
			factions.change_capped(definition.faction, fd.trade_gain, fd.trade_cap, "a trade")
	return ""
