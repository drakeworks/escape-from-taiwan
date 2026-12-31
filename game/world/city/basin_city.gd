class_name BasinCity
extends Node3D
## Taipei round the part that can be walked, as it is seen from the tower's top (WP-232): the roads going on, the blocks between them, the two rivers, parks, schools,
## the airport, the Dome, the hills that ring the basin with the woods on them. It was a beige plain with boxes strewn over it.
## - The ground is one picture (tools/assets/city/basin_paint.py: 3 m to a point), the hills a mesh with the woods' own look.
## - The houses are the city's rows ([CityFabric.far_mesh]); from 2.4 km on a pair of rows is one block.
## - They are drawn only for an eye above the roofs ([constant ROOFS]): from the street nothing of them is seen. [member low]: what the street sees instead.

const PLAN := "res://assets/street/city/basin.res"
const PICTURE := "res://assets/street/city/basin_ground.webp"
const ROOFS := 34.0
## The picture's square: its corner and side (m).
const MAP := Rect2(-6944.0, -6744.0, 12288.0, 12288.0)
## How far the eye must see up there (m): to the mountains.
const SIGHT := 15000.0

## What burns: x, z, how big (1: a front of 60 m). Smoke stands over each by day and night.
const FIRES := [[-1235.0, -610.0, 1.0], [-2360.0, -1790.0, 1.35], [-3420.0, 560.0, 1.0], [-4900.0, -2320.0, 1.4], [1390.0, -1480.0, 1.15], [2650.0, -1420.0, 0.9], [-1840.0, 1130.0, 0.8], [-3300.0, -3560.0, 1.2], [1150.0, -3820.0, 1.0],
	[-5900.0, 2600.0, 1.5], [-4450.0, 1750.0, 0.9], [3560.0, -1650.0, 1.1]]

var low : Array[Node3D] = []
var high := false
var _houses : Node3D
static var _mats := {}


func _ready() -> void:
	name = "BasinCity"
	var plan := load(PLAN) as BasinPlan
	if plan == null:
		return
	var land := MeshInstance3D.new()
	land.name = "Land"
	var flat := PlaneMesh.new()
	flat.size = Vector2(30000, 30000)
	land.mesh = flat
	land.position.y = -0.3
	land.material_override = material("ground")
	land.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(land)
	var hills := MeshInstance3D.new()
	hills.name = "Hills"
	hills.mesh = plan.hills
	hills.material_override = material("ground")
	hills.position.y = -0.3
	hills.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(hills)
	_houses = Node3D.new()
	_houses.name = "Houses"
	_houses.visible = false
	add_child(_houses)
	var where : Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CityFabric.FAR_PLACES))
	var meshes := {}
	for key : String in plan.rows:
		var kind := key.get_slice(" ", 0) + " " + key.get_slice(" ", 1)
		if !meshes.has(kind):
			var id := key.get_slice(" ", 0)
			meshes[kind] = CityFabric.far_mesh(id, where.get(id, {}), material("rows"), false) if key.get_slice(" ", 1) == "near" else pair_mesh(id, where.get(id, {}), material("rows"))
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = meshes[kind]
		var buffer : PackedFloat32Array = plan.rows[key]
		mm.instance_count = buffer.size() / 16
		mm.buffer = buffer
		var mmi := MultiMeshInstance3D.new()
		mmi.name = key.replace(" ", "_")
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_houses.add_child(mmi)
	_landmarks()
	_burning(plan)


## The fires with their smoke, and the lights by night (WP-232).
func _burning(plan: BasinPlan) -> void:
	var at := PackedVector3Array()
	for f : Array in FIRES:
		at.append(Vector3(f[0], f[1], 300.0 * float(f[2])))
	for k in ["ground", "rows"]:
		material(k).set_shader_parameter("fires", at)
	var ribbon := func(rows: int) -> ArrayMesh:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for r in rows + 1:
			for x : float in [-0.5, 0.5]:
				st.set_normal(Vector3.BACK)
				st.add_vertex(Vector3(x, float(r) / rows, 0))
		for r in rows:
			for i : int in [0, 1, 3, 0, 3, 2]:
				st.add_index(r * 2 + i)
		return st.commit()
	for kind : String in ["smoke", "flame"]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = ribbon.call(18 if kind == "smoke" else 1)
		mm.instance_count = FIRES.size()
		for i in FIRES.size():
			var big : float = FIRES[i][2]
			var size := Vector3(95.0 * big, 620.0 * big, 1.0) if kind == "smoke" else Vector3(112.0 * big, 78.0 * big, 1.0)
			mm.set_instance_transform(i, Transform3D(Basis.from_scale(size), Vector3(FIRES[i][0], 9.0, FIRES[i][1])))
			mm.set_instance_custom_data(i, Color(fposmod(i * 0.618, 1.0), 0, 0, 0))
		_burn("Smoke" if kind == "smoke" else "Flames", mm, kind, self if kind == "smoke" else _houses)
	if plan.lights.is_empty():
		return
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = true
	var quad := QuadMesh.new()
	many.mesh = quad
	many.instance_count = plan.lights.size() / 16
	many.buffer = plan.lights
	_burn("Lights", many, "lights", _houses)


func _burn(name_: String, mm: MultiMesh, kind: String, into: Node3D) -> void:
	var mi := MultiMeshInstance3D.new()
	mi.name = name_
	mi.multimesh = mm
	mi.material_override = material(kind)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-8000, -10, -8000), Vector3(16000, 1500, 16000))        # (each is turned and stretched by its shader)
	into.add_child(mi)


func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or _houses == null:
		return
	var up := cam.global_position.y > (ROOFS - 3.0 if high else ROOFS)
	if up != high:
		high = up
		_houses.visible = up
		for n in low:
			n.visible = !up
	if cam.far < SIGHT:
		cam.far = SIGHT


static func material(kind: String) -> ShaderMaterial:
	if !_mats.has(kind):
		var m := ShaderMaterial.new()
		m.shader = load("res://assets/street/city/basin_%s.gdshader" % kind)
		if kind == "rows":
			m.set_shader_parameter("pictures", load(CityFabric.FAR_PICTURE))
			m.set_shader_parameter("night", load(CityFabric.FAR_NIGHT))
		elif kind == "ground":
			m.set_shader_parameter("picture", load(PICTURE))
			m.set_shader_parameter("woods", load(HillsideMaterial.COLOR))
			m.set_shader_parameter("corner", MAP.position)
			m.set_shader_parameter("side", MAP.size.x)
		_mats[kind] = StreetKit.follow(m)
	return _mats[kind]


static func clear_cache() -> void:
	_mats.clear()


## Two rows back to back as one block, for far off: the front on both sides, the gables, the roof twice.
static func pair_mesh(id: String, where: Dictionary, mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var w := CityStamps.size_of(id).x
	var d := CityFabric.PAIR
	var h := lerpf(CityStamps.low_of(id), CityStamps.height_of(id), 0.7)
	var v0 := 1.0 - h / (CityStamps.height_of(id) + CityStamps.HEAD)
	var quad := func(p: Array, n: Vector3, side: String, uv: Array) -> void:
		var r : Array = where.get(side, [0.0, 0.0, 1.0, 1.0])
		for i : int in [0, 2, 1, 0, 3, 2]:
			st.set_normal(n)
			st.set_uv(Vector2(r[0] + r[2] * (uv[i] as Vector2).x, r[1] + r[3] * (uv[i] as Vector2).y))
			st.add_vertex(p[i])
	var wall := [Vector2(0, 1), Vector2(1, 1), Vector2(1, v0), Vector2(0, v0)]
	quad.call([Vector3(0, 0, 0), Vector3(w, 0, 0), Vector3(w, h, 0), Vector3(0, h, 0)], Vector3.BACK, "front", wall)
	quad.call([Vector3(w, 0, -d), Vector3(0, 0, -d), Vector3(0, h, -d), Vector3(w, h, -d)], Vector3.FORWARD, "front", wall)
	quad.call([Vector3(w, 0, 0), Vector3(w, 0, -d), Vector3(w, h, -d), Vector3(w, h, 0)], Vector3.RIGHT, "b", wall)
	quad.call([Vector3(0, 0, -d), Vector3(0, 0, 0), Vector3(0, h, 0), Vector3(0, h, -d)], Vector3.LEFT, "a", wall)
	for k in 2:
		quad.call([Vector3(0, h, -d * 0.5 * k), Vector3(w, h, -d * 0.5 * k), Vector3(w, h, -d * 0.5 * (k + 1)), Vector3(0, h, -d * 0.5 * (k + 1))], Vector3.UP, "roof", [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)])
	st.index()
	st.set_material(mat)
	return st.commit()


#region What is known by its shape
## [kind, x, z, height] as in basin_plan.py; the Dome, the station's tower, the memorial hall, the hotel on its hill, the airport's halls, the big wheel, the bridges.
const PLACES := [["station_tower", -4960, -1386, 244], ["twin", -1490, 700, 165], ["twin", -1440, 760, 165], ["office", -2230, -2010, 130], ["office", -1700, -2150, 125], ["office", -3240, -2010, 120], ["office", -4260, -1150, 130],
	["office", -1525, -480, 135], ["office", -1700, 10, 128], ["office", 2480, -1000, 140], ["office", 2650, -1010, 160], ["office", 3080, -960, 138], ["office", -2700, 140, 120], ["office", -5080, -1720, 150],
	["office", -4000, -2160, 115], ["office", -980, -930, 118], ["office", 1240, -3180, 95], ["office", 1720, -3330, 100], ["office", 2060, -3180, 90]]


func _landmarks() -> void:
	var kit := MeshKit.new()
	kit.collide = false
	T101Materials.apply(kit, ["white_paint", "stone_beige", "stone_grey", "concrete", "neighbour_glass_blue", "neighbour_glass_silver", "steel_brushed", "ornament_gold"])
	kit.set_material("tower_a", StreetKit.block_material(Color(0.50, 0.52, 0.52)))
	kit.set_material("tower_b", StreetKit.block_material(Color(0.60, 0.55, 0.48)))
	var red := StandardMaterial3D.new()
	red.albedo_color = Color(0.45, 0.10, 0.07)
	red.roughness = 0.8
	kit.set_material("lacquer", red)
	var tile := StandardMaterial3D.new()
	tile.albedo_color = Color(0.72, 0.50, 0.16)
	tile.roughness = 0.6
	kit.set_material("yellow_tiles", tile)
	var blue := StandardMaterial3D.new()
	blue.albedo_color = Color(0.10, 0.20, 0.42)
	blue.roughness = 0.5
	kit.set_material("blue_tiles", blue)
	for i in PLACES.size():
		var p : Array = PLACES[i]
		var at := Vector3(p[1], -0.3, p[2])
		var h := float(p[3])
		match p[0]:
			"station_tower":
				kit.box("tower_b", at + Vector3(0, h * 0.42, 0), Vector3(44, h * 0.84, 44))
				kit.box("tower_b", at + Vector3(0, h * 0.88, 0), Vector3(34, h * 0.10, 34))
				_roof(kit, "neighbour_glass_silver", at + Vector3(0, h * 0.93, 0), Vector2(34, 34), h * 0.07, 0.0)
			"twin":
				kit.box("tower_b", at + Vector3(0, h * 0.5, 0), Vector3(38, h, 38))
				kit.box("tower_b", at + Vector3(0, h + 4.0, 0), Vector3(22, 8, 22))
			_:
				var w := 34.0 + 9.0 * (i % 3)
				kit.box("tower_a" if i % 2 else "neighbour_glass_blue", at + Vector3(0, h * 0.5, 0), Vector3(w, h, w * 0.8))
				kit.box("concrete", at + Vector3(w * 0.1, h + 3.0, 0), Vector3(w * 0.5, 6, w * 0.4))
	# the Dome: a low shell of pale plates over a glass foot
	_dome(Vector3(-470, -0.3, -1040))
	# the memorial hall on its square: white, a blue roof in two tiers; the two halls at the other end with yellow ones
	var m := Vector3(-4150, -0.3, -170)
	kit.box("white_paint", m + Vector3(0, 10, 0), Vector3(100, 20, 100))
	kit.box("white_paint", m + Vector3(0, 32, 0), Vector3(56, 30, 56))
	_roof(kit, "blue_tiles", m + Vector3(0, 46, 0), Vector2(74, 74), 12.0, 0.45)
	_roof(kit, "blue_tiles", m + Vector3(0, 57, 0), Vector2(40, 40), 14.0, 0.0)
	for z : float in [-290.0, -50.0]:
		kit.box("lacquer", Vector3(-4490, 14, z), Vector3(70, 28, 46))
		_roof(kit, "yellow_tiles", Vector3(-4490, 28, z), Vector2(88, 62), 14.0, 0.3)
	# the hotel on the hill over the river
	var g := Vector3(-3853, 22, -5010)
	kit.box("lacquer", g + Vector3(0, 26, 0), Vector3(116, 52, 42))
	for k in 9:
		kit.box("ornament_gold", g + Vector3(0, 5.0 + k * 5.4, 0), Vector3(119, 0.8, 45))
	_roof(kit, "yellow_tiles", g + Vector3(0, 52, 0), Vector2(134, 58), 11.0, 0.55)
	kit.box("lacquer", g + Vector3(0, 64, 0), Vector3(70, 8, 24))
	_roof(kit, "yellow_tiles", g + Vector3(0, 68, 0), Vector2(86, 36), 12.0, 0.4)
	# the airport's halls and its tower
	kit.box("white_paint", Vector3(-1000, 10, -3190), Vector3(330, 20, 60))
	kit.box("white_paint", Vector3(-1420, 8, -3180), Vector3(240, 16, 70))
	for k in 4:
		kit.box("concrete", Vector3(-2260 + k * 120, 9, -3230), Vector3(96, 18, 70))
	kit.box("concrete", Vector3(-780, 24, -3250), Vector3(9, 48, 9))
	kit.box("neighbour_glass_silver", Vector3(-780, 51, -3250), Vector3(16, 7, 16))
	# the big wheel across the river, on a mall
	var w := Vector3(-560, 66, -5420)
	kit.box("stone_beige", w + Vector3(0, -48, 0), Vector3(170, 36, 90))
	for k in 28:
		var a0 := TAU * k / 28.0
		var a1 := TAU * (k + 1) / 28.0
		for rr : float in [35.0, 31.0]:
			var p0 := w + Vector3(cos(a0), sin(a0), 0) * rr
			var p1 := w + Vector3(cos(a1), sin(a1), 0) * rr
			kit.box("steel_brushed", (p0 + p1) * 0.5, Vector3(p0.distance_to(p1), 0.9, 1.6), Basis(Vector3.BACK, (a0 + a1) * 0.5 + PI * 0.5))
		if k % 2 == 0:
			kit.box("steel_brushed", w + Vector3(cos(a0), sin(a0), 0) * 16.0, Vector3(32, 0.35, 0.5), Basis(Vector3.BACK, a0))
			kit.box("lacquer", w + Vector3(cos(a0), sin(a0), 0) * 36.5, Vector3(2.4, 2.8, 2.4))
	# a bridge with a red arch where the river bends
	for k in 14:
		var a0 := PI * k / 14.0
		var a1 := PI * (k + 1) / 14.0
		for side : float in [-13.0, 13.0]:
			var p0 := Vector3(760 + side, 10.0 + sin(a0) * 34.0, -2330 - cos(a0) * 115.0)
			var p1 := Vector3(760 + side, 10.0 + sin(a1) * 34.0, -2330 - cos(a1) * 115.0)
			kit.box("lacquer", (p0 + p1) * 0.5, Vector3(2.2, 2.6, p0.distance_to(p1) + 0.6), Basis(Vector3.RIGHT, -atan2(p1.y - p0.y, p1.z - p0.z)))
	kit.build_into(self, "Landmarks", false)
	for n in find_children("Landmarks*", "GeometryInstance3D", true, false):
		(n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## The Dome: [param c] its middle on the ground.
func _dome(c: Vector3) -> void:
	const ROUND := 72
	const UP := 14
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ring := func(r: int, k: int) -> Vector3:
		var t := float(r) / UP
		var a := TAU * k / ROUND
		var out := cos(t * PI * 0.5)
		return c + Vector3(signf(cos(a)) * pow(absf(cos(a)), 0.7) * 118.0 * out, 20.0 + 44.0 * sin(t * PI * 0.5), signf(sin(a)) * pow(absf(sin(a)), 0.7) * 92.0 * out)
	for r in UP:
		for k in ROUND:
			var p := [ring.call(r, k), ring.call(r, k + 1), ring.call(r + 1, k + 1), ring.call(r + 1, k)]
			var shade := 0.86 + 0.10 * float(hash(Vector2i(r / 2, k / 3)) % 100) / 100.0
			for i : int in [0, 1, 2, 0, 2, 3]:
				st.set_normal((((p[i] as Vector3) - c) * Vector3(1.0, 2.6, 1.6)).normalized())
				st.set_color(Color(shade, shade, shade))
				st.add_vertex(p[i])
	var shell := StandardMaterial3D.new()
	shell.albedo_color = Color(0.66, 0.68, 0.70)
	shell.vertex_color_use_as_albedo = true
	shell.metallic = 0.25
	shell.roughness = 0.55
	shell.cull_mode = BaseMaterial3D.CULL_DISABLED
	st.set_material(shell)
	var mesh := st.commit()
	st.clear()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in ROUND:
		var a : Vector3 = ring.call(0, k)
		var b : Vector3 = ring.call(0, k + 1)
		var inward := Vector3(0.97, 0.0, 0.97)
		var p := [Vector3(c.x, 0, c.z) + (a - c) * inward, Vector3(c.x, 0, c.z) + (b - c) * inward, Vector3(b.x, 20.0, b.z), Vector3(a.x, 20.0, a.z)]
		for i : int in [0, 1, 2, 0, 2, 3]:
			st.set_normal(((a - c) * Vector3(1, 0, 1)).normalized())
			st.add_vertex(p[i])
	var foot := StandardMaterial3D.new()
	foot.albedo_color = Color(0.20, 0.24, 0.27)
	foot.roughness = 0.25
	foot.cull_mode = BaseMaterial3D.CULL_DISABLED
	st.set_material(foot)
	st.commit(mesh)
	var mi := MeshInstance3D.new()
	mi.name = "Dome"
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## A hipped roof of [param size] on [param at], [param high] m to its ridge; [param flat]: how much of it is left open on top.
static func _roof(kit: MeshKit, key: String, at: Vector3, size: Vector2, high_: float, flat: float) -> void:
	var a := size * 0.5
	var b := a * flat if flat > 0.0 else Vector2(maxf(a.x - a.y, 0.0), 0.0)
	var lo := [Vector3(-a.x, 0, -a.y), Vector3(a.x, 0, -a.y), Vector3(a.x, 0, a.y), Vector3(-a.x, 0, a.y)]
	var hi := [Vector3(-b.x, high_, -b.y), Vector3(b.x, high_, -b.y), Vector3(b.x, high_, b.y), Vector3(-b.x, high_, b.y)]
	var out := [Vector3(0, 1, -1), Vector3(1, 1, 0), Vector3(0, 1, 1), Vector3(-1, 1, 0)]
	for i in 4:
		var j := (i + 1) % 4
		kit.quad(key, at + lo[i], at + lo[j], at + hi[j], at + hi[i], (out[i] as Vector3).normalized())
	kit.quad(key, at + hi[0], at + hi[1], at + hi[2], at + hi[3], Vector3.UP)
#endregion
