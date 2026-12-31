class_name Money
extends RefCounted
## Cash, loyalty points and collectibles (WP-119, D-199). Everything lives in the game's global state
## (CogitoSceneManager), so it is saved with the game and carried across regions.
## - Cash: the item "cash" (NT$100 notes, tags "trade" and "cash"). Survivor traders take and give it at face
##   value (Trader.buy_price / sell_price), whatever their markup or standing.
## - Loyalty points: store receipts (item "receipt") are scanned at any powered kiosk for POINTS_PER_RECEIPT
##   points each; points buy the REWARDS at a kiosk. Key "loyalty": {points, receipts, redeemed}.
## - Collectibles: two sets (SETS), fridge magnets and night-market stickers. Pieces are filed into the
##   collector's album at a kiosk (the piece leaves the inventory); a complete set pays its reward once.
##   Key "collectibles": {set id: [piece ids]}, plus "rewarded": [set ids].

const CASH := &"cash"
const NOTE := 100
const RECEIPT := &"receipt"
const BANK_CARD := &"bank_card"
const POINTS_PER_RECEIPT := 15
const LOYALTY_KEY := "loyalty"
const ALBUM_KEY := "collectibles"
## Reward item -> points.
const REWARDS := {&"bottled_water": 25, &"canned_coffee": 30, &"plasters": 40, &"bento": 50, &"batteries": 60, &"painkillers": 120}
const SETS := {
	&"magnets": {"name": "Landmark Magnets", "pieces": [&"magnet_tower", &"magnet_jiufen", &"magnet_lake", &"magnet_gorge"],
		"reward_item": &"first_aid_kit", "reward_points": 200},
	&"stickers": {"name": "Night Market Stickers", "pieces": [&"sticker_bubble_tea", &"sticker_tofu", &"sticker_pineapple", &"sticker_noodles"],
		"reward_item": &"cash", "reward_count": 10, "reward_points": 200},
}


#region Inventory helpers
static func count(inv: InventoryPD, id: StringName) -> int:
	var n := 0
	if inv:
		for s in inv.inventory_slots:
			if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
				n += int(s.quantity)
	return n


## Takes up to n of an item; returns how many were taken.
static func take(inv: InventoryPD, id: StringName, n: int) -> int:
	var taken := 0
	if inv == null:
		return 0
	for i in inv.inventory_slots.size():
		var s : InventorySlotPD = inv.inventory_slots[i]
		if taken >= n:
			break
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			var k := mini(int(s.quantity), n - taken)
			s.quantity -= k
			taken += k
			if s.quantity <= 0:
				inv.inventory_slots[i] = null
	if taken > 0:
		inv.inventory_updated.emit(inv)
	return taken


## Gives n of an item, in stacks; what does not fit is dropped at the holder's feet (returns false then).
static func give(inv: InventoryPD, id: StringName, n: int, holder: Node3D = null) -> bool:
	var item := ItemDatabase.get_item(id)
	if inv == null or item == null or n <= 0:
		return false
	var all_in := true
	var left := n
	var stack := maxi(1, int(item.stack_size) if item.is_stackable else 1)
	while left > 0:
		var k := mini(left, stack)
		left -= k
		var slot := ItemDatabase.make_slot(id, k)
		if !inv.pick_up_slot_data(slot):
			all_in = false
			if holder and holder.is_inside_tree():
				ItemDatabase.spawn_pickup(id, k, holder.get_parent(), holder.global_position + Vector3(0, 0.3, 0))
	return all_in


static func cash_of(inv: InventoryPD) -> int:
	return count(inv, CASH) * NOTE
#endregion


#region Loyalty points
static func _loyalty() -> Dictionary:
	var d = CogitoSceneManager.get_global(LOYALTY_KEY, null)
	return (d as Dictionary).duplicate() if d is Dictionary else {"points": 0, "receipts": 0, "redeemed": 0}


static func points() -> int:
	return int(_loyalty().get("points", 0))


static func add_points(n: int) -> void:
	var d := _loyalty()
	d["points"] = maxi(0, int(d.get("points", 0)) + n)
	CogitoSceneManager.set_global(LOYALTY_KEY, d)


## Scans every receipt in the inventory; returns the points earned.
static func scan_receipts(inv: InventoryPD) -> int:
	var n := take(inv, RECEIPT, count(inv, RECEIPT))
	if n <= 0:
		return 0
	var d := _loyalty()
	d["points"] = int(d.get("points", 0)) + n * POINTS_PER_RECEIPT
	d["receipts"] = int(d.get("receipts", 0)) + n
	CogitoSceneManager.set_global(LOYALTY_KEY, d)
	return n * POINTS_PER_RECEIPT


## Buys a reward with points; returns a line for the screen.
static func redeem(inv: InventoryPD, item_id: StringName, holder: Node3D = null) -> String:
	if !REWARDS.has(item_id):
		return "That reward is not offered."
	var cost := int(REWARDS[item_id])
	var d := _loyalty()
	if int(d.get("points", 0)) < cost:
		return "Not enough points: %d needed, %d held." % [cost, int(d.get("points", 0))]
	d["points"] = int(d.get("points", 0)) - cost
	d["redeemed"] = int(d.get("redeemed", 0)) + 1
	CogitoSceneManager.set_global(LOYALTY_KEY, d)
	give(inv, item_id, 1, holder)
	return "Redeemed: %s (%d points). %d points left." % [ItemDatabase.get_item(item_id).name, cost, int(d["points"])]
#endregion


#region Collectibles
static func album() -> Dictionary:
	var d = CogitoSceneManager.get_global(ALBUM_KEY, null)
	return (d as Dictionary).duplicate(true) if d is Dictionary else {}


static func set_of(item_id: StringName) -> StringName:
	for k in SETS:
		if (SETS[k]["pieces"] as Array).has(item_id):
			return k
	return &""


static func filed(set_id: StringName) -> Array:
	return album().get(String(set_id), [])


static func complete(set_id: StringName) -> bool:
	var have := filed(set_id)
	for p in SETS[set_id]["pieces"]:
		if !have.has(String(p)):
			return false
	return true


static func rewarded(set_id: StringName) -> bool:
	return (album().get("rewarded", []) as Array).has(String(set_id))


## Files every collectible piece in the inventory into the album (duplicates stay in the inventory, for
## trade); pays a completed set's reward once. Returns the lines for the screen.
static func file_pieces(inv: InventoryPD, holder: Node3D = null) -> Array[String]:
	var lines : Array[String] = []
	var a := album()
	for set_id in SETS:
		var have : Array = a.get(String(set_id), [])
		for p in SETS[set_id]["pieces"]:
			if !have.has(String(p)) and take(inv, p, 1) == 1:
				have.append(String(p))
				lines.append("Filed: %s." % ItemDatabase.get_item(p).name)
		a[String(set_id)] = have
	var paid : Array = a.get("rewarded", [])
	CogitoSceneManager.set_global(ALBUM_KEY, a)
	for set_id in SETS:
		if complete(set_id) and !paid.has(String(set_id)):
			paid.append(String(set_id))
			a["rewarded"] = paid
			CogitoSceneManager.set_global(ALBUM_KEY, a)
			var s : Dictionary = SETS[set_id]
			give(inv, s["reward_item"], int(s.get("reward_count", 1)), holder)
			add_points(int(s.get("reward_points", 0)))
			lines.append("%s complete! Reward: %s x%d and %d points." % [s["name"], ItemDatabase.get_item(s["reward_item"]).name, int(s.get("reward_count", 1)), int(s.get("reward_points", 0))])
	return lines


## One line per set: "Landmark Magnets 2/4".
static func album_lines() -> Array[String]:
	var out : Array[String] = []
	for set_id in SETS:
		var s : Dictionary = SETS[set_id]
		out.append("%s %d/%d%s" % [s["name"], filed(set_id).size(), (s["pieces"] as Array).size(), " (complete)" if complete(set_id) else ""])
	return out
#endregion
