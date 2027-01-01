class_name MeleeMoves
## How each sort of melee weapon is swung (WP-244, D-311): before it all fourteen went along one path. A move is where the weapon is when he has drawn it back ("from"), where it meets
## somebody in the middle of the view ("mid") and where it comes to ("to"): each [place in the view (m), pitch, yaw, roll (degrees)]. Pitch 90 is the tip straight up, 0 forward; a positive yaw turns
## the tip to the left. The blow itself goes over the view from "a" to "b" (right, up; metres at the weapon's reach), and "way" is where it drives whoever it meets (right, up, back).
## "touch": where it begins to meet somebody, if not at TOUCH[0]. "thrust": it goes forward, not across. "most": how many it can meet. "lean": what the view does on contact (pitch down, yaw left, roll left; degrees).

## From this part of the blow on, and up to this one, it can meet somebody: the weapon is before him then, not beside him.
const TOUCH := [0.34, 0.85]

const REST := [Vector3(0.32, -0.30, -0.45), 65.0, 10.0, 0.0]

const MOVES := {
	# Level, from the right to the left: a bat, a pipe, a crowbar, a pan.
	&"across": {"from": [Vector3(0.44, -0.20, -0.38), 48.0, -48.0, -60.0], "mid": [Vector3(0.20, -0.26, -0.52), 20.0, 30.0, -75.0], "to": [Vector3(-0.26, -0.36, -0.44), 4.0, 98.0, -85.0],
		"a": Vector2(0.55, 0.06), "b": Vector2(-0.55, -0.06), "way": Vector3(-0.75, 0.0, -0.66), "most": 4, "lean": Vector3(-0.15, 0.55, 0.75)},
	# And back again.
	&"back": {"from": [Vector3(-0.26, -0.22, -0.40), 36.0, 76.0, 70.0], "mid": [Vector3(-0.10, -0.25, -0.52), 20.0, -24.0, 80.0], "to": [Vector3(0.42, -0.34, -0.44), 4.0, -82.0, 80.0],
		"a": Vector2(-0.55, 0.06), "b": Vector2(0.55, -0.06), "way": Vector3(0.75, 0.0, -0.66), "most": 4, "lean": Vector3(-0.15, -0.55, -0.75)},
	# Down on the head, with all his weight: every heavy blow that is not a stab.
	&"overhead": {"touch": 0.47, "from": [Vector3(0.42, -0.08, -0.34), 116.0, -20.0, 0.0], "mid": [Vector3(0.16, -0.17, -0.54), 15.0, 12.0, 0.0], "to": [Vector3(0.02, -0.46, -0.50), -40.0, 26.0, 0.0],
		"a": Vector2(0.08, 0.50), "b": Vector2(-0.02, -0.50), "way": Vector3(0.0, -0.45, -0.9), "most": 1, "lean": Vector3(-1.0, 0.0, 0.25)},
	# Aslant from the right shoulder: a cleaver, a hammer.
	&"chop": {"touch": 0.42, "from": [Vector3(0.42, -0.04, -0.36), 104.0, -24.0, -15.0], "mid": [Vector3(0.20, -0.18, -0.54), 20.0, 24.0, -20.0], "to": [Vector3(-0.14, -0.42, -0.48), -30.0, 56.0, -25.0],
		"a": Vector2(0.40, 0.42), "b": Vector2(-0.34, -0.38), "way": Vector3(-0.55, -0.3, -0.78), "most": 2, "lean": Vector3(-0.6, 0.35, 0.5)},
	# The same from the left.
	&"chop_back": {"touch": 0.42, "from": [Vector3(-0.20, -0.02, -0.36), 100.0, 52.0, 35.0], "mid": [Vector3(-0.02, -0.18, -0.55), 20.0, -14.0, 35.0], "to": [Vector3(0.36, -0.42, -0.46), -30.0, -42.0, 35.0],
		"a": Vector2(-0.40, 0.40), "b": Vector2(0.36, -0.38), "way": Vector3(0.55, -0.3, -0.78), "most": 2, "lean": Vector3(-0.6, -0.35, -0.5)},
	# Straight in, and out again.
	&"stab": {"from": [Vector3(0.36, -0.24, -0.20), 14.0, 10.0, 0.0], "mid": [Vector3(0.16, -0.18, -0.78), 9.0, 12.0, 0.0], "to": [Vector3(0.30, -0.27, -0.46), 24.0, 8.0, 0.0],
		"a": Vector2(0.02, 0.0), "b": Vector2(0.0, 0.0), "thrust": true, "way": Vector3(0.0, 0.0, -1.0), "most": 1, "lean": Vector3(-0.35, 0.0, 0.0)},
	# The blade across, back-handed.
	&"slash": {"from": [Vector3(-0.16, -0.20, -0.36), 26.0, 78.0, 60.0], "mid": [Vector3(0.06, -0.18, -0.66), 12.0, 8.0, 60.0], "to": [Vector3(0.44, -0.28, -0.44), 14.0, -66.0, 60.0],
		"a": Vector2(-0.40, 0.08), "b": Vector2(0.40, -0.06), "way": Vector3(0.8, 0.0, -0.6), "most": 2, "lean": Vector3(-0.1, -0.35, -0.45)},
	# A knife from above, the point first.
	&"plunge": {"touch": 0.42, "from": [Vector3(0.26, 0.10, -0.26), 62.0, 4.0, 0.0], "mid": [Vector3(0.13, -0.02, -0.72), -16.0, 10.0, 0.0], "to": [Vector3(0.08, -0.34, -0.58), -48.0, 8.0, 0.0],
		"a": Vector2(0.05, 0.30), "b": Vector2(0.0, -0.20), "thrust": true, "way": Vector3(0.0, -0.3, -0.95), "most": 1, "lean": Vector3(-0.9, 0.0, 0.0)},
	# A spear, both hands: the whole body behind it.
	&"lunge": {"from": [Vector3(0.36, -0.26, -0.02), 10.0, 5.0, 0.0], "mid": [Vector3(0.10, -0.16, -0.98), 2.0, 3.0, 0.0], "to": [Vector3(0.28, -0.28, -0.46), 26.0, 6.0, 0.0],
		"a": Vector2(0.0, 0.0), "b": Vector2(0.0, 0.0), "thrust": true, "way": Vector3(0.0, 0.0, -1.0), "most": 2, "lean": Vector3(-0.8, 0.0, 0.0)},
	# The bottom of something heavy in the face.
	&"ram": {"from": [Vector3(0.24, -0.22, -0.20), 70.0, 12.0, 0.0], "mid": [Vector3(0.06, -0.12, -0.72), 48.0, 8.0, 0.0], "to": [Vector3(0.20, -0.30, -0.46), 64.0, 10.0, 0.0],
		"a": Vector2(0.05, 0.0), "b": Vector2(0.0, 0.0), "thrust": true, "way": Vector3(0.0, 0.0, -1.0), "most": 1, "lean": Vector3(-0.7, 0.0, 0.0)},
	# His fists (WP-245): the left, the right, and a wide one with the shoulder behind it. The hands themselves go by PowerHands.MOVES ("fist_...").
	&"jab": {"from": REST, "mid": REST, "to": REST, "a": Vector2(-0.06, 0.0), "b": Vector2(0.0, 0.0), "way": Vector3(0.1, 0.0, -1.0), "most": 1, "lean": Vector3(-0.15, -0.35, 0.0)},
	&"cross": {"from": REST, "mid": REST, "to": REST, "a": Vector2(0.08, 0.0), "b": Vector2(0.0, 0.0), "way": Vector3(-0.15, 0.0, -1.0), "most": 1, "lean": Vector3(-0.15, 0.45, 0.2)},
	&"haymaker": {"from": REST, "mid": REST, "to": REST, "a": Vector2(0.35, 0.04), "b": Vector2(-0.25, -0.04), "way": Vector3(-0.7, 0.0, -0.7), "most": 1, "lean": Vector3(-0.3, 0.9, 0.8)},
}

## Each sort of weapon: its light blows one after the other, and its heavy one.
const STYLES := {
	&"swing": {"light": [&"across", &"back"], "heavy": &"overhead"},
	&"chop": {"light": [&"chop", &"chop_back"], "heavy": &"overhead"},
	&"knife": {"light": [&"stab", &"slash"], "heavy": &"plunge"},
	&"spear": {"light": [&"stab"], "heavy": &"lunge"},
	&"poke": {"light": [&"stab", &"back"], "heavy": &"overhead"},
	&"ram": {"light": [&"ram"], "heavy": &"overhead"},
	&"fists": {"light": [&"jab", &"cross"], "heavy": &"haymaker"},
}


static func style(name_: StringName) -> Dictionary:
	return STYLES.get(name_, STYLES[&"swing"])


static func move(name_: StringName) -> Dictionary:
	return MOVES.get(name_, MOVES[&"across"])


## [param key] of a move as a Transform3D in the camera's space.
static func pose(m: Dictionary, key: String) -> Transform3D:
	var p : Array = m[key]
	return Transform3D(Basis.from_euler(Vector3(deg_to_rad(p[1]), deg_to_rad(p[2]), deg_to_rad(p[3]))), p[0])


## The weapon [param k] (0..1) of the way through the blow itself.
static func along(m: Dictionary, k: float) -> Transform3D:
	var a := pose(m, "from")
	var b := pose(m, "mid")
	var c := pose(m, "to")
	var q := Quaternion(a.basis).slerp(Quaternion(b.basis), k * 2.0) if k < 0.5 else Quaternion(b.basis).slerp(Quaternion(c.basis), k * 2.0 - 1.0)
	# (through the middle in a curve, not by way of a corner)
	var mid := b.origin * 2.0 - (a.origin + c.origin) * 0.5
	return Transform3D(Basis(q), a.origin.lerp(mid, k).lerp(mid.lerp(c.origin, k), k))


static func between(a: Transform3D, b: Transform3D, k: float) -> Transform3D:
	return Transform3D(Basis(Quaternion(a.basis.orthonormalized()).slerp(Quaternion(b.basis.orthonormalized()), k)), a.origin.lerp(b.origin, k))
