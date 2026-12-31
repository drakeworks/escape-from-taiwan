class_name StoreOutside
extends RefCounted
## WP-221: a store that stands by itself (FamiWay in the Yonghe car park, at the Keelung service area) seen from behind: sheet cladding on a concrete foot, flashing,
## the brand's band round its corner, a roof with its machines, the back door with what is always there: meters, air conditioners, down-pipes, crates, a pallet of drinks.
## Before, its sides, back and roof were plain white boxes. Local space: the front at z 0 looking to +Z, the back at -depth. Everything here is only for the eye,
## except what stands on the ground (solid boxes in the store's shell).

const T := 0.03                     # the sheets' thickness
const FOOT := 0.45                  # the concrete foot's height


static func build(b: StoreBuilder) -> void:
	var l := b.layout
	var w := l.width
	var d := l.depth
	var hw := w * 0.5
	var top := l.ceiling_height + 0.9
	var service := l.variant == &"service_area"
	var skin := "panel_white" if service else "tin_white"
	var k := MeshKit.new()
	k.collide = false
	for key in [skin, "raw", "clinic", "tin_grey"]:
		k.set_material(key, StreetKit.wall_material(key, FOOT, 3.6, 0.0))
	k.set_material("trim", b._flat(Color(0.30, 0.32, 0.33), 0.55, 0.4))
	k.set_material("zinc", b._flat(Color(0.56, 0.58, 0.58), 0.5, 0.5))
	k.set_material("tar", b._flat(Color(0.20, 0.205, 0.20), 0.95))
	var out := StreetKit.new(null, 5 + int(w), true)

	var away := -1.0 if b.door_x >= 0.0 else 1.0                                   # the side of the toilet block
	# --- the walls: foot, sheets, corners, flashing
	_clad(k, skin, Rect2(-hw, -d, w, d), top, true)
	# --- the roof: felt inside the flashing, a gravel stop, what stands there
	k.box("tar", Vector3(0, top + 0.015, -d * 0.5), Vector3(w - 0.10, 0.03, d - 0.10))
	for z in [-d * 0.30, -d * 0.62]:
		k.box("zinc", Vector3(0, top + 0.036, z), Vector3(w - 0.4, 0.012, 0.22))        # laps of the felt
	out.part("roof_plant", Transform3D(Basis(Vector3.UP, 0.0), Vector3(-0.6, top + 0.03, -d + 3.2)), Color(0.70, 0.71, 0.69), 0.5)
	for i in 3:
		var x := hw - 1.2 - i * 1.15
		out.part("ac_ground", Transform3D(Basis(Vector3.UP, PI), Vector3(x, top + 0.26, -d * 0.36)), Color.WHITE, 0.35 + 0.12 * i)
	for x in [hw - 0.8, hw - 3.9]:
		k.box("zinc", Vector3(x, top + 0.07, -d * 0.36), Vector3(0.08, 0.08, 1.1))      # their rails
	k.box("zinc", Vector3(hw - 2.35, top + 0.05, -d * 0.36 - 0.62), Vector3(3.6, 0.06, 0.12))
	out.part("antenna", Transform3D(Basis(Vector3.UP, 0.6), Vector3(-hw + 1.0, top + 0.03, -d + 1.1)), Color.WHITE, 0.6)
	# --- the brand round the corner: its band along both sides, a second sign on them
	for s in [-1.0, 1.0]:
		if service and s == away:
			continue
		var band := b._quad_node("BandSide%d" % int(s), Vector2(d - 0.3, 0.42), Vector3(s * (hw + T + 0.012), 2.98, -d * 0.5 - 0.05), b.brand.band_material, d / 4.0)
		band.rotation.y = s * PI * 0.5
		k.box("trim", Vector3(s * (hw + 0.09), top - 0.55, -2.5), Vector3(0.12, 0.92, 3.7))
		var face := b._quad_node("SignSide%d" % int(s), Vector2(3.4, 0.85), Vector3(s * (hw + 0.17), top - 0.55, -2.5), b.brand.sign_material)
		face.rotation.y = s * PI * 0.5
		b._lit_surface(face, b.brand.sign_material)

	# --- the back
	var back := Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -d - T))             # x to its right as one looks at the back, z out
	var at := func(x: float, y: float, z := 0.0) -> Transform3D: return StreetKit.at_wall(back, x, y, z)
	var dx := -hw + 1.6                                                                # the door, as seen from behind (the store room is behind it)
	out.part("door_fire", at.call(dx + 0.5, 0.16, 0.0), Color(0.42, 0.47, 0.46), 0.5)
	k.box("raw", back * Vector3(dx + 0.5, 0.075, 0.42), Vector3(1.7, 0.15, 0.80))
	b.shell.solid_box("dark", back * Vector3(dx + 0.5, 0.075, 0.42), Vector3(1.7, 0.15, 0.80))
	k.box("zinc", back * Vector3(dx + 0.5, 2.50, 0.42), Vector3(1.9, 0.05, 0.85))      # a roof over it
	for x in [dx - 0.36, dx + 1.36]:
		k.box("trim", back * Vector3(x, 2.36, 0.30), Vector3(0.04, 0.24, 0.56))
	out.part("lamp_box", at.call(dx + 1.75, 2.0), Color.WHITE, 0.4)
	out.part("cctv", at.call(hw - 0.35, top - 0.5), Color.WHITE, 0.4)
	out.part("meters", at.call(dx + 2.9, 1.35), Color.WHITE, 0.5)
	k.box("trim", back * Vector3(dx + 2.9, 3.05, 0.03), Vector3(0.05, 1.6, 0.05))      # the cable down to them
	for v in [[dx + 4.6, 2.35, 0.45], [dx + 5.8, 2.35, 0.6]]:
		if v[0] < hw - 1.0:
			out.part("ac_split", at.call(v[0], v[1]), Color.WHITE, v[2])
	out.part("fan_wall", at.call(dx + 3.9, 3.25), Color.WHITE, 0.7)
	for x in [-hw + 0.22, hw - 0.22]:                                                  # down-pipes at the corners, from the gutter
		out.part("pipe", at.call(x, 0.0), StreetKit.PVC[0], 0.6)
		k.box("zinc", back * Vector3(x, (3.0 + top - 0.12) * 0.5, 0.075), Vector3(0.09, top - 0.12 - 3.0, 0.09))
	k.box("zinc", back * Vector3(0, top - 0.10, 0.08), Vector3(w + 0.1, 0.13, 0.14))   # the gutter
	# what the shop puts out of the back door
	out.part("cases_pb", back * Transform3D(Basis(Vector3.UP, 0.06), Vector3(hw - 1.3, 0.0, 0.75)), Color.WHITE, 0.45)
	b.shell.solid_box("dark", back * Vector3(hw - 1.3, 0.54, 0.75), Vector3(1.25, 1.08, 1.05))
	out.part("crates", back * Transform3D(Basis(Vector3.UP, -0.10), Vector3(dx + 2.6, 0.0, 0.40)), Color(0.16, 0.34, 0.60), 0.45)
	b.shell.solid_box("dark", back * Vector3(dx + 2.6, 0.45, 0.40), Vector3(1.25, 0.9, 0.5))
	out.part("bags", back * Transform3D(Basis(Vector3.UP, 0.5), Vector3(dx + 3.95, 0.02, 0.62)), Color.WHITE, 0.5)
	# --- one side: a strip of high windows for the store room, the pipes of the machines above
	var free := -away if service else -1.0
	var side := Transform3D(Basis(Vector3.UP, free * PI * 0.5), Vector3(free * (hw + T), 0, -d * 0.5))
	out.part("win_strip", StreetKit.at_wall(side, free * (d * 0.5 - 2.0), 1.35, 0.03), Color.WHITE, 0.5)
	out.part("pipes_thin", StreetKit.at_wall(side, free * (d * 0.5 - 4.4), 0.0, 0.0), Color.WHITE, 0.5)
	out.part("breaker_box", StreetKit.at_wall(side, free * (d * 0.5 - 5.2), 0.0, 0.10), Color.WHITE, 0.5)
	b.shell.solid_box("dark", side * Vector3(free * (d * 0.5 - 5.27), 0.48, 0.25), Vector3(0.45, 0.95, 0.55))
	if service:
		_toilets(b, k, out, away * (hw + StoreBuilder.RESTROOM.x * 0.5), l.ceiling_height + 0.5, away)
	k.build_into(b.store, "Outside", false)
	out.build_parts(b.store, "Outside")


## The foot, the sheets, the corners and the flashing round a building on [param r]; [param open_front]: its front (+Z) is left as it is.
static func _clad(k: MeshKit, skin: String, r: Rect2, top: float, open_front: bool) -> void:
	var cx := r.get_center().x
	var cz := r.get_center().y
	top -= 0.012                                                       # (its upper edge under the flashing, not in the walls' own)
	for s in [-1.0, 1.0]:
		var x : float = r.position.x if s < 0.0 else r.end.x
		k.box(skin, Vector3(x + s * T * 0.5, (FOOT + top) * 0.5, cz - 0.01), Vector3(T, top - FOOT, r.size.y - 0.04))
		k.box("raw", Vector3(x + s * 0.03, FOOT * 0.5, cz - 0.01), Vector3(0.06, FOOT, r.size.y - 0.04))
		k.box("trim", Vector3(x + s * 0.02, (FOOT + top) * 0.5, r.position.y - 0.02), Vector3(0.09, top - FOOT - 0.02, 0.09))
		k.box("trim", Vector3(x + s * 0.026, top * 0.5, r.end.y - 0.05), Vector3(0.05, top - 0.02, 0.10))
		k.box("zinc", Vector3(x, top + 0.05, cz), Vector3(0.16, 0.13, r.size.y + 0.16))
	k.box(skin, Vector3(cx, (FOOT + top) * 0.5, r.position.y - T * 0.5), Vector3(r.size.x - 0.05, top - FOOT, T))
	k.box("raw", Vector3(cx, FOOT * 0.5, r.position.y - 0.03), Vector3(r.size.x - 0.05, FOOT, 0.06))
	k.box("zinc", Vector3(cx, top + 0.05, r.position.y), Vector3(r.size.x - 0.17, 0.128, 0.16))
	k.box("zinc", Vector3(cx, top + 0.05, r.end.y), Vector3(r.size.x - 0.17, 0.128, 0.16))
	if !open_front:
		k.box(skin, Vector3(cx, (FOOT + top) * 0.5, r.end.y + T * 0.5), Vector3(r.size.x - 0.11, top - FOOT, T))
		k.box("raw", Vector3(cx, FOOT * 0.5, r.end.y + 0.03), Vector3(r.size.x - 0.11, FOOT, 0.06))


## The toilet block: tiles, two doors, a basin and a mirror between them, small windows high up, a roof.
static func _toilets(b: StoreBuilder, k: MeshKit, out: StreetKit, bx: float, bh: float, away: float) -> void:
	var size := StoreBuilder.RESTROOM
	var r := Rect2(bx - size.x * 0.5, -0.5 - size.y, size.x, size.y)
	_clad(k, "clinic", r, bh, false)
	k.box("tar", Vector3(bx, bh + 0.015, r.get_center().y), Vector3(size.x - 0.10, 0.03, size.y - 0.10))
	var front := Transform3D(Basis.IDENTITY, Vector3(bx, 0, -0.5 + T))
	for s in [-1.0, 1.0]:
		out.part("door_wood", StreetKit.at_wall(front, s * 1.32 - 0.45, 0.02, 0.05), Color(0.24, 0.40, 0.60) if s < 0.0 else Color(0.66, 0.34, 0.40), 0.35)
	out.part("basin", StreetKit.at_wall(front, 0.0, 0.0, 0.03), Color.WHITE, 0.4)
	out.part("mirror_bath", StreetKit.at_wall(front, 0.0, 0.05, 0.0), Color.WHITE, 0.4)
	k.box("zinc", Vector3(bx, 2.36, -0.5 + 0.50), Vector3(size.x - 0.1, 0.05, 1.0))      # a roof over the doors
	var side := Transform3D(Basis(Vector3.UP, away * PI * 0.5), Vector3(bx + away * (size.x * 0.5 + T), 0, r.get_center().y))
	for x in [-1.9, 0.0, 1.9]:
		out.part("win_small", StreetKit.at_wall(side, x, 2.45, 0.02), Color.WHITE, 0.4)
	var back := Transform3D(Basis(Vector3.UP, PI), Vector3(bx, 0, r.position.y - T))
	for x in [-1.0, 1.0]:
		out.part("win_small", StreetKit.at_wall(back, x, 2.45, 0.02), Color.WHITE, 0.4)
	out.part("fan_wall", StreetKit.at_wall(back, 0.0, 2.9, 0.0), Color.WHITE, 0.6)
	out.part("pipe", StreetKit.at_wall(back, -1.7, 0.0, 0.0), StreetKit.PVC[0], 0.6)
	out.part("tank", Transform3D(Basis.IDENTITY, Vector3(bx, bh + 0.03, r.get_center().y - 1.0)), Color.WHITE, 0.5)
