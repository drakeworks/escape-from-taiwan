class_name MeleeWeaponItemPD
extends WieldableItemPD
## A melee weapon item (WP-018, D-048): a COGITO wieldable item with a WeaponDefinition. Wielded by
## the player's generic MeleeWieldable node. Durability uses COGITO's charge (charge_max /
## charge_current, saved by the wieldables save provider); at 0 the weapon breaks.

@export var weapon : WeaponDefinition
## Spray uses left (WP-110, weapons with secondary SPRAY); -1 = full (weapon.spray_charges).
@export var secondary_charge := -1


func spray_left() -> int:
	if weapon == null:
		return 0
	return weapon.spray_charges if secondary_charge < 0 else secondary_charge


func durability() -> float:
	return charge_current


func wear(amount: float) -> bool:
	ItemInstances.warn_shared(self)   # WP-160: should never happen (KI-034)
	charge_current = maxf(charge_current - amount, 0.0)
	return charge_current <= 0.0
