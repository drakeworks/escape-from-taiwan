extends Node
## Screenshot driver (WP-018): the baseball bat held and mid-swing at an infected on Lane A.
## godot --path . res://tools/qa/shots/melee_shots.tscn -- <out_dir>

func _ready() -> void:
	var out := "/tmp/shots"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	var region := (load("res://game/world/regions/taipei/taipei_region.tscn") as PackedScene).instantiate()
	add_child(region)
	for i in 30:
		await get_tree().process_frame
	var p := get_tree().get_first_node_in_group("Player") as EFTPlayer
	p.global_position = Vector3(-40.5, 1.2, 140.0)
	p.rotation.y = 0.0
	var inf := (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
	region.add_child(inf)
	inf.global_position = Vector3(-40.5, 0.3, 138.0)
	var inv := p.inventory_data
	inv.pick_up_slot_data(ItemDatabase.make_slot(&"baseball_bat", 1))
	for i in inv.inventory_slots.size():
		var s : InventorySlotPD = inv.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item).id == &"baseball_bat":
			inv.use_slot_data(i)
	await get_tree().create_timer(1.2).timeout
	inf.get_node("StateMachine").process_mode = Node.PROCESS_MODE_DISABLED
	inf.perception.set_active(false)
	inf.stop()
	inf.facing_node.rotation.y = PI
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("melee_ready.png"))
	var m := p.get_node("Neck/Head/Wieldables/Melee") as MeleeWieldable
	m.start_swing(true)
	await get_tree().create_timer(m.def.heavy_time * 0.45).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("melee_swing.png"))
	print("melee shots done")
	get_tree().quit()
