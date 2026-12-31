class_name LootTable
extends Resource
## Data-driven loot (WP-015, D-034). A roll gives the guaranteed entries, then (unless the table rolls
## empty) [member rolls_min]-[member rolls_max] weighted picks from [member entries]. Entries can nest
## tables. Rolls are deterministic for a given RandomNumberGenerator state.

const MAX_DEPTH := 4

@export var guaranteed : Array[LootEntry] = []
@export var entries : Array[LootEntry] = []
@export var rolls_min : int = 1
@export var rolls_max : int = 3
## Chance (0-1) that the random part of the table yields nothing (guaranteed entries still apply).
@export_range(0.0, 1.0) var empty_chance : float = 0.0


## Returns [[id, count], ...] (ids may repeat). [param rolls_scale] scales the number of random picks
## (store area weights, WP-033); [param tag_weights] multiplies an entry's weight by the weights of its
## item's tags (brand food focus). Both default to no change.
func roll(rng: RandomNumberGenerator, depth := 0, rolls_scale := 1.0, tag_weights := {}) -> Array:
	var out := []
	if depth > MAX_DEPTH:
		push_warning("LootTable: nesting deeper than %d in %s" % [MAX_DEPTH, resource_path])
		return out
	for e in guaranteed:
		out.append_array(_yield(e, rng, depth, rolls_scale, tag_weights))
	if rng.randf() < empty_chance:
		return out
	var n := rng.randi_range(rolls_min, maxi(rolls_min, rolls_max))
	if rolls_scale != 1.0:
		n = int(round(n * maxf(rolls_scale, 0.0)))
	for i in n:
		var e := _pick(rng, tag_weights)
		if e and rng.randf() < e.chance:
			out.append_array(_yield(e, rng, depth, rolls_scale, tag_weights))
	return out


func _yield(e: LootEntry, rng: RandomNumberGenerator, depth: int, rolls_scale := 1.0, tag_weights := {}) -> Array:
	if e.table:
		return e.table.roll(rng, depth + 1, rolls_scale, tag_weights)
	var n := rng.randi_range(e.min_count, maxi(e.min_count, e.max_count))
	return [[e.item_id, n]] if n > 0 else []


func _weight(e: LootEntry, tag_weights: Dictionary) -> float:
	var w := maxf(e.weight, 0.0)
	if !tag_weights.is_empty() and e.table == null:
		var d := EFTItemData.of(ItemDatabase.get_item(e.item_id))
		if d:
			for t in d.tags:
				w *= float(tag_weights.get(t, 1.0))
	return w


func _pick(rng: RandomNumberGenerator, tag_weights := {}) -> LootEntry:
	var total := 0.0
	for e in entries:
		total += _weight(e, tag_weights)
	if total <= 0.0:
		return null
	var r := rng.randf() * total
	for e in entries:
		r -= _weight(e, tag_weights)
		if r < 0.0:
			return e
	return entries.back()


## Problems with this table and its nested tables (unknown item ids, bad counts); empty = valid.
func validate(depth := 0) -> PackedStringArray:
	var errs := PackedStringArray()
	if depth > MAX_DEPTH:
		errs.append("%s: nested too deep" % resource_path)
		return errs
	for e in guaranteed + entries:
		if e == null:
			errs.append("%s: empty entry" % resource_path)
		elif e.table:
			errs.append_array(e.table.validate(depth + 1))
		elif !ItemDatabase.has_item(e.item_id):
			errs.append("%s: unknown item id '%s'" % [resource_path, e.item_id])
		elif e.min_count < 0 or e.max_count < e.min_count:
			errs.append("%s: bad counts for '%s'" % [resource_path, e.item_id])
	return errs
