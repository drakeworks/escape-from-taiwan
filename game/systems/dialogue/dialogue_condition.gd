class_name DialogueCondition
extends Resource
## A condition on a dialogue choice or node (WP-053): a global flag, a mission's status, how many of an
## item the player carries, or the standing with a faction (WP-055).

enum Kind { FLAG, MISSION_STATUS, ITEM_COUNT, STANDING }

@export var kind : Kind = Kind.FLAG
## Flag name, mission id, item id or faction id.
@export var key := ""
## FLAG: the flag must be true (or false with [member negate]). MISSION_STATUS: one of
## "locked", "available", "active", "completed", "failed". ITEM_COUNT: at least this many. STANDING: at least
## this standing (a number) or tier ("hostile", "wary", "neutral", "friendly", "trusted").
@export var value := ""
@export var negate := false


func test(mm: Node, player: Node) -> bool:
	var ok := false
	match kind:
		Kind.FLAG:
			ok = bool(mm.get_flag(key, false)) if mm else false
		Kind.MISSION_STATUS:
			ok = mm != null and String(mm.Status.keys()[mm.status(StringName(key))]).to_lower() == value.to_lower()
		Kind.ITEM_COUNT:
			ok = Dialogue.count_item(player, StringName(key)) >= int(value)
		Kind.STANDING:
			var f : Node = mm.get_node_or_null(^"/root/Factions") if mm else null
			if f:
				var t : int = f.tier_from_name(value)
				ok = f.tier(StringName(key)) >= t if t >= 0 else f.standing(StringName(key)) >= int(value)
	return ok != negate
