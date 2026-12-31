extends Node
## Screenshot driver (WP-007): first-person arms with the flashlight, at the hip and aiming (ADS).
## godot --path . res://tools/qa/shots/fp_weapon_shots.tscn -- <out_dir>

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
	var p := get_tree().get_first_node_in_group("Player") as PlayerController
	p.global_position = Vector3(-40.5, 1.2, 140.0)
	p.rotation.y = 0.0
	var rig := p.get_node("Neck/Head/FPRig") as FPWeaponRig
	p.player_interaction_component.change_wieldable_to(load("res://modules/wieldables/items/Cogito_Flashlight.tres"))
	await get_tree().create_timer(1.2).timeout
	rig.wielded_node().set_meta(&"fp_ads_fov", 55.0)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("fp_hip.png"))
	Input.action_press("action_secondary")
	await get_tree().create_timer(0.8).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("fp_ads.png"))
	Input.action_release("action_secondary")
	print("fp shots done")
	get_tree().quit()
