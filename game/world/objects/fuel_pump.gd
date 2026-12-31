class_name FuelPump
extends StaticBody3D
## A roadside fuel pump (WP-058 stage 1, D-160), worked by hand (no power): petrol and diesel from the tanks
## under the forecourt, until they run dry.
## - A vehicle within [constant REACH] m with room in its tank: interacting fills it from the tank of its fuel.
## - Otherwise: a can of the first fuel Zhen carries none of (a fuel can, 5 L; a diesel can, 20 L).
## - What is left in each tank is saved with the scene (save_object_state).
## Built in code: the island, the pump, the hose, a "FUEL" sign.

signal object_state_updated(interaction_text: String)

const REACH := 9.0
const CAN := {&"petrol": [&"fuel_can", 5.0], &"diesel": [&"diesel_can", 20.0]}

## Litres left in each tank.
@export var petrol := 80.0
@export var diesel := 80.0
var interaction_text := "Fuel pump"
var interaction_nodes : Array[Node] = []
var _t := 0.0


## Builds a pump named [param pump_name] under [param parent] at [param at], turned [param yaw].
static func place(parent: Node, pump_name: String, at: Vector3, yaw: float, petrol_l := 80.0, diesel_l := 80.0) -> FuelPump:
	var fp := FuelPump.new()
	fp.name = pump_name
	fp.petrol = petrol_l
	fp.diesel = diesel_l
	fp.position = at
	fp.rotation.y = yaw
	parent.add_child(fp)
	return fp


func _ready() -> void:
	add_to_group("interactable")
	add_to_group("save_object_state")
	_build()
	var bi : Node = load("res://framework/interaction/components/BasicInteraction.tscn").instantiate()
	add_child(bi)
	interaction_nodes.append(bi)
	_sync()


func _build() -> void:
	add_child(StreetKit.single("pump_petrol", Color.WHITE, 0.5))
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.6, 1.85, 0.9)   # its faces to the lanes on both sides of the island
	cs.shape = bs
	cs.position = Vector3(0, 0.925 + 0.1, 0)
	add_child(cs)
	var base := CollisionShape3D.new()
	var bb := BoxShape3D.new()
	bb.size = Vector3(1.4, 0.2, 3.2)
	base.shape = bb
	base.position = Vector3(0, 0.1, 0)
	add_child(base)


func _process(delta: float) -> void:
	_t -= delta
	if _t <= 0.0:
		_t = 0.5
		_sync()


## The nearest vehicle with room in its tank and this pump holding its fuel, or null.
func vehicle() -> DrivableCar:
	var best : DrivableCar = null
	var d := REACH
	for c in get_tree().get_nodes_in_group(&"interactable"):
		if c is DrivableCar and !(c as DrivableCar).stowed:
			var car := c as DrivableCar
			var dd := car.global_position.distance_to(global_position)
			if dd < d and car.tank() - car.fuel >= 0.5 and left(car.fuel_kind()) >= 0.5:
				best = car
				d = dd
	return best


func left(kind: StringName) -> float:
	return petrol if kind == &"petrol" else diesel


func _take(kind: StringName, litres: float) -> float:
	var got := minf(litres, left(kind))
	if kind == &"petrol":
		petrol -= got
	else:
		diesel -= got
	return got


## The can this pump would fill for Zhen now ([item id, litres, fuel]), or [] if none.
func can_to_fill() -> Array:
	for kind in [&"petrol", &"diesel"]:
		var c : Array = CAN[kind]
		if left(kind) >= float(c[1]) and StoryKit.count(get_tree(), c[0]) == 0:
			return [c[0], c[1], kind]
	return []


func _sync() -> void:
	var t := "Fuel pump (dry)"
	if vehicle():
		t = "Fill the tank (hand pump)"
	elif !can_to_fill().is_empty():
		t = "Fill a %s" % ("fuel can" if can_to_fill()[2] == &"petrol" else "diesel can")
	elif petrol >= 0.5 or diesel >= 0.5:
		t = "Fuel pump"
	if t != interaction_text:
		interaction_text = t
		object_state_updated.emit(interaction_text)


func interact(_pic) -> void:
	var car := vehicle()
	if car:
		var want := car.tank() - car.fuel
		var put := car.add_fuel(_take(car.fuel_kind(), want))
		StoryKit.hint(get_tree(), "You work the hand pump. The tank takes %d L: %s." % [roundi(put), car.gauge_text()])
	else:
		var c := can_to_fill()
		if !c.is_empty():
			_take(c[2], float(c[1]))
			StoryKit.give(get_tree(), c[0], 1)
			StoryKit.hint(get_tree(), "You work the hand pump and fill a %s." % ("fuel can" if c[2] == &"petrol" else "diesel can"))
		elif petrol < 0.5 and diesel < 0.5:
			StoryKit.hint(get_tree(), "The pump sucks air. The tanks under the forecourt are dry.")
		else:
			StoryKit.hint(get_tree(), "You already carry what you can fill here. Bring a vehicle up to the pump.")
	_sync()


func save() -> Dictionary:
	return {"node_path": get_path(), "pos_x": position.x, "pos_y": position.y, "pos_z": position.z,
		"rot_x": rotation.x, "rot_y": rotation.y, "rot_z": rotation.z, "petrol": petrol, "diesel": diesel}


func set_state() -> void:
	_sync()
