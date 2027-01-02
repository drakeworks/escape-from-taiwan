extends "res://tools/qa/tests/test_eft_region_routes.gd"
## QA_TIMEOUT: 4500
## The movement sweep, the player's part (WP-196, D-268). The route tests walk set paths; this lets the player's own
## body loose. In each region it spreads out from places a player legitimately stands (the arrivals, the sites'
## starts, the stores): from a spot already reached it turns some way, sprints, jumps, vaults or climbs, and every new
## spot it lands on joins the list. The body is the real PlayerController, its own physics step called directly many
## times a frame (the world stands still meanwhile), so a minute of machine time is about an hour of walking.
## It reports:
## - fell: the body dropped below the world;
## - outside: it stood outside the region's WorldEdge (without one, its map grown by OUTSIDE m);
## - door: a doorway, its door open, that cannot be walked through both ways;
## - sunk: it stands with the floor above its feet;
## - trap: it got somewhere it cannot leave: TRAP_TRIES ways out tried, walking, jumping and vaulting, none leads
##   back to where the rest is reached from;
## - camera: the eye came within the near plane's reach of something solid (the player would see through it).
## Findings are grouped by place (GROUP m) and written to /tmp/movement_sweep/<region>.json with the way in: the spot,
## the heading and the action that led there.
## Doors are opened first, as in the route tests; the player is on no physics layer, so exits and triggers stay quiet.
## Options: SWEEP_REGIONS=taipei,tamsui; MOVE_SECONDS=<machine seconds per region>; MOVE_SEED=<n>; MOVE_AT=x,y,z (start
## there only); MOVE_PLANT=1: the self-check (_plant's six faults, in Songshan): each must be found.

const CELL := Vector3(3.0, 2.0, 3.0)
const BURST := 75                 # physics steps in one try (1.25 s: about 9 m at a sprint)
const STEP := 1.0 / 60.0
const FLOOR_BELOW := 25.0         # below the lowest start by this much: out of the world
const OUTSIDE := 8.0   # (Songshan's hoarding stands 4 m beyond its map)
const TRAP_TRIES := 48
const FREE := 4.5                 # this far from where it stood: not in a pocket
const POCKET_TRIES := 30
const GROUP := 6.0
const OUT := "/tmp/movement_sweep"
const TOWER := T101Spec.PLAYABLE_FLOORS

## Places known and accepted: [region, centre, radius, why].
const KNOWN := []

var rng := RandomNumberGenerator.new()
var p : PlayerController
var vault : EFTVault
var space : PhysicsDirectSpaceState3D
var rays : Array = []
var cells := {}        # cell key -> {pos, tries, from (cell key), how}
var keys : Array = []  # the cell keys, for picking
var edges := {}        # cell key -> {cell key: true}
var seeds := {}        # cell keys the body started from
var found := []        # {kind, pos, from, heading, act}
var fine := {}         # Vector3i (1 m) -> the first position there: tested for pockets
var free := {}         # the ones the body has been seen to leave
var edge : WorldEdge
var saved := {}
var stay := Vector2(-INF, INF)   # the heights the body may explore (a storey of the tower)
var outs := {}                   # spots from which it walked out of them, down a stair: a way out, not a trap (0260)
var still_home := false
var again := false     # a fall is being tried a second time
var steps_run := 0
var home := Vector3.ZERO    # where the body stands while the engine has its frames
var paused := 0
var t_step := 0
var t_plan := 0
var t_cam := 0
var slow := []
var low := 0.0         # below this the body has left the world
var rect := Rect2()
var _near : BoxShape3D
var _cam_q : PhysicsShapeQueryParameters3D


func _key(at: Vector3) -> Vector3i:
	return Vector3i((at / CELL).floor())


func _note(kind: String, at: Vector3, from: Vector3, heading: float, act: String, extra := "") -> void:
	for f in found:
		if f.kind == kind and f.pos.distance_to(at) < GROUP:
			f.count += 1
			return
	found.append({"kind": kind, "pos": at, "from": from, "heading": snappedf(rad_to_deg(heading), 1.0), "act": act, "count": 1, "extra": extra})


## One physics step of the player's own code.
func _step() -> void:
	if p.is_movement_paused or p.is_dead or p.on_ladder:
		paused += 1
		if paused == 1:
			print("MOVE   not free to move: paused %s, dead %s, ladder %s at %s" % [p.is_movement_paused, p.is_dead, p.on_ladder, p.global_position])
		p.is_movement_paused = false
		p.is_dead = false
		p.on_ladder = false
	p.jump_timer.stop()
	if p.stamina_attribute:
		p.stamina_attribute.value_current = p.stamina_attribute.value_max
	for r in rays:
		r.force_raycast_update()
	var u := Time.get_ticks_usec()
	p._physics_process(STEP)
	var d := Time.get_ticks_usec() - u
	t_step += d
	if d > 20000 and slow.size() < 12:
		slow.append("%d ms at %s" % [d / 1000, p.global_position.snapped(Vector3.ONE)])
	steps_run += 1


func _stand(at: Vector3) -> void:
	p.global_position = at
	p.velocity = Vector3.ZERO
	p.direction = Vector3.ZERO
	p._was_on_floor = true
	p.is_crouching = false
	p.head.position.y = 0.0


## Lets the engine have its frame with the body where it last was. (A body found somewhere else at the next tick is
## swept across the whole way by the physics server, and its tests then look at half the city.)
func _yield() -> void:
	_stand(home)
	p.rotation.y = 0.0
	await get_tree().physics_frame
	if doubts.is_empty() or checking:
		return
	# Found in something far from home, where the parked cars and scooters are not solid yet (CityFabric puts them up 88 m ahead of the player, KI-081):
	# the same walk once more, with the street there.
	checking = true
	var was := home
	for d : Array in doubts.slice(0, 6):
		await _move_home(d[0])
		_stand(d[0])
		if p.test_move(p.global_transform, Vector3(0, 0.02, 0)):
			continue   # nobody can stand where that walk began
		sure = true
		_burst(d[0], d[1], d[2])
		sure = false
	doubts.clear()
	await _move_home(was)
	checking = false


var doubts := []        # [from, heading, how]
var checking := false
var sure := false


## Moves the home (what is streamed goes by where the player is) and lets the world catch up.
func _move_home(to: Vector3) -> void:
	home = to
	for f in get_tree().root.find_children("CityFabric", "", true, false):
		f.settle(to)   # the streets round it solid before it walks there: whoever comes on foot finds them so 88 m ahead
	for i in 4:
		await _yield()


## What the camera's near plane touches (layer 1), "" for nothing.
func _camera_hit() -> String:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return ""
	_cam_q.transform = Transform3D(cam.global_basis.orthonormalized(), cam.global_position - cam.global_basis.z.normalized() * _near.size.z * 0.5)
	var hits := space.intersect_shape(_cam_q, 1)
	return "" if hits.is_empty() else String((hits[0].collider as Node).name)


var _sunk_by := 0.0
var _ray : PhysicsRayQueryParameters3D
## Whether the body stands in the ground: a floor well above its feet, inside it.
func _sunk(at: Vector3) -> bool:
	if _ray == null:
		_ray = PhysicsRayQueryParameters3D.new()
		_ray.collision_mask = 1
	_ray.from = at + Vector3(0, 0.75, 0)
	_ray.to = at - Vector3(0, 0.76, 0)
	var h := space.intersect_ray(_ray)
	if h.is_empty() or (h.normal as Vector3).y < 0.7:
		return false
	_sunk_by = h.position.y - (at.y - 0.8)
	return true


## A spot reached: joins the list. Returns its key.
func _reach(at: Vector3, from_key: Vector3i, how: String) -> Vector3i:
	var m := Vector3i(at.floor())
	if !fine.has(m):
		fine[m] = at
	var k := _key(at)
	if !cells.has(k):
		cells[k] = {"pos": at, "tries": 0, "from": from_key, "how": how}
		keys.append(k)
	if from_key != k:
		if !edges.has(from_key):
			edges[from_key] = {}
		edges[from_key][k] = true
	return k


## From a reached spot: turn to [param yaw] and go for BURST steps. Returns how far it got (m).
func _burst(start: Vector3, yaw: float, act: String, until := INF) -> float:
	_stand(start)
	p.rotation.y = yaw
	var k := _key(start)
	Input.action_press(&"forward")
	Input.action_press(&"sprint")
	var air := 0
	var far := 0.0
	var vaults := 0
	var passed := []   # the spots on the way: one left FREE m behind is no pocket
	for i in BURST + 900:   # on past the burst only while in the air
		if i >= BURST and p.is_on_floor():
			break
		if i == BURST:
			Input.action_release(&"forward")
			Input.action_release(&"sprint")
		var hop : bool = act != "walk" and i % 24 == 6 and p.is_on_floor() and i < BURST
		if hop:
			# The jump key: a vault or a climb if one fits (its landing, at once), else the jump.
			var u := Time.get_ticks_usec()
			var plan := vault.plan_ahead() if vaults < 3 else {}
			t_plan += Time.get_ticks_usec() - u
			if !plan.is_empty() and !(plan.path as Array).is_empty():
				p.global_position = (plan.path as Array)[-1]
				p.velocity = Vector3.ZERO
				vaults += 1
			else:
				Input.action_press(&"jump")
		_step()
		if hop:
			Input.action_release(&"jump")
		var at := p.global_position
		air = 0 if p.is_on_floor() else air + 1
		if edge and i % 5 == 0 and at.is_finite() and edge.lost(at) != &"":
			saved[edge.lost(at)] = int(saved.get(edge.lost(at), 0)) + 1
			far = 99.0   # the game brings the player back
			break
		if at.y < stay.x or at.y > stay.y:
			far = 99.0   # another storey, not there now
			outs[k] = true
			break
		if at.y < low or !at.is_finite():
			# Once more from a clean stand (a spot noted in the middle of a landing can be a little sunk in).
			_stand(start + Vector3(0, 0.12, 0))
			for j in 40:
				_step()
			if p.global_position.y < start.y - 1.0 or again:
				_note("fell", start, start, yaw, act, "gone below %.0f at %s" % [low, at.snapped(Vector3.ONE * 0.1)])
			else:
				again = true
				_burst(p.global_position, yaw, act)
				again = false
			far = 99.0
			break
		if i % 5 == 0:
			far = maxf(far, Vector2(at.x - start.x, at.z - start.z).length())
			if far >= until and p.is_on_floor():
				break
			if p.is_on_floor() and _sunk(at):
				# (for a moment the engine may still be pushing the body out: one that stays in counts)
				Input.action_release(&"forward")
				Input.action_release(&"sprint")
				for j in 20:
					_step()
				if _sunk(p.global_position):
					if _sunk_by > 1.4:   # KI-075: on a ledge a few centimetres too near the ceiling; one walks off it
						print("MOVE   head in the ceiling (KI-075) at %s from %s" % [p.global_position, start])
					elif sure:
						_note("sunk", at, start, yaw, act, "feet %.2f m under the ground" % (_sunk_by))
					else:
						doubts.append([start, yaw, act])
				far = 99.0
				break
			if p.is_on_floor():
				if !rect.has_point(Vector2(at.x, at.z)):
					_note("outside", at, start, yaw, act)
					far = 99.0
					break   # not explored further
				k = _reach(at, k, act)
				for q in passed:
					if !free.has(q) and Vector2(fine[q].x - at.x, fine[q].z - at.z).length() >= FREE + 1.5:
						free[q] = true
				passed.append(Vector3i(at.floor()))
			if i % 15 == 0:
				var u := Time.get_ticks_usec()
				var c := _camera_hit()
				t_cam += Time.get_ticks_usec() - u
				if c != "":
					if sure:
						_note("camera", at, start, yaw, act, c)
					else:
						doubts.append([start, yaw, act])      # (KI-081: a body put down where a wall had not come yet stands in it: once more, with the street there)
						break
	Input.action_release(&"forward")
	Input.action_release(&"sprint")
	Input.action_release(&"jump")
	if far >= FREE:
		free[Vector3i(start.floor())] = true
	return far


## Every spot (to 1 m) the body has stood on: can it get FREE m away? One that it cannot, in POCKET_TRIES goes all
## round, walking, jumping and vaulting, is a pocket: the player is stuck there.
func _pockets(budget_ms: int) -> void:
	var t0 := Time.get_ticks_msec()
	var todo := fine.keys().filter(func(m): return !free.has(m))
	var n := todo.size()
	# Likeliest first: the spots with the fewest others round them.
	var round := {}
	for m in todo:
		var c := 0
		for x in range(-3, 4):
			for z in range(-3, 4):
				if fine.has(m + Vector3i(x, 0, z)):
					c += 1
		round[m] = c
	todo.sort_custom(func(a, b): return round[a] < round[b])
	var done := 0
	var maybe := []      # [spot, how far it got]
	while done < todo.size() and Time.get_ticks_msec() - t0 < budget_ms:
		var f0 := Time.get_ticks_msec()
		while done < todo.size() and Time.get_ticks_msec() - f0 < 120:
			var m : Vector3i = todo[done]
			done += 1
			var best := 0.0
			var off := rng.randf() * TAU
			for t in POCKET_TRIES:
				best = maxf(best, _burst(fine[m], off + t * 2.4, "walk" if t % 3 == 0 else "jump", FREE))
				if best >= FREE:
					break
			if best < FREE:   # straight ahead from there leads nowhere (a small room behind narrow doors, 0249): go on from where each try ends
				var from : Vector3 = fine[m]
				for t in POCKET_TRIES * 10:   # (a bedroom with its door in the corner took more than ninety)
					_burst(from, rng.randf() * TAU, "walk" if t % 3 else "jump", FREE)
					var at := p.global_position
					best = maxf(best, Vector2(at.x - fine[m].x, at.z - fine[m].z).length())
					if best >= FREE:
						free[m] = true
						break
					from = at if p.is_on_floor() and t % 24 != 23 else fine[m]
			if best < FREE:
				maybe.append([fine[m], best])
		await _yield()
	# As with the doubts in _yield: reached from far off, where the parked cars are not solid yet, a spot may lie inside one (0280). Once more with the
	# street there, and nobody can stand in a car.
	var was := home
	for d : Array in maybe:
		await _move_home(d[0])
		_stand(d[0])
		if p.test_move(p.global_transform, Vector3(0, 0.02, 0)):
			print("MOVE   no pocket at %s: something stands there" % (d[0] as Vector3).snapped(Vector3.ONE * 0.1))
			continue
		_note("trap", d[0], d[0], 0.0, "pocket", "no further than %.1f m in %d tries" % [d[1], POCKET_TRIES * 11])
	await _move_home(was)
	print("MOVE   pockets: %d spots, %d left once already; tested %d of the other %d in %d s" % [fine.size(), fine.size() - n, done, n, (Time.get_ticks_msec() - t0) / 1000])


## The cells from which a start can be reached again (back along the edges).
func _can_return() -> Dictionary:
	var back := {}
	for a in edges:
		for b in edges[a]:
			if !back.has(b):
				back[b] = []
			back[b].append(a)
	var good := seeds.duplicate()
	good.merge(outs)
	var todo := good.keys()
	while !todo.is_empty():
		var k = todo.pop_back()
		for a in back.get(k, []):
			if !good.has(a):
				good[a] = true
				todo.append(a)
	return good


## The spots with no way back yet, tried hard; what is left is a trap.
func _traps(budget_ms: int) -> void:
	var t0 := Time.get_ticks_msec()
	var n := 0
	while Time.get_ticks_msec() - t0 < budget_ms:
		var good := _can_return()
		var stuck := keys.filter(func(k): return !good.has(k) and cells[k].tries < TRAP_TRIES)
		if stuck.is_empty():
			break
		for i in 40:
			var k : Vector3i = stuck[rng.randi() % stuck.size()]
			cells[k].tries += 1
			# Back the way it came first (that settles most), then all round.
			var yaw := TAU * float(cells[k].tries) / 12.0 + rng.randf() * 0.4
			if cells[k].tries < 6 and cells.has(cells[k].from) and cells[k].from != k:
				var to : Vector3 = cells[cells[k].from].pos - cells[k].pos
				yaw = atan2(-to.x, -to.z) + rng.randf_range(-0.3, 0.3)
			_burst(cells[k].pos, yaw, "jump" if cells[k].tries % 3 else "walk")
			n += 1
		await _yield()
	var good2 := _can_return()
	var left := keys.filter(func(k): return !good2.has(k))
	for k in left:
		if cells[k].tries >= TRAP_TRIES and _all_tried(k):
			_note("trap", cells[k].pos, cells[cells[k].from].pos if cells.has(cells[k].from) else cells[k].pos, 0.0, cells[k].how, "%d tries" % cells[k].tries)
	print("MOVE   traps: %d tries; %d spots without a way back, %d of them tried out" % [n, left.size(), left.filter(func(k): return cells[k].tries >= TRAP_TRIES).size()])


## Whether everywhere one gets to from [param k] has been tried too (else the way out may just not be found yet).
func _all_tried(k: Vector3i) -> bool:
	var seen := {k: true}
	var todo := [k]
	while !todo.is_empty():
		var c = todo.pop_back()
		if cells[c].tries < 12:
			return false
		for o in edges.get(c, {}):
			if !seen.has(o):
				seen[o] = true
				todo.append(o)
	return true


func _explore(ms: int) -> void:
	var busy := 0
	var t0 := Time.get_ticks_msec()
	var moved := t0
	while Time.get_ticks_msec() - t0 < ms:
		var f0 := Time.get_ticks_msec()
		if f0 - moved > 8000 and !still_home:
			moved = f0
			await _move_home(cells[keys[rng.randi() % keys.size()]].pos)
		while Time.get_ticks_msec() - f0 < 120:
			# Of three picks, the least tried: the edge of the known area moves out.
			var k : Vector3i = keys[rng.randi() % keys.size()]
			for j in 2:
				var o : Vector3i = keys[rng.randi() % keys.size()] if j == 0 else keys[keys.size() - 1 - rng.randi() % mini(keys.size(), 60)]
				if cells[o].tries < cells[k].tries:
					k = o
			cells[k].tries += 1
			_burst(cells[k].pos, rng.randf() * TAU, "jump" if rng.randf() < 0.5 else "walk")
		busy += Time.get_ticks_msec() - f0
		await _yield()
	print("MOVE   explored: %d s, %d s of it walking" % [(Time.get_ticks_msec() - t0) / 1000, busy / 1000])
	print("MOVE   the eye now: head %s, eyes %s, camera %s from the body's axis" % [p.head.position, p.eyes.position, p.to_local(get_viewport().get_camera_3d().global_position)])
	print("MOVE   time: %d steps, stepping %d ms, vault plans %d ms, camera %d ms; slow %s" % [steps_run, t_step / 1000, t_plan / 1000, t_cam / 1000, slow])


## Every doorway, its door open: walked through both ways, a little to one side and the other of its middle too.
func _doors(doorways: Array) -> void:
	var both := 0
	var none := []
	for w in doorways:
		var c : Vector3 = w[1]
		var ok := [false, false]
		var tried := [false, false]
		for way in 2:
			var d : Vector3 = (w[2] as Vector3) * (1.0 if way == 0 else -1.0)
			var side := d.cross(Vector3.UP)
			for off in [0.0, 0.2, -0.2, 0.4, -0.4]:
				for back in [1.1, 0.8, 1.6]:
					var from : Vector3 = c - d * back + side * off + Vector3(0, 0.85, 0)
					_stand(from)
					if p.test_move(p.global_transform, Vector3(0, 0.02, 0)):
						continue   # no room to stand there
					for i in 20:
						_step()
						if p.is_on_floor():
							break
					if !p.is_on_floor() or absf(p.global_position.y - from.y) > 0.6:
						continue
					tried[way] = true
					p.rotation.y = atan2(-d.x, -d.z)
					Input.action_press(&"forward")
					for i in 150:
						_step()
						if (p.global_position - c).dot(d) > 0.75:
							ok[way] = true
							break
					Input.action_release(&"forward")
					if ok[way]:
						break
				if ok[way]:
					break
		if ok[0] and ok[1]:
			both += 1
		else:
			_note("door", c, c, 0.0, "walk", "%s: through %s, room to start %s" % [String((w[0] as Node).get_path()).right(70), ok, tried])
	print("MOVE   doorways: %d of %d walked through both ways" % [both, doorways.size()])


## Six faults, put where the exploration starts: a hole out of the world, a pit, something the body goes through but the
## eye sees (camera), a floor the body stands in (sunk), the region's bound drawn short (outside), a walled-up doorway.
func _plant(at: Vector3) -> void:
	var root := get_tree().current_scene
	var body := func(c: Vector3, size: Vector3) -> void:
		var b := StaticBody3D.new()
		b.name = "Planted"
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = size
		cs.shape = bs
		b.add_child(cs)
		root.add_child(b)
		b.global_position = c
	var g := at.y - 0.8
	# A walled deck round a hole, under the world (the ground itself is one mesh), with a start of its own.
	var o := Vector3(at.x, -60.0, at.z)
	low = -120.0
	for r in [[Vector3(-6, 0, 0), Vector3(8, 0.4, 20)], [Vector3(6, 0, 0), Vector3(8, 0.4, 20)], [Vector3(0, 0, -6), Vector3(4, 0.4, 8)], [Vector3(0, 0, 6), Vector3(4, 0.4, 8)]]:
		body.call(o + r[0], r[1])
	for w in [[Vector3(-10, 1.5, 0), Vector3(0.4, 4, 20)], [Vector3(10, 1.5, 0), Vector3(0.4, 4, 20)], [Vector3(0, 1.5, -10), Vector3(20, 4, 0.4)], [Vector3(0, 1.5, 10), Vector3(20, 4, 0.4)]]:
		body.call(o + w[0], w[1])
	seeds[_reach(o + Vector3(-6, 1.1, 0), _key(o + Vector3(-6, 1.1, 0)), "plant")] = true
	# A pit beside the start, seen from a block one climbs on: four walls 3 m high.
	var q := at + Vector3(0, -0.8, 0)
	body.call(Vector3(q.x + 3.0, g + 0.75, q.z), Vector3(1.6, 1.5, 1.6))    # climbed
	var top := Vector3(q.x + 4.6, g + 3.9, q.z)
	_reach(top, _key(at), "plant")
	set_meta(&"top", top)
	# A pillar and a low slab the body passes through; both solid to the camera's and the floor's checks.
	for g2 in [[Vector3(at.x - 6.0, g + 1.5, at.z), Vector3(1.0, 1.0, 6.0)], [Vector3(at.x, g + 0.3, at.z - 7.0), Vector3(6.0, 0.3, 2.0)]]:
		body.call(g2[0], g2[1])
		p.add_collision_exception_with(root.get_child(root.get_child_count() - 1))
	rect = Rect2(rect.position, Vector2(rect.size.x, at.z + 12.0 - rect.position.y))
	var way := Vector3(at.x, g, at.z + 5.0)
	body.call(way + Vector3(0, 1.1, 0), Vector3(3.0, 2.2, 0.1))
	set_meta(&"way", way)
	body.call(Vector3(q.x + 4.6, g + 1.5, q.z), Vector3(1.6, 3.0, 1.6))     # climbed from the first
	body.call(Vector3(q.x + 8.6, g + 1.5, q.z), Vector3(0.6, 3.0, 5.2))
	body.call(Vector3(q.x + 5.7, g + 1.5, q.z + 1.7), Vector3(0.6, 3.0, 1.8))
	body.call(Vector3(q.x + 5.7, g + 1.5, q.z - 1.7), Vector3(0.6, 3.0, 1.8))
	body.call(Vector3(q.x + 7.1, g + 1.5, q.z + 2.6), Vector3(3.4, 3.0, 0.6))
	body.call(Vector3(q.x + 7.1, g + 1.5, q.z - 2.6), Vector3(3.4, 3.0, 0.6))


func _region_sweep(id: StringName, seconds_each: float) -> void:
	var def : RegionDefinition = get_node("/root/RegionManager").get_definition(id)
	CogitoSceneManager.start_new_game(def.scene_path)
	await wait_until(func(): return get_tree().current_scene != null and get_tree().current_scene.scene_file_path == def.scene_path, 150.0)
	await frames(30)
	var root := get_tree().current_scene
	get_node("/root/MissionManager").set_flag("a1_done", true)   # Act 1 over: Taipei's story boundary is open
	p = find_player()
	var map : RID = p.get_world_3d().navigation_map
	var bakers := root.find_children("*", "NavigationAutoBaker", true, false)
	await wait_until(func(): return bakers.all(func(b): return !is_instance_valid(b) or b.is_baked), 180.0)
	var doorways := []   # [the door, the middle of its leaf while shut, across it]
	for d in root.find_children("*", "CogitoDoor", true, false):
		var bb := AABB()
		var any := false
		for m in d.find_children("*", "MeshInstance3D", true, false):
			var b : AABB = m.global_transform * m.get_aabb()
			bb = b if !any else bb.merge(b)
			any = true
		if any and bb.size.y > 1.5:   # a door one walks through, not a cupboard's
			doorways.append([d, bb.get_center() - Vector3(0, bb.size.y * 0.5, 0), Vector3.RIGHT if bb.size.x < bb.size.z else Vector3.BACK, d.is_open])
	for d in root.find_children("*", "CogitoDoor", true, false):
		d.is_locked = false
		d.open_door(p)
	await seconds(2.5)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	space = p.get_world_3d().direct_space_state
	rect = def.map_rect.grow(OUTSIDE)
	var we := WorldEdge.find(get_tree())
	if we and we.area.has_area():
		rect = we.area.grow(0.5)
	found = []
	# The region's walls must stand outside everything there is to walk on (Keelung's cut its terraces off at first).
	for b in bakers:
		if we and we.area.has_area() and is_instance_valid(b) and b.navigation_mesh:
			for v in b.navigation_mesh.get_vertices():
				var at : Vector3 = b.global_transform * v
				if !we.area.has_point(Vector2(at.x, at.z)):
					_note("walled off", at, at, 0.0, "", "walkable ground outside the region's walls")
	vault = p.get_node_or_null(^"Vault") as EFTVault
	if vault == null:
		var vs := p.find_children("*", "EFTVault", true, false)
		vault = vs[0] if vs.size() > 0 else null
	rays = p.find_children("*", "RayCast3D", true, false).filter(func(r): return String(r.name) in ["StaircheckRayCast3D", "CrouchRayCast"])
	p.set_physics_process(false)
	vault.set_physics_process(false)
	p.collision_layer = 0
	_near = BoxShape3D.new()
	var cam := get_viewport().get_camera_3d()
	var h := cam.near * tan(deg_to_rad(cam.fov * 0.5))
	_near.size = Vector3(h * 2.0 * 16.0 / 9.0, h * 2.0, cam.near)   # from the eye to the near plane
	_cam_q = PhysicsShapeQueryParameters3D.new()
	_cam_q.shape = _near
	_cam_q.collision_mask = 1
	var unseen : Array[RID] = [p.get_rid()]
	for b in root.find_children("*", "StaticBody3D", true, false):
		if b.has_meta(&"unseen"):
			unseen.append(b.get_rid())
	_cam_q.exclude = unseen
	cells = {}
	fine = {}
	free = {}
	saved = {}
	edge = WorldEdge.find(get_tree())
	keys = []
	edges = {}
	seeds = {}
	outs = {}
	steps_run = 0
	# The starts: where the player stands now, the arrivals, the sites' starts, the stores' and outposts' own spots.
	var starts := [p.global_position]
	var targets := _targets(root)
	var arrivals := targets.filter(func(t): return t[0] == "arrival")
	for t in arrivals:
		starts.append(t[2] + Vector3(0, 0.9, 0))
	for b in bakers:
		var s := _start(b, arrivals, map)
		if !s.is_empty():
			starts.append(s[1] + Vector3(0, 0.9, 0))
	for t in targets:
		if t[0] in ["store", "outpost"]:
			var c := NavigationServer3D.map_get_closest_point(map, t[2])
			if c.distance_to(t[2]) < 6.0:
				starts.append(c + Vector3(0, 0.9, 0))
	var at_only := OS.get_environment("MOVE_AT")
	if at_only != "":
		var v := at_only.split_floats(",")
		starts = [Vector3(v[0], v[1], v[2])]
	low = INF
	for s in starts:
		# Settled on the floor by the body itself.
		_stand(s + Vector3(0, 0.2, 0))
		for i in 90:
			_step()
			if p.is_on_floor():
				break
		if p.is_on_floor() and rect.has_point(Vector2(s.x, s.z)):
			var k := _key(p.global_position)
			seeds[_reach(p.global_position, k, "start")] = true
			low = minf(low, p.global_position.y)
	low -= FLOOR_BELOW
	print("MOVE   starts %s" % [keys.map(func(k): return cells[k].pos.snapped(Vector3.ONE * 0.1))])
	if at_only == "":
		_doors(doorways)
	if id == &"songshan" and OS.get_environment("MOVE_PLANT") != "":
		_plant(cells[keys[0]].pos)
		edge = null   # (it would catch the fall)
		await get_tree().physics_frame
		await get_tree().physics_frame
		for i in 12:   # (in a real region many ways lead to a pit; here there is this one)
			_burst(get_meta(&"top"), TAU * i / 12.0, "walk")
		_doors([[p, get_meta(&"way"), Vector3.BACK, true]])
	await _move_home(cells[keys[0]].pos)
	var ms := int(seconds_each * 1000.0)
	await _explore(int(ms * 0.55))
	await _pockets(int(ms * 0.3))
	await _traps(int(ms * 0.15))
	var area := cells.size() * CELL.x * CELL.z
	DirAccess.make_dir_recursive_absolute(OUT)
	var f := FileAccess.open("%s/%s.json" % [OUT, id], FileAccess.WRITE)
	f.store_string(JSON.stringify({"region": id, "starts": seeds.size(), "spots": cells.size(), "steps": steps_run,
		"found": found.map(func(x): var y : Dictionary = x.duplicate(); y.pos = [x.pos.x, x.pos.y, x.pos.z]; y.from = [x.from.x, x.from.y, x.from.z]; return y),
		"cells": keys.map(func(k): var q : Vector3 = cells[k].pos; return [snappedf(q.x, 0.1), snappedf(q.y, 0.1), snappedf(q.z, 0.1)])}))
	f.close()
	print("MOVE   brought back by the world's edge: %s" % [saved])
	print("MOVE %s: %d starts, %d spots (%.0f m2), %.0f min of walking; found %d" % [id, seeds.size(), cells.size(), area, steps_run * STEP / 60.0, found.size()])
	for x in found:
		print("MOVE FOUND %s %s at %s (x%d) from %s heading %.0f %s %s" % [id, x.kind, x.pos.snapped(Vector3.ONE * 0.1), x.count, x.from.snapped(Vector3.ONE * 0.1), x.heading, x.act, x.extra])


## Taipei 101, storey by storey: each is only there while one stands on it, so each is explored from its own starts,
## no further than its own ceiling and the floor below's.
func _tower(seconds_each: float) -> void:
	var all := {}
	for f in TOWER:
		var y := T101Spec.elevation(f)
		home = Vector3(0, y + 0.9, 0)
		_stand(home)
		p.velocity = Vector3.ZERO
		for i in 150:   # built, its neighbours too
			_stand(home)
			OS.delay_msec(8)
			await get_tree().physics_frame
		cells = {}
		fine = {}
		free = {}
		keys = []
		edges = {}
		seeds = {}
		outs = {}
		var hw := T101Spec.floor_half_width(f)
		var trial := []
		for i in 400:
			if trial.size() >= 24:
				break
			var at := Vector3(rng.randf_range(-hw, hw), y + 1.0, rng.randf_range(-hw, hw))
			if f < 88 and maxf(absf(at.x), absf(at.z)) < T101Spec.CORE_HALF:
				continue   # the hollow of the tower's core: nobody comes there
			_stand(at)
			if p.test_move(p.global_transform, Vector3(0, 0.02, 0)):
				continue
			for j in 40:
				_step()
				if p.is_on_floor():
					break
			if p.is_on_floor() and absf(p.global_position.y - y - 0.8) < 0.4 and !_sunk(p.global_position):
				# (a random place can be inside a hollow column or shaft: one that is not left in a few goes is none)
				var from := p.global_position
				stay = Vector2(y - 3.0, y + T101Spec.storey_height(f) + 2.0)
				var out := false
				for g in 10:
					if _burst(from, g * 2.4, "jump" if g % 2 else "walk", 6.0) >= 6.0:
						out = true
						break
				if out:
					trial.append(from)
		cells = {}
		fine = {}
		free = {}
		keys = []
		edges = {}
		for from in trial:
			seeds[_reach(from, _key(from), "start")] = true
		if seeds.is_empty():
			_note("tower", Vector3(0, y, 0), Vector3(0, y, 0), 0.0, "", "%s: nowhere to stand" % T101Spec.floor_label(f))
			continue
		low = y - 400.0
		stay = Vector2(y - 3.0, y + T101Spec.storey_height(f) + 2.0)
		await _move_home(cells[seeds.keys()[0]].pos)
		var ms := int(seconds_each * 1000.0)
		still_home = true
		await _explore(int(ms * 0.5))
		await _pockets(int(ms * 0.35))
		await _traps(int(ms * 0.15))
		still_home = false
		print("MOVE   storey %s: %d starts, %d spots" % [T101Spec.floor_label(f), seeds.size(), cells.size()])
		all[f] = cells.size()
	stay = Vector2(-INF, INF)
	check(all.size() >= TOWER.size() - 1 and found.is_empty(), "Taipei 101: %d storeys, nothing to fall through, be trapped in or see through (%d found)" % [all.size(), found.size()])
	for x in found:
		print("MOVE FOUND tower %s at %s (x%d) from %s heading %.0f %s %s" % [x.kind, x.pos.snapped(Vector3.ONE * 0.1), x.count, x.from.snapped(Vector3.ONE * 0.1), x.heading, x.act, x.extra])


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.switch_active_slot_to("qa_move_%d" % OS.get_process_id())
	CogitoSceneManager.saving_enabled = false
	rng.seed = int(OS.get_environment("MOVE_SEED")) if OS.get_environment("MOVE_SEED") != "" else 196
	var want := OS.get_environment("SWEEP_REGIONS")
	var each := float(OS.get_environment("MOVE_SECONDS")) if OS.get_environment("MOVE_SECONDS") != "" else 240.0
	var plant := OS.get_environment("MOVE_PLANT") != ""
	for id in REGIONS:
		if plant and id != &"songshan" or want != "" and !want.split(",").has(String(id)):
			continue
		await _region_sweep(id, each)
		var reached := cells.size()
		if id == &"taipei" and OS.get_environment("MOVE_AT") == "":
			found = found.duplicate()
			var before := found
			found = []
			await _tower(each / 12.0)
			found = before
		if plant:
			var kinds := {}
			for x in found:
				if x.kind != "fell" or x.pos.y < -50.0:
					kinds[x.kind] = true
			var missed := ["fell", "trap", "camera", "sunk", "outside", "door"].filter(func(k): return !kinds.has(k))
			print("MOVE PLANT caught %d of 6, missed %s" % [6 - missed.size(), missed])
			check(missed.is_empty(), "the sweep finds each planted fault")
			continue
		var bad := found.filter(func(x): return !KNOWN.any(func(k): return k[0] == id and k[1].distance_to(x.pos) <= k[2]))
		check(reached > 100 and bad.is_empty(), "%s: %d spots reached, nothing to fall through, leave by, be trapped in or see through (%d found, %d known)" % [id, reached, found.size(), found.size() - bad.size()])
	CogitoSceneManager.saving_enabled = true

