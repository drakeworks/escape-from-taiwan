extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 300
## WP-199: rules out of the picture reviews, so that each finding fixed stays fixed without looking again:
## - the sun's shadow bias small enough that no daylight comes through a roof (WP-198: 0.1 lit the top of every top-floor wall);
## - concrete, dark concrete and terrazzo with an even sheen (their photo's gloss shone like foil on ceilings);
## - rough plaster's shader keeps it rough, and an underside (a shop's ceiling) is plain, not the roof's weathered picture;
## - the parking and warehouse floor has a photo's grain (its noise picture looked like water);
## - surface photos are square (the concretes were twice as wide as high: stretched all over the game);
## - a shop's floor stands above the ground it is on (level with it, the paving flickered through);
## - the sign font has every Chinese character that a script can put on a board (WP-219: a stall and a school had empty boxes);
## - rain does not lie in rooms: their tiles and boards are told so (WP-219: puddles stood in the lab and the hospital);
## - parked scooters stand on their wheels (six stood 33 cm in the floor);
## - each way off the island has a sign that names it on both sides;
## - the picture tool lets the sky's light settle after a change of hour (it judged a day lit by the night's sky).

func run() -> void:
	var l := (load("res://taipei101/scenes/parts/lighting.tscn") as PackedScene).instantiate()
	var sun := l.get_node(^"Sun") as DirectionalLight3D
	check(sun.shadow_enabled and sun.shadow_bias <= 0.05, "the sun's shadows start within a roof's thickness (bias %.3f)" % sun.shadow_bias)
	l.free()

	var shiny := []
	for n in ["concrete", "concrete_dark", "terrazzo"]:
		var m := load("res://taipei101/materials/%s.tres" % n) as StandardMaterial3D
		if m.roughness_texture != null or m.roughness < 0.4 or (n != "terrazzo" and m.roughness < 0.85):
			shiny.append(n)
	var mats := {"concrete": StandardMaterial3D.new(), "terrazzo": StandardMaterial3D.new()}
	SurfaceTextures.upgrade_interior(mats)
	for n in mats:
		if (mats[n] as StandardMaterial3D).roughness_texture != null:
			shiny.append("indoors: " + String(n))
	check(shiny.is_empty(), "concrete and terrazzo have an even sheen %s" % [shiny])
	var code := (load(SurfaceTextures.FACADE_SHADER) as Shader).code
	check(code.contains("clamp(rough, 0.6, 1.0)"), "plaster and tile walls are never glossy")

	check(code.contains("if (n.y < 0.0)"), "a building's underside is plain painted concrete, not its roof")
	var floor_ := load("res://taipei101/materials/parking_floor.tres") as StandardMaterial3D
	check(floor_.albedo_texture.resource_path.contains("Concrete034") and floor_.roughness_texture == null, "the parking floor is concrete")

	var oblong := []
	for id in DirAccess.get_directories_at("res://assets/Textures"):
		var t := SurfaceTextures.tex(id, "Color")
		if t and t.get_width() != t.get_height():
			oblong.append(id)
	check(oblong.is_empty(), "every surface photo is square, so none is stretched on a wall %s" % [oblong])

	var st := StoreBuilder.build(load("res://game/world/stores/layouts/7go_harbour.tres"))
	get_tree().root.add_child(st)
	await frames(4)
	var space := st.get_world_3d().direct_space_state
	await get_tree().physics_frame
	await get_tree().physics_frame
	var at := st.global_transform * Vector3(0, 0, -1.2)
	var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3(0, 0.4, 0), at - Vector3(0, 0.4, 0), 1))
	check(!h.is_empty() and h.position.y > st.global_position.y + 0.008, "a shop's floor is above its ground (%.3f m)" % (h.position.y - st.global_position.y if !h.is_empty() else -9.0))
	st.queue_free()

	var sm := TaipeiOutbreakDressing.scooter_mesh(StandardMaterial3D.new())
	check(absf(sm.get_aabb().position.y + TaipeiOutbreakDressing.SCOOTER_STAND) < 0.02, "a scooter's wheels are SCOOTER_STAND under its origin")
	var ap := ApartmentInterior.new()
	get_tree().root.add_child(ap)
	await frames(6)
	var sunk := []
	var found := 0
	for mi in ap.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh and m.mesh.get_aabb().size.is_equal_approx(sm.get_aabb().size):
			found += 1
			var foot := (m.global_transform * m.mesh.get_aabb()).position.y
			if absf(foot - ApartmentInterior.GROUND) > 0.03:
				sunk.append(snappedf(foot - ApartmentInterior.GROUND, 0.01))
	check(found == 6 and sunk.is_empty(), "the flats' %d parked scooters stand on the floor %s" % [found, sunk])
	ap.queue_free()

	var bare := []
	for r in RouteDeparture.SIGN_ZH:
		var d := RouteDeparture.place(get_tree().root, r, Vector3(0, 60, 0))
		await frames(2)
		var words := d.find_children("*", "Label3D", true, false)
		if words.size() != 4 or words.any(func(w): return (w as Label3D).text == ""):
			bare.append(r)
		d.queue_free()
	check(RouteDeparture.SIGN_ZH.size() == 5 and bare.is_empty(), "each way off the island has its sign, named on both sides %s" % [bare])

	var tool_ := FileAccess.get_file_as_string("res://tools/qa/visual/shot_grid.gd")
	check(tool_.contains("for i in SKY_FRAMES:") and int(tool_.get_slice("const SKY_FRAMES := ", 1).get_slice("\n", 0)) >= 16, "the picture tool lets the sky's light settle")

	var font := load("res://assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf") as Font
	var missing := {}
	var dirs := ["res://game", "res://taipei101"]
	var quoted := RegEx.create_from_string("\"([^\"]*)\"")
	while !dirs.is_empty():
		var d : String = dirs.pop_back()
		for sub in DirAccess.get_directories_at(d):
			dirs.append(d + "/" + sub)
		for f in DirAccess.get_files_at(d):
			if f.ends_with(".gd"):
				for line in FileAccess.get_file_as_string(d + "/" + f).split("\n"):
					for m in quoted.search_all(line):
						for c in m.get_string(1):
							if c.unicode_at(0) >= 0x4E00 and c.unicode_at(0) < 0xA000 and !font.has_char(c.unicode_at(0)):
								missing[c] = f
	check(missing.is_empty(), "the sign font has every character the scripts write %s" % [missing])

	var dry := true
	for m : ShaderMaterial in [StreetKit.room_tiles(Color(0.5, 0.5, 0.5)), StreetKit.boards(Color(0.5, 0.3, 0.2))]:
		dry = dry and float(m.get_shader_parameter("indoors")) == 1.0
	check(dry and StreetKit.pavement().get_shader_parameter("indoors") == null, "a room's floor stays dry in the rain, a pavement does not")
