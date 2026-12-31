class_name T101Prints
## WP-232: the big pictures of the upper floors (tools/assets/street/tower_prints.py: one sheet): the sky lobby's three on its walls, the board of floors, what is seen from the
## windows, how the damper works. Queued on a floor's root with their part while it is made; [method flush] draws them all as one mesh.

const SHEET := "res://assets/street/tower_prints.webp"
const PLACES := "res://assets/street/tower_prints.json"
## How far a picture stands out from its frame. It was 1.5 mm: from across the floor picture and frame fell together and flickered (WP-238).
const PROUD := 0.008
static var _places := {}
static var _mat : StandardMaterial3D


## The part [param part] (StreetKit) at [param xf] with its picture on it.
static func put(root: Node3D, part: String, xf: Transform3D, old := 0.06) -> void:
	T101Props.put(root, part, xf, Color.WHITE, old)
	if !root.has_meta(&"prints"):
		root.set_meta(&"prints", [])
	(root.get_meta(&"prints") as Array).append([part, xf])


## The same standing on the floor, with what stops the player in it.
static func stand(kit: MeshKit, root: Node3D, part: String, p: Vector3, yaw: float, takes: Vector3) -> void:
	var b := Basis(Vector3.UP, yaw)
	put(root, part, Transform3D(b, p))
	kit.solid_box("wall_plaster", p + Vector3(0, takes.y * 0.5, 0), takes, b)


static func flush(root: Node3D) -> void:
	if !root.has_meta(&"prints"):
		return
	if _places.is_empty():
		_places = JSON.parse_string(FileAccess.get_file_as_string(PLACES))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for e : Array in root.get_meta(&"prints"):
		if !_places.has(e[0]):
			continue
		var r : Array = _places[e[0]][0]
		var size : Array = _places[e[0]][1]
		var m : Array = _places[e[0]][2]
		var xf := (e[1] as Transform3D) * Transform3D(Vector3(m[0], m[1], m[2]), Vector3(m[3], m[4], m[5]), Vector3(m[6], m[7], m[8]), Vector3(m[9], m[10], m[11]))
		var n := (xf.basis * Vector3.BACK).normalized()
		for i : int in [0, 1, 2, 0, 2, 3]:
			var q : Vector2 = [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)][i]
			st.set_normal(n)
			st.set_uv(Vector2(float(r[0]) + float(r[2]) * q.x, float(r[1]) + float(r[3]) * q.y))
			st.add_vertex(xf * Vector3((q.x - 0.5) * float(size[0]), (0.5 - q.y) * float(size[1]), PROUD))
	root.remove_meta(&"prints")
	if _mat == null:
		_mat = StandardMaterial3D.new()
		_mat.albedo_texture = load(SHEET)
		_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		_mat.roughness = 0.5
		_mat.metallic_specular = 0.3
	st.set_material(_mat)
	var mi := MeshInstance3D.new()
	mi.name = "Prints"
	mi.mesh = st.commit()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 60.0
	root.add_child(mi)
