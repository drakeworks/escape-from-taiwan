extends Node3D
## Everything Zhen can hold, in his hands through his own camera, in the plain light of the small test region (WP-220): one sheet of all of it.
## Args: <out.jpg> <columns> [item,item…|all] [clothing,clothing…]; --resolution is one picture's.
## godot --path . --resolution 640x360 res://tools/qa/shots/held_shots.tscn -- /tmp/held.jpg 4 all

const REGION := "res://tools/qa/fixtures/test_region/test_region.tscn"


func _ready() -> void:
	_run.call_deferred()


func _hold(p: EFTPlayer, id: StringName) -> void:
	var inv := p.inventory_data
	inv.pick_up_slot_data(ItemDatabase.make_slot(id, 1))
	for i in inv.inventory_slots.size():
		var s : InventorySlotPD = inv.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item).id == id:
			inv.use_slot_data(i)
			return


func _run() -> void:
	var a := OS.get_cmdline_user_args()
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	var scene := (load(REGION) as PackedScene).instantiate()
	add_child(scene)
	for i in 30:
		await get_tree().process_frame
	var env := (scene.get_node("WorldEnvironment") as WorldEnvironment).environment
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.46, 0.53, 0.60)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var ground := StandardMaterial3D.new()
	ground.albedo_color = Color(0.32, 0.32, 0.33)
	(scene.get_node("Floor/Mesh") as MeshInstance3D).material_override = ground
	(scene.get_node("Sun") as DirectionalLight3D).rotation_degrees = Vector3(-48, 35, 0)
	for hud in get_tree().root.find_children("Player_HUD", "", true, false):
		(hud as CanvasItem).visible = false
	var p := get_tree().get_first_node_in_group("Player") as EFTPlayer
	var ids := []
	if a[2] == "all":
		for id in ItemDatabase.ids():
			var pd = ItemDatabase.make_slot(id, 1).inventory_item
			if pd is MeleeWeaponItemPD or pd is RangedWeaponItemPD:
				ids.append(id)
	else:
		ids = Array(a[2].split(","))
	if a.size() > 3:
		for c in a[3].split(","):
			p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(StringName(c), 1))
			for i in p.inventory_data.inventory_slots.size():
				var s : InventorySlotPD = p.inventory_data.inventory_slots[i]
				if s and EFTItemData.of(s.inventory_item).id == StringName(c):
					p.equipment.equip_from_inventory(i)
					break
	var rig := p.get_node("Neck/Head/FPRig") as FPWeaponRig
	var pic := p.get_node("PlayerInteractionComponent") as WieldablePlayerInteractionComponent
	var shots : Array[Image] = []
	for id in ids:
		_hold(p, StringName(id))
		await get_tree().create_timer(1.6).timeout
		if OS.has_environment("AIM"):
			Input.action_press("action_secondary")
			await get_tree().create_timer(0.8).timeout
		print("HELD %d %s %s" % [shots.size(), id, rig._handles])
		if OS.has_environment("MATS"):
			for mi : MeshInstance3D in rig.wielded_node().find_children("*", "MeshInstance3D", true, false):
				for k in mi.mesh.get_surface_count():
					var m := mi.get_active_material(k)
					print("MAT %s %d %s %s" % [mi.name, k, m, ("viewmodel" in (m as ShaderMaterial).shader.code) if m is ShaderMaterial else "PLAIN"])
					if false and m is ShaderMaterial:
						print((m as ShaderMaterial).shader.code.substr(0, 3000))
		await RenderingServer.frame_post_draw
		shots.append(get_viewport().get_texture().get_image())
		if OS.has_environment("FIRE"):                      # the flame at the muzzle
			for turn in 2:
				var w := rig.wielded_node()
				w.set("_cooldown", 0.0)
				(w.get("item") as WieldableItemPD).charge_current = (w.get("item") as WieldableItemPD).charge_max
				print("fired ", w.call("fire") if w.has_method("fire") else null)
				await get_tree().process_frame
				await RenderingServer.frame_post_draw
				shots.append(get_viewport().get_texture().get_image())
		if OS.has_environment("AIM"):
			Input.action_release("action_secondary")
		for i in p.inventory_data.inventory_slots.size():      # put away and out of the bag
			var s : InventorySlotPD = p.inventory_data.inventory_slots[i]
			if s and EFTItemData.of(s.inventory_item).id == StringName(id):
				p.inventory_data.use_slot_data(i)
				await get_tree().create_timer(0.8).timeout
				break
		for i in p.inventory_data.inventory_slots.size():
			p.inventory_data.inventory_slots[i] = null
	var cols := int(a[1])
	var w := shots[0].get_width()
	var h := shots[0].get_height()
	var sheet := Image.create(w * cols, h * int(ceil(shots.size() / float(cols))), false, shots[0].get_format())
	for i in shots.size():
		sheet.blit_rect(shots[i], Rect2i(0, 0, w, h), Vector2i(i % cols * w, i / cols * h))
	sheet.save_jpg(a[0], 0.9)
	get_tree().quit()
