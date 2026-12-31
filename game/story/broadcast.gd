class_name Broadcast
extends RefCounted
## WP-089 stage 3 (checkpoint 0143, D-156): the evidence reaches DJ Lulu (the bible: "if she gets the evidence, she
## can broadcast it to the whole island"). The four pieces ([constant EVIDENCE]): the payoff (33F), the care-home
## report (Xinyi General), the trial schedule (the Nangang lab), Victor's own orders (the last night).
## - With all four, mission a4_broadcast, "Midnight Taipei", begins (begin(): from LastNight when Victor's orders are
##   taken, and from Act2Director in Taipei, for a load).
## - Zhen at Lulu's desk with them (Act2Director): deliver(): a4_evidence_lulu; Penglai is exposed in every ending
##   (Ending), and her broadcast (a4_endings.evidence_1-2) plays at the end.

const MISSION := &"a4_broadcast"
const EVIDENCE := ["a1_evidence_1", "a2_evidence_2", "a2_evidence_3", "a4_evidence_4"]


static func _mm(tree: SceneTree) -> Node:
	return tree.root.get_node_or_null(^"MissionManager")


static func count(tree: SceneTree) -> int:
	var mm := _mm(tree)
	var n := 0
	for f in EVIDENCE:
		if mm and bool(mm.get_flag(f, false)):
			n += 1
	return n


static func has_all(tree: SceneTree) -> bool:
	return count(tree) == EVIDENCE.size()


## Begins "Midnight Taipei" once, with all four pieces held and none delivered.
static func begin(tree: SceneTree) -> bool:
	var mm := _mm(tree)
	if mm == null or !has_all(tree) or bool(mm.get_flag("a4_evidence_lulu", false)) or mm.is_active(MISSION) or mm.is_completed(MISSION):
		return false
	return mm.start(MISSION)


## Lulu takes the evidence: Penglai will be exposed.
static func deliver(tree: SceneTree, lulu: Node3D) -> void:
	var mm := _mm(tree)
	if mm == null or !has_all(tree):
		return
	if lulu:
		StoryKit.face(lulu, StoryKit.player(tree).global_position)
	mm.set_flag("a4_evidence_lulu", true)
	StorySequence.play(lulu if lulu else tree.current_scene, ["a4_broadcast.01", 1.0, "a4_broadcast.02", 1.5, "a4_broadcast.03"], {&"zhen": StoryKit.player(tree), &"dj_lulu_room": lulu})
