@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name T101TowerExterior
extends Node3D
## Generates the complete exterior shell of Taipei 101 from [T101Spec]:
## sloped base (1F-26F), eight flared 8-storey modules with fire-safety decks, ruyi emblems, corner
## dragon fins and base coins, the narrow top section (91F-101F) with the 91F outdoor deck and the
## Skyline 460 roof terrace, the crown and the 60 m spire.
##
## Every storey is a separate spandrel band + glass band so floor lines are real geometry; mullions are
## drawn by the glass shader. Collision covers walls, decks and parapets. Built once on ready.

signal built()

## Faces (0 south, 1 west, 2 north, 3 east) where floors 1F-5F are covered by the mall podium.
@export var podium_faces : Array[int] = [1]
## Floors covered by the podium on those faces.
@export var podium_top_floor : int = 5
## Width of the lobby door openings on the east and south faces (1F).
@export var entrance_width : float = 10.0
@export var build_on_ready : bool = true

const FACE_SOUTH := 0
const FACE_WEST := 1
const FACE_NORTH := 2
const FACE_EAST := 3
const SPANDREL := 0.75         # E: slab edge + spandrel height
const SPANDREL_OUT := 0.1      # E: spandrel projection

var stats := {}
## Distance beyond which the simplified tower mesh is drawn (E: tuned by eye at 1080p).
@export var far_lod_distance := 2500.0
var _occluders : Array[OccluderInstance3D] = []


func _ready() -> void:
	if build_on_ready:
		build()


func build() -> void:
	var t0 := Time.get_ticks_msec()
	for c in get_children():
		c.queue_free()
	var shell := MeshKit.new()
	T101Materials.apply(shell, ["facade_glass", "facade_glass_top", "spandrel", "frame_metal", "glass_clear", "paving_dark", "structure"])
	var orn := MeshKit.new()
	orn.collide = false
	T101Materials.apply(orn, ["ornament_gold", "ornament_bronze", "frame_metal", "black_metal", "facade_light"])

	_build_base(shell)
	for m in range(1, T101Spec.MODULE_COUNT + 1):
		_build_module(shell, m)
		_build_module_ornaments(orn, m)
	_build_coins(orn)
	_build_top(shell, orn)
	_build_spire(orn)

	var shell_mi := shell.build_into(self, "Shell", true, 1)
	var orn_mi := orn.build_into(self, "Ornaments", false)
	# LOD: beyond far_lod_distance a ~2k-vertex silhouette replaces the detailed shell; ornaments go earlier.
	shell_mi.visibility_range_end = far_lod_distance
	shell_mi.visibility_range_end_margin = 150.0
	shell_mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	orn_mi.visibility_range_end = far_lod_distance * 0.8
	var low := _build_low_lod()
	low.visibility_range_begin = far_lod_distance
	low.visibility_range_begin_margin = 150.0
	low.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	_build_occluders()
	stats = {"shell_vertices": shell.vertex_count, "ornament_vertices": orn.vertex_count,
		"build_ms": Time.get_ticks_msec() - t0}
	built.emit()


## Simplified silhouette: one prism per section (no storey bands, ornaments or deck details).
func _build_low_lod() -> MeshInstance3D:
	var kit := MeshKit.new()
	kit.collide = false
	T101Materials.apply(kit, ["facade_glass", "spandrel", "ornament_gold", "facade_light"])
	var y0 := 0.0
	var y1 := T101Spec.elevation(27)
	kit.loft("facade_glass", T101Plan.outline(T101Spec.half_width_at(y0)), y0, T101Plan.outline(T101Spec.half_width_at(y1 - 0.01)), y1)
	for m in range(1, T101Spec.MODULE_COUNT + 1):
		var a := T101Spec.elevation(27 + (m - 1) * 8)
		var b := T101Spec.elevation(27 + m * 8)
		kit.loft("facade_glass", T101Plan.outline(T101Spec.half_width_at(a + 0.01)), a, T101Plan.outline(T101Spec.half_width_at(b - 0.01)), b)
		kit.ring_cap("spandrel", T101Plan.outline(T101Spec.half_width_at(b - 0.01)), T101Plan.outline(T101Spec.half_width_at(b + 0.01)), b, Vector3.UP)
	var y91 := T101Spec.elevation(91)
	var roof := T101Spec.HEIGHT_ROOF
	kit.loft("facade_glass", T101Plan.outline(T101Spec.TOP_SECTION_HALF), y91, T101Plan.outline(T101Spec.TOP_SECTION_HALF - 1.6), roof)
	kit.cap("spandrel", T101Plan.outline(T101Spec.TOP_SECTION_HALF - 1.6), roof, Vector3.UP)
	kit.cylinder("ornament_gold", Vector3(0, roof, 0), 3.0, 0.6, T101Spec.HEIGHT_TIP - roof, 8)
	var mi := kit.build_into(self, "FarLOD", false)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## Box occluders inside the shell (base, modules, top) so the tower hides the city behind it. They are
## switched off while the camera is inside the tower (an occluder around the camera would hide everything).
func _build_occluders() -> void:
	var sections := [[0.0, T101Spec.elevation(27)]]
	for m in range(1, T101Spec.MODULE_COUNT + 1):
		sections.append([T101Spec.elevation(27 + (m - 1) * 8), T101Spec.elevation(27 + m * 8)])
	sections.append([T101Spec.elevation(91), T101Spec.HEIGHT_ROOF])
	for sec in sections:
		var a : float = sec[0]
		var b : float = sec[1]
		var half := minf(T101Spec.half_width_at(a + 0.5), T101Spec.half_width_at(b - 0.5)) - 1.5
		var oi := OccluderInstance3D.new()
		var box := BoxOccluder3D.new()
		box.size = Vector3(half * 2.0, b - a - 0.5, half * 2.0)
		oi.occluder = box
		oi.position = Vector3(0, (a + b) * 0.5, 0)
		add_child(oi)
		_occluders.append(oi)


func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam == null or _occluders.is_empty():
		return
	var p := cam.global_position
	var inside := p.y < T101Spec.HEIGHT_TIP and absf(p.x) < T101Spec.half_width_at(maxf(p.y, 0.0)) + 3.0 and absf(p.z) < T101Spec.half_width_at(maxf(p.y, 0.0)) + 3.0
	if _occluders[0].visible == inside:
		for o in _occluders:
			o.visible = !inside


# ------------------------------------------------------------------------------------------ helpers

static func face_edge_index(face: int) -> int:
	return 5 * face + 4


## Lofts one horizontal band between outlines o0 (at y0) and o1 (at y1). [param gaps] maps an edge index
## to an Array of [t0, t1] openings along that edge (0..1), [param skip_faces] omits whole faces.
func _band(kit: MeshKit, key: String, o0: PackedVector2Array, y0: float, o1: PackedVector2Array, y1: float, gaps := {}, skip_faces: Array = []) -> void:
	var n := o0.size()
	for i in n:
		var j := (i + 1) % n
		var face_of_edge := -1
		for f in 4:
			if face_edge_index(f) == i:
				face_of_edge = f
		if face_of_edge in skip_faces:
			continue
		var a0 := Vector3(o0[i].x, y0, o0[i].y)
		var b0 := Vector3(o0[j].x, y0, o0[j].y)
		var a1 := Vector3(o1[i].x, y1, o1[i].y)
		var b1 := Vector3(o1[j].x, y1, o1[j].y)
		var nrm := (b0 - a0).cross(a1 - a0).normalized()
		var mid := (a0 + b0) * 0.5
		if nrm.dot(Vector3(mid.x, 0, mid.z)) < 0.0:
			nrm = -nrm
		var spans := [[0.0, 1.0]]
		if gaps.has(i):
			spans = _subtract_gaps(gaps[i])
		for s in spans:
			var p0 := a0.lerp(b0, s[0])
			var p1 := a0.lerp(b0, s[1])
			var q0 := a1.lerp(b1, s[0])
			var q1 := a1.lerp(b1, s[1])
			kit.quad(key, p0, p1, q1, q0, nrm)


static func _subtract_gaps(gaps: Array) -> Array:
	var spans := []
	var cursor := 0.0
	var sorted := gaps.duplicate()
	sorted.sort_custom(func(a, b): return a[0] < b[0])
	for g in sorted:
		if g[0] > cursor:
			spans.append([cursor, g[0]])
		cursor = maxf(cursor, g[1])
	if cursor < 1.0:
		spans.append([cursor, 1.0])
	return spans


## One storey of facade: spandrel band then glass band (glass may be replaced by [param glass_key]).
func _storey(kit: MeshKit, f: int, glass_key := "facade_glass", gaps := {}, skip_faces: Array = []) -> void:
	var y0 := T101Spec.elevation(f)
	var y1 := y0 + T101Spec.storey_height(f)
	var ys := y0 + minf(SPANDREL, T101Spec.storey_height(f) * 0.3)
	var h0 := T101Spec.half_width_at(y0 + 0.001)
	var hs := T101Spec.half_width_at(ys)
	var h1 := T101Spec.half_width_at(y1 - 0.001)
	# Spandrel projects slightly; close its top and bottom with thin rings.
	var so0 := T101Plan.outline(h0 + SPANDREL_OUT)
	var so1 := T101Plan.outline(hs + SPANDREL_OUT)
	_band(kit, "spandrel", so0, y0, so1, ys, {}, skip_faces)
	if skip_faces.is_empty():
		kit.ring_cap("spandrel", so1, T101Plan.outline(hs), ys, Vector3.UP)
		kit.ring_cap("spandrel", so0, T101Plan.outline(h0), y0, Vector3.DOWN)
	_band(kit, glass_key, T101Plan.outline(hs), ys, T101Plan.outline(h1), y1, gaps, skip_faces)


# ------------------------------------------------------------------------------------------ base

func _build_base(kit: MeshKit) -> void:
	var lobby_y0 := 0.0
	var lobby_y1 := T101Spec.storey_height(1)
	var h0 := T101Spec.half_width_at(0.0)
	var h1 := T101Spec.half_width_at(lobby_y1)
	# 1F: clear lobby glazing with door openings on the east and south faces.
	var door_t := entrance_width * 0.5 / (h0 * 2.0)
	var gaps := {face_edge_index(FACE_EAST): [[0.5 - door_t, 0.5 + door_t]],
		face_edge_index(FACE_SOUTH): [[0.5 - door_t, 0.5 + door_t]]}
	var o0 := T101Plan.outline(h0)
	var o1 := T101Plan.outline(h1)
	var door_h := 3.6
	_band(kit, "glass_clear", o0, lobby_y0, T101Plan.outline(T101Spec.half_width_at(door_h)), door_h, gaps, podium_faces)
	_band(kit, "glass_clear", T101Plan.outline(T101Spec.half_width_at(door_h)), door_h, o1, lobby_y1, {}, podium_faces)
	# 1F mullions (real geometry), every 2.4 m along the open faces.
	kit.collide = false
	for face in [FACE_SOUTH, FACE_NORTH, FACE_EAST]:
		if face in podium_faces:
			continue
		var i := face_edge_index(face)
		var a := o0[i]
		var b := o0[(i + 1) % o0.size()]
		var a1 := o1[i]
		var b1 := o1[(i + 1) % o1.size()]
		var count := int(a.distance_to(b) / 2.4)
		for k in range(1, count):
			var t := float(k) / count
			if gaps.has(i) and t > gaps[i][0][0] - 0.01 and t < gaps[i][0][1] + 0.01:
				continue
			var p0 := a.lerp(b, t)
			var p1 := a1.lerp(b1, t)
			kit.tube("frame_metal", Vector3(p0.x, 0, p0.y), Vector3(p1.x, lobby_y1, p1.y), 0.07, 4)
	kit.collide = true
	# 1F door transoms (header above the openings).
	for face in [FACE_EAST, FACE_SOUTH]:
		var i := face_edge_index(face)
		var oy := T101Plan.outline(T101Spec.half_width_at(door_h))
		var a := oy[i].lerp(oy[(i + 1) % oy.size()], 0.5 - door_t)
		var b := oy[i].lerp(oy[(i + 1) % oy.size()], 0.5 + door_t)
		kit.box("frame_metal", Vector3((a.x + b.x) * 0.5, door_h - 0.15, (a.y + b.y) * 0.5), Vector3(absf(a.x - b.x) + 0.3, 0.3, absf(a.y - b.y) + 0.3))
	for f in range(2, T101Spec.FIRST_MODULE_FLOOR):
		_storey(kit, f, "facade_glass", {}, podium_faces if f <= podium_top_floor else [])


# ------------------------------------------------------------------------------------------ modules

func _build_module(kit: MeshKit, m: int) -> void:
	var f0 := T101Spec.module_bottom_floor(m)
	var f1 := T101Spec.module_top_floor(m)
	for f in range(f0, f1 + 1):
		_storey(kit, f)
	# Fire-safety deck where this module sits on the flared top of the one below (or on the base).
	var y := T101Spec.elevation(f0)
	var below := T101Spec.half_width_at(y - 0.01)
	var here := T101Spec.half_width_at(y + 0.01)
	var deck_out := below + SPANDREL_OUT
	if deck_out > here + 0.05:
		kit.ring_cap("paving_dark", T101Plan.outline(deck_out), T101Plan.outline(here), y, Vector3.UP)
		# Parapet on the deck edge (outer + inner skin + cap).
		var po := T101Plan.outline(deck_out)
		var pi := T101Plan.outline(deck_out - 0.25)
		_band(kit, "spandrel", po, y, po, y + 1.2)
		_band(kit, "spandrel", pi, y, pi, y + 1.2)
		kit.ring_cap("frame_metal", po, pi, y + 1.2, Vector3.UP)
	# Top of the module: close the flare at the next module's deck level (handled by next deck), and at
	# module 8 the 91F deck (see _build_top).


func _build_module_ornaments(kit: MeshKit, m: int) -> void:
	var y := T101Spec.elevation(T101Spec.module_bottom_floor(m))
	var here := T101Spec.half_width_at(y + 0.01)
	var below := T101Spec.half_width_at(y - 0.01)
	# Ruyi emblems: ~8 m (V: "eight-metre ruyi emblems"), centred on each face just above the deck.
	var profile := T101Plan.ruyi_profile()
	var scaled := PackedVector2Array()
	for p in profile:
		scaled.append(p * 8.0)
	for face in 4:
		var outward := _face_normal(face)
		var along := outward.cross(Vector3.UP) * -1.0
		var origin := outward * (here + 0.6) + Vector3(0, y + 0.6, 0)
		kit.extrude_profile("ornament_bronze", scaled, origin, along, 0.6)
	# Dragon-head fins at the module's corners (E: stylised blades projecting diagonally).
	for q in 4:
		var diag := Vector3(1, 0, 1).rotated(Vector3.UP, -q * PI * 0.5).normalized()
		var base := diag * (here * 1.32) + Vector3(0, y + 1.0, 0)
		var tip := diag * (below * 1.42 + 1.5) + Vector3(0, y + 7.5, 0)
		var side := diag.cross(Vector3.UP) * 0.35
		kit.face("ornament_bronze", [base - side, base + side, tip + side * 0.3, tip - side * 0.3], diag.cross(side).normalized())
		kit.face("ornament_bronze", [base - side, base + side, tip + side * 0.3, tip - side * 0.3], -diag.cross(side).normalized())
	# Night accent: a light line along the deck parapet (energy driven by T101Lighting).
	var lo := T101Plan.outline(below + SPANDREL_OUT + 0.02)
	for i in lo.size():
		var a := lo[i]
		var b := lo[(i + 1) % lo.size()]
		var mid := (a + b) * 0.5
		var len_ := a.distance_to(b)
		var dir := (b - a).normalized()
		var basis := Basis(Vector3.UP, -atan2(dir.y, dir.x))
		kit.box("facade_light", Vector3(mid.x, y + 1.25, mid.y), Vector3(len_, 0.1, 0.1), basis)


static func _face_normal(face: int) -> Vector3:
	match face:
		FACE_SOUTH: return Vector3.BACK
		FACE_WEST: return Vector3.LEFT
		FACE_NORTH: return Vector3.FORWARD
		_: return Vector3.RIGHT


## Giant ancient-coin ornaments on the four sides at the top of the base (V: coins on all four sides at
## the base; E: diameter, height).
func _build_coins(kit: MeshKit) -> void:
	var y := T101Spec.elevation(24) + 2.0
	var h := T101Spec.half_width_at(y)
	for face in 4:
		var outward := _face_normal(face)
		var along := outward.cross(Vector3.UP)
		var c := outward * (h + 0.7) + Vector3(0, y, 0)
		# Disc: a flat cylinder facing outward.
		var r := 4.6
		for i in 32:
			var a0 := TAU * i / 32.0
			var a1 := TAU * (i + 1) / 32.0
			var p0 := c + (along * cos(a0) + Vector3.UP * sin(a0)) * r
			var p1 := c + (along * cos(a1) + Vector3.UP * sin(a1)) * r
			kit.tri("ornament_gold", c + outward * 0.35, p0 + outward * 0.35, p1 + outward * 0.35, outward)
			kit.quad("ornament_gold", p0, p1, p1 + outward * 0.35, p0 + outward * 0.35, (along * cos((a0 + a1) * 0.5) + Vector3.UP * sin((a0 + a1) * 0.5)))
		# Square hole, drawn as a dark inset.
		kit.box("black_metal", c + outward * 0.38, Vector3(2.0, 2.0, 2.0) * (along.abs() + Vector3.UP) + outward.abs() * 0.05)


# ------------------------------------------------------------------------------------------ top

func _build_top(kit: MeshKit, orn: MeshKit) -> void:
	var y91 := T101Spec.elevation(91)
	var top_h := T101Spec.TOP_SECTION_HALF
	var deck_out := T101Spec.half_width_at(y91 - 0.01) + SPANDREL_OUT
	# 91F outdoor observatory deck on the roof of module 8.
	kit.ring_cap("paving_dark", T101Plan.outline(deck_out), T101Plan.outline(top_h), y91, Vector3.UP)
	var po := T101Plan.outline(deck_out)
	var pi := T101Plan.outline(deck_out - 0.3)
	_band(kit, "spandrel", po, y91, po, y91 + 1.3)
	_band(kit, "spandrel", pi, y91, pi, y91 + 1.3)
	kit.ring_cap("frame_metal", po, pi, y91 + 1.3, Vector3.UP)
	# Safety screen above the parapet (E: vertical bars, open to the air).
	kit.collide = false
	for i in po.size():
		var a := pi[i]
		var b := pi[(i + 1) % pi.size()]
		var count := maxi(1, int(a.distance_to(b) / 0.6))
		for k in count:
			var p := a.lerp(b, float(k) / count)
			kit.tube("frame_metal", Vector3(p.x, y91 + 1.3, p.y), Vector3(p.x, y91 + 3.2, p.y), 0.025, 4)
	kit.collide = true
	for i in pi.size():
		var a := pi[i]
		var b := pi[(i + 1) % pi.size()]
		kit.tube("frame_metal", Vector3(a.x, y91 + 3.2, a.y), Vector3(b.x, y91 + 3.2, b.y), 0.05, 4)
		# Invisible-ish safety barrier collision up to 3.2 m (thin glass band).
	_band(kit, "glass_clear", pi, y91 + 1.3, pi, y91 + 3.2)

	# Top section floors 91-100 with a setback ledge at 96F (E: proportions from photographs).
	# 91F: full-height glazing with four doors out to the outdoor observatory deck (E: positions).
	var h91 := T101Spec.half_width_at(y91 + 0.01)
	var door_t := 1.2 / (h91 * 2.0)
	var gaps91 := {}
	for face in 4:
		gaps91[face_edge_index(face)] = [[0.5 - door_t, 0.5 + door_t]]
	var y92 := T101Spec.elevation(92)
	_band(kit, "facade_glass_top", T101Plan.outline(h91), y91, T101Plan.outline(h91), y91 + 2.6, gaps91)
	_band(kit, "facade_glass_top", T101Plan.outline(h91), y91 + 2.6, T101Plan.outline(h91), y92)
	var o91 := T101Plan.outline(h91)
	for face in 4:
		var i := face_edge_index(face)
		for t in [0.5 - door_t, 0.5 + door_t]:
			var p := o91[i].lerp(o91[(i + 1) % o91.size()], t)
			kit.box("frame_metal", Vector3(p.x, y91 + 1.3, p.y), Vector3(0.15, 2.6, 0.15))
		var p0 := o91[i].lerp(o91[(i + 1) % o91.size()], 0.5 - door_t)
		var p1 := o91[i].lerp(o91[(i + 1) % o91.size()], 0.5 + door_t)
		kit.box_between("frame_metal", Vector3(minf(p0.x, p1.x) - 0.1, y91 + 2.6, minf(p0.y, p1.y) - 0.1),
			Vector3(maxf(p0.x, p1.x) + 0.1, y91 + 2.75, maxf(p0.y, p1.y) + 0.1))
	for f in range(92, 96):
		_storey(kit, f, "facade_glass_top")
	var y96 := T101Spec.elevation(96)
	kit.ring_cap("spandrel", T101Plan.outline(top_h + SPANDREL_OUT + 0.6), T101Plan.outline(top_h - 0.9), y96, Vector3.UP)
	_band(kit, "spandrel", T101Plan.outline(top_h + SPANDREL_OUT + 0.6), y96 - 0.6, T101Plan.outline(top_h + SPANDREL_OUT + 0.6), y96)
	for f in range(96, 101):
		var y0 := T101Spec.elevation(f)
		var y1 := y0 + T101Spec.storey_height(f)
		_band(kit, "spandrel", T101Plan.outline(top_h - 0.9 + SPANDREL_OUT), y0, T101Plan.outline(top_h - 0.9 + SPANDREL_OUT), y0 + SPANDREL)
		_band(kit, "facade_glass_top", T101Plan.outline(top_h - 0.9), y0 + SPANDREL, T101Plan.outline(top_h - 0.9), y1)
	# 101F: taller crown storey, slightly narrower (E).
	var y101 := T101Spec.elevation(101)
	var h101 := top_h - 1.6
	kit.ring_cap("spandrel", T101Plan.outline(top_h + SPANDREL_OUT), T101Plan.outline(h101), y101, Vector3.UP)
	_band(kit, "facade_glass_top", T101Plan.outline(h101), y101, T101Plan.outline(h101), T101Spec.HEIGHT_ROOF)
	# Crown: flared cornice ring at the roof (pagoda eave, E).
	var roof := T101Spec.HEIGHT_ROOF
	_band(kit, "spandrel", T101Plan.outline(h101), roof, T101Plan.outline(top_h + 1.2), roof + 1.6)
	kit.ring_cap("spandrel", T101Plan.outline(top_h + 1.2), T101Plan.outline(h101 - 3.0), roof + 1.6, Vector3.UP)
	# Skyline 460 terrace: roof deck with glass balustrade (V: open-air platform on the roof, E: layout).
	var deck_y := T101Spec.SKYLINE_460_DECK
	kit.ring_cap("paving_dark", T101Plan.outline(h101 - 3.0), T101Plan.outline(6.5), deck_y, Vector3.UP)
	kit.loft("spandrel", T101Plan.outline(h101 - 3.0), roof + 1.6, T101Plan.outline(h101 - 3.0), deck_y)
	var bo := T101Plan.outline(h101 - 3.3)
	_band(kit, "glass_clear", bo, deck_y, bo, deck_y + 1.4)
	for i in bo.size():
		var a := bo[i]
		var b := bo[(i + 1) % bo.size()]
		kit.tube("frame_metal", Vector3(a.x, deck_y + 1.4, a.y), Vector3(b.x, deck_y + 1.4, b.y), 0.05, 4)
	# Spire housing: stepped pyramidal cap, pagoda-like (E).
	# Housing wall with the door from the stair room onto the terrace (south face, E).
	var hd := 0.8 / 13.0
	_band(kit, "spandrel", T101Plan.outline(6.5), deck_y, T101Plan.outline(6.5), deck_y + 2.5, {face_edge_index(FACE_SOUTH): [[0.5 - hd, 0.5 + hd]]})
	kit.box("frame_metal", Vector3(0, deck_y + 2.2, 6.5), Vector3(1.9, 0.12, 0.3))
	kit.loft("spandrel", T101Plan.outline(7.4), deck_y + 2.5, T101Plan.outline(3.6), deck_y + 6.0, true, true)


func _build_spire(kit: MeshKit) -> void:
	# 60 m pinnacle (V height; E profile): tapered mast with ring bands and a tip beacon.
	var y0 := T101Spec.SKYLINE_460_DECK + 6.0
	var y_tip := T101Spec.HEIGHT_TIP
	kit.cylinder("frame_metal", Vector3(0, y0, 0), T101Spec.SPIRE_BASE_RADIUS, 2.0, 18.0, 16)
	for k in 5:
		var yy := y0 + 2.0 + k * 3.5
		kit.cylinder("ornament_bronze", Vector3(0, yy, 0), 3.6 - k * 0.25, 3.6 - k * 0.25, 0.5, 16)
	kit.cylinder("frame_metal", Vector3(0, y0 + 18.0, 0), 2.0, 0.9, 20.0, 12)
	kit.cylinder("frame_metal", Vector3(0, y0 + 38.0, 0), 0.9, 0.25, y_tip - (y0 + 38.0) - 0.6, 8)
	kit.sphere("facade_light", Vector3(0, y_tip - 0.4, 0), 0.4, 6, 10)
