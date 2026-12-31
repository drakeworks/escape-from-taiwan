extends "res://tools/qa/test_case.gd"
## WP-113: the 7GO and FamiWay brands as data: complete, assets load, chimes under 4 s, brands differ,
## no real chain names, and the preview builds either brand from the resource alone.

const BRANDS := ["res://game/world/stores/brands/7go.tres", "res://game/world/stores/brands/famiway.tres"]
const PREVIEW := "res://game/world/stores/brand_preview.tscn"
## Real chains the fictional brands must not name (D-013, CONVENIENCE_STORES.md 2.4).
const REAL_NAMES := ["7-eleven", "seven-eleven", "7-11", "familymart", "family mart", "全家", "統一超商", "萊爾富", "hi-life", "ok mart"]


func run() -> void:
	var b7 := load(BRANDS[0]) as StoreBrand
	var bf := load(BRANDS[1]) as StoreBrand
	check(b7 != null and bf != null, "both brand resources load as StoreBrand")
	check(b7.validate().is_empty() and bf.validate().is_empty(), "both brands complete: %s %s" % [b7.validate(), bf.validate()])

	for b in [b7, bf]:
		var mats := [b.wall_material, b.band_material, b.sign_material, b.shelf_label_material, b.floor_material, b.ceiling_accent_material]
		var textured := true
		for m in [b.band_material, b.sign_material, b.shelf_label_material, b.floor_material]:
			textured = textured and m is StandardMaterial3D and (m as StandardMaterial3D).albedo_texture != null
		check(mats.all(func(m): return m is Material) and textured, "%s: every material slot set, textured slots have their textures" % b.display_name)
		var labels_ok : bool = b.product_labels.size() >= 5 and b.product_labels.size() <= 10 and b.product_labels.all(func(t): return t is Texture2D and t.get_width() == 256)
		check(labels_ok and b.posters.size() >= 1 and b.logo.get_width() == 512, "%s: logo, %d posters, %d product labels load" % [b.display_name, b.posters.size(), b.product_labels.size()])
		var len : float = b.chime.get_length() if b.chime else 0.0
		check(b.chime is AudioStreamWAV and len > 0.5 and len < 4.0, "%s: door chime loads (%.2f s, under 4 s)" % [b.display_name, len])
		var text := ("%s %s %s %s" % [b.display_name, b.display_name_zh, b.slogan, b.slogan_zh]).to_lower()
		check(!REAL_NAMES.any(func(n): return n in text), "%s: no real chain names in names or slogans" % b.display_name)

	check(b7.sign_style == StoreBrand.SignStyle.STRIPES and bf.sign_style == StoreBrand.SignStyle.AWNING and bf.awning_material != null,
		"7GO uses stripes, FamiWay an awning")
	check(!b7.primary.is_equal_approx(bf.primary) and !b7.light_color.is_equal_approx(bf.light_color) and b7.light_energy > bf.light_energy and b7.exterior_glow_range > bf.exterior_glow_range,
		"palettes and lighting differ (7GO brighter and visible further)")
	check(b7.shelf_density > bf.shelf_density and bf.seating_density > b7.seating_density and bf.kiosk_services.size() > b7.kiosk_services.size(),
		"7GO denser shelves; FamiWay more seating and kiosk services")
	check(b7.food_focus.get(&"hot_meal", 1.0) > 1.0 and bf.food_focus.get(&"dessert", 1.0) > 1.0, "food focus: 7GO hot meals, FamiWay desserts")

	# Preview: builds each brand only from its resource; reversing the order swaps the look.
	for order in [[b7, bf], [bf, b7]]:
		var pv := (load(PREVIEW) as PackedScene).instantiate()
		pv.brands.assign(order)
		get_tree().root.add_child(pv)
		await frames(2)
		var ok := true
		for b in order:
			var r : Node3D = pv.built.get(b.id)
			ok = ok and r != null
			if r:
				ok = ok and (r.get_node("Sign/SignFace") as MeshInstance3D).material_override == b.sign_material
				ok = ok and (r.get_node("Chime") as AudioStreamPlayer3D).stream == b.chime
				ok = ok and (r.get_node_or_null("Awning") != null) == (b.sign_style == StoreBrand.SignStyle.AWNING)
				var products := 0
				for c in r.get_node("Shelf").get_children():
					if c is MultiMeshInstance3D:
						products += c.multimesh.instance_count
				ok = ok and products >= 16
		check(ok, "preview builds %s from the resources (sign, chime, awning, shelf fill)" % [order.map(func(b): return b.display_name)])
		pv.queue_free()
		await frames(1)
