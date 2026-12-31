extends Node
## WP-119 (D-199): the 7GO's ATM and kiosk, then the kiosk's loyalty points and collector's album.
## godot --path . --resolution 1280x720 res://tools/qa/shots/money_shots.tscn -- <out_dir>

var out := "/tmp/shots"


func _ready() -> void:
	_run.call_deferred()


func _shot(name: String) -> void:
	await get_tree().create_timer(0.6).timeout
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join(name + ".png"))
	print("shot " + name)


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
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	for hud in get_tree().root.find_children("Player_HUD", "", true, false):
		(hud as CanvasItem).visible = false
	var xs := scene.find_children("*", "XinyiSouth", true, false)[0] as XinyiSouth
	var store := xs.store_7go
	var power := store.get_node("Power") as StorePower
	power.fuel_hours = 6.0
	power.set_generator(true)
	var atm : StoreAppliance = store.appliances().filter(func(a): return a.kind == &"atm")[0]
	var cam := get_viewport().get_camera_3d()
	p.global_position = Vector3(0, -200, 0)
	cam.global_position = atm.global_position + atm.global_transform.basis * Vector3(-2.4, 0.75, 1.3)
	cam.look_at(atm.global_position + Vector3(0, 0.2, -0.4), Vector3.UP)
	await _shot("money_atm")

	var inv : InventoryPD = p.get("inventory_data")
	Money.give(inv, Money.RECEIPT, 6)
	for piece in Money.SETS[&"magnets"]["pieces"]:
		Money.give(inv, piece, 1)
	Money.give(inv, &"sticker_tofu", 1)
	var k := power.kiosk
	k.open(p.get("player_interaction_component"))
	k.use(&"album")
	await _shot("money_album")
	k.use(&"points")
	await _shot("money_points")
	get_tree().quit()
