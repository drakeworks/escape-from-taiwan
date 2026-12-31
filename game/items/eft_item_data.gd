class_name EFTItemData
extends Resource
## Escape from Taiwan data for an inventory item (WP-011, decision D-030).
##
## Composition: every item is an ordinary COGITO item resource (InventoryItemPD, ConsumableItemPD,
## AmmoItemPD, WieldableItemPD, ...) that carries one EFTItemData as metadata "eft" in the same .tres:
##   [resource] ... metadata/eft = SubResource("EFTItemData_x")
## This keeps every COGITO item class usable without parallel subclasses, and saves keep working because
## COGITO stores items by resource path. Read it with [method of].

const CATEGORIES : Array[StringName] = [&"food", &"water", &"medical", &"weapon", &"ammo", &"material",
	&"clothing", &"tool", &"quest", &"vehicle_part"]
enum Rarity { COMMON, UNCOMMON, RARE, VERY_RARE }

## Unique, snake_case, never reused (saves and loot tables refer to it).
@export var id : StringName
@export var category : StringName = &"material"
@export var weight_kg : float = 0.1
## Trade value in NT$ (used by traders and loot balancing).
@export var value : int = 0
@export var rarity : Rarity = Rarity.COMMON
@export var tags : Array[StringName] = []
## Logical model id in the asset catalog (WP-004); empty = the generic pickup box.
@export var model_id : StringName

@export_group("Equipment")
## Extra carry capacity while equipped (backpacks, WP-013).
@export var carry_bonus_kg : float = 0.0
## Extra inventory slots while equipped (backpacks, WP-013).
@export var extra_slots : int = 0
## Body armour (WP-016): fraction of torso damage removed while worn (0..0.9; see Damageable).
@export_range(0.0, 0.9) var armour : float = 0.0


## The EFT data of [param item], or null for items without it (e.g. COGITO demo items).
static func of(item: Resource) -> EFTItemData:
	if item and item.has_meta(&"eft"):
		return item.get_meta(&"eft") as EFTItemData
	return null


static func is_valid_id(s: StringName) -> bool:
	var re := RegEx.create_from_string("^[a-z][a-z0-9_]*$")
	return re.search(String(s)) != null
