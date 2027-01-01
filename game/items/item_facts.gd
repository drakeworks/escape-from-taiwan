class_name ItemFacts
extends RefCounted
## WP-248 (KI-123): what a thing does, in a few words each, for the bag's box: "Damage 18, hard blow 32", "Food +35", "Loaded 5 of 12". Read from the item
## itself, so nothing is written down twice and nothing can differ from what happens when it is used.

## Words for his needs in which more is better ("Hunger 99" says nothing).
const NEEDS := {"health": "Health", "hunger": "Food", "thirst": "Water", "fatigue": "Rest", "stamina": "Breath", "serum": "Serum"}
const QUICK := 0.5          # s for a light blow: below it is quick, above SLOW it is slow
const SLOW := 0.7
const WORN_OUT := 0.25      # of its condition: soon broken


## [words, how: &"" plain, &"good", &"bad"] for each fact. [param tree]: to count what he carries for it (null: not told).
static func of(item: InventoryItemPD, tree: SceneTree = null) -> Array:
	var out := []
	if item == null:
		return out
	var d := EFTItemData.of(item)
	if item is MeleeWeaponItemPD and item.weapon:
		_melee(item, out)
	elif item is RangedWeaponItemPD and item.weapon:
		_ranged(item, out, tree)
	elif item is ThrowableItemPD:
		_thrown(item, out)
	if item is FoodItemPD:
		for p in [["hunger", item.hunger_restore], ["thirst", item.thirst_restore], ["fatigue", item.fatigue_restore]]:
			_need(p[0], p[1], out)
	if item is ConsumableItemPD:
		_need(item.attribute_name, item.attribute_change_amount, out)
	if item is MedicalItemPD:
		var ends := PackedStringArray()
		for id : StringName in item.cures:
			var e := StatusEffects.definition(id)
			ends.append(e.display_name.to_lower() if e else String(id))
		if !ends.is_empty():
			out.append(["Ends: " + ", ".join(ends), &"good"])
		if item.applies != &"":
			var e := StatusEffects.definition(item.applies)
			if e:
				out.append(["%s for %s" % [e.display_name, _time(e.duration)] if e.duration > 0.0 else e.display_name, &"good"])
		if item.exposure_change < 0.0:
			out.append(["Infection %d" % roundi(item.exposure_change), &"good"])
	if item is PowerUnlockItemPD:
		out.append(["A power for good", &"good"])
	if d:
		if d.armour > 0.0:
			out.append(["Worn: %d %% less harm to the body" % roundi(d.armour * 100.0), &"good"])
		if d.extra_slots > 0:
			out.append(["+%d places" % d.extra_slots, &"good"])
		if d.carry_bonus_kg > 0.0:
			out.append(["Carry +%d kg" % roundi(d.carry_bonus_kg), &"good"])
		if SurvivalDoor.PRY_TAG in d.tags:
			out.append(["Forces doors", &"good"])
		_uses(d.id, out)
	return out


static func _need(what: String, by: float, out: Array) -> void:
	if NEEDS.has(what) and !is_zero_approx(by):
		out.append(["%s %s%d" % [NEEDS[what], "+" if by > 0.0 else "", roundi(by)], &"good" if by > 0.0 else &"bad"])


static func _melee(item: MeleeWeaponItemPD, out: Array) -> void:
	var w := item.weapon
	out.append(["Damage %d, hard blow %d" % [roundi(w.light_damage), roundi(w.heavy_damage)], &""])
	if w.light_time < QUICK:
		out.append(["Quick", &"good"])
	elif w.light_time > SLOW:
		out.append(["Slow", &"bad"])
	out.append(["Reach %.1f m" % w.reach, &""])
	if w.secondary == WeaponDefinition.Secondary.SPRAY:
		out.append(["Spray: %d left" % item.spray_left(), &"good" if item.spray_left() > 0 else &"bad"])
	elif w.can_block:
		out.append(["Blocks %d %%" % roundi(w.block_reduction * 100.0), &""])
	_condition(item, out)


static func _ranged(item: RangedWeaponItemPD, out: Array, tree: SceneTree) -> void:
	var w := item.weapon
	out.append([("Damage %d x %d" % [w.pellets, roundi(w.ranged_damage)]) if w.pellets > 1 else "Damage %d" % roundi(w.ranged_damage), &""])
	out.append(["Loaded %d of %d" % [item.rounds(), item.magazine()], &"" if item.rounds() > 0 else &"bad"])
	if w.ammo_item_id != &"" and ItemDatabase.has_item(w.ammo_item_id):
		var n := StoryKit.count(tree, w.ammo_item_id) if tree else -1
		out.append(["%s%s" % [ItemDatabase.get_item(w.ammo_item_id).name, ": %d" % n if n >= 0 else ""], &"bad" if n == 0 else &""])
	out.append(["Heard %d m away" % roundi(w.shot_noise_radius) if w.shot_noise_radius > 0.0 else "Silent", &"bad" if w.shot_noise_radius >= 30.0 else &"good" if w.shot_noise_radius <= 0.0 else &""])


static func _condition(item: WieldableItemPD, out: Array) -> void:
	if item.charge_max > 0.0:
		out.append(["Condition %d of %d" % [ceili(item.charge_current), roundi(item.charge_max)], &"bad" if item.charge_current <= item.charge_max * WORN_OUT else &""])


static func _thrown(item: ThrowableItemPD, out: Array) -> void:
	match item.kind:
		ThrowableItemPD.Kind.IMPACT:
			out.append(["Thrown: heard %d m away" % roundi(item.noise_radius), &""])
			if item.effect_damage > 0.0 and item.effect_radius <= 0.0:
				out.append(["Damage %d" % roundi(item.effect_damage), &""])
		ThrowableItemPD.Kind.FIRECRACKER:
			out.append(["Thrown: draws them for %d s" % roundi(item.duration), &"good"])
		ThrowableItemPD.Kind.BLAST:
			out.append(["Blows up when hit: %d damage" % roundi(item.effect_damage), &""])
		ThrowableItemPD.Kind.FIRE:
			out.append(["Thrown: burns for %d s" % roundi(item.duration), &""])


## What it is needed for: a weapon's rounds, a thing made at the workbench.
static func _uses(id: StringName, out: Array) -> void:
	var guns := PackedStringArray()
	for other in ItemDatabase.ids():
		var it = ItemDatabase.get_item(other)
		if it is RangedWeaponItemPD and it.weapon and it.weapon.ammo_item_id == id:
			guns.append(it.name)
	if !guns.is_empty():
		out.append(["For: " + ", ".join(guns), &""])
	var makes := PackedStringArray()
	for r in Crafting.recipes():
		if r.inputs.has(id) or r.inputs.has(String(id)) or id in r.tools:
			makes.append(r.title if r.title != "" else ItemDatabase.get_item(r.output).name)
	if !makes.is_empty():
		out.append(["Workbench: " + ", ".join(makes), &""])


static func _time(seconds: float) -> String:
	return "%d min" % roundi(seconds / 60.0) if seconds >= 90.0 else "%d s" % roundi(seconds)
