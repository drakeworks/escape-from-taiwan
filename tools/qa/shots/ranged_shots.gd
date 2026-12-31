extends Node
## Screenshot driver (WP-019): the police pistol held, then the frame of a shot (muzzle flash, tracer).
## godot --path . res://tools/qa/shots/ranged_shots.tscn -- <out_dir>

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
	var inv := p.inventory_data
	inv.pick_up_slot_data(ItemDatabase.make_slot(&"police_pistol", 1))
	inv.pick_up_slot_data(ItemDatabase.make_slot(&"ammo_9mm", 12))
	for i in inv.inventory_slots.size():
		var s : InventorySlotPD = inv.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item).id == &"police_pistol":
			inv.use_slot_data(i)
			break
	await get_tree().create_timer(1.2).timeout
	var rw := p.get_node("Neck/Head/Wieldables/Ranged") as RangedWieldable
	rw.start_reload()
	await get_tree().create_timer(2.2).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("ranged_pistol.png"))
	rw.fire()
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("ranged_shot.png"))
	print("ranged shots done %d" % rw.item.rounds())
	get_tree().quit()
