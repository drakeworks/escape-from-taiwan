extends Node3D
## Brand preview (WP-113): for each StoreBrand, a storefront (wall, band, sign, awning or stripes,
## posters, hours sign, glass door), a stocked shelf with label strips and a drinks fridge, all from
## the brand resource only. Run the scene to compare brands; press 1/2 to play each brand's chime.
## Not the store kit (WP-033); geometry here is a sample.

@export var brands : Array[StoreBrand] = []
@export var spacing := 12.0
@export var night := true

var built := {}


func _ready() -> void:
	var x := -spacing * (brands.size() - 1) * 0.5
	for b in brands:
		var root := Node3D.new()
		root.name = "Brand_" + String(b.id)
		root.position = Vector3(x, 0, 0)
		add_child(root)
		_build(b, root)
		built[b.id] = root
		x += spacing
	_environment()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and !event.echo:
		var i : int = event.keycode - KEY_1
		if i >= 0 and i < brands.size():
			(built[brands[i].id].get_node("Chime") as AudioStreamPlayer3D).play()


func _box(parent: Node3D, n: String, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.name = n
	var bm := BoxMesh.new()
	bm.size = size
	m.mesh = bm
	m.material_override = mat
	m.position = pos
	parent.add_child(m)
	return m


func _quad(parent: Node3D, n: String, size: Vector2, pos: Vector3, mat: Material, uv_x := 1.0) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.name = n
	var q := QuadMesh.new()
	q.size = size
	m.mesh = q
	if uv_x != 1.0 and mat is StandardMaterial3D:
		mat = mat.duplicate()
		(mat as StandardMaterial3D).uv1_scale = Vector3(uv_x, 1, 1)
	m.material_override = mat
	m.position = pos
	parent.add_child(m)
	return m


func _tex_mat(t: Texture2D, emissive := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = t
	m.roughness = 0.6
	if emissive > 0.0:
		m.emission_enabled = true
		m.emission_texture = t
		m.emission_energy_multiplier = emissive
	return m


func _flat(c: Color, rough := 0.7) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m


func _build(b: StoreBrand, r: Node3D) -> void:
	var w := 8.0
	var h := 4.0
	# Floor in front and inside (brand tiles), street in front.
	_box(r, "Floor", Vector3(w, 0.05, 6.0), Vector3(0, 0.0, -1.0), b.floor_material)
	_box(r, "Pavement", Vector3(w + 2.0, 0.04, 4.0), Vector3(0, -0.01, 4.0), _flat(Color(0.42, 0.42, 0.44), 0.95))
	# Facade: wall pieces around a glass front with a door gap.
	_box(r, "WallLeft", Vector3(1.0, h, 0.3), Vector3(-w / 2 + 0.5, h / 2, 2.0), b.wall_material)
	_box(r, "WallRight", Vector3(1.0, h, 0.3), Vector3(w / 2 - 0.5, h / 2, 2.0), b.wall_material)
	_box(r, "Header", Vector3(w, 1.3, 0.3), Vector3(0, h - 0.65, 2.0), b.wall_material)
	var glass := _flat(Color(0.6, 0.75, 0.82, 0.16), 0.05)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.metallic = 0.3
	_box(r, "Glass", Vector3(w - 2.0, 2.7, 0.04), Vector3(0, 1.35, 2.0), glass)
	_box(r, "BackWall", Vector3(w, h, 0.2), Vector3(0, h / 2, -4.0), b.wall_material)
	_box(r, "SideLeft", Vector3(0.2, h, 6.0), Vector3(-w / 2 + 0.1, h / 2, -1.0), b.wall_material)
	_box(r, "SideRight", Vector3(0.2, h, 6.0), Vector3(w / 2 - 0.1, h / 2, -1.0), b.wall_material)
	_box(r, "Ceiling", Vector3(w, 0.1, 6.0), Vector3(0, h - 0.6, -1.0), b.wall_material)
	for i in 3:
		_box(r, "CeilingPanel%d" % i, Vector3(1.2, 0.04, 0.6), Vector3(-2.4 + i * 2.4, h - 0.66, -1.0), b.ceiling_accent_material)
	# Band along the header, and the sign.
	_quad(r, "Band", Vector2(w, 0.5), Vector3(0, h - 1.15, 2.16), b.band_material, w / 4.0)
	var sign := _box(r, "Sign", Vector3(3.6, 0.9, 0.25), Vector3(0, h - 0.4, 2.3), b.wall_material)
	_quad(sign, "SignFace", Vector2(3.6, 0.9), Vector3(0, 0, 0.13), b.sign_material)
	if b.sign_style == StoreBrand.SignStyle.AWNING and b.awning_material:
		var aw := _quad(r, "Awning", Vector2(w - 1.0, 1.1), Vector3(0, h - 1.75, 2.55), b.awning_material, (w - 1.0) / 2.0)
		aw.rotation_degrees.x = -35.0
	else:
		_quad(r, "BandLower", Vector2(w, 0.25), Vector3(0, 0.35, 2.16), b.band_material, w / 4.0)
	# Window graphics.
	_quad(r, "Hours", Vector2(0.45, 0.45), Vector3(w / 2 - 1.45, 1.55, 2.05), _tex_mat(b.hours_sign))
	for i in mini(b.posters.size(), 2):
		_quad(r, "Poster%d" % i, Vector2(0.6, 0.9), Vector3(-w / 2 + 1.5 + i * 0.75, 1.4, 2.05), _tex_mat(b.posters[i]))
	# Shelf with product blocks (MultiMesh per label) and label strips.
	var shelf := Node3D.new()
	shelf.name = "Shelf"
	shelf.position = Vector3(-2.0, 0, -1.2)
	r.add_child(shelf)
	var metal := _flat(Color(0.82, 0.82, 0.8), 0.5)
	_box(shelf, "Back", Vector3(1.0, 1.8, 0.04), Vector3(0, 0.9, -0.18), metal)
	for lvl in 4:
		var y := 0.15 + lvl * 0.45
		_box(shelf, "Board%d" % lvl, Vector3(1.0, 0.03, 0.4), Vector3(0, y, 0), metal)
		_quad(shelf, "Label%d" % lvl, Vector2(1.0, 0.06), Vector3(0, y - 0.035, 0.205), b.shelf_label_material, 4.0)
	var per_row := int(round(lerpf(4.0, 7.0, b.shelf_density)))
	var labels := b.product_labels
	for li in labels.size():
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var pm := BoxMesh.new()
		pm.size = Vector3(0.11, 0.16, 0.1)
		mm.mesh = pm
		var spots := []
		for lvl in 4:
			for k in per_row:
				if (lvl * per_row + k) % labels.size() == li:
					spots.append(Vector3(-0.42 + k * (0.84 / maxf(per_row - 1, 1)), 0.15 + lvl * 0.45 + 0.095, 0.06))
		mm.instance_count = spots.size()
		for k in spots.size():
			mm.set_instance_transform(k, Transform3D(Basis(), spots[k]))
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Products%d" % li
		mmi.multimesh = mm
		mmi.material_override = _tex_mat(labels[li], 0.15)
		shelf.add_child(mmi)
	# Drinks fridge: body, lit interior with label blocks, glass door.
	var fr := Node3D.new()
	fr.name = "Fridge"
	fr.position = Vector3(1.8, 0, -3.5)
	r.add_child(fr)
	_box(fr, "Body", Vector3(1.2, 2.0, 0.75), Vector3(0, 1.0, 0), _flat(b.base.darkened(0.05), 0.4))
	var inner := _flat(Color(0.95, 0.97, 1.0))
	inner.emission_enabled = true
	inner.emission = b.light_color
	inner.emission_energy_multiplier = 0.6
	_box(fr, "Inside", Vector3(1.05, 1.7, 0.02), Vector3(0, 1.05, 0.36), inner)
	for row in 4:
		for k in 5:
			_box(fr, "Drink%d_%d" % [row, k], Vector3(0.08, 0.22, 0.08), Vector3(-0.4 + k * 0.2, 0.35 + row * 0.42, 0.42), _tex_mat(labels[(row * 5 + k) % labels.size()], 0.2))
	_box(fr, "Door", Vector3(1.1, 1.8, 0.02), Vector3(0, 1.05, 0.5), glass)
	_box(fr, "Header", Vector3(1.2, 0.18, 0.05), Vector3(0, 1.95, 0.4), _flat(b.primary, 0.5))
	# Light and chime.
	var lamp := OmniLight3D.new()
	lamp.name = "StoreLight"
	lamp.light_color = b.light_color
	lamp.light_energy = b.light_energy * 2.2
	lamp.omni_range = 9.0
	lamp.position = Vector3(0, h - 1.0, -1.0)
	r.add_child(lamp)
	var sl := OmniLight3D.new()
	sl.name = "SignLight"
	sl.light_color = b.primary.lerp(Color.WHITE, 0.5)
	sl.light_energy = b.sign_light_energy
	sl.omni_range = 5.0
	sl.position = Vector3(0, h - 1.0, 3.6)
	r.add_child(sl)
	var ch := AudioStreamPlayer3D.new()
	ch.name = "Chime"
	ch.stream = b.chime
	ch.position = Vector3(0, 2.4, 2.0)
	r.add_child(ch)
	var title := Label3D.new()
	# Latin only: the project has no CJK font yet (Chinese is baked into the sign textures).
	title.text = "%s\n%s" % [b.display_name, b.slogan]
	title.font_size = 64
	title.outline_size = 12
	title.position = Vector3(0, 0.3, 5.4)
	title.rotation_degrees.x = -70.0
	r.add_child(title)


func _environment() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.05, 0.07, 0.12) if night else Color(0.6, 0.72, 0.85)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.35, 0.4, 0.5) if night else Color(0.8, 0.8, 0.8)
	e.ambient_light_energy = 0.35 if night else 0.8
	e.glow_enabled = true
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 25, 0)
	sun.light_energy = 0.15 if night else 1.0
	sun.shadow_enabled = true
	add_child(sun)
	if get_viewport().get_camera_3d() == null:
		var cam := Camera3D.new()
		cam.name = "Camera"
		cam.position = Vector3(0, 2.6, 15.0)
		cam.rotation_degrees.x = -6.0
		cam.fov = 70.0
		add_child(cam)
		cam.current = true
