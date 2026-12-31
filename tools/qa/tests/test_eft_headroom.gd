extends "res://tools/qa/test_case.gd"
## WP-236 (KI-075): the player stands only where his whole body fits, not just the line above its middle.
## - Crouched beside something that hangs over a shoulder, and the key let go: he stays down, gets up where there is room, and walks off by himself.
## - On a ledge with the ceiling a few centimetres too low he crouches, and his eye keeps clear of it.
## - Under a ceiling that is high enough, by a wall, in a corner and in a doorway he stands as ever.

const BASE := Vector3(-300.0, 300.0, -300.0)

var p : EFTPlayer
var course : Node3D
var lane := 0


func _box(at: Vector3, size: Vector3) -> void:
	var b := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	cs.shape = BoxShape3D.new()
	(cs.shape as BoxShape3D).size = size
	b.add_child(cs)
	course.add_child(b)
	b.global_position = at


func _lane() -> Vector3:
	lane += 1
	return BASE + Vector3(lane * 8.0, 0, 0)


func _physics(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


## How far the standing body would be inside something solid, by trying it: true when it does not fit.
func _inside() -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(0.62, 1.52, 0.62)
	q.shape = b
	q.transform = p.global_transform
	q.collision_mask = 1
	q.exclude = [p.get_rid()]
	return !p.standing_collision_shape.disabled and !p.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


func _eye_clear() -> bool:
	var q := PhysicsPointQueryParameters3D.new()
	q.position = p.camera.global_position + Vector3(0, 0.03, 0)
	q.collision_mask = 1
	return p.get_world_3d().direct_space_state.intersect_point(q, 1).is_empty()


func _put(at: Vector3) -> void:
	place_player(p, at + Vector3(0, 0.82, 0), at + Vector3(0, 0.82, -5.0))
	p.velocity = Vector3.ZERO


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	EFTSave.autosave_on_region_change = false
	PopulationManager.default_auto_spawn = false
	CogitoSceneManager.start_new_game("res://game/world/regions/taipei/taipei_region.tscn")
	var region := await wait_for_scene("TaipeiRegion", 90.0)
	await frames(20)
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Infection", "Fatigue"]:
		p.get_node(n).enabled = false
	course = Node3D.new()
	region.add_child(course)
	_box(BASE + Vector3(60, -0.25, 0), Vector3(140, 0.5, 30))

	# Something hangs over a shoulder, not over the middle.
	var bad := []
	for d : Array in [[Vector3(0.65, 0, 0), "right"], [Vector3(-0.65, 0, 0), "left"], [Vector3(0, 0, -0.65), "before"], [Vector3(0, 0, 0.65), "behind"]]:
		var o := _lane()
		await _put_crouched(o)
		_box(o + (d[0] as Vector3) + Vector3(0, 1.30 + 0.5, 0), Vector3(1.0, 1.0, 1.0))
		await _physics(3)
		release("crouch")
		await _physics(60)
		if !p.is_crouching or _inside() or absf(p.global_position.x - o.x) > 0.1 or absf(p.global_position.z - o.z) > 0.1:
			bad.append([d[1], p.is_crouching, _inside(), (p.global_position - o).snapped(Vector3.ONE * 0.01)])
		# Where there is room he gets up again.
		_put(o + Vector3(0, 0, 4.0))
		await _physics(60)
		if p.is_crouching or p.standing_collision_shape.disabled:
			bad.append([d[1], "did not get up"])
	check(bad.is_empty(), "under something that hangs over one side of him he stays down, and gets up beside it (%s)" % [bad])

	# On a ledge whose ceiling is 7 cm too low, set down standing as the step-up does.
	var o := _lane()
	_box(o + Vector3(0, 0.2, 0), Vector3(3, 0.4, 3))
	_box(o + Vector3(0.96, 1.1, 0), Vector3(1.0, 1.4, 3))
	_box(o + Vector3(0.6, 0.4 + 1.53 + 0.5, 0), Vector3(1.0, 1.0, 3))
	_box(o + Vector3(-0.96, 1.5, 0), Vector3(1.0, 3.0, 3))          # (and a wall on the other side: he cannot be shoved out of it)
	_put(o + Vector3(0, 0.4, 0))
	await _physics(90)
	check(p.is_crouching and !_inside() and _eye_clear(), "on a ledge with too low a ceiling he crouches (crouching %s, inside %s, the eye clear %s)" % [p.is_crouching, _inside(), _eye_clear()])
	press("forward")
	await _physics(330)
	release("forward")
	await _physics(60)
	check(!p.is_crouching and p.global_position.z < o.z - 1.9, "and walks off it, and stands (z %.1f)" % (p.global_position.z - o.z))

	# Where he fits he stands.
	var down := []
	for w : Array in [["1.7 m ceiling", Vector3(0, 1.70 + 0.5, 0), Vector3(3, 1, 3)], ["wall", Vector3(0, 1.5, -0.5), Vector3(3, 3, 0.2)]]:
		o = _lane()
		_box(o + w[1], w[2])
		_put(o + Vector3(0, 0, 0.05))
		press("forward")
		var low := false
		for i in 60:
			await get_tree().physics_frame
			low = low or (i > 5 and p.is_crouching)
		release("forward")
		if low:
			down.append(w[0])
	o = _lane()   # a doorway 0.9 wide, 2.0 high
	_box(o + Vector3(-0.95, 1.5, -1.5), Vector3(1.0, 3, 0.2))
	_box(o + Vector3(0.95, 1.5, -1.5), Vector3(1.0, 3, 0.2))
	_box(o + Vector3(0, 2.5, -1.5), Vector3(1.0, 1.0, 0.2))
	_put(o)
	press("forward")
	var stooped := false
	for i in 120:
		await get_tree().physics_frame
		stooped = stooped or (i > 5 and p.is_crouching)
	release("forward")
	check(down.is_empty() and !stooped and p.global_position.z < o.z - 2.0, "under 1.7 m, against a wall and through a doorway he stands as ever (%s, stooped %s, z %.1f)" % [down, stooped, p.global_position.z - o.z])


func _put_crouched(at: Vector3) -> void:
	_put(at)
	press("crouch")
	await _physics(40)
