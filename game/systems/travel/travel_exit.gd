class_name TravelExit
extends Node3D
## WP-063: a way out of a region on a road (D-128). Walk or drive into its box and the journey is offered:
## where to, how long on foot or by car, how risky. Built by the region that has it (Taipei's region
## script, New Taipei's landing). The way out is the node's local -x; the sign faces +x, at the player.
## - Closed while [member required_flag] is not set (story mode; free roam opens every road), or while the
##   destination region does not exist yet: [member locked_text] says why.
## - [member requires_vehicle]: refused on foot.
## - Declined: offered again only after the player leaves the box.

## Where the road goes (a RegionDefinition id) and where the player arrives there (a connector).
@export var destination : StringName
@export var arrival_connector : StringName
@export var route_title := ""
@export var sign_zh := ""
@export var sign_en := ""
## The box (local, centred on the node) the player or the player's car must enter.
@export var size := Vector3(8, 4, 30)
@export var hours_on_foot := 1.5
@export var hours_by_car := 0.5
## Chance of something happening on the way (0..1), before night and the car.
@export_range(0.0, 1.0) var risk := 0.3
@export var requires_vehicle := false
## Story gate (MissionManager flag); empty: always open.
@export var required_flag := ""
@export var locked_text := ""

var _inside := false
var _by_car := false
var _t := 0.0
var label : Label3D


func _ready() -> void:
	add_to_group(&"travel_exits")
	if sign_en != "":
		_sign()


func _physics_process(delta: float) -> void:
	_t += delta
	if _t < 0.25:
		return
	_t = 0.0
	var who := occupant()
	var inside := who != null
	# Refused on foot, he fetches the car parked in the box (WP-197): asked again, now that he drives.
	var by_car := inside and who.has_meta(&"in_vehicle") and is_instance_valid(who.get_meta(&"in_vehicle"))
	if by_car and !_by_car:
		_inside = false
	_by_car = by_car
	if inside and !_inside and Travel.current == null and DialogueBox.current(get_tree()) == null:
		Travel.offer(self)
	_inside = inside


## The player (on foot or driving) if inside the box, else null.
func occupant() -> Node3D:
	var p := get_tree().get_first_node_in_group(&"Player") as Node3D
	if p == null:
		return null
	var car = (p.get_meta(&"in_vehicle") if p.has_meta(&"in_vehicle") else null)
	var at : Vector3 = (car as Node3D).global_position if is_instance_valid(car) and car is Node3D else p.global_position
	var local := global_transform.affine_inverse() * at
	return p if AABB(-size * 0.5, size).has_point(local) else null


func is_story_locked() -> bool:
	if required_flag == "" or GameMode.is_free_roam():
		return false
	var mm := get_node_or_null(^"/root/MissionManager")
	return !(mm and mm.get_flag(required_flag, false))


func destination_exists() -> bool:
	return RegionManager.get_definition(destination) != null


## A green gantry across the road (Taiwan's road signs): two posts at the box's edges, a beam, the board over
## the middle of the road with the destination in Chinese and English, facing back along the road (+x).
func _sign() -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.08, 0.36, 0.2)
	var grey := StandardMaterial3D.new()
	grey.albedo_color = Color(0.45, 0.46, 0.47)
	grey.metallic = 0.5
	var top := 5.5   # the beam 7 m over the road (the node is 1.5 m above it)
	var x := size.x * 0.5 - 0.5
	for z in [-(size.z * 0.5 - 0.6), size.z * 0.5 - 0.6]:
		_part(Vector3(0.3, top + 1.5, 0.3), Vector3(x, (top + 1.5) * 0.5 - 1.5, z), grey)
	_part(Vector3(0.3, 0.4, size.z - 1.2), Vector3(x, top, 0.0), grey)
	var board_w := minf(7.0, size.z - 3.0)
	_part(Vector3(0.1, 2.0, board_w), Vector3(x + 0.2, top - 1.2, 0.0), m)   # against the beam's face (a 5 cm gap before; WP-193)
	label = Label3D.new()
	label.font = preload("res://assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf")
	label.text = sign_zh + "\n" + sign_en
	label.font_size = 96
	label.pixel_size = 0.0075
	label.modulate = Color(1, 1, 1)
	label.outline_size = 0
	label.double_sided = false
	label.shaded = false
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# (as large as the board takes: "To Taipei, Freeway 3" ran off a narrow one; WP-238)
	var text := label.font.get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_CENTER, -1, label.font_size) * label.pixel_size
	label.pixel_size *= minf(1.0, minf((board_w - 0.5) / maxf(text.x, 0.01), 1.8 / maxf(text.y, 0.01)))
	label.position = Vector3(x + 0.26, top - 1.2, 0.0)
	label.rotation.y = PI * 0.5   # faces local +x: back along the road, at the player coming out (who heads to -x)
	add_child(label)


func _part(sz: Vector3, at: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	bm.material = mat
	mi.mesh = bm
	mi.position = at
	add_child(mi)
