extends Node3D
## WP-153 (D-222): Zhen's third-person body in three outfits: his own T-shirt; the leather jacket and work
## gloves; the hoodie and nitrile gloves (front and back), and walking.
## godot --path . --resolution 1280x720 res://tools/qa/shots/zhen_body_shots.tscn -- <out_dir>

var out := "/tmp/shots"
var p : EFTPlayer


func _shot(name: String) -> void:
	for i in 4:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join(name + ".png"))
	print("shot " + name)


func _idx(id: StringName) -> int:
	for i in p.inventory_data.inventory_slots.size():
		var s = p.inventory_data.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			return i
	return -1


func _wear(id: StringName) -> void:
	Money.give(p.inventory_data, id, 1)
	p.equipment.equip_from_inventory(_idx(id))


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	var floor_mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(20, 20)
	floor_mi.mesh = pm
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.45, 0.46, 0.47)
	floor_mi.material_override = fm
	add_child(floor_mi)
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(20, 0.2, 20)
	cs.shape = bs
	cs.position.y = -0.1
	sb.add_child(cs)
	add_child(sb)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-45, 35, 0)
	light.shadow_enabled = true
	add_child(light)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.62, 0.7, 0.78)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.8, 0.82, 0.85)
	env.environment.ambient_light_energy = 0.6
	add_child(env)
	p = (load("res://game/player/eft_player.tscn") as PackedScene).instantiate() as EFTPlayer
	add_child(p)
	p.global_position = Vector3(0, 0.82, 0)
	for i in 10:
		await get_tree().process_frame
	for hud in get_tree().root.find_children("Player_HUD", "", true, false):
		(hud as CanvasItem).visible = false
	p.set_physics_process(false)
	var cc := p.get_node("CameraController") as PlayerCameraController
	cc.set_mode(PlayerCameraController.CameraMode.THIRD_PERSON)
	var cam := Camera3D.new()
	add_child(cam)
	cam.fov = 40.0
	cam.make_current()
	var looks := [["plain", []], ["jacket_gloves", [&"leather_jacket", &"work_gloves"]], ["hoodie_nitrile", [&"hoodie", &"nitrile_gloves"]]]
	for l in looks:
		for slot in [&"top", &"gloves"]:
			p.equipment.unequip(slot)
		for id in l[1]:
			_wear(id)
		await get_tree().process_frame
		cam.global_position = p.global_position + Vector3(0.9, 0.35, -3.2)   # in front of him (he looks down -Z)
		cam.look_at(p.global_position + Vector3(0, 0.05, 0))
		await get_tree().create_timer(0.4).timeout
		await _shot("zhen_body_" + l[0])
	cam.global_position = p.global_position + Vector3(-0.8, 0.35, 3.2)
	cam.look_at(p.global_position + Vector3(0, 0.05, 0))
	await _shot("zhen_body_hoodie_nitrile_back")
	p.body._play(&"walk")
	await get_tree().create_timer(0.5).timeout
	cam.global_position = p.global_position + Vector3(3.0, 0.3, -0.6)
	cam.look_at(p.global_position + Vector3(0, 0.05, 0))
	await _shot("zhen_body_walk")
	get_tree().quit()
