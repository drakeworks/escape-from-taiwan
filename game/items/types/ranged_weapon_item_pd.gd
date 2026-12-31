class_name RangedWeaponItemPD
extends WieldableItemPD
## A ranged weapon item (WP-019, D-057): a COGITO wieldable item with a WeaponDefinition. The rounds in
## the magazine are COGITO's charge (charge_max = magazine), so they are saved like any charge: by the
## wieldables provider in the inventory and by the equipment provider when equipped (WP-041).

@export var weapon : WeaponDefinition


func rounds() -> int:
	return int(charge_current)


func magazine() -> int:
	return int(charge_max)
