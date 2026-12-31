extends Node
## WP-117 (D-200): the parcel lockers: the FamiWay's (Taipei), the Temple Watch's camp (New Taipei), the Harbour
## Crew's yard (Keelung).
## godot --path . --resolution 1280x720 res://tools/qa/shots/parcel_shots.tscn -- <out_dir>

var out := "/tmp/shots"
const SHOTS := [["res://game/world/regions/taipei/taipei_region.tscn", "famiway_xinyi_south", "parcels_store", Vector3(1.9, 1.5, 1.4)],
	["res://game/world/regions/new_taipei/new_taipei_landing.tscn", "yonghe_camp", "parcels_yonghe", Vector3(2.4, 1.6, 2.4)],
	["res://game/world/regions/keelung/keelung_region.tscn", "keelung_crew", "parcels_keelung", Vector3(2.4, 1.6, 2.4)]]


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	for s in SHOTS:
		var scene := (load(s[0]) as PackedScene).instantiate()
		add_child(scene)
		get_tree().current_scene = scene
		RegionManager._set_current(RegionManager.region_for_scene(s[0]))
		for i in 90:
			await get_tree().process_frame
		var p := get_tree().get_first_node_in_group("Player") as Node3D
		p.set_physics_process(false)
		p.global_position = Vector3(0, -200, 0)
		for hud in get_tree().root.find_children("Player_HUD", "", true, false):
			(hud as CanvasItem).visible = false
		var l : ParcelLocker = null
		for n in get_tree().get_nodes_in_group(&"parcel_locker"):
			if (n as ParcelLocker).locker_id == s[1]:
				l = n
		var cam := get_viewport().get_camera_3d()
		var off : Vector3 = s[3]
		var fwd := l.global_transform.basis.z
		var side := l.global_transform.basis.x
		cam.global_position = l.global_position + fwd * off.x + side * off.z * 0.5 + Vector3(0, off.y, 0)
		cam.look_at(l.global_position + Vector3(0, 0.9, 0), Vector3.UP)
		await get_tree().create_timer(1.0).timeout
		for i in 3:
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join(String(s[2]) + ".png"))
		print("shot " + String(s[2]))
		scene.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
	get_tree().quit()
