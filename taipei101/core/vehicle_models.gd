class_name VehicleModels
## The vehicles built by tools/assets/cars (WP-202, D-274), nose towards +Z, wheels on y 0: every parked, left and wrecked car,
## van, bus and lorry. mesh() gives a type in a colour (made once); leave() puts one in a region: drawn as its model, solid as the
## plain boxes the walls' mesh kit has always had there, so that where one can walk stays as it was.

const DIR := "res://assets/vehicles/"
const SHADER := "res://taipei101/materials/vehicle.gdshader"
## Types that share another's pictures.
const PICTURES := {"garbage": "lorry", "garbage_drive": "lorry", "delivery": "truck", "wheel_alloy": "sedan", "wheel_steel": "truck",
	"sedan_boot": "sedan", "sedan_crash": "sedan", "sedan_far": "sedan", "van_crash": "van", "lorry_plain": "lorry", "lorry_army": "lorry"}
## Paint key (the materials' names used all over the regions) -> [type, colour]. Yellow cars are taxis, as most are in Taipei;
## blue ones the small flatbeds every street has.
const PAINT := {
	"car_paint_white": ["sedan", Color(0.80, 0.81, 0.80)],
	"car_paint_silver": ["suv", Color(0.50, 0.52, 0.54)],
	"car_paint_black": ["sedan", Color(0.045, 0.048, 0.055)],
	"car_paint_red": ["hatchback", Color(0.55, 0.06, 0.055)],
	"car_paint_blue": ["truck", Color(0.05, 0.20, 0.50)],
	"car_paint_yellow": ["taxi", Color(0.95, 0.66, 0.05)],
	"black_metal": ["van", Color(0.10, 0.11, 0.13)],
	"steel_brushed": ["van", Color(0.62, 0.64, 0.65)],
}
## What a left car of a key may be, picked by where it stands, so that a street is not one car six times over.
const MIX := {
	"car_paint_white": [["sedan", Color(0.80, 0.81, 0.80)], ["hatchback", Color(0.78, 0.79, 0.77)], ["suv", Color(0.80, 0.80, 0.78)], ["van", Color(0.79, 0.80, 0.79)]],
	"car_paint_silver": [["suv", Color(0.50, 0.52, 0.54)], ["sedan", Color(0.55, 0.56, 0.57)], ["sedan", Color(0.33, 0.34, 0.36)], ["hatchback", Color(0.47, 0.50, 0.53)]],
	"car_paint_red": [["hatchback", Color(0.55, 0.06, 0.055)], ["sedan", Color(0.33, 0.05, 0.06)], ["suv", Color(0.42, 0.06, 0.05)]],
	"car_paint_blue": [["truck", Color(0.05, 0.20, 0.50)], ["sedan", Color(0.06, 0.11, 0.24)], ["hatchback", Color(0.16, 0.33, 0.47)]],
	"black_metal": [["van", Color(0.10, 0.11, 0.13)], ["sedan", Color(0.045, 0.048, 0.055)], ["suv", Color(0.06, 0.065, 0.07)]],
}
## Solid boxes per type: [middle, size], as low body and cabin.
const SOLID := {
	"sedan": [[Vector3(0, 0.6, 0), Vector3(1.8, 0.9, 4.5)], [Vector3(0, 1.25, -0.2), Vector3(1.5, 0.44, 2.3)]],
	"hatchback": [[Vector3(0, 0.6, 0), Vector3(1.75, 0.9, 4.0)], [Vector3(0, 1.28, -0.5), Vector3(1.5, 0.48, 2.5)]],
	"suv": [[Vector3(0, 0.62, 0), Vector3(1.85, 0.95, 4.55)], [Vector3(0, 1.37, -0.6), Vector3(1.6, 0.58, 2.9)]],
	"van": [[Vector3(0, 0.62, 0), Vector3(1.75, 0.95, 4.7)], [Vector3(0, 1.54, -0.4), Vector3(1.65, 0.9, 3.8)]],
	"ambulance": [[Vector3(0, 0.62, 0), Vector3(1.75, 0.95, 4.7)], [Vector3(0, 1.54, -0.4), Vector3(1.65, 0.9, 3.8)]],
	"truck": [[Vector3(0, 0.56, 0), Vector3(1.65, 0.85, 4.5)], [Vector3(0, 1.4, 1.3), Vector3(1.5, 0.8, 1.5)]],
	"bus": [[Vector3(0, 1.6, 0), Vector3(2.5, 2.9, 11.6)]],
	"lorry": [[Vector3(0, 0.75, 0), Vector3(2.2, 1.1, 8.5)], [Vector3(0, 2.3, -1.0), Vector3(2.35, 2.1, 6.4)], [Vector3(0, 1.9, 3.2), Vector3(2.2, 1.3, 1.9)]],
	"semi": [[Vector3(0, 0.8, -3.4), Vector3(2.2, 1.2, 15.6)], [Vector3(0, 2.5, -4.65), Vector3(2.4, 2.5, 13.1)], [Vector3(0, 1.9, 3.25), Vector3(2.2, 1.3, 1.9)]],
}

## A type's cabin, seen through its windows (vehicle.gdshader): low corner, high corner, the windows' foot, rows of seats (z), the dashboard's edge, and how far apart the
## rows are where they go on all along.
const CABIN := {
	"sedan": [Vector3(-0.72, 0.35, -1.72), Vector3(0.72, 1.42, 1.15), 0.95, Vector4(-0.12, -1.02, -99, -99), 0.74, 0.0],
	"hatchback": [Vector3(-0.70, 0.35, -1.82), Vector3(0.70, 1.48, 1.10), 0.95, Vector4(-0.18, -1.05, -99, -99), 0.70, 0.0],
	"suv": [Vector3(-0.76, 0.42, -2.05), Vector3(0.76, 1.61, 1.18), 1.04, Vector4(-0.18, -1.10, -99, -99), 0.78, 0.0],
	"van": [Vector3(-0.72, 0.42, -2.22), Vector3(0.72, 1.92, 1.80), 1.14, Vector4(0.62, -0.42, -1.32, -99), 1.38, 0.0],
	"truck": [Vector3(-0.70, 0.55, 0.62), Vector3(0.70, 1.74, 2.02), 1.07, Vector4(0.84, -99, -99, -99), 1.82, 0.0],
	"bus": [Vector3(-1.14, 0.45, -5.55), Vector3(1.14, 2.92, 5.60), 1.19, Vector4(4.0, -99, -99, -99), 5.15, 1.25],
	"lorry": [Vector3(-1.02, 0.80, 2.32), Vector3(1.02, 2.50, 4.10), 1.41, Vector4(2.62, -99, -99, -99), 3.88, 0.0],
}

static var _made := {}


static func clear_cache() -> void:
	_made.clear()


static func exists() -> bool:
	return ResourceLoader.exists(DIR + "sedan.gltf")


## The mesh of [param type] painted [param paint]; [param burnt] 1: a burnt-out shell. [param by_copy]: the colour comes with
## each copy of a MultiMesh.
static func mesh(type: String, paint := Color(0.8, 0.8, 0.8), burnt := 0.0, by_copy := false) -> ArrayMesh:
	var key := "%s|%s|%.1f|%s" % [type, paint.to_html(), burnt, by_copy]
	if _made.has(key):
		return _made[key]
	var root := (load(DIR + type + ".gltf") as PackedScene).instantiate()
	var src := (root.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh as ArrayMesh
	root.free()
	StreetKit.keep(src)
	var out := src.duplicate() as ArrayMesh
	var pictures : String = DIR + String(PICTURES.get(type, type))
	var m := ShaderMaterial.new()
	m.shader = load(SHADER)
	m.set_shader_parameter("body", load(pictures + "_color.png"))
	m.set_shader_parameter("orm", load(pictures + "_orm.png"))
	m.set_shader_parameter("relief", load(pictures + "_normal.png"))
	m.set_shader_parameter("paint", paint)
	m.set_shader_parameter("burnt", burnt)
	m.set_shader_parameter("by_copy", by_copy)
	var like := String(PICTURES.get(type, type))
	var cab : Array = CABIN.get({"taxi": "sedan", "police": "sedan", "ambulance": "van", "semi": "lorry"}.get(like, like), CABIN["sedan"])
	for q in 6:
		m.set_shader_parameter(["cab_lo", "cab_hi", "belt", "rows", "dash", "row_step"][q], cab[q])
	for s in out.get_surface_count():
		out.surface_set_material(s, m)
	_made[key] = out
	return out


## mesh() for a car one sits in: its inside is lined, its windows are open to look through.
static func driven_mesh(type: String, paint: Color) -> ArrayMesh:
	var key := "driven|%s|%s" % [type, paint.to_html()]
	if !_made.has(key):
		var m := mesh(type, paint).duplicate() as ArrayMesh
		var mat := m.surface_get_material(0).duplicate() as ShaderMaterial
		var sh := Shader.new()
		sh.code = (mat.shader as Shader).code.replace("shader_type spatial;", "shader_type spatial;\nrender_mode cull_disabled;\n#define DRIVEN\n")
		mat.shader = sh
		m.surface_set_material(0, mat)
		_made[key] = m
	return _made[key]


## The far car: a few hundred triangles, every colour in one draw.
static func far_mesh() -> ArrayMesh:
	return mesh("sedan_far", Color.WHITE, 0.0, true)


## Leaves a vehicle at [param at] (nose towards its +Z) under [param parent]; [param solid]'s kit gets its collision (null: none).
## [param key]: a paint key, or a type (then painted [param paint]). [param how]: "" as driven; "boot" with its boot open (a sedan);
## "crash" with its nose pushed in; "burnt" a shell.
static func leave(parent: Node3D, solid: MeshKit, at: Transform3D, key: String, how := "", paint := Color(0.8, 0.8, 0.79)) -> MeshInstance3D:
	var type := key
	if PAINT.has(key):
		var pick : Array = PAINT[key]
		if MIX.has(key):
			pick = MIX[key][posmod(hash(Vector2i(roundi(at.origin.x * 2.0), roundi(at.origin.z * 2.0))), (MIX[key] as Array).size())]
		type = pick[0]
		paint = pick[1]
	if how == "boot":
		type = "sedan_boot"
	elif how == "crash":
		type = "van_crash" if type == "van" else "sedan_crash"
	var mi := MeshInstance3D.new()
	mi.mesh = mesh(type, paint, 1.0 if how == "burnt" else 0.0)
	mi.name = "Vehicle_%s" % type
	mi.set_meta(&"vehicle", type)
	mi.transform = at
	mi.visibility_range_end = 420.0
	parent.add_child(mi, true)
	if solid:
		for b in SOLID[String(PICTURES.get(type, type)) if type != "taxi" and type != "police" else "sedan"]:
			solid.solid_box("car_paint_white", at * (b[0] as Vector3), b[1], at.basis)
	return mi


## Lays a vehicle whose long side runs along +X (as the regions' old boxes did): nose to +X, or to -X with [param back].
static func along_x(at: Vector3, rot := 0.0, back := false) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, rot + (-PI * 0.5 if back else PI * 0.5)), at)


## leave() for a car that may be one to search: when one of [param containers]' boots ([id, "car_boot", place, facing, ...]) stands
## by it (and no car has it yet), the car turns its open boot to it, and the container goes into the boot: [param boots] notes
## id -> [prefab, place, facing] for spot().
static func leave_searched(parent: Node3D, solid: MeshKit, at: Transform3D, key: String, containers: Array, boots: Dictionary, reach := 3.4) -> MeshInstance3D:
	for c in containers:
		var d : Vector3 = (c[2] as Vector3) - at.origin
		if c[1] != "car_boot" or boots.has(c[0]) or absf(d.y) > 1.0 or Vector2(d.x, d.z).length() > reach:
			continue
		if d.dot(at.basis.z) > 0.3:
			at.basis = at.basis * Basis(Vector3.UP, PI)
		boots[c[0]] = boot_of(at)
		return leave(parent, solid, at, key, "boot")
	return leave(parent, solid, at, key)


## Where a car's boot is searched: [prefab, place, facing] on the ground; [param reach] m behind the middle.
static func boot_of(at: Transform3D, reach := 2.0) -> Array:
	return ["vehicle_boot", at * Vector3(0, 0, -reach), at.basis * Vector3(0, 0, -1)]


## A container's [prefab, place, facing]: its own, or its car's boot.
static func spot(c: Array, boots: Dictionary) -> Array:
	return boots.get(c[0], [c[1], c[2], c[3]])


## Parked scooters: [param list] of [Transform3D on the ground, paint key], one draw a cell.
static func scooters(parent: Node3D, list: Array, base := "Scooters") -> void:
	if list.is_empty():
		return
	var xf := []
	var colours := []
	for s in list:
		xf.append((s[0] as Transform3D).translated_local(Vector3(0, TaipeiOutbreakDressing.SCOOTER_STAND, 0)))
		colours.append(PAINT[s[1]][1] if PAINT.has(s[1]) else Color(0.7, 0.7, 0.7))
	ChunkedMultiMesh.build(parent, base, TaipeiOutbreakDressing.scooter_mesh(TaipeiOutbreakDressing.scooter_paint()), xf, TaipeiOutbreakDressing.scooter_far(), 34.0, 130.0, 24.0,
		colours, GeometryInstance3D.SHADOW_CASTING_SETTING_ON)
