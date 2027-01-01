class_name Dialogue
extends RefCounted
## Runs one conversation (WP-053, D-082): logic only, the UI (DialogueBox) shows it.
## start() enters the definition's start node; each node runs its actions when entered; the player then
## picks one of the choices whose conditions hold, or continues to [member DialogueNode.next].
## Restarting a conversation always begins at its start node (nothing is saved mid-conversation).

signal node_entered(node: DialogueNode)
signal finished

var definition : DialogueDefinition
var speaker_node : Node
var player : Node
var current : DialogueNode
var history : Array[StringName] = []
var is_running := false


static func count_item(p: Node, id: StringName) -> int:
	var inv = p.get("inventory_data") if p else null
	var n := 0
	if inv:
		for s in inv.inventory_slots:
			if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
				n += s.quantity
	return n


func _mm() -> Node:
	return Engine.get_main_loop().root.get_node_or_null(^"MissionManager") if Engine.get_main_loop() else null


func start(def: DialogueDefinition, speaker: Node = null, p: Node = null) -> void:
	definition = def
	speaker_node = speaker
	player = p
	history.clear()
	is_running = true
	_enter(def.start)


func speaker_name() -> String:
	if current and current.speaker != "":
		return tr_text(current.speaker)
	return tr_text(definition.speaker) if definition else ""


static func tr_text(s: String) -> String:
	return TranslationServer.translate(s)


func line() -> String:
	return tr_text(current.text) if current else ""


## The choices whose conditions hold now.
func choices() -> Array[DialogueChoice]:
	var out : Array[DialogueChoice] = []
	if current == null:
		return out
	for c in current.choices:
		if c.conditions.all(func(k): return k.test(_mm(), player)):
			out.append(c)
	return out


func choose(index: int) -> void:
	var cs := choices()
	if index < 0 or index >= cs.size():
		return
	_enter(cs[index].next)


## Continue a node without choices.
func advance() -> void:
	if current and choices().is_empty():
		_enter(current.next)


func end() -> void:
	if !is_running:
		return
	is_running = false
	current = null
	finished.emit()


func _enter(node_id: StringName) -> void:
	var n := definition.node(node_id) if node_id != &"" else null
	if n == null:
		end()
		return
	current = n
	history.append(n.id)
	for a in n.actions:
		_run(a)
	node_entered.emit(n)


func _run(a: DialogueAction) -> void:
	if a.only_in > 0 and (a.only_in == 2) != GameMode.is_free_roam():
		return
	var mm := _mm()
	match a.kind:
		DialogueAction.Kind.SET_FLAG:
			if mm:
				mm.set_flag(a.key, a.value.to_lower() != "false")
		DialogueAction.Kind.START_MISSION:
			if mm and mm.can_start(StringName(a.key)):
				mm.start(StringName(a.key))
		DialogueAction.Kind.GIVE_ITEM:
			var inv = player.get("inventory_data") if player else null
			if inv and !inv.pick_up_slot_data(ItemDatabase.make_slot(StringName(a.key), maxi(int(a.value), 1))):
				StoryKit.put_down(Engine.get_main_loop() as SceneTree, StringName(a.key), maxi(int(a.value), 1))
		DialogueAction.Kind.TAKE_ITEM:
			_take(StringName(a.key), maxi(int(a.value), 1))
		DialogueAction.Kind.CALL_SPEAKER:
			if speaker_node and speaker_node.has_method(a.key):
				if a.value == "":
					speaker_node.call(a.key)
				else:
					speaker_node.call(a.key, a.value)
		DialogueAction.Kind.CHANGE_STANDING:
			var f : Node = mm.get_node_or_null(^"/root/Factions") if mm else null
			if f:
				f.change(StringName(a.key), int(a.value))


func _take(id: StringName, n: int) -> void:
	var inv = player.get("inventory_data") if player else null
	if inv == null:
		return
	for i in inv.inventory_slots.size():
		if n <= 0:
			break
		var s = inv.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			var t := mini(s.quantity, n)
			s.quantity -= t
			n -= t
			if s.quantity <= 0:
				inv.inventory_slots[i] = null
	inv.inventory_updated.emit(inv)
