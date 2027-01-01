extends "res://tools/qa/test_case.gd"
## WP-200: every item has a model and an icon of its own; a pickup shows its item, sized and lying the right way, and
## keeps doing so when its item is set late (a loaded save); weapons in the hand are the same models with their
## sockets in place, the umbrella opens; long things turn to where there is room; what is thrown or shot looks its part.
## QA_TIMEOUT: 120

func run() -> void:
	var ids := ItemModels.items()
	var no_model := []
	var no_icon := []
	var heavy := []
	var odd := []
	for id : String in ids:
		var m := ItemModels.mesh(id)
		if m == null:
			no_model.append(id)
			continue
		var tris := 0
		for s in m.get_surface_count():
			tris += (m.surface_get_arrays(s)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
			var mat := m.surface_get_material(s) as ShaderMaterial
			if mat == null or mat.resource_path != "res://assets/items/item.tres":
				odd.append(id + " material")
		if tris > 8000:
			heavy.append("%s %d" % [id, tris])
		var size := m.get_aabb().size
		if maxf(size.x, maxf(size.y, size.z)) < 0.045 or maxf(size.x, maxf(size.y, size.z)) > 2.0:
			odd.append("%s %s" % [id, size])
		var item := ItemDatabase.get_item(id)
		if item == null or item.icon == null or item.icon.resource_path != "res://game/items/icons/%s.png" % id or item.icon.get_width() < 128:
			no_icon.append(id)
	check(ids.size() >= 120 and no_model.is_empty() and odd.is_empty() and heavy.is_empty(), "%d items, each with its model, the shared material and a sane size (without %s, odd %s, heavy %s)" % [ids.size(), no_model, odd, heavy])
	check(no_icon.is_empty(), "each item has its own icon, 128 dots wide, taken from its model (without %s)" % [no_icon])

	# WP-246: the sheet of printed labels had gone white (built again for one item), and with it every can, box and battery in the game.
	var sheet := Image.load_from_file(ProjectSettings.globalize_path("res://assets/items/labels.png"))
	var layout : Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tools/assets/items/labels_layout.json"))
	var blank := []
	for key : String in layout:
		var r : Array = layout[key]
		var first := sheet.get_pixel(int(r[0]) + 2, int(r[1]) + 2)
		var same := true
		for k in 400:
			if !sheet.get_pixel(int(r[0]) + 2 + (k * 37) % maxi(int(r[2]) - 4, 1), int(r[1]) + 2 + (k * 11) % maxi(int(r[3]) - 4, 1)).is_equal_approx(first):
				same = false
				break
		if same:
			blank.append(key)
	check(layout.size() >= 120 and blank.is_empty(), "all %d printed labels are on their sheet (blank: %s)" % [layout.size(), blank])

	# Weapons in the hand
	var bad := []
	for id : StringName in ItemDatabase.ids():
		var it := ItemDatabase.get_item(id)
		var def : Resource = it.get("weapon") if "weapon" in it else null
		if def == null:
			continue
		var cat : StringName = def.catalog_model_id
		var v := AssetCatalog.instantiate(cat, "weapon")
		add_child(v)
		if v.get_meta(AssetCatalog.PLACEHOLDER_META, false) or v.find_child("Grip", true, false) == null or v.find_child("Tip", true, false) == null:
			bad.append("%s sockets" % id)
		for mi : MeshInstance3D in v.find_children("*", "MeshInstance3D", true, false):
			if mi.mesh is PrimitiveMesh:
				bad.append("%s still made of primitives" % id)
		var box := ItemModels.bounds(v)
		var tip := (v.find_child("Tip", true, false) as Node3D).position
		if !box.grow(0.03).has_point(tip) or absf(box.position.z - tip.z) > 0.12 or !box.grow(0.02).has_point(Vector3.ZERO):
			bad.append("%s: tip %s, box %s" % [id, tip, box])
		v.free()
	check(bad.is_empty(), "weapons in the hand are built models, held at the grip, the tip where they end %s" % [bad])

	# Pickups
	var world := Node3D.new()
	add_child(world)
	var floor_ := StaticBody3D.new()
	var fs := CollisionShape3D.new()
	var fb := BoxShape3D.new()
	fb.size = Vector3(40, 1, 40)
	fs.shape = fb
	floor_.position.y = -0.5
	floor_.add_child(fs)
	world.add_child(floor_)
	var wrong := []
	var made := {}
	for k in ids.size():
		made[ids[k]] = ItemDatabase.spawn_pickup(ids[k], 1, world, Vector3((k % 12) * 2.2 - 12.0, 0.12, (k / 12) * 1.4 - 8.0))
	await seconds(1.5)
	for id : String in ids:
		var b := made[id] as Node3D
		var mi := b.get_node("Mesh") as MeshInstance3D
		var box := mi.global_transform * mi.get_aabb()
		var shape := (b.get_node("CollisionShape3D") as CollisionShape3D).shape as BoxShape3D
		if mi.mesh != ItemModels.mesh(id) or box.position.y < -0.02 or box.position.y > 0.05 or shape.size.x < 0.11 or shape.size.x > 0.63:
			wrong.append("%s y %.3f shape %s" % [id, box.position.y, shape.size])
	check(wrong.is_empty(), "every pickup shows its item, lying on the ground %s" % [wrong])

	# The item set late, as a loaded save does
	var late := (load("res://game/items/pickups/generic_item_pickup.tscn") as PackedScene).instantiate() as CogitoObject
	world.add_child(late)
	late.pickup_slot = ItemDatabase.make_slot(&"canned_food", 1)
	await frames(3)
	check((late.get_node("Mesh") as MeshInstance3D).mesh == ItemModels.mesh(&"canned_food"), "an item given to a pickup just after it was placed is shown")
	late.queue_free()

	# Between two walls a long thing lies along them
	for side : float in [-1.0, 1.0]:
		var w := StaticBody3D.new()
		var ws := CollisionShape3D.new()
		var wb := BoxShape3D.new()
		wb.size = Vector3(0.2, 2, 6)
		ws.shape = wb
		w.add_child(ws)
		w.position = Vector3(side * 0.7, 1, 40)
		world.add_child(w)
	var spear := ItemDatabase.spawn_pickup(&"bamboo_spear", 1, world, Vector3(0, 0.4, 40)) as RigidBody3D
	spear.gravity_scale = 0.0
	await seconds(0.4)
	var sm := spear.get_node("Mesh") as MeshInstance3D
	var sb := sm.global_transform * sm.get_aabb()
	check(sb.size.x < 1.25 and sb.size.z > 1.5, "a spear between two walls turns along them (%s)" % sb.size)

	# The umbrella
	var u := AssetCatalog.instantiate(&"weapon.golf_umbrella", "weapon")
	add_child(u)
	check((u.find_child("Closed", true, false) as Node3D).visible and !(u.find_child("Open", true, false) as Node3D).visible, "the umbrella is furled until it blocks")
	u.free()
	var shots := []
	for id : StringName in [&"nails", &"speargun_spear", &"rebar", &"flare_cartridge", &"steel_balls"]:
		if ItemModels.shot(id) == null or !ItemModels.has(StringName("shot_" + String(id))):
			shots.append(id)
	check(shots.is_empty(), "nails, spears, rebar, flares and balls fly as themselves %s" % [shots])
