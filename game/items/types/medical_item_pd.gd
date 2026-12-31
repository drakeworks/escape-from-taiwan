extends ConsumableItemPD
class_name MedicalItemPD
## Medical item (WP-029, D-051): removes status effects (bandage: bleeding), starts one (painkillers),
## lowers infection exposure (antiviral, WP-031) and applies the COGITO attribute change (health).
## Used up only if it did something.

@export_group("Treatment")
## Status effects this item ends.
@export var cures : Array[StringName] = []
## Status effect this item starts (empty = none).
@export var applies : StringName = &""
## Change of infection exposure (negative lowers it: antiviral, WP-031). Used only while infected.
@export var exposure_change := 0.0


func use(target) -> bool:
	if target == null or target.is_in_group("external_inventory"):
		target = CogitoSceneManager._current_player_node
	if target == null or !target.has_method("get_attribute"):
		return false
	var se := target.get_node_or_null("StatusEffects") as StatusEffects
	var used := false
	if se:
		for id in cures:
			used = se.remove(id, true) or used
		if applies != &"":
			used = se.add(applies) or used
	var inf := target.get_node_or_null("Infection") as Infection
	if inf and exposure_change < 0.0:
		used = inf.reduce_exposure(-exposure_change) > 0.0 or used
	if attribute_name != "" and !is_zero_approx(attribute_change_amount):
		var a := target.get_attribute(attribute_name) as CogitoAttribute
		if a and a.value_current < a.value_max:
			a.add(attribute_change_amount * (Skills.bonus(&"medical") * Clothing.medical_factor(target) if attribute_change_amount > 0.0 else 1.0))   # WP-090; WP-091 gloves
			used = true
	var pic = target.get("player_interaction_component")
	if used:
		Skills.gain(&"medical", Skills.XP.medical_use)   # WP-090
	if !used:
		if pic:
			pic.send_hint(hint_icon_on_use, "You do not need that right now.")
		return false
	Audio.play_sound(sound_use)
	if pic and hint_text_on_use != "":
		pic.send_hint(hint_icon_on_use, hint_text_on_use)
	return true
