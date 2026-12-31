extends Node
## WP-120 (D-197): Ah-Bing behind the 7GO's counter, seen from the sales floor.
## godot --path . --resolution 1280x720 res://tools/qa/shots/store_clerk_shots.tscn -- <out_dir>

var out := "/tmp/shots"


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
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	p.global_position = Vector3(0, -200, 0)
	for hud in get_tree().root.find_children("Player_HUD", "", true, false):
		(hud as CanvasItem).visible = false
	var c := scene.find_children("Clerk", "StoreClerk", true, false)[0] as StoreClerk
	var cam := get_viewport().get_camera_3d()
	var front := c.store.to_global(c.store.to_local(c.global_position) + Vector3(-2.6, 1.55, 0.3))
	cam.global_position = front
	cam.look_at(c.global_position + Vector3(0, 1.3, 0), Vector3.UP)
	await get_tree().create_timer(1.0).timeout
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("store_clerk.png"))
	print("shot store_clerk")
	get_tree().quit()
