class_name RouteMap
extends StaticBody3D
## A map to travel by (WP-118 stage 2, D-163): F offers fast travel to the other claimed outposts and the
## safehouse (OutpostTravel). Its prompt is empty while there is nowhere to go. [member size] is its box (it is
## drawn only if [member drawn]: the safehouse's whiteboard draws itself).

signal object_state_updated(interaction_text: String)

var size := Vector3(0.4, 0.04, 0.3)
var drawn := true
var interaction_text := ""
var interaction_nodes : Array[Node] = []
## A second action on the same board (F, interact2): the safehouse's household (WP-195: the household board stood
## behind this one, so its menu could not be reached). Set by its owner, with alt_action.
var alt_text := ""
var alt_action : Callable
var _t := 0.0


func _ready() -> void:
	add_to_group("interactable")
	add_to_group(&"route_map")
	collision_layer = 3
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size + Vector3(0.1, 0.2, 0.1)
	cs.shape = bs
	add_child(cs)
	if drawn:
		var mi := StreetKit.single("map_spread", Color.WHITE, -0.3)   # a road map, unfolded
		mi.rotation.y = PI * 0.5
		add_child(mi)
	var bi : Node = load("res://framework/interaction/components/BasicInteraction.tscn").instantiate()
	add_child(bi)
	interaction_nodes.append(bi)
	_sync()


func _process(delta: float) -> void:
	_t -= delta
	if _t <= 0.0:
		_t = 1.0
		_sync()


func _sync() -> void:
	var t := "Travel (outposts, safehouse)" if visible and !OutpostTravel.destinations(get_tree(), self).is_empty() else ""
	if t != interaction_text:
		interaction_text = t
		for n in interaction_nodes:
			n.is_disabled = t == ""
		object_state_updated.emit(interaction_text)


## Adds the second action (the safehouse whiteboard is the route map and the household board).
func add_alt(text: String, action: Callable) -> void:
	alt_text = text
	alt_action = action
	var alt := AltInteraction.new()
	alt.name = "AltInteraction"
	add_child(alt)
	interaction_nodes.append(alt)


func interact_alt(pic) -> void:
	if alt_action.is_valid():
		alt_action.call(pic)


func interact(_pic) -> void:
	if interaction_text != "":
		OutpostTravel.offer(self)
