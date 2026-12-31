@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name T101PodiumExterior
extends Node3D
## Exterior of the Taipei 101 Mall podium (B1-5F retail, west of the tower).
## V: five above-ground retail storeys, ruyi-shaped roof, the large ruyi emblem on the exterior, skybridge to
## TWTC Exhibition Hall 1. E: footprint, facade rhythm, entrance positions and roof profile.
##
## Facades: glazed 1F shopfronts with entrance openings (south main entrance on Xinyi Rd, west entrance on
## Shifu Rd), beige stone upper storeys with vertical glazing slots, arched roof with a central skylight.

@export var build_on_ready := true
## Opening widths (m) for the entrances.
@export var south_entrance_width := 16.0
@export var west_entrance_width := 10.0

var rect : Rect2
var height : float


func _ready() -> void:
	if build_on_ready:
		build()


func build() -> void:
	for c in get_children():
		c.queue_free()
	rect = T101SiteLayout.PODIUM
	height = T101SiteLayout.PODIUM_HEIGHT
	var kit := MeshKit.new()
	T101Materials.apply(kit, ["stone_beige", "glass_clear", "frame_metal", "spandrel", "facade_glass",
		"granite_dark", "ornament_bronze", "ornament_gold", "steel_brushed", "emissive_warm", "black_metal"])
	var x0 := rect.position.x
	var x1 := rect.end.x
	var z0 := rect.position.y
	var z1 := rect.end.y
	var s_door := T101SiteLayout.MALL_SOUTH_ENTRANCE.x
	var w_door := T101SiteLayout.MALL_WEST_ENTRANCE.z
	# South facade (z = z1), runs x0 -> x1, main entrance.
	_facade(kit, Vector2(x0, z1), Vector2(x1, z1), Vector3.BACK, [[s_door - south_entrance_width * 0.5, s_door + south_entrance_width * 0.5]], "x")
	# North facade (z = z0).
	_facade(kit, Vector2(x0, z0), Vector2(x1, z0), Vector3.FORWARD, [[-120.0, -108.0]], "x")
	# West facade (x = x0), runs z0 -> z1, west entrance.
	_facade(kit, Vector2(x0, z0), Vector2(x0, z1), Vector3.LEFT, [[w_door - west_entrance_width * 0.5, w_door + west_entrance_width * 0.5]], "z")
	# East: joins the tower base; a short stone return wall north and south of the tower.
	var tower_h := T101Spec.base_half_width()
	_facade(kit, Vector2(x1, z0), Vector2(x1, -tower_h), Vector3.RIGHT, [], "z")
	_facade(kit, Vector2(x1, tower_h), Vector2(x1, z1), Vector3.RIGHT, [], "z")
	for side : float in [-1.0, 1.0]:   # on behind the tower's cut corners, which lean away from it as they rise (0258)
		kit.wall("stone_beige", Vector2(x1, side * tower_h), Vector2(x1, side * 26.2), 0.0, height + 1.2, 0.2)
	_roof(kit)
	_ruyi_emblem(kit)
	_canopies(kit)
	kit.build_into(self, "Podium", true, 1)


## One facade line from a to b. [param openings] are [from, to] ranges along the varying axis.
func _facade(kit: MeshKit, a: Vector2, b: Vector2, outward: Vector3, openings: Array, axis: String) -> void:
	var along_x := axis == "x"
	var lo := minf(a.x, b.x) if along_x else minf(a.y, b.y)
	var hi := maxf(a.x, b.x) if along_x else maxf(a.y, b.y)
	var fixed := a.y if along_x else a.x
	var storey := T101Spec.RETAIL_STOREY
	var spans := _spans(lo, hi, openings)
	var thick := 0.6
	var off := outward * (thick * 0.5)

	# 1F shopfront: glass between granite piers, open where entrances are.
	for s in spans:
		# 1 cm short of the frames and the fascia at its ends and top (WP-140: their faces were coplanar).
		_wall_segment(kit, "glass_clear", s[0] + 0.01, s[1] - 0.01, fixed, 0.0, storey - 1.01, 0.05, along_x, Vector3.ZERO)
		var n := int((s[1] - s[0]) / 6.0)
		for k in range(n + 1):
			var p : float = s[0] + (s[1] - s[0]) * k / maxf(n, 1)
			_wall_segment(kit, "granite_dark", p - 0.4, p + 0.4, fixed, 0.0, storey - 1.0, thick, along_x, off)
	# Entrance openings: tall glazed portal frames (doors are interior, stage 2).
	for o in openings:
		_wall_segment(kit, "granite_dark", o[0] - 1.0, o[0], fixed, 0.0, storey * 2.0, thick * 1.5, along_x, off)
		_wall_segment(kit, "granite_dark", o[1], o[1] + 1.0, fixed, 0.0, storey * 2.0, thick * 1.5, along_x, off)
		_wall_segment(kit, "glass_clear", o[0] + 0.01, o[1] - 0.01, fixed, storey - 1.0 + 4.0, storey * 2.0 - 0.01, 0.05, along_x, Vector3.ZERO)
		_wall_segment(kit, "frame_metal", o[0], o[1], fixed, storey - 1.0 + 3.6, storey - 1.0 + 4.0, 0.3, along_x, off)
	# Fascia band over the shopfronts.
	_wall_segment(kit, "stone_beige", lo, hi, fixed, storey - 1.0, storey + 0.4, thick, along_x, off)
	# 2F-5F: stone with vertical glazing slots (E rhythm: 3 m stone / 2.4 m glass).
	var bay := 5.4
	var count := int((hi - lo) / bay)
	var y0 := storey + 0.4
	var y1 := height
	for k in count:
		var p0 := lo + (hi - lo) * k / count
		var p1 := lo + (hi - lo) * (k + 1) / count
		var mid := (p0 + p1) * 0.5
		var in_opening := false
		for o in openings:
			if mid > o[0] - 1.0 and mid < o[1] + 1.0:
				in_opening = true
		if in_opening:
			# Above entrances: full-height glass atrium wall.
			_wall_segment(kit, "glass_clear", p0, p1, fixed, storey * 2.0, y1, 0.05, along_x, Vector3.ZERO)
			continue
		_wall_segment(kit, "stone_beige", p0, mid - 1.2, fixed, y0, y1, thick, along_x, off)
		_wall_segment(kit, "stone_beige", mid + 1.2, p1, fixed, y0, y1, thick, along_x, off)
		_wall_segment(kit, "facade_glass", mid - 1.2, mid + 1.2, fixed, y0, y1, 0.08, along_x, Vector3.ZERO)
		# Slab lines across the glazing slot.
		for f in range(2, 6):
			var yy := T101Spec.elevation(f) - 0.2
			if yy > y0:
				_wall_segment(kit, "spandrel", mid - 1.2, mid + 1.2, fixed, yy, yy + 0.5, 0.3, along_x, off)
	# Parapet / cornice.
	_wall_segment(kit, "stone_beige", lo - 0.6, hi + 0.6, fixed, y1, y1 + 1.2, thick + 0.4, along_x, off * 1.6)


static func _spans(lo: float, hi: float, openings: Array) -> Array:
	var spans := []
	var cursor := lo
	var sorted := openings.duplicate()
	sorted.sort_custom(func(p, q): return p[0] < q[0])
	for o in sorted:
		if o[0] > cursor:
			spans.append([cursor, o[0]])
		cursor = maxf(cursor, o[1])
	if cursor < hi:
		spans.append([cursor, hi])
	return spans


func _wall_segment(kit: MeshKit, key: String, p0: float, p1: float, fixed: float, y0: float, y1: float, thick: float, along_x: bool, offset: Vector3) -> void:
	if p1 - p0 < 0.01:
		return
	var c := Vector3((p0 + p1) * 0.5, (y0 + y1) * 0.5, fixed) if along_x else Vector3(fixed, (y0 + y1) * 0.5, (p0 + p1) * 0.5)
	var size := Vector3(p1 - p0, y1 - y0, thick) if along_x else Vector3(thick, y1 - y0, p1 - p0)
	kit.box(key, c + offset, size)


## Arched roof (V: ruyi-shaped mall roof; E: profile) with a central skylight strip over the atrium.
func _roof(kit: MeshKit) -> void:
	var x0 := rect.position.x
	var x1 := rect.end.x
	var z0 := rect.position.y
	var z1 := rect.end.y
	var rise := T101SiteLayout.PODIUM_ROOF_RISE
	var steps := 16
	var skylight := Vector2(-0.18, 0.18) # fraction band around the ridge
	for i in steps:
		var t0 := float(i) / steps
		var t1 := float(i + 1) / steps
		var za := lerpf(z0, z1, t0)
		var zb := lerpf(z0, z1, t1)
		var ya := height + 1.2 + rise * sin(t0 * PI)
		var yb := height + 1.2 + rise * sin(t1 * PI)
		var mid := (t0 + t1) * 0.5 - 0.5
		var key := "glass_clear" if mid > skylight.x and mid < skylight.y else "spandrel"
		var n := Vector3(0, zb - za, -(yb - ya)).normalized()
		if n.y < 0:
			n = -n
		kit.quad(key, Vector3(x0, ya, za), Vector3(x1, ya, za), Vector3(x1, yb, zb), Vector3(x0, yb, zb), n)
		# Gable ends.
		kit.face("stone_beige", [Vector3(x0, height + 1.2, za), Vector3(x0, ya, za), Vector3(x0, yb, zb), Vector3(x0, height + 1.2, zb)], Vector3.LEFT)
		kit.face("stone_beige", [Vector3(x1, height + 1.2, za), Vector3(x1, ya, za), Vector3(x1, yb, zb), Vector3(x1, height + 1.2, zb)], Vector3.RIGHT)
	# Skylight ribs.
	kit.collide = false
	for k in range(int((x1 - x0) / 4.0)):
		var x := x0 + k * 4.0
		var prev := Vector3(x, height + 1.2 + rise * sin(0.32 * PI), lerpf(z0, z1, 0.32))
		for s in range(1, 9):
			var t := lerpf(0.32, 0.68, s / 8.0)
			var p := Vector3(x, height + 1.3 + rise * sin(t * PI), lerpf(z0, z1, t))
			kit.tube("frame_metal", prev, p, 0.08, 4)
			prev = p
	kit.collide = true


## The large ruyi emblem on the south facade (V: "world's largest ruyi symbol"; E: size ~18 m, position).
func _ruyi_emblem(kit: MeshKit) -> void:
	var profile := T101Plan.ruyi_profile(24)
	var scaled := PackedVector2Array()
	for p in profile:
		scaled.append(p * 18.0)
	var origin := Vector3(-60.0, 9.0, rect.end.y + 0.9)
	kit.extrude_profile("ornament_bronze", scaled, origin, Vector3.RIGHT, 0.8)
	# Raised gold face with a recessed band, then a central boss: reads as a cast emblem, not a cut-out.
	var face := PackedVector2Array()
	var c := Vector2(0.0, 0.5) * 18.0
	for p in scaled:
		face.append(c + (p - c) * 0.84)
	kit.extrude_profile("ornament_gold", face, origin + Vector3(0, 0, 0.8), Vector3.RIGHT, 0.25)
	var inner := PackedVector2Array()
	for p in scaled:
		inner.append(c + (p - c) * 0.6)
	kit.extrude_profile("ornament_bronze", inner, origin + Vector3(0, 0, 1.05), Vector3.RIGHT, 0.2)
	kit.extrude_profile("ornament_gold", T101Plan.circle(1.6, 24, Vector2(0.0, 0.64) * 18.0), origin + Vector3(0, 0, 1.25), Vector3.RIGHT, 0.3)


## Entrance canopies (south main entrance, west entrance, tower east lobby).
func _canopies(kit: MeshKit) -> void:
	var s := T101SiteLayout.MALL_SOUTH_ENTRANCE
	_canopy(kit, Vector3(s.x, 5.0, rect.end.y + 4.0), Vector3(south_entrance_width + 4.0, 0.4, 8.0))
	var w := T101SiteLayout.MALL_WEST_ENTRANCE
	_canopy(kit, Vector3(rect.position.x - 3.5, 5.0, w.z), Vector3(7.0, 0.4, west_entrance_width + 4.0))
	var e := T101SiteLayout.TOWER_EAST_DOOR
	_canopy(kit, Vector3(e.x + 5.5, 5.2, 0.0), Vector3(11.0, 0.45, 16.0))
	var so := T101SiteLayout.TOWER_SOUTH_DOOR
	_canopy(kit, Vector3(0.0, 5.2, so.z + 5.0), Vector3(14.0, 0.45, 10.0))


func _canopy(kit: MeshKit, center: Vector3, size: Vector3) -> void:
	kit.box("frame_metal", center, size)
	kit.box("glass_clear", center + Vector3(0, 0.3, 0), size * Vector3(0.9, 0.2, 0.9))
	kit.collide = false
	# Downlights under the canopy.
	var nx := maxi(1, int(size.x / 3.0))
	var nz := maxi(1, int(size.z / 3.0))
	for i in nx:
		for j in nz:
			var p := center + Vector3(-size.x * 0.5 + (i + 0.5) * size.x / nx, -size.y * 0.5 - 0.02, -size.z * 0.5 + (j + 0.5) * size.z / nz)
			kit.box("emissive_warm", p, Vector3(0.5, 0.04, 0.5))
	# Two slender columns at the outer corners.
	kit.collide = true
	var hx := size.x * 0.5 - 0.4
	var hz := size.z * 0.5 - 0.4
	var outer := [Vector3(hx, 0, hz), Vector3(-hx, 0, hz), Vector3(hx, 0, -hz), Vector3(-hx, 0, -hz)]
	for o in outer:
		var p : Vector3 = center + o
		# Columns only on the side away from the building (canopy centre is offset outward from the wall).
		kit.tube("steel_brushed", Vector3(p.x, 0.0, p.z), Vector3(p.x, center.y, p.z), 0.15, 8)
