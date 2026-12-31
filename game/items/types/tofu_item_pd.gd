extends FoodItemPD
class_name TofuItemPD
## Auntie Kuei's box (WP-215, side_tofu): eaten, or carried open. The choice comes with every box; so using it from the bag asks first.

const OPEN_FOR := 300.0          # seconds, real ones


func use(target) -> bool:
	if target == null or target.is_in_group("external_inventory"):
		target = CogitoSceneManager._current_player_node
	if target == null:
		return false
	_ask.call_deferred(target)
	return false   # (it leaves the bag when he has chosen)


func _ask(p: Node) -> void:
	var tree := p.get_tree()
	if p.get("is_showing_ui") == true:   # out of the bag first
		if p.has_signal(&"toggle_inventory_interface"):
			p.emit_signal(&"toggle_inventory_interface")
		await tree.process_frame
		await tree.process_frame
	var said := await TofuItemPD.eat_or_open(p)
	if said == "" or StoryKit.take(tree, &"stinky_tofu", 1) < 1:
		return
	if said == "open":
		Reek.start(tree, OPEN_FOR, true)
		StoryKit.hint(tree, "For five minutes nothing dead comes near of its own accord. What is after you already does not mind the smell.")
		return
	for a : Array in [["hunger", 38.0], ["thirst", -2.0], ["stamina", 60.0], ["fatigue", 8.0]]:
		var need = p.get_attribute(a[0]) if p.has_method("get_attribute") else null
		if need:
			need.add(a[1]) if a[1] > 0.0 else need.subtract(-a[1])
	Audio.play_sound(sound_use)
	MissionManager.report(&"eaten", &"stinky_tofu")
	if !MissionManager.get_flag("side_tofu_eaten", false):
		MissionManager.set_flag("side_tofu_eaten", true)
		StorySequence.play(p, [0.8, "side_tofu.10"], {})


static func eat_or_open(p: Node) -> String:
	var def := DialogueDefinition.new()
	def.id = &"tofu_choice"
	def.speaker = "Stinky tofu"
	var ask := DialogueNode.new()
	ask.id = &"start"
	ask.text = "Six pieces, and pickled cabbage."
	for c : Array in [["eat", "Eat it."], ["open", "Carry it open."]]:
		var ch := DialogueChoice.new()
		ch.text = c[1]
		ch.next = StringName(c[0])
		ask.choices.append(ch)
		var n := DialogueNode.new()
		n.id = StringName(c[0])
		def.nodes.append(n)
	def.nodes.append(ask)
	var box := DialogueBox.open(def, p, null)
	if box == null:
		return ""
	var picked := [""]
	box.dialogue.node_entered.connect(func(n: DialogueNode):
		if n.id != &"start":
			picked[0] = String(n.id)
			box.dialogue.end.call_deferred())
	await box.closed
	return picked[0]
