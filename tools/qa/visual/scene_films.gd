extends "res://tools/qa/test_case.gd"
## QA_ARGS: --fixed-fps 60
## QA_TIMEOUT: 3000
## WP-231: what moves in the game, filmed where it does (Taipei): a pack that chases, blows and falls, a car driven, the garbage truck, a door, stairs. Ten pictures a second.
##   FILM=<folder> FILM_ONLY=chase,car godot --fixed-fps 60 --resolution 640x360 --path . res://tools/qa/test_runner.tscn -- res://tools/qa/visual/scene_films.gd
const EVERY := 6

var out := "/tmp/films"
var cam : Camera3D
var n := 0
var p : Node


func _shoot(name_: String, secs: float, each: Callable) -> void:
	n = 0
	for i in int(secs * 60.0):
		RenderingServer.render_loop_enabled = i % EVERY == 0
		await get_tree().physics_frame
		each.call(i / 60.0)
		if i % EVERY != 0:
			await get_tree().process_frame
		else:
			cam.make_current()
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("%s/%s_%04d.jpg" % [out, name_, n], 0.85)
			n += 1
	RenderingServer.render_loop_enabled = false


func _put(at: Vector3) -> void:
	p.velocity = Vector3.ZERO
	p.global_position = at


func run() -> void:
	out = OS.get_environment("FILM") if OS.get_environment("FILM") != "" else out
	DirAccess.make_dir_recursive_absolute(out)
	var only := Array(OS.get_environment("FILM_ONLY").split(",", false))
	var want := func(s: String) -> bool: return only.is_empty() or only.has(s)
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	Damageable.god_mode = true
	RenderingServer.render_loop_enabled = false       # (sixty pictures a second are asked for: only those kept are drawn)
	await open_scene(get_node("/root/RegionManager").get_definition(&"taipei").scene_path)
	await seconds(3.0)
	p = find_player()
	for l in get_tree().root.find_children("*", "T101Lighting", true, false):
		l.set_time_of_day(11.0)
	for c in get_tree().root.find_children("*", "CanvasLayer", true, false) + get_tree().root.find_children("Player_HUD", "", true, false):
		c.visible = false
	cam = Camera3D.new()
	cam.fov = 60.0
	cam.far = 3000.0
	get_tree().current_scene.add_child(cam)
	var pop := PopulationManager.find(get_tree())
	var here := Vector3(-40.0, 0.9, 118.0)
	if want.call("chase") or want.call("fall"):
		_put(here)
		await seconds(1.0)
		var pack := []
		var kinds := ["", "runner", "", "brute", "crawler", ""]
		for k in kinds.size():
			var inf : Infected = pop.spawn_at(here + Vector3(-1.0 + (k % 3) * 1.4, -0.7, 7.0 + (k / 3) * 2.5))
			if inf and kinds[k] != "":
				inf.settings = load("res://game/characters/infected/variants/%s.tres" % kinds[k])
				inf.apply_settings()
			if inf:
				pack.append(inf)
				inf.look_at(Vector3(p.global_position.x, inf.global_position.y, p.global_position.z))
		await seconds(0.3)
		for inf : Infected in pack:
			inf.perception.notice_hit(p.global_position)
		if want.call("chase"):
			await _shoot("chase", 7.0, func(_t: float) -> void:
				cam.global_position = here + Vector3(0.2, 0.75, -0.6)
				cam.look_at(here + Vector3(0, 0.1, 9.0)))
		if want.call("fall"):
			var done := {}
			await _shoot("fall", 6.0, func(t: float) -> void:
				cam.global_position = here + Vector3(4.2, 1.2, 1.5)
				cam.look_at(here + Vector3(0, -0.2, 1.5))
				var k := int(t / 0.9)
				if k < pack.size() and !done.has(k):
					done[k] = true
					var d := (pack[k] as Infected).damageable
					var away : Vector3 = (pack[k].global_position - p.global_position).normalized() * (1.0 if k % 2 == 0 else -1.0)
					var info := DamageInfo.new(900.0, DamageInfo.Type.BLUNT, p)
					info.at(pack[k].global_position + Vector3(0, 1.2, 0), away)
					d.apply_damage(info))
		pop.kill_all()
	if want.call("car"):
		var cars := get_tree().current_scene.find_children("*", "DrivableCar", true, false)
		var car : DrivableCar = cars.filter(func(c: DrivableCar) -> bool: return c.body_kind == &"sedan" and !c.stowed)[0] if !cars.is_empty() else null
		if car:
			_put(Vector3(-38.0, 1.0, 84.0))
			await seconds(1.0)
			car.unstow() if car.stowed else null
			car.global_transform = Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-30.0, 0.9, 82.0))
			car.linear_velocity = Vector3.ZERO
			await seconds(1.0)
			car.fuel = 30.0
			car.unlock()
			car.enter(p)
			car.use_input_actions = false
			await _shoot("car", 8.0, func(t: float) -> void:
				car.throttle_input = 1.0 if t < 4.5 else -0.6
				car.steer_input = 0.0 if t < 2.0 else (0.7 if t < 4.0 else -0.4)
				var b := car.global_transform.basis.orthonormalized()
				cam.global_position = car.global_position + b.x * 4.6 + b.z * 1.5 + Vector3(0, 1.0, 0)
				cam.look_at(car.global_position + Vector3(0, 0.3, 0)))
			car.exit()
			_put(here)
	if want.call("garbage"):
		var tr := get_tree().current_scene.find_children("*", "GarbageTruck", true, false)
		print("FILM garbage trucks ", tr.size())
	check(true, "filmed")
