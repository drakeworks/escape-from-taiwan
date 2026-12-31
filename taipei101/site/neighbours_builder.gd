@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name T101NeighboursBuilder
extends Node3D
## Buildings around Taipei 101.
##
## Named neighbours are placed at their published coordinates (V) with massing and facades reconstructed from
## photographs and published heights/floor counts (E for footprints and detailing):
## Taipei Nan Shan Plaza (272 m), TWTC Exhibition Hall 1 (with the skybridge to the Taipei 101 Mall), TWTC
## International Trade Building (142.9 m), Grand Hyatt Taipei (104 m), Taipei International Convention Center
## (49 m). Remaining blocks get plausible generic buildings (E), seeded so the city is identical every run.
##
## Each building is one mesh (one draw call per material) with a box collider and an occluder.

@export var build_on_ready := true
@export var generic_seed := 101
## Generic buildings beyond this distance from the tower are skipped (keeps the draw distance sensible).
@export var generic_radius := 650.0
## Extra areas (x, z) kept free of generic buildings, e.g. a hand-built game district. Plots there are
## skipped after their random values are drawn, so every other generic building stays identical.
@export var reserved_rects : Array[Rect2] = []
## The named buildings in the street kit's glass, stone and cladding (WP-208), as the game shows them; off: the showcase's plain materials.
@export var street_look := false
## Generic buildings built in the last build(): [centre, size] pairs (for tests and tools).
var generic_solids : Array = []

var building_count := 0
var _body : StaticBody3D


func _ready() -> void:
	if build_on_ready:
		build()


func build() -> void:
	for c in get_children():
		c.queue_free()
	_body = StaticBody3D.new()
	_body.name = "Colliders"
	add_child(_body)
	_nan_shan_plaza()
	_twtc_hall_1()
	_twtc_trade_building()
	_grand_hyatt()
	_ticc()
	_generic_city()


## [param storey], [param foot]: where a glazed building's floors are, so the panes and the rooms behind them fit (street_look).
func _kit(storey := 3.8, foot := 0.15) -> MeshKit:
	var k := MeshKit.new()
	k.collide = false
	T101Materials.apply(k, ["neighbour_glass_blue", "neighbour_glass_silver", "neighbour_glass_green", "neighbour_stone",
		"neighbour_concrete", "neighbour_tile_red", "frame_metal", "spandrel", "glass_clear", "black_metal",
		"steel_brushed", "emissive_warm", "emissive_white", "emissive_sign_red", "emissive_sign_blue", "stone_beige",
		"granite_dark", "white_paint", "concrete"])
	if street_look:
		var pane := Vector2(1.5, storey)
		k.set_material("neighbour_glass_blue", StreetKit.curtain_material(Color(0.30, 0.42, 0.50), pane, foot))
		k.set_material("neighbour_glass_silver", StreetKit.curtain_material(Color(0.42, 0.48, 0.51), pane, foot))
		k.set_material("neighbour_glass_green", StreetKit.curtain_material(Color(0.28, 0.42, 0.38), pane, foot))
		for w : Array in [["neighbour_stone", "sand_upright"], ["neighbour_concrete", "panel_white"], ["neighbour_tile_red", "oxblood"], ["spandrel", "panel_grey"], ["white_paint", "panel_white"]]:
			k.set_material(w[0], StreetKit.wall_material(w[1], foot + storey, storey, 0.15))
	return k


func _finish(kit: MeshKit, node_name: String, solids: Array, visibility_end := 0.0) -> void:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = kit.commit()
	if visibility_end > 0.0:
		mi.visibility_range_end = visibility_end
	add_child(mi)
	for s in solids:
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = s[1]
		cs.shape = sh
		cs.position = s[0]
		_body.add_child(cs)
		var occ := OccluderInstance3D.new()
		var bo := BoxOccluder3D.new()
		bo.size = s[1] * 0.96
		occ.occluder = bo
		occ.position = s[0]
		mi.add_child(occ)
	building_count += 1


## Banded curtain-wall tower: per-storey spandrel + glass, optional taper.
func _banded_tower(kit: MeshKit, c: Vector2, half0: Vector2, half1: Vector2, y0: float, y1: float, storey: float, glass: String, band: String, chamfer := 0.0) -> void:
	var floors := int((y1 - y0) / storey)
	for f in floors:
		var ya := y0 + f * storey
		var yb := ya + storey
		var t0 := float(f) / floors
		var t1 := float(f + 1) / floors
		var ha := half0.lerp(half1, t0)
		var hb := half0.lerp(half1, t1)
		var hs := half0.lerp(half1, (t0 + t1) * 0.5)
		kit.loft(band, _chamfered(c, ha + Vector2(0.08, 0.08), chamfer), ya, _chamfered(c, hs + Vector2(0.08, 0.08), chamfer), ya + storey * 0.28)
		kit.loft(glass, _chamfered(c, hs, chamfer), ya + storey * 0.28, _chamfered(c, hb, chamfer), yb)


static func _chamfered(c: Vector2, h: Vector2, ch: float) -> PackedVector2Array:
	if ch <= 0.0:
		return T101Plan.rect(c, h)
	return PackedVector2Array([
		c + Vector2(h.x, h.y - ch), c + Vector2(h.x - ch, h.y), c + Vector2(-h.x + ch, h.y), c + Vector2(-h.x, h.y - ch),
		c + Vector2(-h.x, -h.y + ch), c + Vector2(-h.x + ch, -h.y), c + Vector2(h.x - ch, -h.y), c + Vector2(h.x, -h.y + ch)])


# ------------------------------------------------------------------------------------------------ named

## Taipei Nan Shan Plaza (V: 272 m, 48 floors, mall + office tower + diamond-shaped art pavilion facing
## Songren Rd; "stacked box-like" commercial facility). E: footprints, taper, crown.
func _nan_shan_plaza() -> void:
	var data : Dictionary = T101SiteLayout.NEIGHBOURS["Taipei Nan Shan Plaza"]
	var c : Vector2 = data["pos"]
	var kit := _kit(4.6, 0.0)
	var top : float = data["height"]
	var roof := top - 22.0
	# Tower: chamfered square tapering from 27 m to 23 m half-width, fine vertical fins.
	_banded_tower(kit, c, Vector2(27, 27), Vector2(22.5, 22.5), 0.0, roof, 4.6, "neighbour_glass_silver", "spandrel", 6.0)
	# Crown: two stepped glass lanterns.
	kit.loft("neighbour_glass_silver", _chamfered(c, Vector2(22, 22), 6.0), roof, _chamfered(c, Vector2(17, 17), 5.0), roof + 12.0, false, false)
	kit.loft("frame_metal", _chamfered(c, Vector2(17, 17), 5.0), roof + 12.0, _chamfered(c, Vector2(11, 11), 3.0), top, false, true)
	# Stacked-box mall west of the tower (7 floors ~ 45 m), boxes offset like a stack.
	var boxes := [[Vector2(-70, 10), Vector2(30, 34), 0.0, 13.0], [Vector2(-74, 6), Vector2(27, 30), 13.0, 26.0],
		[Vector2(-64, 14), Vector2(28, 28), 26.0, 38.0], [Vector2(-70, 8), Vector2(24, 26), 38.0, 46.0]]
	var solids := [[Vector3(c.x, roof * 0.5, c.y), Vector3(52, roof, 52)]]
	for b in boxes:
		var bc : Vector2 = c + b[0]
		kit.loft("neighbour_stone", T101Plan.rect(bc, b[1]), b[2], T101Plan.rect(bc, b[1]), b[3] - 1.2, false, true)
		kit.loft("neighbour_glass_blue", T101Plan.rect(bc, b[1] + Vector2(0.2, 0.2)), b[3] - 1.2 - 3.0, T101Plan.rect(bc, b[1] + Vector2(0.2, 0.2)), b[3] - 1.2)
		kit.loft("glass_clear", T101Plan.rect(bc, b[1] - Vector2(1, 1)), b[3] - 1.2, T101Plan.rect(bc, b[1] - Vector2(1, 1)), b[3], false, true)
		solids.append([Vector3(bc.x, (b[2] + b[3]) * 0.5, bc.y), Vector3(b[1].x * 2, b[3] - b[2], b[1].y * 2)])
	# Diamond pavilion facing Songren Rd (east): diagonal lattice faces.
	var dc := c + Vector2(80, 40)
	var dh := 14.0
	kit.loft("neighbour_glass_green", PackedVector2Array([dc + Vector2(12, 0), dc + Vector2(0, 12), dc + Vector2(-12, 0), dc + Vector2(0, -12)]), 0.15,
		PackedVector2Array([dc + Vector2(16, 0), dc + Vector2(0, 16), dc + Vector2(-16, 0), dc + Vector2(0, -16)]), dh, false, true)
	for k in 8:
		kit.tube("frame_metal", Vector3(dc.x + 14.0, 0.15 + k * 1.7, dc.y - 2 + k * 0.4), Vector3(dc.x + 4 + k, dh, dc.y + 12 - k), 0.12, 4)
	solids.append([Vector3(dc.x, dh * 0.5, dc.y), Vector3(28, dh, 28)])
	_name_sign(kit, "NAN SHAN", Vector3(c.x - 70, 47.5, c.y + 44.5))
	_finish(kit, "NanShanPlaza", solids)


## TWTC Exhibition Hall 1 (V: exhibition hall with a 2F skybridge to Taipei 101). E: massing 120 x 100 x 26 m,
## vertical ribbed facade, entrance canopy on Xinyi Rd.
func _twtc_hall_1() -> void:
	var data : Dictionary = T101SiteLayout.NEIGHBOURS["TWTC Exhibition Hall 1"]
	var c : Vector2 = data["pos"]
	var kit := _kit()
	var half := Vector2(58, 48)
	var h : float = data["height"]
	kit.loft("neighbour_concrete", T101Plan.rect(c, half), 0.15, T101Plan.rect(c, half), h, false, true)
	# Vertical ribs on every face.
	for side in [-1.0, 1.0]:
		for k in range(int(half.x * 2.0 / 3.0)):
			var x := c.x - half.x + k * 3.0
			kit.box("white_paint", Vector3(x, h * 0.5 + 3.0, c.y + side * (half.y + 0.25)), Vector3(0.5, h - 6.0, 0.5))
		for k in range(int(half.y * 2.0 / 3.0)):
			var z := c.y - half.y + k * 3.0
			kit.box("white_paint", Vector3(c.x + side * (half.x + 0.25), h * 0.5 + 3.0, z), Vector3(0.5, h - 6.0, 0.5))
	# Glazed ground floor on the Xinyi Rd side with entrance canopy.
	kit.box("neighbour_glass_blue", Vector3(c.x, 3.0, c.y + half.y + 0.05), Vector3(half.x * 2.0 - 8.0, 5.6, 0.1))
	kit.box("frame_metal", Vector3(c.x, 6.4, c.y + half.y + 5.0), Vector3(40, 0.5, 10))
	_name_sign(kit, "TWTC  EXHIBITION HALL 1", Vector3(c.x, h - 3.0, c.y + half.y + 0.6))
	# Skybridge to the Taipei 101 Mall across Shifu Rd at 2F level (V: 2F aerial bridge; E: route). It lands on
	# the mall's west corridor and is walkable; the exhibition-hall end is a closed glass door.
	var y0 := T101Spec.elevation(2)
	var bz := -20.0
	var bx0 := c.x + half.x
	var bx1 := T101SiteLayout.PODIUM.position.x + 0.6   # meets the mall floor's edge (it overlapped it: WP-140)
	var bl := bx1 - bx0
	var bmx := (bx0 + bx1) * 0.5
	kit.box("frame_metal", Vector3(bmx, y0 - 0.47, bz), Vector3(bl, 0.9, 6.4))   # 2 cm under the walkway (WP-140)
	kit.box("granite_dark", Vector3(bmx, y0 - 0.01, bz), Vector3(bl, 0.02, 5.6))
	kit.box("glass_clear", Vector3(bmx, y0 + 1.7, bz - 2.95), Vector3(bl, 3.4, 0.08))
	kit.box("glass_clear", Vector3(bmx, y0 + 1.7, bz + 2.95), Vector3(bl, 3.4, 0.08))
	kit.box("frame_metal", Vector3(bmx, y0 + 3.55, bz), Vector3(bl, 0.3, 6.2))
	for k in int(bl / 6.0) + 1:
		var x := bx0 + k * bl / int(bl / 6.0)
		for side : float in [-1.0, 1.0]:
			kit.box("frame_metal", Vector3(x, y0 + 1.7, bz + side * 3.0), Vector3(0.12, 3.5, 0.12))
	kit.box("emissive_warm", Vector3(bmx, y0 + 3.38, bz), Vector3(bl - 2.0, 0.04, 0.4))
	var door := Node3D.new()
	add_child(door)
	var dkit := MeshKit.new()
	T101Materials.apply(dkit, T101Fit.KEYS)
	T101Fit.locked_door(dkit, door, Vector3(bx0 + 0.1, y0, bz), Vector3.RIGHT, "TWTC Exhibition Hall 1", "The exhibition hall is closed today.", 4.0, 2.8)
	dkit.build_into(door, "HallDoor", true)
	# Bridge colliders (floor + glass sides) without occluders.
	for b in [[Vector3(bmx, y0 - 0.45, bz), Vector3(bl, 0.9, 6.4)], [Vector3(bmx, y0 + 1.7, bz - 2.95), Vector3(bl, 3.4, 0.1)],
			[Vector3(bmx, y0 + 1.7, bz + 2.95), Vector3(bl, 3.4, 0.1)]]:
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = b[1]
		cs.shape = sh
		cs.position = b[0]
		_body.add_child(cs)
	_finish(kit, "TWTC_Hall1", [[Vector3(c.x, h * 0.5, c.y), Vector3(half.x * 2, h, half.y * 2)]])


## TWTC International Trade Building (V: 142.9 m, 34 storeys). E: 48 m square, horizontal ribbon windows,
## recessed crown.
func _twtc_trade_building() -> void:
	var data : Dictionary = T101SiteLayout.NEIGHBOURS["TWTC International Trade Building"]
	var c : Vector2 = data["pos"]
	var kit := _kit(3.9, 0.0)
	var h : float = data["height"]
	_banded_tower(kit, c, Vector2(23, 23), Vector2(23, 23), 0.0, h - 8.0, 3.9, "neighbour_glass_blue", "neighbour_stone", 3.0)
	kit.loft("neighbour_stone", _chamfered(c, Vector2(20, 20), 3.0), h - 8.0, _chamfered(c, Vector2(18, 18), 3.0), h, false, true)
	_name_sign(kit, "INTERNATIONAL TRADE BUILDING", Vector3(c.x, h - 4.0, c.y + 21.0))
	_finish(kit, "TWTC_TradeBuilding", [[Vector3(c.x, h * 0.5, c.y), Vector3(46, h, 46)]])


## Grand Hyatt Taipei (V: 104 m, 27 storeys). E: symmetrical slab with two wings, stone and glass.
func _grand_hyatt() -> void:
	var data : Dictionary = T101SiteLayout.NEIGHBOURS["Grand Hyatt Taipei"]
	var c : Vector2 = data["pos"]
	var kit := _kit(3.4, 12.0)
	var h : float = data["height"]
	_banded_tower(kit, c, Vector2(42, 11), Vector2(42, 11), 12.0, h, 3.4, "neighbour_glass_green", "neighbour_stone")
	for side in [-1.0, 1.0]:
		var wc := c + Vector2(side * 34.0, 18.0)
		_banded_tower(kit, wc, Vector2(9, 16), Vector2(9, 16), 12.0, h - 14.0, 3.4, "neighbour_glass_green", "neighbour_stone")
	# Podium with porte-cochère facing Songshou Rd (south).
	kit.loft("neighbour_stone", T101Plan.rect(c + Vector2(0, 6), Vector2(55, 30)), 0.15, T101Plan.rect(c + Vector2(0, 6), Vector2(55, 30)), 12.0, false, true)
	kit.box("frame_metal", Vector3(c.x, 6.0, c.y + 40.0), Vector3(24, 0.6, 12))
	_name_sign(kit, "GRAND HYATT", Vector3(c.x, h - 3.0, c.y + 11.6))
	_finish(kit, "GrandHyatt", [[Vector3(c.x, h * 0.5, c.y), Vector3(84, h, 22)], [Vector3(c.x, 6, c.y + 6), Vector3(110, 12, 60)]])


## Taipei International Convention Center (V: 49 m, 6 floors). E: stone box with a deep lattice facade and a
## flared roof edge echoing traditional eaves.
func _ticc() -> void:
	var data : Dictionary = T101SiteLayout.NEIGHBOURS["Taipei International Convention Center"]
	var c : Vector2 = data["pos"]
	var kit := _kit()
	var h : float = data["height"]
	var half := Vector2(40, 26)
	if street_look:   # rows of deep windows in the stone
		kit.set_material("neighbour_stone", StreetKit.curtain_material(Color(0.30, 0.34, 0.35), Vector2(2.0, 4.2), 0.15, Color(0.66, 0.60, 0.50), 0.42))
	kit.loft("neighbour_stone", T101Plan.rect(c, half), 0.15, T101Plan.rect(c, half), h - 4.0, false, false)
	# Lattice: grid of deep fins over the long facades.
	for side in [-1.0, 1.0]:
		for k in range(int(half.x * 2.0 / 4.0) + 1):
			var x := c.x - half.x + k * 4.0
			kit.box("neighbour_concrete", Vector3(x, h * 0.5, c.y + side * (half.y + 0.6)), Vector3(0.6, h - 10.0, 1.2))
		for y in range(8, int(h) - 4, 6):
			kit.box("neighbour_concrete", Vector3(c.x, float(y), c.y + side * (half.y + 0.6)), Vector3(half.x * 2.0, 0.5, 1.2))
	# Flared roof eave.
	kit.loft("neighbour_tile_red", T101Plan.rect(c, half), h - 4.0, T101Plan.rect(c, half + Vector2(4, 4)), h, false, false)
	kit.cap("neighbour_concrete", T101Plan.rect(c, half + Vector2(4, 4)), h, Vector3.UP)
	_name_sign(kit, "TICC", Vector3(c.x, 10.0, c.y + half.y + 1.4))
	_finish(kit, "TICC", [[Vector3(c.x, h * 0.5, c.y), Vector3(half.x * 2, h, half.y * 2)]])


## Building name sign: emissive backing plate (text is added by T101Signage as Label3D).
func _name_sign(kit: MeshKit, text: String, pos: Vector3) -> void:
	kit.box("black_metal", pos, Vector3(maxf(text.length() * 1.1, 6.0), 2.2, 0.3))
	var l := Label3D.new()
	l.text = text
	l.font_size = 160
	l.pixel_size = 0.01
	l.position = pos + Vector3(0, 0, 0.2)
	l.modulate = Color(1, 1, 1)
	l.outline_size = 0
	l.name = "Sign_" + text.validate_node_name().replace(" ", "_")
	l.visibility_range_end = 450.0
	add_child(l)


# ------------------------------------------------------------------------------------------------ generic

## Fills remaining blocks with plausible mid- and high-rise buildings (E). Deterministic.
func _generic_city() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = generic_seed
	var kit := _kit()
	var solids := []
	var reserved : Array[Rect2] = [T101SiteLayout.BLOCK_101.grow(2.0)]
	for name in T101SiteLayout.NEIGHBOURS:
		var p : Vector2 = T101SiteLayout.NEIGHBOURS[name]["pos"]
		if name == "Grand Hyatt Taipei":   # (where it stood, across Shifu Road, until WP-196: kept so the rest of the city stays as it was)
			p = Vector2(-238, -202)
		reserved.append(Rect2(p - Vector2(70, 70), Vector2(140, 140)))
	reserved.append(Rect2(Vector2(90, -115), Vector2(220, 175))) # Nan Shan block
	reserved.append(Rect2(Vector2(-500, -110), Vector2(285, 165))) # TWTC block
	for block in T101SiteLayout.blocks():
		if block.get_center().length() > generic_radius:
			continue
		var inner := block.grow(-8.0)
		if inner.size.x < 20 or inner.size.y < 20:
			continue
		# Subdivide the block into plots.
		var nx := maxi(1, int(inner.size.x / 55.0))
		var nz := maxi(1, int(inner.size.y / 45.0))
		for i in nx:
			for j in nz:
				var plot := Rect2(inner.position + Vector2(inner.size.x * i / nx, inner.size.y * j / nz), Vector2(inner.size.x / nx, inner.size.y / nz)).grow(-5.0)
				var skip := false
				for r in reserved:
					if r.intersects(plot):
						skip = true
				if skip or plot.size.x < 12 or plot.size.y < 12:
					continue
				var dist := plot.get_center().length()
				var c := plot.get_center()
				# Xinyi is low-rise apart from a few towers (E): south of Xinyi Rd residential 6-14 storeys,
				# elsewhere commercial 4-15 storeys with an occasional office tower.
				var south_residential := c.y > 95.0
				var tall := !south_residential and rng.randf() < 0.12 and dist > 220
				var h := rng.randf_range(60, 120) if tall else (rng.randf_range(18, 42) if south_residential else rng.randf_range(14, 50))
				if rng.randf() < 0.18:
					continue # open space / low plot
				var half := plot.size * 0.5 * rng.randf_range(0.7, 0.95)
				var glass : String = ["neighbour_glass_blue", "neighbour_glass_silver", "neighbour_glass_green"][rng.randi() % 3]
				var hyatt : Vector2 = T101SiteLayout.NEIGHBOURS["Grand Hyatt Taipei"]["pos"]
				var extra_reserved := Rect2(hyatt - Vector2(60, 36), Vector2(120, 90)).intersects(plot)
				for r in reserved_rects:
					if r.intersects(plot):
						extra_reserved = true
				if extra_reserved:
					continue
				if tall:
					_banded_tower(kit, c, half, half * 0.95, 0.15, h, 3.8, glass, "neighbour_stone")
					kit.cap("neighbour_concrete", T101Plan.rect(c, half * 0.95), h, Vector3.UP)
				else:
					# Residential/commercial mid-rise: concrete with window bands and rooftop plant.
					_banded_tower(kit, c, half, half, 0.15, h, 3.2, glass, "neighbour_concrete")
					kit.cap("neighbour_concrete", T101Plan.rect(c, half), h, Vector3.UP)
				kit.box("neighbour_concrete", Vector3(c.x, h + 1.5, c.y), Vector3(half.x * 0.6, 3.0, half.y * 0.5))
				solids.append([Vector3(c.x, h * 0.5, c.y), Vector3(half.x * 2.0, h, half.y * 2.0)])
	generic_solids = solids
	_finish(kit, "GenericCity", solids)
