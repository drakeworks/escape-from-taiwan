class_name Clothing
extends RefCounted
## Clothing and the first-person look (WP-091, D-210). Two equipment slots (EquipmentPD): "top" (items tagged
## "top": jackets, a hoodie) and "gloves" (tagged "hands"). What Zhen wears shows on his first-person arms
## (FPWeaponRig.apply_clothing): the upper arm takes the top's colour (his FamiWay polo without one), the
## forearm too when the top has long sleeves (else skin), the hands the gloves' colour (else skin).
## Stats: the item data's own fields (armour, carry bonus, extra slots) count like any equipment (a top's armour
## adds to the body armour's, EFTPlayer._armour_for); the gloves' handling bonuses are here (STATS), read by
## the melee hit (MeleeWieldable) and medical items (MedicalItemPD).
## Equipment is saved with the player, so the look and the stats persist. WP-153: the third-person body wears it too
## (ZhenBody).

const SKIN := Color(0.86, 0.67, 0.55)
const SHIRT := Color(0.8, 0.81, 0.78)   # the FamiWay polo (WP-168: was a dark T-shirt)
## Item id -> its look: colour and, for tops, long sleeves; "rough": how dull it is; "knit": stitches (thing.gdshader).
const LOOKS := {
	&"leather_jacket": {"color": Color(0.33, 0.2, 0.12), "long": true, "rough": 0.55},
	&"field_jacket": {"color": Color(0.33, 0.37, 0.22), "long": true},
	&"hoodie": {"color": Color(0.52, 0.53, 0.55), "long": true},
	&"work_gloves": {"color": Color(0.72, 0.6, 0.38), "knit": 150.0},
	&"nitrile_gloves": {"color": Color(0.35, 0.55, 0.9), "rough": 0.42},
}
## Item id -> handling factors.
const STATS := {
	&"work_gloves": {"melee": 1.15},
	&"nitrile_gloves": {"medical": 1.2},
}


static func _equipment(player: Node) -> EFTEquipment:
	return player.get_node_or_null(^"Equipment") as EFTEquipment if player else null


static func worn(player: Node, slot: StringName) -> StringName:
	var eq := _equipment(player)
	var item := eq.data.get_item(slot) if eq and eq.data else null
	var d := EFTItemData.of(item) if item else null
	return d.id if d else &""


static func _stat(player: Node, key: String) -> float:
	var f := 1.0
	for slot in [&"top", &"gloves"]:
		var id := worn(player, slot)
		if STATS.has(id):
			f *= float(STATS[id].get(key, 1.0))
	return f


## Melee damage factor from what Zhen wears (work gloves: 1.15).
static func melee_factor(player: Node) -> float:
	return _stat(player, "melee")


## Healing factor of medical items from what Zhen wears (nitrile gloves: 1.2).
static func medical_factor(player: Node) -> float:
	return _stat(player, "medical")


## The arms' colours: {"sleeve", "forearm", "hand"}.
static func look(player: Node) -> Dictionary:
	var top := worn(player, &"top")
	var gloves := worn(player, &"gloves")
	var t : Dictionary = LOOKS.get(top, {})
	var g : Dictionary = LOOKS.get(gloves, {})
	return {
		"sleeve": t.get("color", SHIRT),
		"forearm": t.get("color", SKIN) if t.get("long", false) else SKIN,
		"hand": g.get("color", SKIN),
		"sleeve_rough": t.get("rough", 0.92),
		"hand_rough": g.get("rough", 0.9),
		"knit": g.get("knit", 0.0),
	}
