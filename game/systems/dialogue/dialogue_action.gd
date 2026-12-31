class_name DialogueAction
extends Resource
## Something a dialogue node does when it is shown (WP-053).

enum Kind { SET_FLAG, START_MISSION, GIVE_ITEM, TAKE_ITEM, CALL_SPEAKER, CHANGE_STANDING }

@export var kind : Kind = Kind.SET_FLAG
## Flag name, mission id, item id, a method of the speaker (CALL_SPEAKER), or a faction id (CHANGE_STANDING).
@export var key := ""
## SET_FLAG: "true" / "false"; GIVE_ITEM / TAKE_ITEM: count; CALL_SPEAKER: one string argument ("" = none);
## CHANGE_STANDING: the standing added (negative takes; WP-055).
@export var value := ""
## Where it holds: everywhere, or in one mode only (WP-218: a power's syringe is given in free roam; the story brings the powers itself).
@export_enum("any", "story", "free roam") var only_in := 0
