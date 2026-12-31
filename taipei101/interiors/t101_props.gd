class_name T101Props
## The tower's and the mall's furniture, as parts of the street kit (WP-204). Generic designs, no real products.

## What a prop is now drawn as (WP-204, tools/assets/street/modules_mall.py): [the part, its turn, its colours]; "" for what another part
## holds already (the screens stand on the desk, the chairs round the table).
const PARTS := {
	"desk": ["office_station", 0.0, [Color(0.30, 0.36, 0.42), Color(0.40, 0.42, 0.42)]],
	"monitor": ["", 0.0, []], "monitor_triple": ["", 0.0, []],
	"office_chair": ["office_chair", 0.0, [Color(0.13, 0.135, 0.15), Color(0.11, 0.115, 0.12), Color(0.13, 0.19, 0.27)]],
	"plant": ["office_plant", 0.0, []],
	"cafe_table": ["food_table", 0.0, [Color(0.62, 0.42, 0.22), Color(0.70, 0.66, 0.58), Color(0.32, 0.42, 0.36)]],
	"cafe_chair": ["", 0.0, []],
	"meeting_chair": ["meeting_chair", PI, [Color(0.12, 0.125, 0.135), Color(0.16, 0.10, 0.07)]],
	"auditorium_seat": ["hall_seat", 0.0, [Color(0.36, 0.05, 0.07)]],
}
## How finely a floor's furniture is divided, and from how far off it is drawn simply (m).
const FIT_CELL := 13.0
const FIT_FULL := 16.0


## Queues a part of the street kit on [param root] while its floor is made; [method flush_goods] draws them all. [param own] its own colour,
## [param old] how worn.
static func put(root: Node3D, part: String, xf: Transform3D, own := Color.WHITE, old := 0.12) -> void:
	if !root.has_meta(&"fit"):
		var kit := StreetKit.new(null, 101, true)
		kit.cell = FIT_CELL
		kit.full = FIT_FULL
		root.set_meta(&"fit", kit)
	(root.get_meta(&"fit") as StreetKit).part(part, xf, own, -maxf(old, 0.01))


## An office chair on its back where it was pushed over (WP-232), [param yaw] which way.
static func fallen_chair(root: Node3D, p: Vector3, yaw: float) -> void:
	put(root, "office_chair", Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -1.545), p + Vector3(0, 0.268, 0)), Color(0.13, 0.135, 0.15))


## A part standing at [param p], turned by [param yaw], and what stops the player in it ([param takes]: wide, high, deep).
static func stand(kit: MeshKit, root: Node3D, part: String, p: Vector3, yaw: float, takes: Vector3, own := Color.WHITE, old := 0.12) -> void:
	var b := Basis(Vector3.UP, yaw)
	put(root, part, Transform3D(b, p), own, old)
	kit.solid_box("wall_plaster", p + Vector3(0, takes.y * 0.5, 0), takes, b)


## Queues [param prop] at each of [param transforms] on [param parent] (see PARTS).
static func scatter(parent: Node3D, prop: String, transforms: Array) -> void:
	if PARTS.has(prop):
		var p : Array = PARTS[prop]
		if p[0] != "":
			var turn := Transform3D(Basis(Vector3.UP, p[1]), Vector3.ZERO)
			var tints : Array = p[2]
			for i in transforms.size():
				put(parent, p[0], (transforms[i] as Transform3D) * turn, tints[(i * 7 + i / 3) % tints.size()] if !tints.is_empty() else Color.WHITE)
		return
	push_error("T101Props: no part for " + prop)


## Draws all that was queued on [param root].
static func flush_goods(root: Node3D) -> void:
	T101Prints.flush(root)
	if root.has_meta(&"fit"):
		(root.get_meta(&"fit") as StreetKit).build_parts(root, "Fit")
		root.remove_meta(&"fit")


## Food-court seating: tables with four chairs on a grid over [param r], with simple colliders.
static func food_court(root: Node3D, r: Rect2, y: float, density := 0.85, pitch := Vector2(3.4, 3.2), seed_value := 404, keep: Array = []) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var tables := []
	var chairs := []
	var body := StaticBody3D.new()
	body.name = "FoodCourtTables"
	root.add_child(body)
	var x := r.position.x + pitch.x * 0.5
	while x < r.end.x:
		var z := r.position.y + pitch.y * 0.5
		while z < r.end.y:
			if rng.randf() < density and !keep.any(func(k: Rect2) -> bool: return k.has_point(Vector2(x, z))):
				var c := Vector3(x, y, z)
				tables.append(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.12, 0.12) + (PI * 0.5 if rng.randf() < 0.5 else 0.0)), c))
				if rng.randf() < 0.10:
					put(root, "food_chair", Transform3D(Basis(Vector3.UP, rng.randf() * TAU), c + Vector3(1.3, 0, 0.9)), Color(0.62, 0.42, 0.22))
				for k in 4:
					var a := k * PI * 0.5 + 0.4
					chairs.append(Transform3D(Basis(Vector3.UP, -a + PI * 0.5), c + Vector3(cos(a) * 0.8, 0, sin(a) * 0.8)))
				var sh := CylinderShape3D.new()
				sh.radius = 0.5
				sh.height = 0.75
				T101Shapes.attach(body, sh, Transform3D(Basis.IDENTITY, c + Vector3(0, 0.375, 0)))
			z += pitch.y
		x += pitch.x
	scatter(root, "cafe_table", tables)
	scatter(root, "cafe_chair", chairs)
