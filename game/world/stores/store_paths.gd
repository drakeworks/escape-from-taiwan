class_name StorePaths
extends RefCounted
## The ways in a shop that the baked navigation leaves out (WP-247, KI-122): behind the counter (1.05 m wide) and through the staff door
## (1.2 m, a rack standing right behind it in the smaller shops). The path grid keeps half a metre from every wall, so nothing is left of them, and
## whoever stood behind the till or in the back room could never be reached: the infected stopped at the counter, and people told to run to the back
## room stopped in front of its door.
## Two strips of walkable floor, behind the counter and along the back room's wall, joined to the floor at both their ends.

const HALF := 0.14      # of a strip's width: wider than a cell of the grid, narrow enough to keep a body off the counter
const Y := 0.1


static func add(store: StoreInstance) -> void:
	var r : Rect2 = store.areas[&"counter"]
	var x := r.end.x - 0.45 - StoreBuilder.STAFF_GAP * 0.5
	var front := r.end.y - 0.35
	var back := r.position.y - 0.25
	_strip(store, "BehindCounter", Rect2(x - HALF, back, HALF * 2.0, front - back))
	_link(store, "CounterBack", Vector2(x, back + 0.1), Vector2(r.position.x - 0.1, back - 0.45))
	_link(store, "CounterFront", Vector2(x, front - 0.1), Vector2(x - 0.45, front + 0.95))
	var door := StoreBuilder.staff_door_x(store.layout.width * 0.5) - 0.05
	var wall := -(store.layout.depth - store.layout.back_room_depth)
	_strip(store, "BehindStaffDoor", Rect2(door - 1.2, wall - 0.55 - HALF, 1.3, HALF * 2.0))
	_link(store, "StaffDoor", Vector2(door, wall + 1.15), Vector2(door, wall - 0.55))
	_link(store, "PastTheRack", Vector2(door - 1.1, wall - 0.55), Vector2(door - 1.15, wall - 1.5))
	# The doors of a shop that is open are shut when the map is made, and they open for whoever comes.
	if store.power_on:
		_link(store, "Doors", Vector2(store.layout.door_x, 0.9), Vector2(store.layout.door_x, -0.9))


static func _strip(store: StoreInstance, n: String, r: Rect2) -> void:
	var mesh := NavigationMesh.new()
	mesh.cell_size = 0.25
	mesh.cell_height = 0.25
	mesh.vertices = PackedVector3Array([Vector3(r.position.x, Y, r.position.y), Vector3(r.end.x, Y, r.position.y), Vector3(r.end.x, Y, r.end.y), Vector3(r.position.x, Y, r.end.y)])
	mesh.add_polygon(PackedInt32Array([0, 1, 2, 3]))
	var strip := NavigationRegion3D.new()
	strip.name = n
	strip.navigation_mesh = mesh
	store.add_child(strip)


static func _link(store: StoreInstance, n: String, a: Vector2, b: Vector2) -> void:
	var l := NavigationLink3D.new()
	l.name = n
	l.start_position = Vector3(a.x, Y, a.y)
	l.end_position = Vector3(b.x, Y, b.y)
	store.add_child(l)
