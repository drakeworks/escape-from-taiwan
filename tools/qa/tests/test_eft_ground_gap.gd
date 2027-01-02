extends "res://tools/qa/test_case.gd"
## 0280 (KI-131): the walkable ground is baked in pieces here and there that do not touch. An infected at the edge of one, with the one it is after
## in full sight a few metres on, stood there for good. Now it goes straight on if the way is clear and there is ground all along; past a post with a
## step aside; not through a wall and not over a drop.

const AT := Vector3(0, 0, 0)
var _home : Node3D


func _box(size: Vector3, at: Vector3) -> StaticBody3D:
	var b := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	b.add_child(cs)
	_home.add_child(b)
	b.global_position = at
	return b


func _ground(x0: float, x1: float) -> void:
	var m := NavigationMesh.new()
	m.vertices = PackedVector3Array([Vector3(x0, 0.3, -5), Vector3(x1, 0.3, -5), Vector3(x1, 0.3, 5), Vector3(x0, 0.3, 5)])
	m.add_polygon(PackedInt32Array([0, 1, 2, 3]))
	var r := NavigationRegion3D.new()
	r.navigation_mesh = m
	_home.add_child(r)


func _walk(x: float) -> AIAgent:
	var a := (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
	_home.add_child(a)
	a.global_position = Vector3(x, 0.05, 0)
	a.perception.set_physics_process(false)
	a.state_machine.process_mode = Node.PROCESS_MODE_DISABLED
	a.state_machine.set_physics_process(false)
	await frames(5)
	return a


func run() -> void:
	_home = Node3D.new()
	add_child(_home)
	_box(Vector3(40, 1, 12), Vector3(0, -0.5, 0))
	_ground(-12, -2)
	_ground(2, 12)
	await frames(10)
	var goal := Vector3(5, 0, 0)
	for what: String in ["nothing", "a post", "a wall"]:
		var thing : StaticBody3D = null
		if what == "a post":
			thing = _box(Vector3(0.16, 3, 0.16), Vector3(0, 1.5, 0))
		elif what == "a wall":
			thing = _box(Vector3(0.3, 3, 12), Vector3(0, 1.5, 0))
		await frames(3)
		var a : AIAgent = await _walk(-8.0)
		var t := 0.0
		while t < 25.0 and a.global_position.x < 4.0:
			a.move_to(goal)
			await seconds(0.25)
			t += 0.25
		if what == "a wall":
			check(a.global_position.x < -0.1 and a.straight_on == 0, "a wall between: it stays on its side (x %.1f, tried %d times)" % [a.global_position.x, a.straight_on])
		else:
			check(a.global_position.x >= 4.0, "over the gap with %s in the way, in %.1f s (x %.1f)" % [what, t, a.global_position.x])
		a.queue_free()
		if thing:
			thing.queue_free()
		await frames(3)
	# No ground between: not over the edge.
	for c in _home.get_children():
		if c is StaticBody3D:
			c.queue_free()
	_box(Vector3(14, 1, 12), Vector3(-8, -0.5, 0))
	_box(Vector3(14, 1, 12), Vector3(8, -0.5, 0))
	await frames(5)
	var b : AIAgent = await _walk(-8.0)
	for k in 32:
		b.move_to(goal)
		await seconds(0.25)
	check(b.global_position.x < 0.0 and b.global_position.y > -0.5, "a hole between: it stays on its side (%s)" % b.global_position.snapped(Vector3.ONE * 0.1))
