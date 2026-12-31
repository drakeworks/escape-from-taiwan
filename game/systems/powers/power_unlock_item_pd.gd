extends ConsumableItemPD
class_name PowerUnlockItemPD
## A serum syringe that unlocks one signature power (WP-105, D-083). Used up when it unlocks something new.

@export var power_id : StringName = &""


func use(target) -> bool:
	if target == null or target.is_in_group("external_inventory"):
		target = CogitoSceneManager._current_player_node
	var caster := target.get_node_or_null("PowerCaster") as PowerCaster if target else null
	var pic = target.get("player_interaction_component") if target else null
	if caster == null or caster.is_unlocked(power_id):
		if pic:
			pic.send_hint(null, "You already have that power.")
		return false
	caster.unlock(power_id)
	if pic:
		var def := caster.definition(power_id)
		pic.send_hint(null, "New power: %s. [%s] cast, [%s] switch." % [def.display_name if def else String(power_id), "Q", "Z"])
	return true
