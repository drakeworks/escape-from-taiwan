extends ConsumableItemPD
class_name FoodItemPD
## Food or drink (WP-028): restores hunger and thirst, plus the optional COGITO attribute change
## (attribute_name / attribute_change_amount, e.g. a little health). Consumed if anything was restored.

@export_group("Nutrition")
## Hunger points restored (of 100).
@export var hunger_restore := 0.0
## Thirst points restored (of 100).
@export var thirst_restore := 0.0
## Rest restored (coffee; WP-030 fatigue bar "fatigue").
@export var fatigue_restore := 0.0


func use(target) -> bool:
	if target == null or target.is_in_group("external_inventory"):
		target = CogitoSceneManager._current_player_node
	if target == null or !target.has_method("get_attribute"):
		return false
	var used := false
	for pair in [["hunger", hunger_restore], ["thirst", thirst_restore], ["fatigue", fatigue_restore], [attribute_name, attribute_change_amount]]:
		if pair[0] == "" or is_zero_approx(pair[1]):
			continue
		var a := target.get_attribute(pair[0]) as CogitoAttribute
		if a and pair[1] < 0.0:
			a.subtract(-pair[1])   # (makes one thirsty; no reason to eat it)
		elif a and a.value_current < a.value_max:
			a.add(pair[1])
			used = true
	var pic = target.get("player_interaction_component")
	if !used:
		if pic:
			pic.send_hint(hint_icon_on_use, "You are not hungry or thirsty right now.")
		return false
	MissionManager.report(&"eaten", (get_meta(&"eft") as EFTItemData).id if has_meta(&"eft") else &"")   # (no eating in the station: WP-215)
	Audio.play_sound(sound_use)
	if pic and hint_text_on_use != "":
		pic.send_hint(hint_icon_on_use, hint_text_on_use)
	return true
