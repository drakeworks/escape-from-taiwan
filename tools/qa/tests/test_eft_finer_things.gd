extends "res://tools/qa/test_case.gd"
## WP-224 to WP-229: what the sweep of checkpoint 0263 found blocky or bare.
## - Every part the tables of the street, the shops and the rooms name is there (a name without a part drew nothing, and said nothing).
## - Every trade has shelves of its own: no two that sell different things share all their fittings (WP-226).
## - What grows is drawn with leaves cut out of the leaves' sheet, near and far, and goes with its bed or its cage (WP-225).
## - Every vehicle left in the streets has a cabin behind its glass (WP-228).
## - A room that is filled (WP-229) has things in it, none in another, none at a place that is to stay free; groups on open ground likewise.


func _names(v: Variant, out: Dictionary) -> void:
	if v is Array and v.size() > 1 and v[0] is String and (v[1] is float or v[1] is int):
		out[v[0]] = true
	elif v is Array:
		for x in v:
			_names(x, out)
	elif v is Dictionary:
		for k in v:
			_names(v[k], out)


func run() -> void:
	# ---- names
	var named := {}
	_names(StreetKit.GROUPS, named)
	for k in StreetKit.FITTINGS:
		for n in StreetKit.FITTINGS[k][0]:
			named[n] = true
		_names(StreetKit.FITTINGS[k][1], named)
	for d : Dictionary in [StreetKit.TAKES, RoomKit.TAKES, HomeKit.SOLID, StreetKit.WITH]:
		for k in d:
			named[k] = true
	for k in StreetKit.WITH:
		named[StreetKit.WITH[k]] = true
	for k in StreetKit.OTHERS:
		for n in StreetKit.OTHERS[k]:
			named[n] = true
	for k in RoomKit.FILLS:
		for list in ["tall", "low", "hung", "middle", "about"]:
			for n in RoomKit.FILLS[k].get(list, []):
				named[n] = true
	for n in StreetKit.LEAFY + StreetKit.MARKET + StreetKit.BIG + StreetKit.LANDMARK:
		named[n] = true
	var gone := named.keys().filter(func(n: String) -> bool: return !ResourceLoader.exists(StreetKit.DIR + n + ".gltf"))
	check(named.size() > 120 and gone.is_empty(), "%d parts named in the tables, all there %s" % [named.size(), gone])

	# ---- trades
	var same := []
	var seen := {}
	for k in StreetKit.FITTINGS:
		var f : Array = StreetKit.FITTINGS[k][0].duplicate()
		if f.is_empty():
			continue
		f.sort()
		var key := str(f)
		if seen.has(key):
			same.append("%s = %s" % [k, seen[key]])
		seen[key] = k
	check(same.is_empty() and seen.size() >= 10, "%d trades with shelves, each its own %s" % [seen.size(), same])

	# ---- plants
	var bare := []
	for n : String in StreetKit.LEAFY:
		for far : String in ["", "_far"]:
			if !ResourceLoader.exists(StreetKit.DIR + n + far + ".gltf"):
				continue
			var m := StreetKit.part_mesh(n + far)
			var uv : PackedVector2Array = m.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
			var leaves := 0
			for q in uv:
				leaves += 1 if q.x + q.y > 0.012 else 0
			if leaves < uv.size() * 0.12 or (m.surface_get_material(0) as ShaderMaterial).shader.resource_path.get_file() != "leaf.gdshader":
				bare.append("%s%s %d of %d" % [n, far, leaves, uv.size()])
	check(bare.is_empty(), "everything that grows is mostly leaves of the sheet %s" % [bare])
	check(float(StreetKit.leaf_material(true).get_shader_parameter("wind")) == 0.0 and StreetKit.leaf_material().get_shader_parameter("wind") == null, "no wind blows indoors")

	# ---- vehicles
	var blind := []
	var types := {}
	for k in VehicleModels.PAINT:
		types[VehicleModels.PAINT[k][0]] = true
	for t : String in types:
		var m := VehicleModels.mesh(t, Color.WHITE)
		var mat := m.surface_get_material(0) as ShaderMaterial
		if mat == null or mat.get_shader_parameter("cab_lo") == null or (mat.get_shader_parameter("cab_hi") as Vector3).z <= (mat.get_shader_parameter("cab_lo") as Vector3).z:
			blind.append(t)
	check(types.size() >= 5 and blind.is_empty(), "%d kinds of vehicle have a cabin behind their glass %s" % [types.size(), blind])

	# ---- filling
	var bad := []
	var least := 99
	for kind in RoomKit.FILLS:
		for size in [Vector2(6.0, 5.0), Vector2(13.0, 10.0)]:
			var kit := StreetKit.new()
			var furn := MeshKit.new()
			var rooms := RoomKit.new(kit, furn, MeshKit.new())
			var r := Rect2(Vector2(20.0, -40.0), size)
			var door := Vector3(r.get_center().x, r.position.y, 1.5)
			var n := rooms.fill_room(r, 3.0, kind, [door], "n", "", 0.9)
			least = mini(least, n)
			var boxes : Array[Rect2] = []
			for part in kit.parts:
				for p : Array in kit.parts[part]:
					var b := StreetKit.part_mesh(part).get_aabb()
					if b.end.y < 0.35 or (p[0] as Transform3D).origin.y > 3.5:
						continue
					var w : AABB = (p[0] as Transform3D) * b
					boxes.append(Rect2(w.position.x, w.position.z, w.size.x, w.size.z))
			for i in boxes.size():
				if !r.grow(0.06).encloses(boxes[i]):
					bad.append("%s: out of the room" % kind)
				if boxes[i].grow(door.z - 0.4).has_point(Vector2(door.x, door.y)):
					bad.append("%s: in the door" % kind)
				for j in i:
					if boxes[i].grow(-0.04).intersects(boxes[j].grow(-0.04)):
						bad.append("%s: one in another" % kind)
	check(least >= 2 and bad.is_empty(), "%d kinds of room, small and large: at least %d things in each, none in another or in the door %s" % [RoomKit.FILLS.size(), least, bad.slice(0, 5)])
	var off := []
	for kind in StreetKit.GROUPS:
		var kit := StreetKit.new()
		kit.solids = MeshKit.new()
		var keep := Vector3(15, 12, 4.0)
		var n := kit.scatter(Rect2(0, 0, 40, 24), 0.0, kind, 6, [keep])
		var near := 0
		for part in kit.parts:
			for p : Array in kit.parts[part]:
				near += 1 if Vector2((p[0] as Transform3D).origin.x - keep.x, (p[0] as Transform3D).origin.z - keep.y).length() < keep.z - 0.2 else 0
		if n < 4 or near > 0:
			off.append("%s: %d placed, %d where it is to stay free" % [kind, n, near])
	check(off.is_empty(), "groups on open ground find their places and keep off what is to stay free %s" % [off])
