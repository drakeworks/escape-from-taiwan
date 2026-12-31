extends Node
## WP-076 stage 3: the night market: Maya in the clinic, Ah-Hui in the camp kitchen at night, the camp lit,
## the raid at the barricade.
## godot --path . --resolution 1280x720 res://tools/qa/shots/act2_market_shots.tscn -- <out_dir>

## [name, feet position, look-at point, hour of the day]
const VIEWS := [
	["clinic", Vector3(-683.00, 0.15, -1.80), Vector3(-686.50, 1.10, 0.40), 14.0, false],
	["kitchen_night", Vector3(-662.50, 0.15, -3.50), Vector3(-659.50, 1.10, 1.50), 19.5, false],
	["camp_night", Vector3(-685.00, 0.15, -10.00), Vector3(-656.00, 1.50, -10.00), 19.5, false],
	["raid", Vector3(-660.00, 0.15, -12.00), Vector3(-640.00, 1.20, -10.00), 19.5, true],
]


func _ready() -> void:
	var out := "/tmp/shots"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	var scene := (load("res://game/world/regions/taipei/taipei_region.tscn") as PackedScene).instantiate()
	add_child(scene)
	get_tree().current_scene = scene
	for i in 40:
		await get_tree().process_frame
	var lighting := scene.get_node_or_null(^"Lighting")
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	var cam := get_viewport().get_camera_3d()
	var market := scene.find_child("NightMarket", true, false) as NightMarket
	var maya := StoryKit.npc(market, "Maya", "Maya", &"maya", Act2Director.MAYA_CLINIC, &"character.survivor_c", Color(0.88, 0.76, 0.64))
	StoryKit.face(maya, Act2Director.MAYA_CLINIC + Vector3(1.0, 0, -1.0))
	var hui := StoryKit.npc(market, "AhHui", "Ah-Hui", &"ah_hui", Act2Director.HUI_KITCHEN, &"character.survivor_b")
	StoryKit.face(hui, Act2Director.HUI_KITCHEN + Vector3(-1.0, 0, -1.0))
	var sh = scene.find_child("XinyiSouth", true, false).get("safehouse")
	for v in VIEWS:
		if v[4] and market.raid.state != &"running":
			market.raid.start()
			for i in 300:
				await get_tree().physics_frame
		if v[0] == "safehouse_flat":
			maya.global_position = sh.flat_point(2.0, 4.6)
			hui.global_position = sh.flat_point(0.95, 4.0)
			StoryKit.face(maya, sh.flat_point(3.5, 2.0))
			StoryKit.face(hui, sh.flat_point(3.5, 2.0))
			v = [v[0], sh.flat_point(3.6, 1.6) - Vector3(0, 0, 0), sh.flat_point(1.5, 4.3, 1.0), v[3], false]
		if lighting:
			lighting.call("set_time_of_day", v[3])
		p.global_position = v[1] + Vector3(0, 1.0, 0)
		await get_tree().process_frame
		cam.look_at(v[2], Vector3.UP)
		for i in 8:
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join("a2_market_%s.png" % v[0]))
		print("shot ", v[0])
	get_tree().quit()
