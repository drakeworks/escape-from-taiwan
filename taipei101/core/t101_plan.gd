class_name T101Plan
## Floor-plan outlines for the tower. The plan is a square with double-notched (stepped) corners
## (E: notch proportions estimated from photographs; the notched-corner square plan is verified).
## Every outline has the same number of points in the same order, so outlines of different sizes can
## be lofted or ring-capped together.

const NOTCH_RATIO := 0.075   ## E: each corner step = 7.5 % of the half-width


## Outline at half-width [param h], shrunk inward by [param inset] metres (for inner faces / slabs).
static func outline(h: float, inset := 0.0) -> PackedVector2Array:
	var a := h * NOTCH_RATIO
	var hh := h - inset
	var pts := PackedVector2Array()
	# Corner template for the (+x, +z) corner, walking from the east face to the south face.
	var corner := [
		Vector2(hh, hh - 2.0 * a), Vector2(hh - a, hh - 2.0 * a), Vector2(hh - a, hh - a),
		Vector2(hh - 2.0 * a, hh - a), Vector2(hh - 2.0 * a, hh)]
	# Rotate the template to the four corners (counter-clockwise in the XZ plane).
	for q in 4:
		var ang := q * PI * 0.5
		for p in corner:
			pts.append(p.rotated(ang))
	return pts


## Plain square outline (for interior zones, cores).
static func square(h: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(h, h), Vector2(-h, h), Vector2(-h, -h), Vector2(h, -h)])


## Rectangle outline centred on [param c].
static func rect(c: Vector2, half: Vector2) -> PackedVector2Array:
	return PackedVector2Array([c + Vector2(half.x, half.y), c + Vector2(-half.x, half.y),
		c + Vector2(-half.x, -half.y), c + Vector2(half.x, -half.y)])


## Whether point [param p] (XZ) is inside the tower outline at height [param y].
static func contains(p: Vector2, y: float) -> bool:
	return Geometry2D.is_point_in_polygon(p, outline(T101Spec.half_width_at(y)))


## Ruyi (cloud-head sceptre) emblem profile, ~1 m tall, centred at origin (x across, y up). E: stylised.
static func ruyi_profile(segments := 18) -> PackedVector2Array:
	var pts := PackedVector2Array()
	# Three-lobed cloud head (heart-like) built from circles, plus a pointed tail.
	for i in segments + 1:
		var t := float(i) / segments
		var ang := lerpf(-0.15 * PI, 1.15 * PI, t)
		var r := 0.3 + 0.1 * cos(ang * 3.0)
		pts.append(Vector2(cos(ang) * r, 0.62 + sin(ang) * r * 0.85))
	pts.append(Vector2(-0.18, 0.28))
	pts.append(Vector2(0.0, 0.0))
	pts.append(Vector2(0.18, 0.28))
	return pts


## Ancient coin outline (circle with square hole) as two polygons [outer, hole]. Used as a ring.
static func circle(r: float, segments := 32, center := Vector2.ZERO) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in segments:
		var a := TAU * i / segments
		pts.append(center + Vector2(cos(a), sin(a)) * r)
	return pts
