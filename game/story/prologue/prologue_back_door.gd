extends StaticBody3D
## The FamiWay's back door in the prologue (WP-071): home, once the store is shut. Locked by Zhen during the shift (WP-258), it opens from the inside all the same.

signal object_state_updated(interaction_text: String)

var interaction_text := "Back door: go home"
var interaction_nodes : Array[Node] = []


func _ready() -> void:
	add_to_group("interactable")
	add_child(load("res://framework/interaction/components/BasicInteraction.tscn").instantiate())
	for c in get_children():
		if c is InteractionComponent:
			interaction_nodes.append(c)
	object_state_updated.emit(interaction_text)


func say(text: String) -> void:
	interaction_text = text
	object_state_updated.emit(text)


## WP-213: it falls shut behind those who have gone.
func slam() -> void:
	var a := AudioStreamPlayer3D.new()
	a.bus = &"World"
	a.stream = load("res://assets/Audio/Taiwan/steel_door_slam_0.ogg")
	a.unit_size = 7.0
	add_child(a)
	a.play()
	a.finished.connect(a.queue_free)


func interact(pic) -> void:
	var pro := get_tree().current_scene as FamiWayPrologue
	if pro:
		pro.on_back_door(pic)
