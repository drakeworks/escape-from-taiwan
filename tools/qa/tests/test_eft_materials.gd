extends "res://tools/qa/test_case.gd"
## WP-132: photo-textured materials (D-094). The CC0 ambientCG pack the user uploaded and the generated
## 二丁掛 tiles are in assets/Textures/ (colour, OpenGL normal and roughness maps), recorded in
## assets/LICENSES.md; the shared street materials and the district facades use them; the interiors'
## plaster, concrete, terrazzo and tiles too; the weather still wets the textured asphalt.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const IDS := ["Plaster001", "Plaster007", "Concrete034", "Concrete035", "Terrazzo001", "Road013A", "PavingStones136",
	"PavingStones152", "CorrugatedSteel002", "CorrugatedSteel005", "CorrugatedSteel007A", "Metal009", "Tiles019",
	"Tiles139", "Leaking012C", "ErDingGua_Red", "ErDingGua_Cream"]


func run() -> void:
	# Files and licences.
	var missing := []
	for id in IDS:
		for kind in ["Color", "NormalGL", "Roughness"]:
			if !(SurfaceTextures.tex(id, kind) is Texture2D):
				missing.append("%s_%s" % [id, kind])
	check(missing.is_empty(), "every texture loads: %d assets x colour, normal, roughness (missing: %s)" % [IDS.size(), missing])
	var lic := FileAccess.get_file_as_string("res://assets/LICENSES.md")
	var unlisted : Array = IDS.filter(func(id): return !lic.contains(String(id)) and !String(id).begins_with("ErDingGua"))
	check(lic.contains("ambientcg_textures") and lic.contains("erdinggua_generated") and unlisted.is_empty(),
		"the ambientCG pack (CC0) and the generated tiles are in assets/LICENSES.md (unlisted: %s)" % [unlisted])

	# Library materials: textured, and saved so (the .tres files were regenerated).
	var bad := []
	for k in T101Materials.TEXTURED:
		var m := T101Materials.get_material(k)
		var ok := false
		if m is StandardMaterial3D:
			ok = m.albedo_texture != null and (m.normal_texture != null or k == "terrazzo") and m.uv1_world_triplanar   # terrazzo is ground flat (WP-198)
		elif m is ShaderMaterial:
			ok = m.get_shader_parameter("wall_albedo") != null and m.get_shader_parameter("grime") != null
		if !ok or !ResourceLoader.exists(T101Materials.DIR + k + ".tres"):
			bad.append(k)
	check(bad.is_empty(), "%d library materials are photo-textured and saved as .tres (bad: %s)" % [T101Materials.TEXTURED.size(), bad])

	# In the district.
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	var region := get_tree().current_scene
	var builder := region.find_child("Builder", true, false) as XinyiSouthBuilder
	var names := {}
	for mi in builder.find_children("*", "MeshInstance3D", true, false):
		var mesh := (mi as MeshInstance3D).mesh as ArrayMesh
		for i in (mesh.get_surface_count() if mesh else 0):
			names[mesh.surface_get_name(i)] = mesh.surface_get_material(i)
	var facades := ["xs_tile_red", "xs_tile_cream", "xs_mosaic", "xs_plaster"]
	var on_buildings : bool = facades.all(func(k): return names.has(k) and names[k] is ShaderMaterial)
	check(on_buildings and names.has("asphalt") and (names["asphalt"] as StandardMaterial3D).albedo_texture != null,
		"the four district buildings wear 二丁掛 tiles (red, cream), mosaic and plaster; the lanes are textured asphalt")
	var flats := []
	for n in ["ApartmentInterior", "CommercialInterior", "SafehouseInterior"]:
		var node := region.find_child(n, true, false)
		if node == null:
			continue
		for mi in node.find_children("*", "MeshInstance3D", true, false):
			var mesh := (mi as MeshInstance3D).mesh as ArrayMesh
			for i in (mesh.get_surface_count() if mesh else 0):
				var sn : String = mesh.surface_get_name(i)
				if SurfaceTextures.INTERIOR.has(sn):
					var worn := mesh.surface_get_material(i) as ShaderMaterial   # WP-204: the kit's painted walls and tiled floors
					var sm := mesh.surface_get_material(i) as StandardMaterial3D
					if (worn == null or worn.get_shader_parameter("grime") == null) and (sm == null or sm.albedo_texture == null):
						flats.append(n + ":" + sn)
					else:
						names["in_" + sn] = true
	check(flats.is_empty() and names.has("in_terrazzo") and names.has("in_plaster") and names.has("in_concrete"),
		"interior plaster, concrete and terrazzo are textured (flat ones left: %s)" % [flats])
	var kit := region.find_child("StreetKit", true, false) as XinyiSouthStreetKit
	check((kit.street.parts.get("shed_tin", []) as Array).size() >= 4 and (kit.street.parts.get("tank", []) as Array).size() >= 7,
		"sheds of corrugated steel (%d) and water tanks (%d) stand on the roofs" % [(kit.street.parts.get("shed_tin", []) as Array).size(), (kit.street.parts.get("tank", []) as Array).size()])

	# The weather still wets the textured street.
	var w := Weather.find(get_tree())
	var asphalt := T101Materials.get_material("asphalt") as StandardMaterial3D
	var dry := asphalt.roughness
	w.set_state(Weather.State.RAIN, true, 1.0, 8.0)
	await frames(3)
	var wet := asphalt.roughness
	var dark := asphalt.albedo_color.v
	w.set_state(Weather.State.CLEAR, true, 0.0, 8.0)
	await frames(3)
	check(dry > 0.7 and wet < 0.25 and dark < 0.7 and absf(asphalt.roughness - dry) < 0.01,
		"rain makes the textured asphalt glossy and dark (roughness %.2f -> %.2f) and it dries back" % [dry, wet])
