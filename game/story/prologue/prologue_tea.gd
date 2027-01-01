class_name PrologueTea
extends StaticBody3D
## WP-247: Mr. Wu's tea on the counter, the first thing to do in the game: "Give Mr. Wu the tea". Once given it goes into his hand. Who does not give it
## sees him take it himself ([FamiWayPrologue] waits a little).

signal object_state_updated(interaction_text: String)
signal given

const ITEM := &"green_tea"
## By its neck, hanging from his fingers.
static var IN_HAND := Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0.0, 0.29, -0.03))

var interaction_text := "Give Mr. Wu the tea"
var interaction_nodes : Array[Node] = []
## He has it, or is taking it.
var gone := false
var bottle : MeshInstance3D


func _ready() -> void:
	name = "Tea"
	collision_layer = StoreBuilder.CONTAINER_LAYER
	add_to_group("interactable")
	bottle = ItemModels.show(ITEM)
	add_child(bottle)
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.16, 0.26, 0.16)      # easier to look at than the bottle alone
	cs.shape = box
	cs.position.y = 0.12
	add_child(cs)
	var tgt := ObjectiveTarget.new()
	tgt.name = "TeaMarker"
	tgt.target_id = &"a1_tea"
	tgt.marker_offset = Vector3(0, 0.3, 0)
	add_child(tgt)


## From now on it can be given.
func offer() -> void:
	if gone or !interaction_nodes.is_empty():
		return
	var i := load("res://framework/interaction/components/BasicInteraction.tscn").instantiate() as Node
	add_child(i)
	interaction_nodes.append(i)
	object_state_updated.emit(interaction_text)


func interact(_pic) -> void:
	if !gone:
		given.emit()


## Into [param who]'s hand.
func to(who: Survivor) -> void:
	if gone:
		return
	gone = true
	for c in get_children():
		if c is CollisionShape3D:
			c.set_deferred("disabled", true)
		elif c is ObjectiveTarget or c is InteractionComponent:
			c.queue_free()
	interaction_nodes.clear()
	var hand : Node3D = who.humanoid.visual.socket(&"hand_r") if who and is_instance_valid(who) and who.humanoid and who.humanoid.visual else null
	if hand == null:
		queue_free()
		return
	who.humanoid.play_action(&"interact")
	await get_tree().create_timer(0.35).timeout
	if !is_instance_valid(hand) or !is_inside_tree():
		return
	var from := bottle.global_transform
	remove_child(bottle)
	hand.add_child(bottle)
	bottle.global_transform = from
	create_tween().tween_property(bottle, "transform", IN_HAND, 0.3)
