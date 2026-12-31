extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1500
## WP-223: the powers, looked at closely: a piece of street with the city's own light and nothing else, Zhen and the infected round him, pictures at the times asked for.
## POWER (id; several with ;), TIMES (for each, with ;)="0.2,0.5" (s after the cast), HOUR (21.0), VIEW: eye | side | back | front | top | near | him (closer) | them (close to those ahead) | far (18 m ahead) (where from; several with commas), WALL=1: a wall in the way, WHO: how many infected (6),
## OUT: the folder (/tmp/pw), HUD=1: with the panels, ARM=bat: a weapon in his hand, THIRD=1: cast in the third-person view (VIEW=eye shows it). Run with --fixed-fps 30.
const HERE := Vector3(0, 0.95, 0)
const RINGS := {
	&"uncle_rage": [Vector3(0, 0, -3.2), Vector3(-2.4, 0, -2.3), Vector3(2.5, 0, -2.2), Vector3(-3.1, 0, 0.6), Vector3(3.2, 0, 0.8), Vector3(0.3, 0, 3.1)],
	&"brute_shove": [Vector3(0, 0, -2.6), Vector3(-1.6, 0, -2.4), Vector3(1.7, 0, -2.9), Vector3(-0.8, 0, -4.1), Vector3(1.0, 0, -4.3), Vector3(2.6, 0, -3.6)],
	&"others": [Vector3(0, 0, -6), Vector3(-2.5, 0, -8), Vector3(2.5, 0, -9), Vector3(-4.0, 0, -11), Vector3(3.5, 0, -12), Vector3(0.5, 0, -13.5)]}
var p : EFTPlayer
var cam : Camera3D
var _at := Transform3D.IDENTITY


func _slab(size: Vector3, at: Vector3, folder: String, metres: float) -> void:
	var b := StaticBody3D.new()
	b.collision_layer = 1
	var c := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = size
	c.shape = s
	b.add_child(c)
	var mi := MeshInstance3D.new()
	var m := BoxMesh.new()
	m.size = size
	mi.mesh = m
	var t := StandardMaterial3D.new()
	var d := "res://assets/open/materials/%s/%s_" % [folder, folder]
	t.albedo_texture = load(d + "color.jpg")
	t.normal_enabled = true
	t.normal_texture = load(d + "normal.jpg")
	t.roughness_texture = load(d + "rough.jpg")
	t.uv1_triplanar = true
	t.uv1_scale = Vector3.ONE / metres
	mi.material_override = t
	b.add_child(mi)
	add_child(b)
	b.global_position = at


## A real place instead of the stage: PLACE="songshan;x,y,z,yaw" (region; where he stands, the ground's height; where he looks), WEATHER 0 clear .. 2 rain .. 4 storm.
func _place() -> Transform3D:
	var a := OS.get_environment("PLACE").split(";")
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	CogitoSceneManager.switch_active_slot_to("qa_look")
	CogitoSceneManager.saving_enabled = false
	var path : String = get_node("/root/RegionManager").get_definition(StringName(a[0])).scene_path
	CogitoSceneManager.start_new_game(path)
	await wait_until(func(): return get_tree().current_scene != null and get_tree().current_scene.scene_file_path == path, 200.0)
	await seconds(1.0)
	p = find_player()
	for l in get_tree().get_nodes_in_group(&"t101_lighting") + get_tree().root.find_children("*", "T101Lighting", true, false):
		l.set_time_of_day(float(OS.get_environment("HOUR")) if OS.has_environment("HOUR") else 21.0)
	if OS.has_environment("WEATHER") and Weather.find(get_tree()):
		Weather.find(get_tree()).set_state(int(OS.get_environment("WEATHER")), true, 1.0, 9999.0)
	var v := a[1].split_floats(",") if a.size() > 1 else PackedFloat64Array([p.global_position.x, p.global_position.y - 0.9, p.global_position.z, rad_to_deg(p.global_rotation.y)])
	p.global_position = Vector3(v[0], v[1] + 0.95, v[2])
	p.global_rotation.y = deg_to_rad(v[3])
	(p.get_node("Neck/Head") as Node3D).rotation.x = 0.0
	for f in get_tree().root.find_children("CityFabric", "", true, false):
		f.settle(p.global_position)
	await seconds(0.7)
	return Transform3D(Basis(Vector3.UP, p.global_rotation.y), Vector3(p.global_position.x, v[1], p.global_position.z))


func run() -> void:
	var at := await _place() if OS.has_environment("PLACE") else await _stage_alone()
	var powers := OS.get_environment("POWER").split(";")
	var times := OS.get_environment("TIMES").split(";")
	for i in powers.size():
		await _cast_at(at, StringName(powers[i]), times[mini(i, times.size() - 1)])


func _stage_alone() -> Transform3D:
	GameMode.set_mode(GameMode.Mode.STORY)
	get_tree().current_scene = self
	var light := (load("res://taipei101/scenes/parts/lighting.tscn") as PackedScene).instantiate()
	add_child(light)
	_slab(Vector3(60, 1, 60), Vector3(0, -0.5, 0), "asphalt033", 3.0)
	_slab(Vector3(0.4, 7, 40), Vector3(-7.5, 3.5, -8), "concrete048", 3.0)
	_slab(Vector3(0.4, 7, 40), Vector3(8.5, 3.5, -8), "bricks105", 2.0)
	if OS.get_environment("WALL") == "1":
		_slab(Vector3(6.0, 3.0, 0.3), Vector3(3.2, 1.5, -4.6), "concrete048", 3.0)
	var nav := NavigationRegion3D.new()
	var nm := NavigationMesh.new()
	nm.vertices = PackedVector3Array([Vector3(-7, 0, -28), Vector3(8, 0, -28), Vector3(8, 0, 12), Vector3(-7, 0, 12)])
	nm.add_polygon(PackedInt32Array([0, 1, 2, 3]))
	nav.navigation_mesh = nm
	add_child(nav)
	for x in [[-5.5, -4.0], [6.0, -15.0]]:
		var l := OmniLight3D.new()                  # a street lamp each side
		l.position = Vector3(x[0], 5.2, x[1])
		l.light_color = Color(1.0, 0.80, 0.55)
		l.light_energy = 3.2
		l.omni_range = 13.0
		l.shadow_enabled = true
		l.visible = float(OS.get_environment("HOUR")) > 17.5 or !OS.has_environment("HOUR")
		add_child(l)
	p = (load("res://game/player/eft_player.tscn") as PackedScene).instantiate() as EFTPlayer
	add_child(p)
	p.global_position = HERE
	await frames(4)
	light.set_time_of_day(float(OS.get_environment("HOUR")) if OS.has_environment("HOUR") else 21.0)
	return Transform3D.IDENTITY


func _cast_at(at: Transform3D, power: StringName, times: String) -> void:
	var out := OS.get_environment("OUT") if OS.has_environment("OUT") else "/tmp/pw"
	DirAccess.make_dir_recursive_absolute(out)
	Damageable.god_mode = true
	Accessibility.subtitles = OS.get_environment("HUD") == "1"
	_at = at
	for n in ["SurvivalNeeds", "Infection", "Fatigue", "StatusEffects"]:
		if p.has_node(n) and power != &"regenerate":
			p.get_node(n).enabled = false
	var many := int(OS.get_environment("WHO")) if OS.has_environment("WHO") else 6
	var bodies : Array[Infected] = []
	for k in many:
		var inf := (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
		get_tree().current_scene.add_child(inf)
		inf.global_position = at * (RINGS.get(power, RINGS[&"others"])[k] as Vector3) + Vector3(0, 0.1, 0)
		inf.look_at(Vector3(at.origin.x, inf.global_position.y, at.origin.z))
		bodies.append(inf)
	await frames(6)
	for inf in bodies:
		inf.perception.set_active(false)
		inf.state_machine.transition_to(&"Idle")
		inf.stop()
		inf.look_at(Vector3(at.origin.x, inf.global_position.y, at.origin.z))
	if OS.get_environment("HUD") != "1":
		for c in p.find_children("*", "CanvasLayer", true, false) + get_tree().root.find_children("*", "CanvasLayer", true, false):
			(c as CanvasLayer).visible = false
		for c in p.find_children("*", "Control", true, false):
			if !((c as Control).get_parent() is Control):
				(c as Control).visible = false
	await frames(10)
	var eye := p.get_node("Neck/Head/Eyes/Camera") as Camera3D
	if OS.get_environment("THIRD") == "1":
		(p.get_node("CameraController") as PlayerCameraController).set_mode(PlayerCameraController.CameraMode.THIRD_PERSON)
		await frames(12)
		eye = get_viewport().get_camera_3d()
	if OS.has_environment("ARM"):
		var id := StringName(OS.get_environment("ARM"))
		p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(id, 1))
		for i in p.inventory_data.inventory_slots.size():
			var s : InventorySlotPD = p.inventory_data.inventory_slots[i]
			if s and EFTItemData.of(s.inventory_item).id == id:
				p.inventory_data.use_slot_data(i)
				break
		await get_tree().create_timer(1.5).timeout
	cam = Camera3D.new()
	cam.fov = 60.0
	cam.far = 3000.0
	get_tree().current_scene.add_child(cam)
	var caster := p.get_node("PowerCaster") as PowerCaster
	caster.unlock(power)
	var serum := p.get_attribute("serum")
	if serum:
		serum.set_attribute(100.0, 100.0)
	var hz := float(Engine.physics_ticks_per_second)
	var f0 := Engine.get_physics_frames()
	if power != &"none":
		print("CAST ", power, " ", caster.cast())
	var views := (OS.get_environment("VIEW") if OS.has_environment("VIEW") else "eye").split(",")
	for t in times.split(","):
		while (Engine.get_physics_frames() - f0) / hz < float(t):
			await get_tree().process_frame
		var still := get_tree().paused
		get_tree().paused = views.size() > 1
		for v in views:
			_look(v, eye)
			if views.size() > 1:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("%s/%s_%s_%04d.jpg" % [out, power, v, int(round(float(t) * 1000.0))], 0.93)
		get_tree().paused = still
		eye.make_current()
	check(true, "pictures of %s" % power)
	for inf in bodies:
		if is_instance_valid(inf):
			inf.queue_free()
	for fx in get_tree().current_scene.get_children():
		if fx is PowerEffect:
			fx.queue_free()
	if p.get_node("PowerCaster").hands.is_up():
		p.get_node("PowerCaster").hands.stop()
	cam.queue_free()
	eye.make_current()
	await frames(3)


func _look(v: String, eye: Camera3D) -> void:
	if v == "eye":
		eye.make_current()
		return
	var at : Array = {"side": [Vector3(6.2, 2.2, -1.5), Vector3(0, 0.9, -4.0)], "back": [Vector3(1.6, 2.6, 4.6), Vector3(0, 0.9, -4.0)], "front": [Vector3(1.5, 1.7, -8.5), Vector3(0, 1.0, 0)],
		"top": [Vector3(0, 11.0, 0.5), Vector3(0, 0, -4.5)], "near": [Vector3(2.6, 1.5, -1.6), Vector3(0, 1.1, -0.6)],
		"him": [Vector3(1.25, 1.65, -1.55), Vector3(0, 1.18, -0.25)], "them": [Vector3(2.3, 1.6, -4.0), Vector3(-0.2, 1.05, -6.6)], "far": [Vector3(3.6, 1.9, -12.0), Vector3(0, 0.9, -17.5)]}[v]
	cam.global_position = _at * (at[0] as Vector3)
	cam.look_at(_at * (at[1] as Vector3))
	cam.make_current()
