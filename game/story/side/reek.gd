class_name Reek
extends Node
## WP-215 (side_tofu): an open box of stinky tofu in Zhen's hand, or a jar of it down his front. While it lasts no infected notices him of its own accord,
## by sight or by his steps ([Perception]); one that is after him already does not mind, and people only step back.

static var on := false

var left := 0.0
var _cloud : CPUParticles3D
var _box : Node3D


## [param sec] real seconds; [param box]: he carries it open before him.
static func start(tree: SceneTree, sec: float, box: bool) -> void:
	var p := StoryKit.player(tree)
	if p == null:
		return
	var r := p.get_node_or_null(^"Reek") as Reek
	if r == null:
		r = Reek.new()
		r.name = "Reek"
		p.add_child(r)
	r.left = maxf(r.left, sec)
	r._open(box)


static func of(tree: SceneTree) -> Reek:
	var p := StoryKit.player(tree)
	return p.get_node_or_null(^"Reek") as Reek if p else null


func _open(box: bool) -> void:
	on = true
	var cam := get_parent().get_node_or_null(^"Neck/Head/Eyes/Camera") as Node3D
	if box and cam and _box == null:
		_box = StreetKit.single("tofu_open", Color.WHITE, -0.3)
		cam.add_child(_box)
		_box.position = Vector3(0.30, -0.34, -0.52)
		_box.rotation = Vector3(0.1, 0.5, 0)
		for g in _box.find_children("*", "GeometryInstance3D", true, false) + [_box]:
			if g is GeometryInstance3D:
				(g as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if _cloud == null:
		_cloud = Steam.make(Vector3(0.25, 0.3, 0.25), 14, 0.5)
		_cloud.color = Color(0.46, 0.50, 0.22, 0.30)
		get_parent().add_child(_cloud)
		_cloud.position = Vector3(0, -0.2, 0)
		_cloud.emitting = true


func _process(delta: float) -> void:
	left -= delta
	if left <= 0.0:
		StoryKit.hint(get_tree(), "The smell has gone out of it.")
		queue_free()


func _exit_tree() -> void:
	on = false
	for n in [_box, _cloud]:
		if n and is_instance_valid(n):
			n.queue_free()
