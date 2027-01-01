extends SceneTree
## The items' icons, taken from their models (WP-200). Needs a graphics driver (not --headless):
## godot --path . -s res://tools/assets/items/render_icons.gd -- [out=DIR] [size=128] [only=a,b] [turn=DEG] [from=DIR of other scenes]
## Without "out" it writes res://game/items/icons/<item>.png for every item (ItemModels says which model shows which item).

const SAMPLES := 3   # drawn so many times larger, then made smaller
## Better seen another way than lying (held things) or from a little above: turns about x, y, z in degrees.
const VIEW := {"torch": Vector3(14, -40, 18), "guard_cap": Vector3(0, -28, 0), "fire_extinguisher": Vector3(-78, 0, 200), "slingshot": Vector3(8, -24, 0), "wok": Vector3(52, -62, 0), "golf_umbrella": Vector3(0, -90, 38)}
## Long thin things, drawn so many times thicker than they are.
const THICKER := {"bamboo_spear": 2.0, "speargun_spear": 2.0, "rebar": 1.4, "incense_sticks": 1.4, "metal_pipe": 1.25, "electrified_pipe": 1.25}


func _initialize() -> void:
	var opt := {"size": "128", "only": "", "out": "", "turn": "0", "from": ""}
	for a : String in OS.get_cmdline_user_args():
		var kv := a.split("=")
		if kv.size() == 2:
			opt[kv[0]] = kv[1]
	_run.call_deferred(opt)


func _run(opt: Dictionary) -> void:
	var size := int(opt.size)
	var vp := SubViewport.new()
	vp.size = Vector2i.ONE * size * SAMPLES
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0, 0, 0, 0)
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.62, 0.68, 0.76)
	sm.sky_horizon_color = Color(0.95, 0.93, 0.90)
	sm.ground_bottom_color = Color(0.20, 0.19, 0.18)
	sm.ground_horizon_color = Color(0.55, 0.53, 0.50)
	sky.sky_material = sm
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 2.0
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)
	for l : Array in [[Vector3(-48, -38, 0), 1.7, Color(1, 0.97, 0.92)], [Vector3(-20, 120, 0), 0.7, Color(0.75, 0.85, 1)], [Vector3(-10, 170, 0), 0.6, Color(1, 1, 1)]]:
		var d := DirectionalLight3D.new()
		d.rotation_degrees = l[0]
		d.light_energy = l[1]
		d.light_color = l[2]
		d.shadow_enabled = l[1] > 1.5
		vp.add_child(d)
	var cam := Camera3D.new()
	cam.fov = 18.0
	vp.add_child(cam)
	cam.current = true
	var stand := Node3D.new()
	vp.add_child(stand)
	var ids := []
	if opt.from != "":
		ids = Array(DirAccess.get_files_at(opt.from)).filter(func(f: String) -> bool: return f.ends_with(".tscn") or f.ends_with(".gltf"))
	else:
		ids = ItemModels.items()
	var only : PackedStringArray = opt.only.split(",", false)
	for id : String in ids:
		if !only.is_empty() and !only.has(id.get_basename()):
			continue
		var m : Node3D = (load(opt.from.path_join(id)) as PackedScene).instantiate() if opt.from != "" else ItemModels.show(id)
		if m == null:
			print("NO MODEL ", id)
			continue
		stand.add_child(m)
		if String(opt.from).contains("street"):   # the street's parts: their own material, no copy's colour
			for q : MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
				var kit : GDScript = load("res://game/world/street/street_kit.gd")
				q.material_override = kit.leaf_material() if String(id).get_basename().trim_suffix("_far") in kit.LEAFY else kit.part_material()
		var box := ItemModels.bounds(m)
		var thin := box.size.y < 0.35 * minf(box.size.x, box.size.z)
		var weapon : bool = (opt.from != "" and !String(opt.from).contains("street")) or (opt.from == "" and ItemModels.is_held(id))
		stand.basis = Basis.from_euler(Vector3(0, deg_to_rad(float(opt.turn)), 0))
		if weapon:
			# From its right side, pointing up to the right.
			m.basis = Basis(Vector3(0, 0, 1), deg_to_rad(32.0)) * Basis(Vector3(0, 1, 0), deg_to_rad(-90.0 - 14.0))
		else:
			m.basis = Basis(Vector3(1, 0, 0), deg_to_rad(58.0 if thin else 24.0)) * Basis(Vector3(0, 1, 0), deg_to_rad(-12.0 if thin else -28.0))
		var name_ := id.get_basename()
		if VIEW.has(name_):
			var v : Vector3 = VIEW[name_] * (PI / 180.0)
			m.basis = Basis(Vector3.RIGHT, v.x) * Basis(Vector3.BACK, v.z) * Basis(Vector3.UP, v.y)
		if THICKER.has(name_):
			var t : float = THICKER[name_]
			m.basis = m.basis * Basis.from_scale(Vector3(t, t, 1) if weapon else Vector3(1, t, t))
		m.position = Vector3.ZERO
		_fit(cam, m)
		for _k in 4:
			await process_frame
		await RenderingServer.frame_post_draw
		var img := vp.get_texture().get_image()
		img.convert(Image.FORMAT_RGBA8)
		img.resize(size, size, Image.INTERPOLATE_LANCZOS)
		var dir : String = opt.out if opt.out != "" else "res://game/items/icons"
		img.save_png(dir.path_join(id.get_basename() + ".png"))
		m.queue_free()
		await process_frame
	print("icons done")
	quit()


## Frames every corner of what is shown (its real points, so nothing is cut and nothing is small).
func _fit(cam: Camera3D, m: Node3D) -> void:
	var pts := PackedVector3Array()
	for mi : MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false) + ([m] if m is MeshInstance3D else []):
		if mi.is_visible_in_tree() and mi.mesh:
			for s in mi.mesh.get_surface_count():
				for v : Vector3 in mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
					pts.append(mi.global_transform * v)
	var box := AABB(pts[0], Vector3.ZERO)
	for v in pts:
		box = box.expand(v)
	var lo := box.position
	var hi := box.end
	var mid := (lo + hi) * 0.5
	var half := maxf(hi.x - lo.x, hi.y - lo.y) * 0.5
	cam.position = mid + Vector3(0, 0, half * 1.06 / tan(deg_to_rad(9.0)) + (hi.z - lo.z) * 0.5)
	cam.near = 0.01
	cam.rotation = Vector3.ZERO
