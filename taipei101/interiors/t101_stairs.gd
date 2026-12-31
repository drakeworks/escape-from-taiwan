class_name T101Stairs
## Straight stair flights: visual steps, a smooth collision ramp, side walls and handrails.

const RISER := 0.175
const TREAD := 0.28


## Flight from [param foot] (floor point, centre of the width) along horizontal [param dir] rising [param rise].
## Returns the top point. Visuals go into [param kit]; collision into [param body].
static func flight(kit: MeshKit, body: StaticBody3D, foot: Vector3, dir: Vector3, rise: float, width: float,
		step_key := "granite_dark", rail_key := "steel_brushed", glass_sides := true) -> Vector3:
	dir = dir.normalized()
	var steps := maxi(1, roundi(rise / RISER))
	var riser := rise / steps
	var run := steps * TREAD
	var side := Vector3.UP.cross(dir).normalized()
	var basis := Basis(side, Vector3.UP, -dir).orthonormalized()
	kit.collide = false
	for i in steps:
		var c := foot + dir * (TREAD * (i + 0.5)) + Vector3(0, riser * (i + 1) - riser * 0.5 - 0.0, 0)
		kit.box(step_key, c - Vector3(0, (riser * (i + 1)) * 0.5 - riser * 0.5, 0), Vector3(width, riser * (i + 1), TREAD), basis)
	var top := foot + dir * run + Vector3(0, rise, 0)
	var length := sqrt(run * run + rise * rise)
	var mid := (foot + top) * 0.5
	var pitch := atan2(rise, run)
	var ramp_basis := basis.rotated(side, -pitch)
	for sgn : float in [-1.0, 1.0]:
		var off := side * (sgn * (width * 0.5 + 0.03))
		if glass_sides:
			kit.box("glass_clear", mid + off + Vector3(0, 0.5, 0), Vector3(0.02, 0.95, length), ramp_basis)
		kit.box(rail_key, mid + off + Vector3(0, 1.0, 0), Vector3(0.06, 0.06, length), ramp_basis)
	kit.collide = true
	if body:
		T101Escalator._add_box(body, Transform3D(ramp_basis, mid - ramp_basis.y * 0.05), Vector3(width, 0.1, length))
		# The steps reach down to the floor, so what is under them is solid too (one could walk into the stair from behind, 0250).
		for k in range(4, steps, 4):
			var high := riser * k - 0.08
			T101Escalator._add_box(body, Transform3D(basis, foot + dir * (TREAD * (k + minf(4.0, steps - k) * 0.5)) + Vector3(0, high * 0.5, 0)), Vector3(width, high, TREAD * minf(4.0, steps - k)))
		for sgn : float in [-1.0, 1.0]:
			T101Escalator._add_box(body, Transform3D(ramp_basis, mid + side * (sgn * (width * 0.5 + 0.05)) + Vector3(0, 0.55, 0)), Vector3(0.06, 1.1, length))
	return top


## Footprint (XZ rect) of a flight, for slab openings.
static func footprint(foot: Vector3, dir: Vector3, rise: float, width: float) -> Rect2:
	var run := maxi(1, roundi(rise / RISER)) * TREAD
	var a := foot - Vector3.UP.cross(dir).normalized() * (width * 0.5)
	var b := foot + dir.normalized() * run + Vector3.UP.cross(dir).normalized() * (width * 0.5)
	return T101Rects.mm(a.x, a.z, b.x, b.z)
