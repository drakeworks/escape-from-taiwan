class_name PowerThings
extends RefCounted
## WP-218 (D-291): the models the powers use (assets/powers, made by tools/assets/powers), each with the material fx/thing.gdshader: drawn in Zhen's hands
## (before the world, with the weapons' view) or in the world, by one shader parameter.

const DIR := "res://assets/powers/"
const THING := "res://game/systems/powers/fx/thing.gdshader"
## The materials by the name the model gives them: what [method material] sets. "paint": the picture's name (its _n and _r go with it).
const MATERIALS := {
	&"hand": {"paint": "zhen_skin", "through": Color(0.17, 0.042, 0.022)},
	&"forearm": {"paint": "zhen_skin", "through": Color(0.15, 0.040, 0.022)},
	&"cloth": {"by_points": 1.0, "relief_by": 0.0, "rough_by": 0.92, "through": Color(0.10, 0.10, 0.10)},
	&"gauze": {"by_points": 1.0, "relief_by": 0.0, "rough_by": 0.95, "through": Color(0.20, 0.17, 0.14)},
	&"strap": {"by_points": 1.0, "relief_by": 0.0, "rough_by": 0.55},
	&"case": {"by_points": 1.0, "relief_by": 0.0, "rough_by": 0.35},
	&"slipper": {"paint": "slipper", "through": Color(0.10, 0.11, 0.13)},
	&"stool": {"paint": "stool", "through": Color(0.11, 0.008, 0.004)},
	&"rack": {"by_points": 1.0, "relief_by": 0.0, "rough_by": 0.85},
	&"paper": {"paint": "paper", "rough_by": 0.75, "glow": Color(1, 1, 1), "glow_by": 0.16, "through": Color(0.25, 0.03, 0.02)},
	&"cloth_red": {"by_points": 1.0, "relief_by": 0.0, "rough_by": 0.70, "through": Color(0.35, 0.02, 0.02)},
	&"lantern": {"by_points": 1.0, "relief_by": 0.0, "rough_by": 0.8, "glow": Color(1.0, 0.62, 0.30), "glow_by": 1.6},
	&"rocket": {"paper": 1.0, "relief_by": 0.0, "rough_by": 0.7},
	&"pearl": {"tint": Color(0.17, 0.085, 0.055), "rough_by": 0.13, "relief_by": 0.0, "through": Color(0.10, 0.03, 0.01)},
	&"straw": {"by_points": 1.0, "rough_by": 0.28, "relief_by": 0.0, "through": Color(0.30, 0.12, 0.10)},
	&"fuse": {"tint": Color(0.62, 0.57, 0.44), "rough_by": 0.9, "relief_by": 0.0},
	&"ember": {"tint": Color(1.0, 0.32, 0.08), "relief_by": 0.0, "glow": Color(1.0, 0.35, 0.08), "glow_by": 6.0},
	&"incense": {"by_points": 1.0, "relief_by": 0.0, "rough_by": 0.9},
}

static var _made := {}


## The material [param key], for the hand or for the world; one of each for the whole game.
static func material(key: StringName, in_hand := false) -> ShaderMaterial:
	var id := [key, in_hand]
	if !_made.has(id):
		var d : Dictionary = MATERIALS.get(key, {})
		var m := ShaderMaterial.new()
		m.resource_name = "%s%s" % [key, "_held" if in_hand else ""]
		m.shader = load(THING)
		m.set_shader_parameter(&"in_hand", 1.0 if in_hand else 0.0)
		for p in d:
			if p == "paint":
				m.set_shader_parameter(&"paint", load("%s%s.png" % [DIR, d.paint]))
				for x in [["_n", &"relief"], ["_r", &"rough"]]:
					var f := "%s%s%s.png" % [DIR, d.paint, x[0]]
					if ResourceLoader.exists(f):
						m.set_shader_parameter(x[1], load(f))
			else:
				m.set_shader_parameter(StringName(p), d[p])
		_made[id] = m
	return _made[id]


## A model's scene, kept once it has been read: nothing is fetched from the disk in the middle of a fight.
static func scene(file: String) -> PackedScene:
	var id := ["scene", file]
	if !_made.has(id):
		_made[id] = load(DIR + file + ".glb")
	return _made[id]


## A model of assets/powers with its materials on it. [param swap]: material names to read as others (the rack's cloth).
static func model(file: String, in_hand := false, swap := {}) -> Node3D:
	var n := scene(file).instantiate() as Node3D
	dress(n, in_hand, swap)
	return n


static func dress(n: Node3D, in_hand: bool, swap := {}) -> void:
	for mi : MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for s in mi.mesh.get_surface_count():
			var was := mi.mesh.surface_get_material(s)
			var key := StringName(was.resource_name if was else "")
			key = swap.get(key, key)
			if MATERIALS.has(key):
				mi.set_surface_override_material(s, material(key, in_hand))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if in_hand else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if in_hand:
			mi.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6))      # it is drawn where the view's angle puts it, not where it is


## The mesh of a model that is one mesh (for a MultiMesh), its materials on it.
static func mesh_of(file: String) -> ArrayMesh:
	var id := ["mesh", file]
	if !_made.has(id):
		var n := scene(file).instantiate()
		var mi := n.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
		var m := mi.mesh.duplicate() as ArrayMesh
		for s in m.get_surface_count():
			m.surface_set_material(s, material(StringName(mi.mesh.surface_get_material(s).resource_name)))
		n.free()
		_made[id] = m
	return _made[id]


## A striped straw, wide enough for pearls, [param long] m; its foot (cut slantwise) at y 0.
static func straw(r: float, long: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg := 20
	var rows := 40
	for i in rows + 1:
		for k in seg + 1:
			var a := TAU * k / seg
			var y := long * i / rows
			var stripe := fposmod(a / TAU * 2.0 + y / (r * 5.0), 1.0)
			st.set_color(Color(0.80, 0.05, 0.05) if stripe < 0.42 else Color(0.90, 0.88, 0.84))
			st.set_normal(Vector3(cos(a), 0, sin(a)))
			st.set_uv(Vector2(k / float(seg), y))
			st.add_vertex(Vector3(cos(a) * r, y + (cos(a) * r * 1.2 if i == 0 else 0.0), sin(a) * r))
	for i in rows:
		for k in seg:
			var a := i * (seg + 1) + k
			for v in [a, a + 1, a + seg + 1, a + 1, a + seg + 2, a + seg + 1]:
				st.add_index(v)
	return st.commit()


## Three sticks of incense, lit: from y 0 (where the fingers hold them) up.
static func incense(in_hand: bool) -> Node3D:
	var root := Node3D.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tips := []
	var n := 0
	for s in 3:
		var foot := Vector3(0.004 * (s - 1), -0.055, 0.0)
		var tip := Vector3(0.017 * (s - 1), 0.185 - 0.012 * absf(s - 1), 0.004 * (s - 1))
		tips.append(tip)
		for i in 4:
			var y : float = [0.0, 0.34, 0.341, 1.0][i]
			for k in 6:
				var d := Vector3(cos(TAU * k / 6.0), 0, sin(TAU * k / 6.0))
				st.set_normal(d)
				st.set_color(Color(0.55, 0.035, 0.06) if i < 2 else Color(0.36, 0.24, 0.12))
				st.add_vertex(foot.lerp(tip, y) + d * (0.0017 if i < 2 else 0.0026))
		for i in 3:
			for k in 6:
				var a := n + i * 6 + k
				var b := n + i * 6 + (k + 1) % 6
				for v in [a, b, a + 6, b, b + 6, a + 6]:
					st.add_index(v)
		n += 24
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = material(&"incense", in_hand)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	for t in tips:
		var e := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.0040
		sm.height = 0.010
		sm.radial_segments = 8
		sm.rings = 4
		e.mesh = sm
		e.material_override = material(&"ember", in_hand)
		e.position = t
		e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(e)
	root.set_meta(&"tip", Vector3(0, 0.19, 0))
	if in_hand:
		for g : GeometryInstance3D in root.get_children():
			g.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6))
	return root


## A ball of tapioca: round, not quite.
static func pearl() -> SphereMesh:
	var sm := SphereMesh.new()
	sm.radius = 0.5
	sm.height = 0.94
	sm.radial_segments = 16
	sm.rings = 9
	return sm
