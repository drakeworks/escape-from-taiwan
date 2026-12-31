extends Node
## WP-145 (D-211): the first-person arms model. In the game (Zhen's camera, a baseball bat in both hands, bare
## arms, then a leather jacket and work gloves), and the model alone up close from the side and from below.
## godot --path . --resolution 1280x720 res://tools/qa/shots/fp_arms_shots.tscn -- <out_dir>

var out := "/tmp/shots"


func _shot(name: String) -> void:
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join(name + ".png"))
	print("shot " + name)


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	var path := "res://game/world/regions/taipei/taipei_region.tscn"
	var scene := (load(path) as PackedScene).instantiate()
	add_child(scene)
	get_tree().current_scene = scene
	RegionManager._set_current(RegionManager.region_for_scene(path))
	for i in 90:
		await get_tree().process_frame
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	for hud in get_tree().root.find_children("Player_HUD", "", true, false):
		(hud as CanvasItem).visible = false
	var p := get_tree().get_first_node_in_group("Player") as EFTPlayer
	p.global_position = Vector3(-40.5, 1.2, 140.0)
	p.rotation.y = 0.0
	var inv := p.inventory_data
	inv.pick_up_slot_data(ItemDatabase.make_slot(&"baseball_bat", 1))
	for i in inv.inventory_slots.size():
		var s : InventorySlotPD = inv.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item).id == &"baseball_bat":
			inv.use_slot_data(i)
			break
	await get_tree().create_timer(1.5).timeout
	await _shot("fp_arms_bat")
	var rig := p.get_node("Neck/Head/FPRig") as FPWeaponRig
	for id in [&"leather_jacket", &"work_gloves"]:
		inv.pick_up_slot_data(ItemDatabase.make_slot(id, 1))
		for i in inv.inventory_slots.size():
			var s : InventorySlotPD = inv.inventory_slots[i]
			if s and EFTItemData.of(s.inventory_item).id == id:
				p.equipment.equip_from_inventory(i)
				break
	rig.apply_clothing()
	await get_tree().create_timer(0.5).timeout
	await _shot("fp_arms_bat_dressed")
	# The model alone, up close: from the outer side of the right hand and from below.
	p.set_physics_process(false)
	p.global_position = Vector3(0, -200, 0)
	var at := Vector3(-40.0, 1.6, 150.0)
	var m := (load("res://game/assets/models/fp_arms.tscn") as PackedScene).instantiate() as Node3D
	scene.add_child(m)
	m.global_position = at
	var cam := get_viewport().get_camera_3d()
	var hand := at + Vector3(0.2, -0.22, -0.56)
	cam.global_position = hand + Vector3(0.32, 0.1, 0.12)
	cam.look_at(hand + Vector3(0, 0, 0.02), Vector3.UP)
	cam.fov = 40.0
	await _shot("fp_arms_side")
	cam.global_position = hand + Vector3(-0.05, -0.28, -0.12)
	cam.look_at(hand, Vector3.UP)
	await _shot("fp_arms_below")
	get_tree().quit()
