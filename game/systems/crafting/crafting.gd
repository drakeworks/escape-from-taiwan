class_name Crafting
## Crafting rules (WP-045, D-071): recipes are resources in RECIPES_DIR; inputs come from the player's
## inventory first, then from the given storages (the safehouse chest and fridge); tools must be in any
## of them and are kept; the result goes to the player's inventory, or the first storage with room.

const RECIPES_DIR := "res://game/crafting/recipes"

static var _cache : Array[RecipeDefinition] = []


static func recipes() -> Array[RecipeDefinition]:
	if _cache.is_empty():
		var dir := DirAccess.open(RECIPES_DIR)
		if dir:
			for f in dir.get_files():
				f = f.trim_suffix(".remap")
				if f.ends_with(".tres"):
					var r := load(RECIPES_DIR.path_join(f)) as RecipeDefinition
					if r and r.id != &"":
						_cache.append(r)
		_cache.sort_custom(func(a, b): return a.title < b.title)
	return _cache


static func recipe(id: StringName) -> RecipeDefinition:
	for r in recipes():
		if r.id == id:
			return r
	return null


static func count(id: StringName, sources: Array) -> int:
	var n := 0
	for inv in sources:
		if inv == null:
			continue
		for s in (inv as InventoryPD).inventory_slots:
			if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
				n += s.quantity
	return n


## What is missing for [param r] ({item id: count short}); empty = craftable.
static func missing(r: RecipeDefinition, sources: Array) -> Dictionary:
	var out := {}
	for id in r.inputs:
		var short := int(r.inputs[id]) - count(id, sources)
		if short > 0:
			out[id] = short
	for t in r.tools:
		if count(t, sources) < 1:
			out[t] = 1
	return out


## Crafts [param r]: consumes inputs (player first), adds the output. Returns true on success.
static func craft(r: RecipeDefinition, player_inv: InventoryPD, storages: Array) -> bool:
	var sources : Array = [player_inv] + storages
	if !missing(r, sources).is_empty():
		return false
	for id in r.inputs:
		var need := int(r.inputs[id])
		for inv in sources:
			need -= _take(inv, id, need)
			if need <= 0:
				break
	var made := ItemDatabase.make_slot(r.output, r.output_count)
	if !player_inv.pick_up_slot_data(made):
		for st in storages:
			if st and (st as InventoryPD).pick_up_slot_data(ItemDatabase.make_slot(r.output, r.output_count)):
				return true
		StoryKit.put_down(Engine.get_main_loop() as SceneTree, r.output, r.output_count)   # what it is made of is used up by now
	return true


static func _take(inv: InventoryPD, id: StringName, n: int) -> int:
	if inv == null or n <= 0:
		return 0
	var taken := 0
	for i in inv.inventory_slots.size():
		var s : InventorySlotPD = inv.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			var q := mini(s.quantity, n - taken)
			s.quantity -= q
			taken += q
			if s.quantity <= 0:
				inv.inventory_slots[i] = null
			if taken >= n:
				break
	inv.inventory_updated.emit(inv)
	return taken
