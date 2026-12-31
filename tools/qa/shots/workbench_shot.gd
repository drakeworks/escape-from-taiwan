extends Node
## Screenshot driver (WP-045): the safehouse workbench and its crafting menu.
## godot --path . --resolution 1280x720 res://tools/qa/shots/workbench_shot.tscn -- <out_dir>

func _ready() -> void:
	var out := "/tmp/shots"
	if OS.get_cmdline_user_args().size() > 0:
		out = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	var region := (load("res://game/world/regions/taipei/taipei_region.tscn") as PackedScene).instantiate()
	add_child(region)
	for i in 40:
		await get_tree().process_frame
	var sh : SafehouseInterior = region.find_child("SafehouseInterior", true, false)
	var wb := sh.workbench
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	var cam := Camera3D.new()
	add_child(cam)
	cam.global_position = wb.global_position + Vector3(-2.6, 1.6, 1.2)
	cam.look_at(wb.global_position + Vector3(0, 0.7, 0))
	cam.fov = 70.0
	cam.current = true
	for i in 10:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("workbench.png"))
	var inv := p.get("inventory_data") as InventoryPD
	inv.pick_up_slot_data(ItemDatabase.make_slot(&"cloth_rags", 2))
	inv.pick_up_slot_data(ItemDatabase.make_slot(&"baseball_bat", 1))
	inv.pick_up_slot_data(ItemDatabase.make_slot(&"nails", 12))
	wb.interact(p.get("player_interaction_component"))
	for i in 10:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("workbench_menu.png"))
	get_tree().quit()
