class_name KaoAlong
extends Node
## WP-213: Uncle Kao with Zhen, outside Xinyi too (a2_kao_left: Old Lu's Post is done, and he crossed the river that night). A child "KaoAlong" of the
## EFT player, so it is in every region.
## - He goes along (flag a2_kao_along) while he is told to follow: into another region, and into whatever Zhen drives. Told to go home, or left behind
##   waiting, he finds his own way back to the hall in Xinyi.
## - In Taipei he is Act1Director's Uncle Kao; elsewhere this puts him beside Zhen (unhurtable, as at home), and again after a load.
## - What one can ask him ([method talk]) by where the story is.

const FAR := 34.0

## The QA runner turns this off.
static var auto_run := true

var player : Node3D
var kao : Survivor
var _t := 0.0
var _riding := false


func _ready() -> void:
	name = "KaoAlong"
	player = get_parent() as Node3D
	if auto_run:
		_enter.call_deferred()


func _mm() -> Node:
	return get_node_or_null(^"/root/MissionManager")


func flag(f: String) -> bool:
	return bool(_mm().get_flag(f, false)) if _mm() else false


func _region() -> StringName:
	var rm := get_node_or_null(^"/root/RegionManager")
	return rm.current_id if rm else &""


## A new region, or a load.
func _enter() -> void:
	if !is_inside_tree() or !GameMode.is_story() or !flag("a2_kao_left") or get_tree().current_scene is FamiWayPrologue:
		return
	for i in 20:   # the region puts its own people up first
		await get_tree().process_frame
		if !is_inside_tree():
			return
	if _region() == &"taipei":
		_find()
		if kao and flag("a2_kao_along"):
			_beside()
			kao.set_mode(&"Follow")
	elif flag("a2_kao_along"):
		place()


func _find() -> void:
	if kao and is_instance_valid(kao):
		return
	kao = null
	for e in EntityRegistry.get_entities(&"survivor"):
		var s := e as Survivor
		if s and is_instance_valid(s) and s.voice_character == &"uncle_kao":
			kao = s


## Beside Zhen in a region that is not his own.
func place() -> void:
	_find()
	if kao:
		return
	kao = (load(StoryKit.SURVIVOR_SCENE) as PackedScene).instantiate() as Survivor
	kao.name = "UncleKao"
	kao.display_name = "Uncle Kao"
	kao.voice_character = &"uncle_kao"
	kao.protected = true
	kao.dialogue = talk(_mm(), _region())
	var h := kao.get_node_or_null(^"Model/Humanoid")
	if h:
		h.set("catalog_id", &"character.kao")
	player.get_parent().add_child(kao)
	kao.remove_from_group("save_object_state")   # the flags say whether he is here
	_beside()
	kao.set_mode(&"Follow")
	if flag("side_vote_kao"):   # (the head of the lane)
		SideVote.sash_on.call_deferred(kao)


func _beside() -> void:
	var at := player.global_position - Vector3(0, 0.95, 0) + player.global_basis.z * 1.6 + player.global_basis.x * 0.8
	var on := NavigationServer3D.map_get_closest_point(player.get_world_3d().navigation_map, at)
	kao.global_position = (on if on.distance_to(at) < 4.0 else at) + Vector3(0, 0.1, 0)


func _process(delta: float) -> void:
	_t += delta
	if _t < 0.5:
		return
	_t = 0.0
	if !auto_run or !flag("a2_kao_left") or !is_inside_tree():
		return
	_find()
	if kao == null:
		return
	if flag("a2_kao_go"):
		if _region() != &"taipei":
			_mm().set_flag("a2_kao_go", false)
			go_home()
			return
		kao.set_mode(&"Wait")
		if player.global_position.distance_to(kao.global_position) > 20.0 and player.global_position.distance_to(SmallScenes.KAO_DOWN) > 14.0:
			_mm().set_flag("a2_kao_go", false)
			kao.global_position = SmallScenes.KAO_DOWN + Vector3(0, 0.1, 0)
			StoryKit.face(kao, SmallScenes.KAO_DOWN + Vector3(-3, 0, 0))
	var car = player.get_meta(&"in_vehicle") if player.has_meta(&"in_vehicle") else null
	if car and !_riding and kao.mode == &"Follow" and kao.global_position.distance_to(player.global_position) < 26.0:
		_riding = true   # he gets in
		kao.visible = false
		kao.process_mode = Node.PROCESS_MODE_DISABLED
		kao.collision_layer = 0
	elif car == null and _riding:
		_riding = false
		kao.visible = true
		kao.process_mode = Node.PROCESS_MODE_INHERIT
		kao.collision_layer = 2
		_beside()
	var along : bool = _riding or kao.mode == &"Follow"
	if along != flag("a2_kao_along"):
		_mm().set_flag("a2_kao_along", along)
	if along and !_riding and kao.global_position.distance_to(player.global_position) > FAR:
		_beside()   # his knees: he comes round some other way


## "Go home, Uncle.": in Taipei to his chair in the hall; elsewhere he is gone once nobody looks.
func go_home() -> void:
	_mm().set_flag("a2_kao_along", false)
	if kao and is_instance_valid(kao) and _region() != &"taipei":
		var k := kao
		k.set_mode(&"Wait")
		k.walk_to(k.global_position - player.global_position + k.global_position)
		k.remove_from_group("interactable")
		await get_tree().create_timer(6.0).timeout
		if is_instance_valid(k):
			k.queue_free()
		kao = null


## What Uncle Kao says when he is spoken to, and what one can ask of him: null while he will not talk ("Somebody passed").
static func talk(mm: Node, region := &"taipei") -> DialogueDefinition:
	var f := func(x: String) -> bool: return mm != null and bool(mm.get_flag(x, false))
	if f.call("a1_done") and !f.call("a1_stool_seen") and region == &"taipei":
		return null
	var words := "Su. The door is locked. Twice. What is it?"
	if f.call("a2_kao_left"):
		words = "I'm here, Su. Don't walk so fast, my knees are seventy-one."
	elif f.call("side_lu_done"):
		words = "Quiet night. I sleep now, sometimes. What is it?"
	elif f.call("a1_stool_seen"):
		words = "I'm watching the stairs. What is it?"
	var def := DialogueDefinition.new()
	def.id = &"kao_talk"
	def.speaker = "Uncle Kao"
	var start := DialogueNode.new()
	start.id = &"start"
	start.text = words
	var asks := [["Come with me.", "follow", "I'm right behind you.", "Follow"], ["Wait here.", "wait", "I'll wait. I'm good at it.", "Wait"]]
	for a : Array in asks:
		var n := DialogueNode.new()
		n.id = StringName(a[1])
		n.text = a[2]
		var act := DialogueAction.new()
		act.kind = DialogueAction.Kind.CALL_SPEAKER
		act.key = "set_mode"
		act.value = a[3]
		n.actions.append(act)
		def.nodes.append(n)
		var c := DialogueChoice.new()
		c.text = a[0]
		c.next = StringName(a[1])
		start.choices.append(c)
	if f.call("a2_kao_left"):
		var home := DialogueNode.new()
		home.id = &"home"
		home.text = "Good. My chair is there. Mind the river."
		var go := DialogueAction.new()
		go.kind = DialogueAction.Kind.SET_FLAG
		go.key = "a2_kao_go"
		go.value = "true"
		home.actions.append(go)
		def.nodes.append(home)
		var hc := DialogueChoice.new()
		hc.text = "Go home, Uncle."
		hc.next = &"home"
		start.choices.append(hc)
	var bye := DialogueChoice.new()
	bye.text = "Later, Uncle."
	start.choices.append(bye)
	def.nodes.append(start)
	return def
