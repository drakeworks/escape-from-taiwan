extends InventoryItemPD
class_name StoryItemPD
## Something to look at, not to use up (WP-215: Mr. Wu's receipt): using it reports the look to whoever waits for it (MissionManager's event "looked_at")
## and shows what one sees.

@export_multiline var seen := ""


func use(target) -> bool:
	if target == null or target.is_in_group("external_inventory"):
		target = CogitoSceneManager._current_player_node
	var pic = target.get("player_interaction_component") if target else null
	if pic and seen != "":
		pic.send_hint(null, seen)
	MissionManager.report(&"looked_at", (get_meta(&"eft") as EFTItemData).id if has_meta(&"eft") else &"")
	return false
