extends Node
## WP-147 (D-213): the hand poses, in the game through Zhen's camera: a police pistol (the trigger finger), the
## slingshot (round its upright handle), the shotgun (trigger and the left fist on the fore-end), the steel pipe
## (the thick fist; item metal_pipe) and the bat (the thin fists).
## godot --path . --resolution 1280x720 res://tools/qa/shots/hand_poses_shots.tscn -- <out_dir>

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
	var rig := p.get_node("Neck/Head/FPRig") as FPWeaponRig
	for id in [&"police_pistol", &"slingshot", &"police_shotgun", &"metal_pipe", &"baseball_bat"]:
		inv.pick_up_slot_data(ItemDatabase.make_slot(id, 1))
		for i in inv.inventory_slots.size():
			var s : InventorySlotPD = inv.inventory_slots[i]
			if s and EFTItemData.of(s.inventory_item).id == id:
				inv.use_slot_data(i)
				break
		await get_tree().create_timer(1.5).timeout
		print("%s %s" % [id, rig.hand_poses])
		await _shot("hand_pose_" + String(id))
	get_tree().quit()
