class_name InteriorKit
extends RefCounted
## Shared helpers for building interiors (WP-034): axis-aligned walls with openings, COGITO doors with
## custom leaves, stair flights (visible steps, ramp collision), prefab loot containers.

## Survival doors (WP-010): barricades, forcing, breakable; same COGITO door underneath.
const DOOR_SCENE := "res://game/world/objects/survival_door.tscn"
const CONTAINERS := "res://game/world/objects/containers/%s.tscn"


## A wall from [param a] to [param b] (axis-aligned, XZ) between heights y0..y1, with openings
## [[start, end, height], ...] measured along the wall from [param a].
## Full-height walls stop this far under the next level (WP-140): their tops end inside the slab above
## instead of in the plane of its floor, where they flickered through it.
const TOP_GAP := 0.03


static func wall(kit: MeshKit, key: String, a: Vector2, b: Vector2, y0: float, y1: float, thickness := 0.12, openings: Array = []) -> void:
	var along_x := absf(b.x - a.x) > absf(b.y - a.y)
	var length := (b - a).length()
	var dir := (b - a) / maxf(length, 0.0001)
	var ops := openings.duplicate()
	ops.sort_custom(func(p, q): return p[0] < q[0])
	var cursor := 0.0
	var segs := []
	if kit.log_boxes:   # doorways for the layout audit (WP-136)
		for o in ops:
			var m0 := a + dir * float(o[0])
			var m1 := a + dir * float(o[1])
			var ob := AABB(Vector3(m0.x, y0, m0.y), Vector3.ZERO).expand(Vector3(m1.x, y0 + float(o[2]), m1.y))
			var g := Vector3(0.0 if along_x else thickness * 0.5, 0.0, thickness * 0.5 if along_x else 0.0)
			ob = AABB(ob.position - g, ob.size + g * 2.0)
			kit.box_log.append(["opening", ob])
	for o in ops:
		segs.append([cursor, o[0], y0, y1])
		segs.append([o[0], o[1], y0 + o[2], y1])
		cursor = o[1]
	segs.append([cursor, length, y0, y1])
	for s in segs:
		var t0 : float = s[0]
		var t1 : float = s[1]
		var h0 : float = s[2]
		var h1 : float = s[3]
		if t1 - t0 < 0.01 or h1 - h0 < 0.01:
			continue
		var mid := a + dir * (t0 + t1) * 0.5
		var size := Vector3(t1 - t0, h1 - h0, thickness) if along_x else Vector3(thickness, h1 - h0, t1 - t0)
		var tag := kit.log_tag
		kit.log_tag = "wall"
		kit.box(key, Vector3(mid.x, (h0 + h1) * 0.5, mid.y), size)
		kit.log_tag = tag


## An inside window pane (a thin box on a facade's inner face) trimmed clear of the partition walls
## already built in [param walls] (InteriorKit.wall boxes, logged): where a partition meets the facade
## behind the pane, only the larger part of the pane is kept, so no pane shows on both sides of a wall
## (WP-136). Panes shorter than 0.4 m are dropped.
## Returns from where to where along the wall it now runs (zero: no pane).
static func pane(kit: MeshKit, walls: MeshKit, key: String, center: Vector3, size: Vector3) -> Vector2:
	var thin_x := size.x < size.z
	var lo := (center.z if thin_x else center.x) - (size.z if thin_x else size.x) * 0.5
	var hi := lo + (size.z if thin_x else size.x)
	var plane_lo := (center.x if thin_x else center.z) - (size.x if thin_x else size.z) * 0.5
	var plane_hi := plane_lo + (size.x if thin_x else size.z)
	for e in walls.box_log:
		if e[0] != "wall":
			continue
		var w : AABB = e[1]
		if w.end.y <= center.y - size.y * 0.5 or w.position.y >= center.y + size.y * 0.5:
			continue
		var wl := w.position.x if thin_x else w.position.z     # across the pane's plane
		var wh := w.end.x if thin_x else w.end.z
		if !(wl < plane_lo - 0.003 and wh > plane_hi + 0.003):
			continue
		var a0 := w.position.z if thin_x else w.position.x      # along the pane
		var a1 := w.end.z if thin_x else w.end.x
		if a1 <= lo or a0 >= hi:
			continue
		if a0 - lo >= hi - a1:
			hi = a0 - 0.01
		else:
			lo = a1 + 0.01
	if hi - lo < 0.4:
		return Vector2.ZERO
	var c := center
	var s := size
	if thin_x:
		c.z = (lo + hi) * 0.5
		s.z = hi - lo
	else:
		c.x = (lo + hi) * 0.5
		s.x = hi - lo
	kit.box(key, c, s)
	return Vector2(lo, hi)


## A COGITO door (Cogito_Door) with its own leaf mesh. The leaf runs along local +Z from the hinge.
## [param closed_deg]/[param open_deg]: absolute yaw. Returns the door node (add it to the tree yourself).
static func door(hinge: Vector3, width: float, height: float, closed_deg: float, open_deg: float, mat: Material, locked := false, key_item: Resource = null, key_hint := "") -> Node3D:
	var d := (load(DOOR_SCENE) as PackedScene).instantiate() as Node3D
	for c in d.get_children():
		if c is MeshInstance3D:
			d.remove_child(c)
			c.queue_free()
		elif c is CollisionShape3D:
			var bs := BoxShape3D.new()
			bs.size = Vector3(0.05, height - 0.02, width - 0.04)
			c.shape = bs
			c.position = Vector3(0, height * 0.5, width * 0.5)
	var k := MeshKit.new()
	k.set_material("leaf", mat)
	k.box("leaf", Vector3(0, height * 0.5, width * 0.5), Vector3(0.045, height - 0.02, width - 0.04))
	var mi := MeshInstance3D.new()
	mi.mesh = k.commit()
	d.add_child(mi)
	d.position = hinge
	d.rotation_degrees.y = closed_deg
	d.closed_rotation_deg = closed_deg
	d.open_rotation_deg = open_deg
	d.is_locked = locked
	d.key = key_item
	if key_hint != "":
		d.key_hint = key_hint
	# Opening and closing are heard (WP-017).
	NoiseSource.attach(d, &"door_state_changed", 8.0, 0.4, NoiseEvent.Type.DOOR)
	return d


## [param d] is a house's iron door: it slams, and its lock goes over three times (WP-217, the owner's sounds).
static func iron(d: Node3D, second := false) -> void:
	d.close_sound = load("res://assets/Audio/Taiwan/steel_door_slam_%d.ogg" % int(second))
	d.unlock_sound = load("res://assets/Audio/Taiwan/steel_door_lock.ogg")


## A stair flight: visible steps in [param visual] and a ramp collider under them (players and the
## navmesh walk the ramp). From [param a] (bottom, floor level) to [param b] (top) along X or Z.
static func flight(parent: Node3D, visual: MeshKit, key: String, a: Vector3, b: Vector3, width: float, steps := 9) -> void:
	var run := Vector2(b.x - a.x, b.z - a.z)
	var length := run.length()
	var rise := b.y - a.y
	var dir := Vector3(run.x, 0, run.y) / length
	var side := Vector3(-dir.z, 0, dir.x)
	for i in steps:
		var t0 := float(i) / steps
		var h := rise * (i + 1) / steps
		var c := a + dir * length * (t0 + 0.5 / steps)
		visual.box(key, Vector3(c.x, a.y + h * 0.5, c.z), Vector3(width, h, length / steps) if absf(dir.z) > 0.5 else Vector3(length / steps, h, width))
	var body := StaticBody3D.new()
	body.name = "Ramp"
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	var slope := Vector3(b.x - a.x, rise, b.z - a.z)
	bs.size = Vector3(width, 0.2, slope.length())
	cs.shape = bs
	body.add_child(cs)
	var fwd := slope.normalized()
	var up := side.cross(fwd).normalized()
	if up.y < 0:
		up = -up
	var basis := Basis(up.cross(fwd).normalized(), up, fwd)  # x = y × z keeps it right-handed
	body.transform = Transform3D(basis, (a + b) * 0.5 - up * 0.1)
	parent.add_child(body)


## A WP-015 container prefab as furniture-loot. Front faces [param facing] (world XZ direction).
static func container(parent: Node3D, prefab: String, pos: Vector3, facing: Vector3, id: String, table: LootTable = null, label := "", guaranteed: Array[StringName] = []) -> LootContainer:
	var c := (load(CONTAINERS % prefab) as PackedScene).instantiate() as LootContainer
	c.container_id = id
	if table:
		c.loot_table = table
	if label != "":
		c.inventory_name = label
	c.guaranteed_items = guaranteed
	c.position = pos
	c.rotation.y = atan2(facing.x, facing.z)
	c.name = id.replace("/", "_")
	parent.add_child(c)
	return c
