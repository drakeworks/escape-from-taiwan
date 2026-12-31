extends Node
## WP-089 stage 1: the endings (D-154). Story mode at Tamsui: a well-played boat with Penglai exposed (the ending,
## then the cards: Ah-Hui, Captain Chen, Dr. Lin, DJ Lulu, Penglai, the arrivals hall), then Victor's deal on the
## freighter (its bitter ending, Penglai, the message never answered).
## godot --path . --resolution 1280x720 res://tools/qa/shots/endings_shots.tscn -- <out_dir>

var out := "/tmp/shots"
var scene : Node


func _ready() -> void:
	EndFilm.enabled = false
	_run.call_deferred()


func _shot(view: String, at: Vector3, look: Vector3) -> void:
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	if p:
		p.set_physics_process(false)
		p.global_position = at
		for i in 12:
			await get_tree().physics_frame
		get_viewport().get_camera_3d().look_at(look, Vector3.UP)
	await get_tree().create_timer(0.8).timeout
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("endings_%s.png" % view))
	print("shot ", view)


func _region(path: String, hour: float) -> void:
	if scene:
		scene.queue_free()
		await get_tree().process_frame
	scene = (load(path) as PackedScene).instantiate()
	add_child(scene)
	get_tree().current_scene = scene
	for i in 60:
		await get_tree().process_frame
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	if env:
		env.set_time_of_day(hour)


const KEPT := ["a1_hui_met", "a1_hui_home", "a2_jun_found", "a2_jun_alive", "a1_kao", "a1_kao_pills_done", "a2_maya_joined", "a2_lin_protect",
	"a2_studio_met", "a3_amy_met", "a3_chen_joined"]


func _pages(card: EndCard, prefix: String, wanted: Array) -> void:
	for k in card.page_count():
		if k > 0:
			card.next_page()
		var h : String = card._heading.text
		if k == 0 or wanted.has(h):
			await get_tree().create_timer(0.3).timeout
			await _grab("%s_%d" % [prefix, k])


## The screen as it is (the card covers it; the game is paused).
func _grab(view: String) -> void:
	await get_tree().create_timer(0.5).timeout
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("endings_%s.png" % view))
	print("shot ", view)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	var mm := get_node(^"/root/MissionManager")
	for f in KEPT + ["a4_evidence_lulu"]:
		mm.set_flag(f, true)
	await _region("res://game/world/regions/tamsui/tamsui_region.tscn", 6.0)
	var card := EndCard.show_for(get_tree(), &"boat")
	await get_tree().create_timer(3.0).timeout
	await _pages(card, "boat", ["Ah-Hui", "Captain Chen", "Dr. Lin", "DJ Lulu", "Penglai", "Los Angeles"])
	card.close()
	for f in ["a4_evidence_lulu"]:
		mm.set_flag(f, false)
	mm.set_flag("a4_victor_deal", true)
	card = EndCard.show_for(get_tree(), &"freighter")
	await get_tree().create_timer(3.0).timeout
	await _pages(card, "deal", ["Penglai", "Los Angeles"])
	card.close()
	get_tree().quit()
