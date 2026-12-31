extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 560
## WP-200: every weapon in the hand through Zhen's camera (ITEMS_HAND="wok,..." for some), then (not with ITEMS_GROUND=none) every pickup of the game laid
## out on the ground; pictures to /tmp/look/items_N.jpg.
var n := 1

func _shot(what: String) -> void:
	await frames(3)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("/tmp/look/items_%d.jpg" % n, 0.9)
	print("picture %d %s" % [n, what])
	n += 1

func run() -> void:
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	await open_scene("res://game/world/regions/taipei/taipei_region.tscn")
	await frames(60)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	for hud in get_tree().root.find_children("Player_HUD", "", true, false):
		(hud as CanvasItem).visible = false
	var p := find_player() as EFTPlayer
	p.global_position = Vector3(-40.5, 1.2, 140.0)
	p.rotation.y = 0.0
	var only := OS.get_environment("ITEMS_HAND").split(",", false)
	var inv := p.inventory_data
	if OS.get_environment("ITEMS_HAND") != "none":
		for id : StringName in ItemModels.HELD:
			if (!only.is_empty() and !only.has(String(id))) or !(ItemDatabase.get_item(id) is WieldableItemPD):
				continue
			inv.pick_up_slot_data(ItemDatabase.make_slot(id, 1))
			for i in inv.inventory_slots.size():
				var s : InventorySlotPD = inv.inventory_slots[i]
				if s and EFTItemData.of(s.inventory_item).id == id:
					inv.use_slot_data(i)
					await seconds(1.2)
					await _shot(String(id))
					if id == &"golf_umbrella":
						press("action_secondary")
						await seconds(0.6)
						await _shot("golf_umbrella open")
						release("action_secondary")
					break
	if OS.get_environment("ITEMS_GROUND") == "none":
		check(n > 1, "%d pictures" % (n - 1))
		return
	# On the ground, in rows
	var ids := ItemModels.items()
	var at := Vector3(-43.0, 0.0, 135.0)
	for k in ids.size():
		ItemDatabase.spawn_pickup(ids[k], 1, get_tree().current_scene, at + Vector3((k % 12) * 0.62, 0.35, -(k / 12) * 0.75))
	await seconds(2.0)
	var cam := Camera3D.new()
	cam.fov = 50.0
	get_tree().root.add_child(cam)
	cam.make_current()
	for r in 6:
		for side in 2:
			var c := at + Vector3(1.7 + side * 3.4, 0.0, -0.4 - r * 1.5 * ids.size() / 124.0)
			cam.look_at_from_position(c + Vector3(0, 1.75, 2.1), c)
			await _shot("ground %d %d" % [r, side])
	check(n > 1, "%d pictures" % (n - 1))
