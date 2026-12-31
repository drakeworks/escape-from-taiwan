extends InventoryItemPD
class_name ThrowableItemPD
## A throwable item (WP-111, D-072). Using it from the inventory selects it for the throw (G); holding G
## shows the arc, releasing throws one. What happens where it lands depends on [member kind]:
## IMPACT one noise; FIRECRACKER pops for a while (a lure); BLAST lies there as a canister that explodes
## when damaged or caught in fire; FIRE starts a fire area (damage over time, light).

enum Kind { IMPACT, FIRECRACKER, BLAST, FIRE }

@export var kind : Kind = Kind.IMPACT
## Launch speed (m/s) along the view; the arc follows THROW_GRAVITY.
@export var throw_speed := 14.0
## IMPACT: noise radius on landing; FIRECRACKER: radius of each pop.
@export var noise_radius := 12.0
## FIRECRACKER: seconds of popping. FIRE: seconds of burning.
@export var duration := 5.0
## BLAST / FIRE: radius (m) and damage (BLAST: at the centre, falling off; FIRE: per second).
@export var effect_radius := 4.0
@export var effect_damage := 60.0


func use(target) -> bool:
	if target == null or target.is_in_group("external_inventory"):
		target = CogitoSceneManager._current_player_node
	var t = target.get_node_or_null("Throwing") if target else null
	if t:
		t.select(EFTItemData.of(self).id if EFTItemData.of(self) else &"")
	return false   # selecting does not use it up
