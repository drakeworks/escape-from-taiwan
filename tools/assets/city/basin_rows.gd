extends SceneTree
## WP-232: from the plan of tools/assets/city/basin_plan.py (/tmp/basin) the houses and hills of [BasinCity]: res://assets/street/city/basin.res, and /tmp/basin/rects.f32 for the ground's
## picture (basin_paint.py). godot --headless --path . --script res://tools/assets/city/basin_rows.gd
const NEAR := 2400.0
const SLICES := 10
const AS := {"a1": "a1", "a2": "a3", "a3": "a3", "a4": "l2", "a5": "l5", "a6": "l6", "l1": "l1", "l2": "l2", "l3": "l3", "l4": "l1", "l5": "l5", "l6": "l6", "m1": "m1", "m2": "m1", "m3": "l5", "o1": "o1", "o2": "o1", "o3": "o3", "o4": "o3"}
const AS_PAIR := {"a1": "a1", "a3": "a1", "l1": "l1", "l2": "l1", "l3": "l3", "l5": "l5", "l6": "l6", "m1": "m1"}


## Where there is power: the old government quarter, the airport, the data halls of Neihu, the hospital quarter by the station, across the river: [x, z, how far, how much of it].
const POWER := [[-4900.0, -260.0, 430.0, 0.42], [-1150.0, -3350.0, 620.0, 0.30], [2300.0, -3150.0, 720.0, 0.50], [-3300.0, 1500.0, 380.0, 0.34], [-5450.0, -2350.0, 300.0, 0.30], [1900.0, -980.0, 330.0, 0.26], [-2300.0, -2650.0, 300.0, 0.30], [-900.0, 1150.0, 240.0, 0.22]]
const WARM := Color(1.0, 0.62, 0.28)
const COOL := Color(0.78, 0.92, 1.0)
const SODIUM := Color(1.0, 0.50, 0.14)


static func _power(p: Vector2) -> float:
	var most := 0.0
	for q : Array in POWER:
		var d := p.distance_to(Vector2(q[0], q[1])) / float(q[2])
		most = maxf(most, float(q[3]) * smoothstep(1.0, 0.65, d))
	return most


static func _light(into: Array, at: Vector3, size: float, c: Color, kind := 1.0) -> void:
	into.append_array([size, 0.0, 0.0, at.x, 0.0, size, 0.0, at.y, 0.0, 0.0, size, at.z, c.r, c.g, c.b, kind])


## The street lamps where there is power, the airport's lights, the red ones on the towers.
static func _lamps(plan: Dictionary, into: Array, rng: RandomNumberGenerator) -> void:
	for r : Array in plan.roads:
		var along := float(r[4])
		while along < float(r[5]):
			along += 46.0
			for side : float in [-1.0, 1.0]:
				var off := float(r[2]) + side * (float(r[3]) * 0.5 - 2.0)
				var p := Vector2(off, along) if r[1] == "z" else Vector2(along, off)
				if maxf(absf(p.x), absf(p.y)) < 720.0 or rng.randf() > _power(p) * 2.4:
					continue
				_light(into, Vector3(p.x, 8.6, p.y), 1.5, SODIUM * 1.1)
	for k in 44:                                   # the runway: its edges white, its ends green and red
		for z : float in [-3790.0, -3730.0]:
			_light(into, Vector3(-2480.0 + k * 56.0, 0.7, z), 1.1, Color(1.0, 0.95, 0.8))
	for k in 7:
		_light(into, Vector3(-2500.0, 0.7, -3790.0 + k * 10.0), 1.3, Color(0.15, 1.0, 0.35))
		_light(into, Vector3(-10.0, 0.7, -3790.0 + k * 10.0), 1.3, Color(1.0, 0.12, 0.08))
	for k in 9:                                    # floodlights over the apron
		_light(into, Vector3(-1700.0 + k * 130.0, 26.0, -3240.0), 3.4, Color(0.9, 0.96, 1.0) * 1.5)
	for l : Array in plan.landmarks:
		_light(into, Vector3(l[1], float(l[3]) + 9.0, l[2]), 2.6, Color(1.0, 0.08, 0.04) * 1.6, 2.0 + rng.randf())


func _init() -> void:
	var plan : Dictionary = JSON.parse_string(FileAccess.get_file_as_string("/tmp/basin/plan.json"))
	var bad := FileAccess.get_file_as_bytes("/tmp/basin/bad.u8")
	var bs : float = plan.bad[0]
	var bn : int = plan.bad[1]
	var R : float = plan.R
	var is_bad := func(p: Vector2) -> bool:
		var i := int((p.x + R) / bs)
		var j := int((p.y + R) / bs)
		return i < 0 or j < 0 or i >= bn or j >= bn or bad[j * bn + i] != 0
	var keep := (plan.keep as Array).map(func(k: Array) -> Rect2: return Rect2(k[0], k[1], k[2] - k[0], k[3] - k[1]))
	var rng := RandomNumberGenerator.new()
	rng.seed = 232
	var out := {}
	var burns := []
	var lamp := RandomNumberGenerator.new()          # (its own dice: the houses stay as they are)
	lamp.seed = 2320
	var rects := PackedFloat32Array()
	var n := 0
	for b : Array in plan.blocks:
		n += 1
		var r := Rect2(b[0], b[1], b[2] - b[0], b[3] - b[1]).grow(-4.0)
		var c := r.get_center()
		if c.length() > R:
			continue        # beyond this the ground's picture shows the roofs
		var mine := keep.filter(func(k: Rect2) -> bool: return k.intersects(r))
		var f := CityFabric.new()
		var offices := (0.62 if c.x > 800.0 and c.y < -2700.0 else 0.0) + (0.30 if absf(c.y + 2080.0) < 200.0 or absf(c.x + 1600.0) < 180.0 or absf(c.y + 850.0) < 150.0 else 0.05)
		if rng.randf() < offices and r.size.x > 70.0 and r.size.y > 52.0:
			f.modern(r, mine, n)
		else:
			f.dense(r, [true, true, true, true], mine, n)
		for row : Array in f.rows:
			var rect : Rect2 = row[2]
			var m := rect.get_center()
			if is_bad.call(m) or is_bad.call(rect.position) or is_bad.call(rect.end):
				continue
			var id : String = AS.get(row[0], "l1")
			var xf : Transform3D = row[1]
			var far := m.length() > NEAR
			var high := 1.0
			var tower : bool = id.begins_with("o")
			if tower:
				high = rng.randf_range(0.55, 1.25)
			elif rng.randf() < (0.05 if far else 0.035) and id != "l5" and id != "l6":      # a tower of flats among them
				high = rng.randf_range(2.0, 3.4)
			else:
				high = rng.randf_range(0.86, 1.16)
			if far and !tower:
				if absf(xf.basis.z.normalized().z) > 0.5:
					if xf.basis.z.z > 0.0:
						continue        # its neighbour's block covers it
					id = AS_PAIR[id]
			var kind := "%s %s %d" % [id, "pair" if far and !tower and absf(xf.basis.z.normalized().z) > 0.5 else "near", int(fposmod(atan2(m.y, m.x), TAU) / TAU * SLICES)]
			if !out.has(kind):
				out[kind] = []
			var s0 := CityStamps.size_of(row[0]).x
			var s1 := CityStamps.size_of(id).x
			var q := xf.basis * Basis.from_scale(Vector3(s0 / s1, high, 1.0))
			(out[kind] as Array).append_array([q.x.x, q.y.x, q.z.x, xf.origin.x, q.x.y, q.y.y, q.z.y, -0.3, q.x.z, q.y.z, q.z.z, xf.origin.z, 1.0, rng.randf(), rng.randf(), rng.randf()])
			var here := _power(m)
			for k in 4:
				if lamp.randf() < (here if here > 0.02 else 0.012):
					var up := CityStamps.low_of(id)
					var at := Transform3D(q, Vector3(xf.origin.x, -0.3, xf.origin.z)) * Vector3(lamp.randf_range(0.6, s1 - 0.6), (floorf(lamp.randf() * up / 3.2) + 0.55) * 3.2, 0.5)
					var cool := lamp.randf() < (0.55 if tower else 0.4) and here > 0.02
					_light(burns, at, 0.95 if here > 0.02 else 0.7, (COOL if cool else WARM) * (lamp.randf_range(0.6, 1.2) if here > 0.02 else 0.45))
			rects.append_array(PackedFloat32Array([rect.position.x, rect.position.y, rect.size.x, rect.size.y, CityStamps.height_of(row[0]) * high]))
		f.free()
	var res := BasinPlan.new()
	for k in out:
		out[k] = PackedFloat32Array(out[k])
	res.rows = out
	res.hills = _hills(plan)
	_lamps(plan, burns, lamp)
	res.lights = PackedFloat32Array(burns)
	print("BASIN lights ", burns.size() / 16)
	var total := 0
	for k in out:
		total += (out[k] as PackedFloat32Array).size() / 16
	print("BASIN rows ", total, " in ", out.size(), " draws; hills ", res.hills.surface_get_array_index_len(0) / 3, " triangles; saved ", ResourceSaver.save(res, "res://assets/street/city/basin.res", ResourceSaver.FLAG_COMPRESS))
	FileAccess.open("/tmp/basin/rects.f32", FileAccess.WRITE).store_buffer(rects.to_byte_array())
	quit()


func _hills(plan: Dictionary) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var inner := float(plan.height[0]) * float(plan.height[1]) * 0.5
	for g : Array in [["height", plan.height], ["far", plan.far]]:
		var h := FileAccess.get_file_as_bytes("/tmp/basin/%s.f32" % g[0]).to_float32_array()
		var step : float = g[1][0]
		var n : int = g[1][1]
		var w := n + 1
		var org := -n * step * 0.5
		var at := func(i: int, j: int) -> Vector3:
			i = clampi(i, 0, n)
			j = clampi(j, 0, n)
			return Vector3(org + i * step, h[j * w + i], org + j * step)
		for j in n:
			for i in n:
				var p := [at.call(i, j), at.call(i + 1, j), at.call(i + 1, j + 1), at.call(i, j + 1)]
				if g[0] == "far" and maxf(absf(p[0].x), absf(p[2].x)) <= inner + 1.0 and maxf(absf(p[0].z), absf(p[2].z)) <= inner + 1.0:
					continue
				if p.all(func(q: Vector3) -> bool: return q.y < 0.01):
					continue
				var order := [0, 1, 2, 0, 2, 3] if absf(p[0].y - p[2].y) < absf(p[1].y - p[3].y) else [0, 1, 3, 1, 2, 3]
				for k : int in order:
					var c := [[0, 0], [1, 0], [1, 1], [0, 1]][k] as Array
					var a : int = i + c[0]
					var b : int = j + c[1]
					var up := Vector3(at.call(a - 1, b).y - at.call(a + 1, b).y, 2.0 * step, at.call(a, b - 1).y - at.call(a, b + 1).y).normalized()
					var v : Vector3 = p[k]
					st.set_normal(up)
					if v.y < 0.01:
						v.y = -4.0 if g[0] == "far" else -1.5      # its foot goes into the ground
					st.add_vertex(v)
	st.index()
	return st.commit()
