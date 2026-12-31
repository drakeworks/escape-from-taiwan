class_name OutpostTravel
extends Node
## Fast travel between the safehouse and the claimed store outposts of a region (WP-118 stage 2, D-163).
## A RouteMap (the safehouse's whiteboard, a map on each outpost's counter) offers the others in the dialogue
## box, with the time on foot. Going: fade out, the hours pass (TimeSkip), at night a chance of infected on
## the way (10-20 damage, never below 10), a card, Zhen at the other end.
## - Time: the straight distance at 400 m an hour (the city is compressed), at least a quarter of an hour.
## - Arrival: an outpost's sales floor in front of its counter, facing it; the safehouse's own connector.

const METRES_PER_HOUR := 400.0
const MIN_HOURS := 0.25
const NIGHT_RISK := 0.3
const SAFEHOUSE_CONNECTOR := "XinyiSouthSafehouse"

## The last journey: {from, to, hours, event, damage}; tests read it.
static var last := {}
## Tests: "" rolls; "quiet" or "infected" forces.
static var force_event := ""

var from : Node3D
var box : DialogueBox


## The places [param from] can go to: [{id, title, position, yaw}], the safehouse first.
static func destinations(tree: SceneTree, from_node: Node3D = null) -> Array:
	var out := []
	var cs := tree.current_scene
	if cs and "connectors" in cs:
		for c in cs.connectors:
			if c and String(c.name) == SAFEHOUSE_CONNECTOR:
				out.append({"id": "safehouse", "title": "the safehouse", "position": (c as Node3D).global_position, "yaw": (c as Node3D).global_rotation.y})
	for o in tree.get_nodes_in_group(&"store_outpost"):
		var so := o as StoreOutpost
		if so.is_claimed():
			out.append({"id": "outpost_" + so.store_id(), "title": "the %s outpost" % so.title(), "position": so.arrival(), "yaw": so.arrival_yaw()})
	if from_node:
		var here := _here(tree, from_node)
		out = out.filter(func(d): return d.id != here)
	return out


## The destination id of the place [param from_node] stands in.
static func _here(tree: SceneTree, from_node: Node3D) -> String:
	var o := from_node.get_parent()
	while o and !(o is StoreOutpost):
		o = o.get_parent()
	return "outpost_" + (o as StoreOutpost).store_id() if o else "safehouse"


static func hours_to(a: Vector3, b: Vector3) -> float:
	return maxf(MIN_HOURS, Vector2(a.x - b.x, a.z - b.z).length() / METRES_PER_HOUR)


## Opens the choice at [param map].
static func offer(map: Node3D) -> void:
	var tree := map.get_tree()
	var dests := destinations(tree, map)
	if dests.is_empty():
		StoryKit.hint(tree, "Nowhere to go from here yet: claim a store as an outpost first.")
		return
	var t := OutpostTravel.new()
	t.name = "OutpostTravel"
	t.from = map
	tree.root.add_child(t)
	t._ask(dests)


func _hour() -> float:
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	return float(env.get("time_of_day")) if env else 12.0


func _ask(dests: Array) -> void:
	var d := DialogueDefinition.new()
	d.id = &"outpost_travel"
	d.speaker = "Route map"
	var n := DialogueNode.new()
	n.id = &"start"
	var night := _hour() >= 19.0 or _hour() < 5.5
	n.text = "Where to?%s" % (" It is dark: the infected are out." if night else "")
	var p := StoryKit.player(get_tree()) as Node3D
	for x in dests:
		var ch := DialogueChoice.new()
		ch.text = "To %s (%s on foot)" % [x.title, Travel._h(hours_to(p.global_position, x.position))]
		ch.next = StringName(x.id)
		n.choices.append(ch)
		var e := DialogueNode.new()
		e.id = StringName(x.id)
		d.nodes.append(e)
	var stay := DialogueChoice.new()
	stay.text = "Stay"
	stay.next = &"stay"
	n.choices.append(stay)
	var se := DialogueNode.new()
	se.id = &"stay"
	d.nodes.append(se)
	d.nodes.append(n)
	box = DialogueBox.open(d, self, null)
	var picked := [""]
	box.dialogue.node_entered.connect(func(x: DialogueNode):
		if x.id != &"start":
			picked[0] = String(x.id)
			box.dialogue.end.call_deferred())
	await box.closed
	box = null
	for x in dests:
		if x.id == picked[0]:
			await _go(x)
	queue_free()


func _go(dest: Dictionary) -> void:
	var tree := get_tree()
	var p := StoryKit.player(tree) as Node3D
	var hours := hours_to(p.global_position, dest.position)
	var night := _hour() >= 19.0 or _hour() < 5.5
	var event := force_event
	if event == "":
		event = "infected" if night and randf() < NIGHT_RISK else "quiet"
	var damage := 0.0
	var text := "The streets are quiet. You keep to the shadows."
	if event == "infected":
		damage = randf_range(10.0, 20.0)
		var dmg = p.get("damageable")
		if dmg and dmg.health:
			damage = minf(damage, maxf(0.0, dmg.health.value_current - 10.0))
		if damage > 0.0:
			p.decrease_attribute("health", damage)
		text = "Infected in a side street. You get past them, not cleanly."
	var cover := StoryKit.overlay(tree, Color(0, 0, 0, 0), "OutpostTravelOverlay")
	await StoryKit.fade(cover, Color(0, 0, 0, 1), 0.8)
	TimeSkip.skip(tree, hours)
	p.global_position = dest.position
	p.global_rotation = Vector3(0, dest.yaw, 0)
	if "velocity" in p:
		p.velocity = Vector3.ZERO
	var card := StoryKit.card(tree, "To " + String(dest.title), text)
	last = {"from": _here(tree, from) if is_instance_valid(from) else "", "to": dest.id, "hours": hours, "event": event, "damage": damage}
	await tree.create_timer(2.0).timeout
	if is_instance_valid(card):
		card.queue_free()
	await StoryKit.fade(cover, Color(0, 0, 0, 0), 0.6)
	if is_instance_valid(cover):
		cover.queue_free()
