class_name FinalChoice
extends Node
## WP-089 stage 2 (checkpoint 0142, D-155): the final choice (the bible's section 9). At the moment of leaving by a
## route (not staying), when two or more of Zhen's people would go with him, there is one place too few: Zhen says
## so (a4_final_choice.01), those who would volunteer offer (Uncle Kao, to keep his building; Captain Chen, unless
## it is his own boat; Dr. Lin, if Zhen kept her), and Zhen chooses:
## - accept a volunteer (.accept): they stay (a4_stays_<id>, a4_final_volunteer);
## - leave someone else behind: they stay, not by their choice (a4_stays_<id>);
## - refuse, "we all go" (.refuse; only when someone volunteered): everyone squeezes aboard (a4_final_refused).
## - "I stay" (WP-212, D-285): the place too few is Zhen's own (a4_zhen_stays): the others leave without him, and the ending is the
##   sixth, "The Night Shift".
## Then a4_final_choice_done. Ending reads it (D-155). RouteDeparture runs it between "Leave" and the departure.
## Zhen's people ([constant PEOPLE]): Ah-Hui (and Jun) if she is home, Uncle Kao if met, Maya if she joined, Dr.
## Lin if protected, Captain Chen if he joined (a passenger only off his own boat).

## [id, name, the flag that makes them Zhen's, volunteers, their line]
const PEOPLE := [["hui", "Ah-Hui", "a1_hui_home", false, ""],
	["kao", "Uncle Kao", "a1_kao", true, "a4_final_choice.kao"],
	["maya", "Maya", "a2_maya_joined", false, ""],
	["lin", "Dr. Lin", "a2_lin_protect", true, "a4_final_choice.lin"],
	["chen", "Captain Chen", "a3_chen_joined", true, "a4_final_choice.chen"]]

var route : StringName
var options : Array = []     # [kind, id, text]: kind "accept", "leave", "refuse", "self"
var picked := -1
var spoken : Array[String] = []
var box : DialogueBox
var sequence : StorySequence


## The people who would go with Zhen on [param id] (ids).
static func people(tree: SceneTree, id: StringName) -> Array:
	var mm := tree.root.get_node_or_null(^"MissionManager")
	var out := []
	if mm == null or id == &"stay":
		return out
	for p in PEOPLE:
		if p[0] == "chen" and id == &"boat":
			continue
		if bool(mm.get_flag(p[2], false)):
			out.append(p[0])
	return out


## How [param p] (one of [constant PEOPLE]) offers to stay. Captain Chen's reason is what became of his hold (WP-210).
static func offer_of(tree: SceneTree, p: Array) -> String:
	var mm := tree.root.get_node_or_null(^"MissionManager")
	if p[0] == "chen" and mm:
		if bool(mm.get_flag("a3_chen_hold_open", false)):
			return "a4_final_choice.chen_open"
		if bool(mm.get_flag("a3_chen_hold_shut", false)):
			return "a4_final_choice.chen_shut"
	return p[4]


static func needed(tree: SceneTree, id: StringName) -> bool:
	var mm := tree.root.get_node_or_null(^"MissionManager")
	return people(tree, id).size() >= 2 and !(mm and bool(mm.get_flag("a4_final_choice_done", false)))


## Runs the choice under [param parent] (a departure post) for [param id]; returns when it is made, or at once if
## it is not needed. The node stays under [param parent] (what was said and chosen; tests).
static func run(parent: Node, id: StringName) -> FinalChoice:
	var fc := FinalChoice.new()
	fc.name = "FinalChoice"
	fc.route = id
	parent.add_child(fc)
	if needed(parent.get_tree(), id):
		await fc._run()
	return fc


func _run() -> void:
	var mm := get_node(^"/root/MissionManager")
	var who := people(get_tree(), route)
	var lines : Array = ["a4_final_choice.01"]
	var volunteers := []
	for p in PEOPLE:
		if who.has(p[0]) and p[3]:
			volunteers.append(p)
			lines.append(offer_of(get_tree(), p))
	await _say(lines)
	for v in volunteers:
		options.append(["accept", v[0], "Accept %s's offer" % v[1]])
	for p in PEOPLE:
		if who.has(p[0]) and !volunteers.has(p):
			options.append(["leave", p[0], "Leave %s behind" % p[1]])
	if !volunteers.is_empty():
		options.append(["refuse", "", "Refuse: we all go"])
	options.append(["self", "", "\"I stay.\""])
	while picked < 0 and is_inside_tree():
		picked = await _choose()
	if !is_inside_tree():
		return
	var o : Array = options[picked]
	match o[0]:
		"accept":
			mm.set_flag("a4_stays_" + o[1], true)
			mm.set_flag("a4_final_volunteer", true)
			await _say(["a4_final_choice.accept"])
		"leave":
			mm.set_flag("a4_stays_" + o[1], true)
		"refuse":
			mm.set_flag("a4_final_refused", true)
			await _say(["a4_final_choice.refuse"])
		"self":
			mm.set_flag("a4_zhen_stays", true)
			await _say(["a4_final_choice.zhen_stay", 1.4] + (["a4_final_choice.stay_hui"] if who.has("hui") else ["a4_final_choice.stay_maya"] if who.has("maya") else []))
	mm.set_flag("a4_final_choice_done", true)


func _say(steps: Array) -> void:
	sequence = StorySequence.play(self, steps, {&"zhen": StoryKit.player(get_tree())})
	sequence.line_started.connect(func(id: String): spoken.append(id))
	await sequence.finished


func _choose() -> int:
	var d := DialogueDefinition.new()
	d.id = &"final_choice"
	d.speaker = "One place too few"
	var n := DialogueNode.new()
	n.id = &"start"
	n.text = "Who stays behind?"
	for i in options.size():
		var ch := DialogueChoice.new()
		ch.text = options[i][2]
		ch.next = StringName("o%d" % i)
		n.choices.append(ch)
		var e := DialogueNode.new()
		e.id = StringName("o%d" % i)
		d.nodes.append(e)
	d.nodes.append(n)
	box = DialogueBox.open(d, self, null)
	var got := [-1]
	box.dialogue.node_entered.connect(func(x: DialogueNode):
		if x.id != &"start":
			got[0] = int(String(x.id).substr(1))
			box.dialogue.end.call_deferred())
	await box.closed
	box = null
	return got[0]
