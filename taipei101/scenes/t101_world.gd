@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name T101World
extends WorldRoot
## Root of the Taipei 101 level. Builds nothing itself: the parts are separate scenes
## (lighting, exterior, site, interiors, elevators). Configures the player for a 500 m world.

## Far clip for every player camera (the tower is visible from kilometres away).
@export var camera_far := 9000.0
## Abandoned-city state (Escape from Taiwan): no pedestrians or moving traffic, flashing amber signals,
## few street lights and lit windows, tower floodlighting and crown off. The showcase keeps it off.
## Parts read it through [method outbreak_for].
@export var outbreak := false


## True when [param node] belongs to a T101World with [member outbreak] on.
static func outbreak_for(node: Node) -> bool:
	var n := node
	while n:
		if n is T101World:
			return (n as T101World).outbreak
		n = n.get_parent()
	return false


func _ready() -> void:
	super()
	var player := get_player() as PlayerController
	if player:
		_configure_player.call_deferred(player)
	if show_controls_card:
		_show_controls()


## The tower demo's controls card. The game's Taipei turns it off (WP-193): for 12 s after every arrival it
## listed developer keys (time of day, the lift skip) over the hints and the objective in the top-left corner.
var show_controls_card := true


## Short controls card at the start of the level (fades out).
func _show_controls() -> void:
	var layer := CanvasLayer.new()
	layer.name = "T101Controls"
	layer.layer = 5
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(24, 24)
	panel.modulate = Color(1, 1, 1, 0.92)
	layer.add_child(panel)
	var label := Label.new()
	var k := InputLabels.key
	label.text = "TAIPEI 101\n%s  interact (lift buttons)\n%s  camera: first person / orbit / shoulder\n%s  time of day     %s  day-night cycle\n%s  fast-forward a lift ride" % [k.call(&"interact"), k.call(&"camera_toggle"), k.call(&"t101_time_next"), k.call(&"t101_time_cycle"), k.call(&"t101_skip")]
	panel.add_child(label)
	var tw := create_tween()
	tw.tween_interval(12.0)
	tw.tween_property(panel, "modulate:a", 0.0, 2.0)
	tw.tween_callback(layer.queue_free)


func _configure_player(player: PlayerController) -> void:
	player.camera.far = camera_far
	var tp := player.get_node_or_null("Neck/Head/ThirdPersonArm/ThirdPersonCamera") as Camera3D
	if tp:
		tp.far = camera_far
	# Lift cabs are on their own layer: solid for the player and cameras, but not a "moving platform"
	# (T101Elevator carries riders itself, which stays stable at 16.8 m/s).
	var lift_bit := PhysicsLayers.bit(T101Elevator.LIFT_LAYER)
	player.collision_mask |= lift_bit
	player.platform_floor_layers &= ~lift_bit
	for arm in player.find_children("*", "SpringArm3D", true, false):
		(arm as SpringArm3D).collision_mask |= lift_bit
	var cc := player.get_node_or_null("CameraController") as PlayerCameraController
	if cc:
		cc.enabled_modes = [PlayerCameraController.CameraMode.FIRST_PERSON, PlayerCameraController.CameraMode.ORBIT,
			PlayerCameraController.CameraMode.THIRD_PERSON]
