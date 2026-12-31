class_name CityFabric
extends Node3D
## The city between the places the story goes to (WP-208): block after block of rows of houses with lanes between them, arcades along the wide roads,
## offices and shops in the new district. [CityStamps] says how a row is built; here they are set out ([method plan]) and shown.
## - Far off ([constant NEAR] m and more) a row is a few flat faces with its own photograph on them (tools/assets/city: city_far.webp), every copy of a
##   row in one draw.
## - Near, its own walls, windows, cages, signs: made once ([method _show_kit]), shared by every copy, put up and taken down as the player walks
##   (straight into the RenderingServer: a row is some eighty instances, and no script looks at them).
## - What is solid stands always: a box for the houses, one for the storeys over the arcade; the pillars come with the near drawing.

const NEAR := 88.0          # rows with a corner nearer than this are drawn in full
const FAR := 104.0          # and until this
const LANE_W := 7.0
const ALLEY := 3.0
const PAIR := 31.0          # two rows back to back and the alley between them
const G := CityStamps.G
const ROADSIDE := ["a1", "a2", "a3", "a4", "m1", "a2", "a1", "m2", "a3", "a4"]
const LANESIDE := ["l1", "l2", "l3", "l4", "l2", "l1", "l4", "l3"]

## [id, Transform3D, Rect2 (x, z), height, hide gable a, hide gable b]
var rows : Array = []
## [id, Transform3D]
var lanes : Array = []
var solids : Array = []                   # [centre, size] of every row, as T101NeighboursBuilder.generic_solids
var trees : Array[Transform3D] = []
var greens : Array[Rect2] = []             # small parks between the houses
var mixed := false                         # KI-095: not row upon row inside the blocks ([method _odd])
var _far := {}                            # id and square -> [MultiMesh of the flat copies, of their tops]
var _far_key := PackedStringArray()       # which of them a row is in
var _far_index := PackedInt32Array()      # and which copy it is there
var put_away := {}                        # rows whose flat copy is not drawn
var _shown := {}                          # row or lane key -> Array[RID]
var _bodies := {}                         # the same -> StaticBody3D
var _queue : Array = []
var _grid := {}                           # Vector2i -> Array of keys
var _t := 0.0
static var _kits := {}                    # id -> what is drawn near, for every copy (_show_kit)
const CELL := 64.0


#region Setting out
## Rows along a line from [param a] to [param b]: ids of [param pool] and how far each is stretched. Empty when it is too short.
static func fill(a: float, b: float, pool: Array, rng: RandomNumberGenerator) -> Array:
	var long := b - a
	if long < 11.0:
		return []
	var best := []
	var off := 9.0
	for n31 in range(int(long / 31.0) + 1, maxi(int(long / 31.0) - 1, 0) - 1, -1):
		for n20 in 3:
			for n12 in 2:
				var sum := n31 * 31.0 + n20 * 20.0 + n12 * 12.0
				if sum < 1.0:
					continue
				var k := long / sum
				if absf(k - 1.0) + n20 * 0.01 + n12 * 0.012 < off and k > 0.86 and k < 1.16:
					off = absf(k - 1.0) + n20 * 0.01 + n12 * 0.012
					best = [n31, n20, n12, k]
	if best.is_empty():
		return []
	var lane := String(pool[0]).begins_with("l")
	var out := []
	var last := ""
	for i : int in best[0]:
		var id : String = pool[rng.randi() % pool.size()]
		if id == last:
			id = pool[(pool.find(id) + 1) % pool.size()]
		last = id
		out.append([id, best[3]])
	for i : int in best[1]:
		out.insert(rng.randi() % (out.size() + 1), ["l5" if lane else ("m3" if rng.randf() < 0.3 else "a5"), best[3]])
	for i : int in best[2]:
		out.insert(rng.randi() % (out.size() + 1), ["l6" if lane else "a6", best[3]])
	return out


## [param from]..[param to] less the stretches where [param keep] comes into the strip [param d0]..[param d1] (z when [param along_x], else x).
static func open_stretches(from: float, to: float, d0: float, d1: float, keep: Array, along_x: bool, margin := 1.2) -> Array:
	var cuts := []
	for r : Rect2 in keep:
		var a0 := r.position.x if along_x else r.position.y
		var a1 := r.end.x if along_x else r.end.y
		var b0 := r.position.y if along_x else r.position.x
		var b1 := r.end.y if along_x else r.end.x
		if b1 > d0 + 0.05 and b0 < d1 - 0.05 and a1 > from and a0 < to:
			cuts.append(Vector2(a0 - margin, a1 + margin))
	cuts.sort_custom(func(p: Vector2, q: Vector2) -> bool: return p.x < q.x)
	var out := []
	var x := from
	for c : Vector2 in cuts:
		if c.x > x + 0.5:
			out.append(Vector2(x, c.x))
		x = maxf(x, c.y)
	if to > x + 0.5:
		out.append(Vector2(x, to))
	return out


## A line of rows with its front on [param line], looking to [param way] (0: +z, 1: +x, 2: -z, 3: -x), from [param a] to [param b].
func _line(a: float, b: float, line: float, way: int, pool: Array, keep: Array, rng: RandomNumberGenerator) -> void:
	var along_x := way % 2 == 0
	var out := 1.0 if way < 2 else -1.0
	var depth := 14.0
	for f : Vector2 in open_stretches(a, b, minf(line, line - out * depth), maxf(line, line - out * depth), keep, along_x):
		var list := fill(f.x, f.y, pool, rng)
		var at := f.x
		for i in list.size():
			var id : String = list[i][0]
			var k : float = list[i][1]
			var w := CityStamps.size_of(id).x * k
			var basis := Basis(Vector3.UP, PI * 0.5 * way) * Basis.from_scale(Vector3(k, 1.0, 1.0))
			# A row's x runs to the right as one looks at it: along +x for way 0, -z for 1, -x for 2, +z for 3.
			var forward := way == 0 or way == 3
			var start := at if forward else at + w
			var o := Vector3(start, 0, line) if along_x else Vector3(line, 0, start)
			var rect := Rect2(at, minf(line, line - out * depth), w, depth) if along_x else Rect2(minf(line, line - out * depth), at, depth, w)
			var first := i == 0
			var last := i == list.size() - 1
			_add(id, Transform3D(basis, o), rect, !(first if forward else last), !(last if forward else first))
			at += w


func _add(id: String, xf: Transform3D, rect: Rect2, hide_a: bool, hide_b: bool) -> void:
	var h := CityStamps.height_of(id)
	rows.append([id, xf, rect, h, hide_a, hide_b])
	solids.append([Vector3(rect.get_center().x, h * 0.5, rect.get_center().y), Vector3(rect.size.x, h, rect.size.y)])


## Fills [param r] (a block without its pavements) with old streets: pairs of rows along x with lanes between, rows facing the roads that run along z at
## both ends, lanes across. [param roads]: which sides are on a road (N, S, W, E).
func dense(r: Rect2, roads: Array, keep: Array, seed_: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var nz := maxi(int((r.size.y + 6.6) / (PAIR + 6.6)), 1)
	var gap := (r.size.y - nz * PAIR) / maxf(nz - 1, 1.0)
	var nx := maxi(roundi(r.size.x / 78.0), 1)
	var cuts := []
	for i in range(1, nx):
		cuts.append(r.position.x + r.size.x * i / nx + rng.randf_range(-5.0, 5.0))
	if nz == 1 and r.size.y > PAIR + 14.0:   # ground left beside a single pair: trees
		for x in range(int(r.position.x) + 8, int(r.end.x) - 6, 11):
			for z in range(int(r.position.y + PAIR) + 8, int(r.end.y) - 2, 10):
				if !keep.any(func(q: Rect2) -> bool: return q.grow(2.0).has_point(Vector2(x, z))):
					trees.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(x + rng.randf_range(-1.5, 1.5), G, z + rng.randf_range(-1.5, 1.5))))
	for i in nz:
		var z0 := r.position.y + i * (PAIR + gap)
		var ends := i == 0 or i == nz - 1
		var x0 := r.position.x + (0.0 if ends else 14.0 + ALLEY)
		var x1 := r.end.x - (0.0 if ends else 14.0 + ALLEY)
		var from := x0
		for c in cuts + [INF]:
			var to : float = minf(c - LANE_W * 0.5, x1)
			if ends or !mixed or !_odd(Rect2(from, z0, to - from, PAIR), keep):
				_line(from, to, z0, 2, ROADSIDE if i == 0 and roads[0] else LANESIDE, keep, rng)
				_line(from, to, z0 + PAIR, 0, ROADSIDE if i == nz - 1 and roads[1] else LANESIDE, keep, rng)
			from = c + LANE_W * 0.5
		if !ends:
			_line(z0, z0 + PAIR, r.position.x, 3, ROADSIDE if roads[2] else LANESIDE, keep, rng)
			_line(z0, z0 + PAIR, r.end.x, 1, ROADSIDE if roads[3] else LANESIDE, keep, rng)
		if i < nz - 1 and gap > 5.0:   # the lane after this pair
			var z := z0 + PAIR + gap * 0.5
			for f : Vector2 in open_stretches(r.position.x, r.end.x, z - 3.5, z + 3.5, keep, true, 0.5):
				var x := f.x + 1.0
				while x + 31.0 < f.y:
					if !cuts.any(func(c: float) -> bool: return x < c + 3.0 and x + 31.0 > c - 3.0 and absf(x + 15.5 - c) < 6.0):
						var turned := rng.randf() < 0.5
						lanes.append([["n1", "n2", "n3", "n4"][rng.randi() % 4], Transform3D(Basis(Vector3.UP, PI if turned else 0.0), Vector3(x + (31.0 if turned else 0.0), 0, z))])
					x += 33.0


const TALL := ["m2", "m1", "m2"]


## KI-095: what stands on [param r], a pair of rows' ground inside a block, where it is not two rows of walk-ups: a small park, an office tower among trees, blocks of nine to
## thirteen storeys, one row with a garden behind it. False: nothing out of the common. Rows on the roads are never touched, nor ground near what is built by hand.
func _odd(r: Rect2, keep: Array) -> bool:
	if r.size.x < 46.0 or keep.any(func(k: Rect2) -> bool: return k.grow(4.0).intersects(r)):
		return false
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(r.position.round()))
	var roll := rng.randf()
	if roll < 0.11:
		_garden(r.grow_individual(-1.0, -1.0, -1.0, -1.0), rng)
	elif roll < 0.18:
		var id : String = ["o3", "o1", "o4", "o3"][rng.randi() % 4]
		var s := CityStamps.size_of(id)
		var at := r.position.x + (0.0 if rng.randf() < 0.5 else r.size.x - s.x)
		var rect := Rect2(at, r.get_center().y - s.y * 0.5, s.x, s.y)
		_add(id, Transform3D(Basis.IDENTITY, Vector3(rect.position.x, 0, rect.end.y)), rect, false, false)
		var left := Rect2(r.position.x, r.position.y + 1.0, r.size.x - s.x - 3.0, r.size.y - 2.0)
		if at < r.get_center().x - s.x * 0.5 or at == r.position.x:
			left.position.x = rect.end.x + 3.0
		_garden(left, rng)
	elif roll < 0.38:
		_line(r.position.x, r.end.x, r.position.y, 2, TALL if rng.randf() < 0.75 else LANESIDE, keep, rng)
		_line(r.position.x, r.end.x, r.end.y, 0, TALL if rng.randf() < 0.5 else LANESIDE, keep, rng)
	elif roll < 0.50:
		var north := rng.randf() < 0.5
		_line(r.position.x, r.end.x, r.position.y if north else r.end.y, 2 if north else 0, TALL if rng.randf() < 0.3 else LANESIDE, keep, rng)
		_garden(Rect2(r.position.x + 1.0, r.position.y + (16.0 if north else 1.0), r.size.x - 2.0, 14.0), rng)
	else:
		return false
	return true


## Grass with trees on it and, where there is room, a path with beds and benches along its middle.
func _garden(r: Rect2, rng: RandomNumberGenerator) -> void:
	greens.append(r)
	var path := r.size.y > 24.0 and r.size.x > 33.0
	if path:
		lanes.append([["q1", "q2", "q3"][rng.randi() % 3], Transform3D(Basis.IDENTITY, Vector3(r.get_center().x - 15.5, 0, r.get_center().y))])
	var x := r.position.x + 4.0
	while x < r.end.x - 3.0:
		var z := r.position.y + 3.5
		while z < r.end.y - 3.0:
			if rng.randf() < 0.72 and !(path and absf(z - r.get_center().y) < 5.5):
				trees.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis.from_scale(Vector3.ONE * rng.randf_range(0.65, 1.15)), Vector3(x + rng.randf_range(-1.2, 1.2), G, z + rng.randf_range(-1.0, 1.0))))
			z += 6.5
		x += 7.5


## Offices and stores apart from each other on [param r], in plots of about [param plot], a wide pavement with trees round them.
func modern(r: Rect2, keep: Array, seed_: int, plot := Vector2(76.0, 58.0)) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var nx := maxi(roundi(r.size.x / plot.x), 1)
	var nz := maxi(roundi(r.size.y / plot.y), 1)
	var bag := ["o2", "o1", "o3", "o1", "o4", "o3"]
	var n := rng.randi() % bag.size()
	for j in nz:
		for i in nx:
			var cell := Rect2(r.position + Vector2(r.size.x * i / nx, r.size.y * j / nz), Vector2(r.size.x / nx, r.size.y / nz))
			if keep.any(func(k: Rect2) -> bool: return k.intersects(cell.grow(-4.0))):
				continue
			var id : String = bag[n % bag.size()]
			n += 1
			var s := CityStamps.size_of(id)
			if s.x > cell.size.x - 8.0 or s.y > cell.size.y - 8.0:
				id = "o4"
				s = CityStamps.size_of(id)
			var c := cell.get_center() + Vector2(0, (cell.size.y - s.y) * (0.5 if j == nz - 1 else 0.0) - (5.0 if j == nz - 1 else 0.0))
			var rect := Rect2(c - s * 0.5, s)
			_add(id, Transform3D(Basis.IDENTITY, Vector3(rect.position.x, 0, rect.end.y)), rect, false, false)
			for side in 2:   # and what stands on the pavement before and behind it
				var z := rect.end.y + 6.0 if side == 0 else rect.position.y - 6.0
				var at := Vector3(rect.get_center().x - 15.5, 0, z)
				if Rect2(cell.position.x - 1.0, cell.position.y - 1.0, cell.size.x + 2.0, cell.size.y + 2.0).encloses(Rect2(at.x, z - 3.5, 31.0, 7.0)) and !keep.any(func(k: Rect2) -> bool: return k.intersects(Rect2(at.x, z - 3.5, 31.0, 7.0))):
					lanes.append([["q1", "q2", "q3"][rng.randi() % 3], Transform3D(Basis.IDENTITY, at)])
			for t in int(cell.size.x / 11.0):   # trees between the plots
				var p := Vector3(cell.position.x + 5.5 + t * 11.0, G, cell.position.y + 3.0)
				if !keep.any(func(k: Rect2) -> bool: return k.grow(2.0).has_point(Vector2(p.x, p.z))) and !rect.grow(3.0).has_point(Vector2(p.x, p.z)):
					trees.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis.from_scale(Vector3.ONE * rng.randf_range(0.8, 1.1)), p))
#endregion


#region Taipei
## The new district north of the tower: this far from Songshou Road; beyond it and everywhere else, the old city.
const NEW_CITY := 190.0


## The named buildings' ground east and west of the tower's block, with their canopies (T101NeighboursBuilder).
const NAMED : Array[Rect2] = [Rect2(174.0, -113.0, 58.0, 58.0), Rect2(99.0, -112.0, 72.0, 76.0), Rect2(265.0, -62.0, 36.0, 36.0), Rect2(-345.0, -65.0, 120.0, 112.0), Rect2(-400.0, -111.0, 50.0, 50.0), Rect2(-482.0, -5.0, 92.0, 62.0)]


## A wide pavement round buildings that stand already: beds of hedges with benches, rows of trees.
func open_ground(r: Rect2, keep: Array, seed_: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var clear := func(q: Rect2) -> bool: return r.encloses(q) and !keep.any(func(k: Rect2) -> bool: return k.grow(3.0).intersects(q))
	var z := r.position.y + 5.0
	var row := 0
	while z < r.end.y - 4.0:
		var x := r.position.x + 4.0 + 9.0 * (row % 2)
		while x < r.end.x - 4.0:
			if row % 2 == 0 and clear.call(Rect2(x, z - 3.5, 31.0, 7.0)):
				lanes.append([["q1", "q2", "q3"][rng.randi() % 3], Transform3D(Basis.IDENTITY, Vector3(x, 0, z))])
				for dz : float in [-6.0, 6.0]:   # what stands on the open pavement between the beds and the trees
					var q := Vector2(x + 3.0 * signf(dz), z + dz)
					if posmod(hash(Vector2i(int(q.x), int(q.y))), 100) < 62 and clear.call(Rect2(q.x, q.y - 3.0, 31.0, 6.0)):
						lanes.append([["q4", "q5", "q6"][posmod(hash(Vector2i(int(q.y), int(q.x))), 3)], Transform3D(Basis.IDENTITY, Vector3(q.x, 0, q.y))])
				x += 41.0
			elif row % 2 == 1 and clear.call(Rect2(x - 1.5, z - 1.5, 3.0, 3.0)):
				trees.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis.from_scale(Vector3.ONE * rng.randf_range(0.8, 1.1)), Vector3(x, G, z)))
				x += 11.0
			else:
				x += 5.0
		z += 12.0
		row += 1


## Taipei's blocks (T101SiteLayout), but the three round the tower; [param keep]: ground that belongs to the places built by hand.
static func taipei(keep: Array) -> CityFabric:
	var c := CityFabric.new()
	c.mixed = true
	var all : Array = keep.map(func(r: Rect2) -> Rect2: return r.grow(6.0)) + [Rect2(-352.0, -242.0, 124.0, 103.0)]   # a lane round each; the Grand Hyatt
	var i := 0
	for b : Rect2 in T101SiteLayout.blocks():
		i += 1
		var r := b.grow(-6.0)
		if b.position.y > -200.0 and b.end.y < 90.0 and b.position.x > -510.0 and b.end.x < 320.0:
			if !b.has_point(Vector2.ZERO):   # the tower's own block has its plaza
				c.open_ground(r, all + NAMED, 100 + i)
			else:   # the tower's own plaza (WP-229): seats round planters, shared bicycles, what was dropped; clear of its doors, beds and kerbs
				var across := Basis(Vector3.UP, PI * 0.5)
				for v : Array in [["q4", across, 50.0, -38.0], ["q6", across, 49.0, -73.0], ["q5", Basis.IDENTITY, 6.0, 43.5], ["q6", Basis.IDENTITY, -37.0, 46.0]]:
					c.lanes.append([v[0], Transform3D(v[1], Vector3(v[2], 0, v[3]))])
			continue
		var roads := [b.position.y > -699.0, b.end.y < 699.0, b.position.x > -699.0, b.end.x < 699.0]
		if b.end.y < -100.0 and roads[2] and roads[3]:   # north of Songshou Road, the three middle blocks
			var old := Rect2(r.position, Vector2(r.size.x, r.size.y - NEW_CITY - 8.0))
			c.dense(old, [roads[0], false, true, true], all, 100 + i)
			c.modern(Rect2(r.position.x, r.end.y - NEW_CITY, r.size.x, NEW_CITY), all, 100 + i)
		else:
			c.dense(r, roads, all, 100 + i)
	return c


## The city beyond a region's walls (WP-219, KI-063): block after block over [param outer], only for the eye (nothing solid, nothing that is drawn in
## full), but where the region's [param own] land is, or a road of its goes on. [param y]: the ground there.
static func beyond(region: Node3D, outer: Rect2, own: Array, roads: Array = [], seed_ := 7, y := 0.0) -> CityFabric:
	const BLOCK := Vector2(150.0, 106.0)
	const ROAD := 13.0
	var c := CityFabric.new()
	c._far_cell = 640.0
	var land := MeshKit.new()
	T101Materials.apply(land, ["asphalt"])
	land.set_material("paving", StreetKit.pavement(Color(0.40, 0.39, 0.37)))
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	for r : Rect2 in T101Rects.subtract(outer, own):
		_flat_on(land, "asphalt", r, y - 0.05)
	var n := Vector2i(maxi(roundi(outer.size.x / (BLOCK.x + ROAD)), 1), maxi(roundi(outer.size.y / (BLOCK.y + ROAD)), 1))
	var cell := outer.size / Vector2(n)
	for i in n.x:
		for j in n.y:
			var r := Rect2(outer.position + Vector2(i, j) * cell, cell).grow(-ROAD * 0.5)
			if !own.any(func(o: Rect2) -> bool: return o.encloses(r)):
				c.dense(r, [true, true, true, true], own + roads, seed_ + i * 31 + j)
				for q : Rect2 in T101Rects.subtract(r.grow(3.0), (own + roads).filter(func(o: Rect2) -> bool: return o.intersects(r.grow(3.0)))):
					_flat_on(land, "paving", q, y - 0.02)
				for side : float in [r.position.y - 1.6, r.end.y + 1.6]:      # a tree here and there along the kerbs
					for k in int(r.size.x / 9.0):
						var at := Vector2(r.position.x + 5.0 + k * 9.0, side)
						if rng.randf() < 0.4 and !(own + roads).any(func(o: Rect2) -> bool: return o.grow(2.0).has_point(at)):
							c.trees.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis.from_scale(Vector3.ONE * rng.randf_range(0.7, 1.05)), Vector3(at.x, G, at.y)))
	c.position.y = y - G
	region.add_child(c)
	c.name = "CityBeyond"
	land.build_into(region, "LandBeyond", false)
	c._make_far()
	if !c.trees.is_empty():
		ChunkedMultiMesh.build(c, "Trees", StreetKit.part_mesh("tree_camphor_dot"), c.trees, null, 0.0, 420.0, 120.0)
	c.set_process(false)
	return c


static func _flat_on(kit: MeshKit, key: String, r: Rect2, y: float) -> void:
	kit.quad(key, Vector3(r.position.x, y, r.position.y), Vector3(r.end.x, y, r.position.y), Vector3(r.end.x, y, r.end.y), Vector3(r.position.x, y, r.end.y), Vector3.UP)


## Where the ground between the buildings is paved, not a lane's asphalt.
static func taipei_paved() -> Array[Rect2]:
	var out : Array[Rect2] = []
	for b : Rect2 in T101SiteLayout.blocks():
		if b.position.y > -200.0 and b.end.y < 90.0 and b.position.x > -510.0 and b.end.x < 320.0 and !b.has_point(Vector2.ZERO):
			out.append(b.grow(-6.0))
		elif b.end.y < -100.0 and b.position.x > -699.0 and b.end.x < 699.0:
			var r := b.grow(-6.0)
			out.append(Rect2(r.position.x, r.end.y - NEW_CITY - 1.0, r.size.x, NEW_CITY + 1.0))
	return out
#endregion


#region Showing
func _ready() -> void:
	name = "CityFabric"


## Puts up what [method dense] and [method modern] have set out. [param around]: where the player starts (drawn in full at once).
func build(around: Vector3) -> void:
	_make_far()
	var body := StaticBody3D.new()
	body.name = "Blocks"
	body.set_meta(&"surface", "concrete")
	add_child(body)
	for i in rows.size():
		var r : Array = rows[i]
		var id : String = r[0]
		for b : AABB in CityStamps.masses(id):
			var xf : Transform3D = r[1]
			var k := xf.basis.x.length()
			var cs := CollisionShape3D.new()
			var sh := BoxShape3D.new()
			sh.size = Vector3(b.size.x * k, b.size.y, b.size.z)
			cs.shape = sh
			cs.transform = Transform3D(xf.basis.orthonormalized(), xf * b.get_center())
			body.add_child(cs)
		var rect : Rect2 = r[2]
		var occ := OccluderInstance3D.new()
		var bo := BoxOccluder3D.new()
		var low := CityStamps.low_of(id)
		var over := CityStamps.over_of(id) + 0.6
		bo.size = Vector3(CityStamps.size_of(id).x * 0.97, low, CityStamps.size_of(id).y - over - 0.4)
		occ.occluder = bo
		occ.transform = (r[1] as Transform3D) * Transform3D(Basis.IDENTITY, Vector3(CityStamps.size_of(id).x * 0.5, low * 0.5, -over - bo.size.z * 0.5))
		add_child(occ)
		_put_in_grid(i, rect.get_center())
	for i in lanes.size():
		var xf : Transform3D = lanes[i][1]
		var c := xf * Vector3(15.5, 0, 0)
		_put_in_grid(-1 - i, Vector2(c.x, c.z))
	if !trees.is_empty():
		ChunkedMultiMesh.build(self, "PlazaTrees", StreetKit.part_mesh("tree_camphor"), trees, StreetKit.part_mesh("tree_camphor_far"), 90.0, 230.0, 40.0, [], GeometryInstance3D.SHADOW_CASTING_SETTING_ON)
		for mmi in ChunkedMultiMesh.build(self, "PlazaTreesDot", StreetKit.part_mesh("tree_camphor_dot"), trees, null, 0.0, 520.0, 40.0):   # the avenues far off (KI-078)
			mmi.visibility_range_begin = 230.0
		for t in trees:
			var cs := CollisionShape3D.new()
			var sh := BoxShape3D.new()
			sh.size = Vector3(0.4, 3.0, 0.4)
			cs.shape = sh
			cs.position = t.origin + Vector3(0, 1.5, 0)
			body.add_child(cs)
		ChunkedMultiMesh.build(self, "TreesAfar", StreetKit.part_mesh("tree_camphor_dot"), trees, null, 0.0, 1300.0, 200.0).map(func(m: GeometryInstance3D) -> void: m.visibility_range_begin = 520.0)      # (from the tower's top)
	if !greens.is_empty():
		var lawn := MeshInstance3D.new()
		lawn.name = "Greens"
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for r in greens:
			for p : Vector2 in [r.position, Vector2(r.end.x, r.position.y), r.end, r.position, r.end, Vector2(r.position.x, r.end.y)]:
				st.set_normal(Vector3.UP)
				st.add_vertex(Vector3(p.x, G + 0.02, p.y))
		var mat := ShaderMaterial.new()
		mat.shader = load("res://assets/street/city/city_green.gdshader")
		st.set_material(StreetKit.follow(mat))
		lawn.mesh = st.commit()
		lawn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(lawn)
		var kerbs := MeshKit.new()
		T101Materials.apply(kerbs, ["curb"])
		for r in greens:
			for e : Rect2 in [Rect2(r.position.x, r.position.y, r.size.x, 0.16), Rect2(r.position.x, r.end.y - 0.16, r.size.x, 0.16), Rect2(r.position.x, r.position.y, 0.16, r.size.y), Rect2(r.end.x - 0.16, r.position.y, 0.16, r.size.y)]:
				kerbs.box("curb", Vector3(e.get_center().x, G + 0.05, e.get_center().y), Vector3(e.size.x, 0.14, e.size.y))
		kerbs.build_into(self, "GreenKerbs", false)
	_junctions()
	settle(around)


## The wide roads' junctions: scooters' boxes behind the stop lines, arrows in the lanes, red lines along the kerbs, the streets' names on the signals.
func _junctions() -> void:
	var street := StreetKit.new(null, 77)
	var y := 0.024
	var white := Color(0.80, 0.80, 0.77)
	for a : String in T101SiteLayout.ROADS:
		var ra : Dictionary = T101SiteLayout.ROADS[a]
		for b : String in T101SiteLayout.ROADS:
			var rb : Dictionary = T101SiteLayout.ROADS[b]
			if ra.axis == rb.axis:
				continue
			var lane : float = ra.width / ra.lanes
			for side : float in [-1.0, 1.0]:   # traffic on road a that comes to road b from this side, keeping right
				var stop : float = rb.centre + side * (rb.width * 0.5 + 6.6)
				if absf(stop + side * 40.0) > T101SiteLayout.EXTENT:
					continue
				var x_way : bool = ra.axis == "x"
				# Coming from +s towards the junction: the right-hand side is +z on an x road when driving to -x.
				var right := (-side if x_way else side) * -1.0
				var yaw := (PI * 0.5 * side) if x_way else (0.0 if side > 0.0 else PI)
				for i in int(ra.lanes) / 2:
					var off : float = ra.centre + right * lane * (i + 0.5)
					var place := func(along: float) -> Vector3: return Vector3(stop + side * along, y, off) if x_way else Vector3(off, y, stop + side * along)
					street.mark("", place.call(0.0), yaw, white, Vector2(lane, 0.40), 0.75)
					if i > 0:
						street.mark("box", place.call(3.0), yaw, white, Vector2(lane - 0.3, 4.6), 0.6)
						street.mark("bike", place.call(3.0), yaw, white, Vector2(1.1, 2.0), 0.6)
					street.mark("arrow", place.call(17.0), yaw, white, Vector2(0.9, 4.2), 0.6)
					street.mark("arrow", place.call(48.0), yaw, white, Vector2(0.9, 4.2), 0.45)
				# The name of the road one comes to, on the mast at the far right corner.
				var id := "road_" + String(NAMES.get(b, ""))
				if StreetKit.has_sign(id):
					var c := Vector3(rb.centre - side * (rb.width * 0.5 + 1.0), 6.45, ra.centre + right * (ra.width * 0.5 - 1.5)) if x_way else Vector3(ra.centre + right * (ra.width * 0.5 - 1.5), 6.45, rb.centre - side * (rb.width * 0.5 + 1.0))
					street.sign_at(id, Transform3D(Basis(Vector3.UP, yaw), c), 0.06, 1.0)
	for block : Rect2 in T101SiteLayout.blocks():
		for e : Array in [[true, block.position.y - 0.22, block.position.x, block.end.x], [true, block.end.y + 0.22, block.position.x, block.end.x], [false, block.position.x - 0.22, block.position.y, block.end.y], [false, block.end.x + 0.22, block.position.y, block.end.y]]:
			if absf(e[1]) > T101SiteLayout.EXTENT - 1.0:
				continue
			var s : float = e[2] + 8.0
			while s < e[3] - 20.0:   # red: no stopping; yellow further from the corners
				var near_corner : bool = s < e[2] + 60.0 or s > e[3] - 72.0
				var c := s + 6.0
				street.mark("", Vector3(c, y, e[1]) if e[0] else Vector3(e[1], y, c), PI * 0.5 if e[0] else 0.0, Color(0.68, 0.09, 0.06) if near_corner or int(s / 36.0) % 3 else Color(0.80, 0.62, 0.10), Vector2(0.10, 11.7), 0.55)
				s += 12.0
	street.build_into(self, "Junctions")


const NAMES := {"Xinyi Rd Sec. 5": "xinyi", "Songshou Rd": "songshou", "Shifu Rd": "shifu", "Songzhi Rd": "songzhi", "Songren Rd": "songren", "Keelung Rd": "keelung"}


func _put_in_grid(key: int, c: Vector2) -> void:
	var g := Vector2i(floori(c.x / CELL), floori(c.y / CELL))
	if !_grid.has(g):
		_grid[g] = []
	_grid[g].append(key)


func _process(delta: float) -> void:
	if !_queue.is_empty():
		var t := Time.get_ticks_usec()
		while !_queue.is_empty() and Time.get_ticks_usec() - t < 1200:
			_show(_queue.pop_front())
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.25
	var cam := get_viewport().get_camera_3d()
	if cam:
		_look_round(cam.global_position)


func _rect_of(key: int) -> Rect2:
	if key >= 0:
		return rows[key][2]
	var xf : Transform3D = lanes[-1 - key][1]
	var a := xf * Vector3(0, 0, -3.5)
	var b := xf * Vector3(31.0, 0, 3.5)
	return Rect2(minf(a.x, b.x), minf(a.z, b.z), absf(a.x - b.x), absf(a.z - b.z))


static func _off(r: Rect2, p: Vector2) -> float:
	return Vector2(maxf(maxf(r.position.x - p.x, p.x - r.end.x), 0.0), maxf(maxf(r.position.y - p.y, p.y - r.end.y), 0.0)).length()


func _look_round(from: Vector3) -> void:
	var p := Vector2(from.x, from.z)
	var high := maxf(from.y - 40.0, 0.0)   # up a tower everything below is far
	for key : int in _shown.keys():
		if Vector2(_off(_rect_of(key), p), high).length() > FAR:
			_hide(key)
	_queue.clear()
	var n := ceili((NEAR + 32.0) / CELL)
	var g := Vector2i(floori(p.x / CELL), floori(p.y / CELL))
	for x in range(g.x - n, g.x + n + 1):
		for z in range(g.y - n, g.y + n + 1):
			for key : int in _grid.get(Vector2i(x, z), []):
				if !_shown.has(key) and Vector2(_off(_rect_of(key), p), high).length() < NEAR:
					_queue.append(key)
	_queue.sort_custom(func(a: int, b: int) -> bool: return _off(_rect_of(a), p) < _off(_rect_of(b), p))


## Draws in full everything near [param from] now (a teleport, a picture).
func settle(from: Vector3) -> void:
	_look_round(from)
	while !_queue.is_empty():
		_show(_queue.pop_front())


func _show(key: int) -> void:
	if _shown.has(key):
		return
	var row := key >= 0
	var item : Array = rows[key] if row else lanes[-1 - key]
	var kit := _show_kit(item[0])
	var xf : Transform3D = item[1]
	var rids : Array[RID] = []
	var scenario := get_world_3d().scenario
	for d : Array in kit.draws:   # [base RID, begin, end, shadow, group]
		if row and ((d[4] == "a" and item[4]) or (d[4] == "b" and item[5])):
			continue
		var rid := RenderingServer.instance_create2(d[0], scenario)
		RenderingServer.instance_set_transform(rid, xf)
		RenderingServer.instance_geometry_set_visibility_range(rid, d[1], d[2], 0.0, 0.0, RenderingServer.VISIBILITY_RANGE_FADE_DISABLED)
		RenderingServer.instance_geometry_set_cast_shadows_setting(rid, RenderingServer.SHADOW_CASTING_SETTING_ON if d[3] else RenderingServer.SHADOW_CASTING_SETTING_OFF)
		rids.append(rid)
	_shown[key] = rids
	if !(kit.boxes as Array).is_empty():
		var body := StaticBody3D.new()
		var k := xf.basis.x.length()
		for b : Array in kit.boxes:   # [centre, size, basis]
			var cs := CollisionShape3D.new()
			var sh := BoxShape3D.new()
			sh.size = Vector3((b[1] as Vector3).x * k, (b[1] as Vector3).y, (b[1] as Vector3).z) if row else b[1]
			cs.shape = sh
			cs.transform = Transform3D(xf.basis.orthonormalized() * (b[2] as Basis), xf * (b[0] as Vector3))
			body.add_child(cs)
		add_child(body)
		_bodies[key] = body
	if row:
		_flat(key, false)


func _hide(key: int) -> void:
	for rid : RID in _shown[key]:
		RenderingServer.free_rid(rid)
	_shown.erase(key)
	if _bodies.has(key):
		(_bodies[key] as Node).queue_free()
		_bodies.erase(key)
	if key >= 0:
		_flat(key, true)


func _exit_tree() -> void:
	for key : int in _shown.keys():
		for rid : RID in _shown[key]:
			RenderingServer.free_rid(rid)
	_shown.clear()


## What a row or a lane is drawn with when near: {draws: [[RID of a mesh or MultiMesh, begin, end, casts a shadow, "" or its gable]...], hold: the
## resources, boxes: what is solid beyond the masses}. Made once.
static func _show_kit(id: String) -> Dictionary:
	if _kits.has(id):
		return _kits[id]
	var lane := CityStamps.LANES.has(id)
	var made := CityStamps.lane(id) if lane else CityStamps.make(id)
	var street : StreetKit = made.street
	var draws := []
	var hold := []
	var walls := street.walls.commit()
	hold.append(walls)
	draws.append([walls.get_rid(), 0.0, FAR + 60.0, true, ""])
	var cuts : Dictionary = made.get("cuts", {})
	var multi := func(mesh: Mesh, list: Array, begin: float, end: float, shadow: bool, group: String) -> void:
		if list.is_empty() or mesh == null:
			return
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = mesh
		mm.instance_count = list.size()
		for i in list.size():
			mm.set_instance_transform(i, list[i][0])
			mm.set_instance_color(i, list[i][1])
			mm.set_instance_custom_data(i, list[i][2])
		hold.append(mm)
		draws.append([mm.get_rid(), begin, end, shadow, group])
	for name : String in street.parts:
		var all : Array = street.parts[name].map(func(p: Array) -> Array: return [p[0], Color.WHITE, p[1]])
		var from := 0
		for group : String in (["body", "a", "b"] if !lane else [""]):
			var to : int = all.size() if lane else int((cuts[group] as Dictionary).get(name, 0))
			var list := all.slice(from, to)
			from = to
			var g := "" if group == "body" else group
			var big := name in StreetKit.BIG or name in StreetKit.MARKET
			var end := FAR + 60.0 if big else StreetKit.NEAR
			var shadow := name in StreetKit.SHADED or name in StreetKit.MARKET
			if ResourceLoader.exists(StreetKit.DIR + name + "_far.gltf"):
				multi.call(StreetKit.part_mesh(name), list, 0.0, 30.0, shadow, g)
				multi.call(StreetKit.part_mesh(name + "_far"), list, 30.0, end, false, g)
			else:
				multi.call(StreetKit.part_mesh(name), list, 0.0, end, shadow, g)
	for sheet in 2:
		multi.call(StreetKit.sign_mesh(sheet), street.signs.filter(func(s: Array) -> bool: return s[3] == sheet).map(func(s: Array) -> Array: return [s[0], s[2], s[1]]), 0.0, FAR + 60.0, true, "")
	multi.call(StreetKit.paint_mesh(), street.marks, 0.0, 90.0, false, "")
	var boxes := [] if lane else CityStamps.pillars(id)
	var scooters := []
	for v : Array in made.vehicles:
		if v[0] == "scooter":
			scooters.append([(v[2] as Transform3D).translated_local(Vector3(0, TaipeiOutbreakDressing.SCOOTER_STAND, 0)), v[1], Color(0, 0, 0, 0)])
			boxes.append([(v[2] as Transform3D) * Vector3(0, 0.5, 0), Vector3(0.6, 1.0, 1.7), (v[2] as Transform3D).basis])
		else:
			multi.call(VehicleModels.mesh(v[0], v[1]), [[v[2], Color.WHITE, Color(0, 0, 0, 0)]], 0.0, FAR + 60.0, true, "")
			for b : Array in VehicleModels.SOLID[v[0]]:
				boxes.append([(v[2] as Transform3D) * (b[0] as Vector3), b[1], (v[2] as Transform3D).basis])
	multi.call(TaipeiOutbreakDressing.scooter_mesh(TaipeiOutbreakDressing.scooter_paint()), scooters, 0.0, 34.0, true, "")
	multi.call(TaipeiOutbreakDressing.scooter_far(), scooters, 34.0, FAR + 60.0, false, "")
	for p : Array in street.parts.get("pole_side", []) if lane else []:
		boxes.append([(p[0] as Transform3D).origin + Vector3(0, 2.0, 0), Vector3(0.3, 4.0, 0.3), Basis.IDENTITY])
	var kit := {"draws": draws, "hold": hold, "boxes": boxes}
	_kits[id] = kit
	return kit


static func clear_cache() -> void:
	_kits.clear()
#endregion


#region The far copies
const FAR_PICTURE := "res://assets/street/city/city_far.webp"
const FAR_NIGHT := "res://assets/street/city/city_far_night.webp"
const FAR_PLACES := "res://assets/street/city/city_far.json"


## The flat copies' squares: a row belongs to one, drawn and shaded with the others in it.
const FAR_CELL := 350.0
var _far_cell := FAR_CELL
static var _far_mats : Array[ShaderMaterial] = []


func _make_far() -> void:
	var where : Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FAR_PLACES)) if FileAccess.file_exists(FAR_PLACES) else {}
	if _far_mats.is_empty():
		for f : String in ["city_far.gdshader", "city_far_card.gdshader"]:
			var mat := ShaderMaterial.new()
			mat.shader = load("res://assets/street/city/" + f)
			if ResourceLoader.exists(FAR_PICTURE):
				mat.set_shader_parameter("pictures", load(FAR_PICTURE))
			if ResourceLoader.exists(FAR_NIGHT):
				mat.set_shader_parameter("night", load(FAR_NIGHT))
			_far_mats.append(StreetKit.follow(mat))
	var mats := _far_mats
	var lists := {}
	for i in rows.size():
		var c := (rows[i][2] as Rect2).get_center()
		var key := "%s_%d_%d" % [rows[i][0], floori(c.x / _far_cell), floori(c.y / _far_cell)]
		if !lists.has(key):
			lists[key] = []
		_far_index.append((lists[key] as Array).size())
		_far_key.append(key)
		lists[key].append(rows[i][1])
	var meshes := {}
	for key : String in lists:
		var id := key.get_slice("_", 0)
		if !meshes.has(id):
			meshes[id] = [far_mesh(id, where.get(id, {}), mats[0], false), far_mesh(id, where.get(id, {}), mats[1], true)]
		_far[key] = []
		for part in 2:
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_custom_data = true
			mm.mesh = meshes[id][part]
			var list : Array = lists[key]
			mm.instance_count = list.size()
			for i in list.size():
				mm.set_instance_transform(i, list[i])
				mm.set_instance_custom_data(i, Color(1, _roof_of(i, key), 0, 0))
			var mmi := MultiMeshInstance3D.new()
			mmi.name = ("Far_" if part == 0 else "Tops_") + key
			mmi.multimesh = mm
			if part == 1:
				mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(mmi)
			_far[key].append(mm)


## Which roof a flat copy has (city_far.gdshader): 0..1. Offices and stores keep theirs.
static func _roof_of(i: int, key: String) -> float:
	return 1.0 if key.begins_with("o") else float(absi(hash(Vector2i(i, hash(key)))) % 1000) / 1000.0


## Whether a row's flat copy is drawn ([member put_away]: those that are not).
func _flat(row: int, on: bool) -> void:
	if on:
		put_away.erase(row)
	else:
		put_away[row] = true
	for mm : MultiMesh in _far[_far_key[row]]:
		mm.set_instance_custom_data(_far_index[row], Color(1.0 if on else 0.0, _roof_of(_far_index[row], _far_key[row]), 0, 0))


## The flat copy of [param id]: a box for each house of it, its photographs ([param where]: front, back, a, b, roof -> [x, y, w, h] parts of the picture)
## on the faces; [param tops]: only the roofs' sheds and tanks, on cards.
static func far_mesh(id: String, where: Dictionary, mat: Material, tops: bool) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var size := CityStamps.size_of(id)
	var top := CityStamps.height_of(id) + CityStamps.HEAD   # the pictures' height
	var quad := func(p: Array, n: Vector3, side: String, uv: Array, cut: bool) -> void:
		if cut != tops:
			return
		var r : Array = where.get(side, [0.0, 0.0, 1.0, 1.0])
		for i : int in [0, 2, 1, 0, 3, 2]:   # clockwise from outside
			var u : Vector2 = uv[i]
			st.set_normal(n)
			st.set_uv(Vector2(r[0] + r[2] * u.x, r[1] + r[3] * u.y))
			st.add_vertex(p[i])
	var over := CityStamps.over_of(id)
	for l : Array in CityStamps.lots(id):   # [x0, x1, height]
		var u0 : float = l[0] / size.x
		var u1 : float = l[1] / size.x
		var h : float = l[2]
		var v0 := 1.0 - h / top
		var v1 := 1.0
		# front (as one looks at it, x runs to the right), back (mirrored), roof; a side where it is seen
		quad.call([Vector3(l[0], 0, 0), Vector3(l[1], 0, 0), Vector3(l[1], h, 0), Vector3(l[0], h, 0)], Vector3.BACK, "front", [Vector2(u0, v1), Vector2(u1, v1), Vector2(u1, v0), Vector2(u0, v0)], false)
		quad.call([Vector3(l[1], 0, -size.y), Vector3(l[0], 0, -size.y), Vector3(l[0], h, -size.y), Vector3(l[1], h, -size.y)], Vector3.FORWARD, "back", [Vector2(1.0 - u1, v1), Vector2(1.0 - u0, v1), Vector2(1.0 - u0, v0), Vector2(1.0 - u1, v0)], false)
		quad.call([Vector3(l[0], h - 0.9, 0), Vector3(l[1], h - 0.9, 0), Vector3(l[1], h - 0.9, -size.y), Vector3(l[0], h - 0.9, -size.y)], Vector3.UP, "roof", [Vector2(u0, 1), Vector2(u1, 1), Vector2(u1, 0), Vector2(u0, 0)], false)
		for s : Array in [["b", l[1], Vector3.RIGHT], ["a", l[0], Vector3.LEFT]]:
			var a := Vector3(s[1], 0, 0 if s[0] == "b" else -size.y)
			var b := Vector3(s[1], 0, -size.y if s[0] == "b" else 0.0)
			quad.call([a, b, b + Vector3(0, h, 0), a + Vector3(0, h, 0)], s[2], s[0], [Vector2(0, 1), Vector2(1, 1), Vector2(1, v0), Vector2(0, v0)], false)
		# what stands on the roof
		for z : Array in [[-over * 0.5 - 1.6, "front", false], [-size.y + 2.0, "back", true]]:
			var pts := [Vector3(l[0], h, z[0]), Vector3(l[1], h, z[0]), Vector3(l[1], top, z[0]), Vector3(l[0], top, z[0])]
			var uvs := [Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, 0), Vector2(u0, 0)]
			if z[2]:
				uvs = uvs.map(func(q: Vector2) -> Vector2: return Vector2(1.0 - q.x, q.y))
			quad.call(pts, Vector3.UP, z[1], uvs, true)
	st.index()
	st.set_material(mat)
	return st.commit()
#endregion
