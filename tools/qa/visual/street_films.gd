extends "res://tools/qa/test_case.gd"
## QA_ARGS: --fixed-fps 60
## QA_TIMEOUT: 3000
## Bodies falling and people walking where the game has them, each from two sides at once (the owner's list of 2026-12-30, 11 and 12). Fifteen pictures a second a side.
##   FILM=<folder> FILM_ONLY=fall_street,fall_wall,fall_stairs,fall_scooters,climb,ward,follow,crowd FILM_REGION=taipei quietly.sh godot --fixed-fps 60 --resolution 640x360 --path . res://tools/qa/test_runner.tscn -- res://tools/qa/visual/street_films.gd
const EVERY := 4
const KINDS := ["", "runner", "", "brute", "crawler", "", "runner", ""]
const CROWD_AT := {"keelung": [Vector3(0, 1, -20), Vector3(-64, 1, 6)], "tamsui": [Vector3(-20, 1, 0), Vector3(-60, 1, 0)], "songshan": [Vector3(-65, 1, 44), Vector3(-100, 1, 44)],
	"new_taipei": [Vector3(-140, 1, 4), Vector3(-200, 1, 0)], "taipei": [Vector3(-40, 1, 118), Vector3(-90, 1, 118)]}

var out := "/tmp/films"
var cam : Camera3D
var p : Node
var pop : PopulationManager
var shots := {}


## [param each](t, side) puts the camera for side 0 or 1; [param act](t) is what happens.
func _shoot(name_: String, secs: float, act: Callable, sides: Array) -> void:
	# Both sides at the same moment, each in a view of its own that no window shows: one window that went to and fro between them flashed on the owner's screen (WP-237).
	var eyes : Array[Camera3D] = []
	for side in 2:
		var view := SubViewport.new()
		view.size = Vector2i(640, 360)
		view.world_3d = cam.get_world_3d()
		view.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
		view.render_target_update_mode = SubViewport.UPDATE_DISABLED
		add_child(view)
		var eye := Camera3D.new()
		eye.fov = cam.fov
		eye.far = cam.far
		view.add_child(eye)
		eye.make_current()
		eyes.append(eye)
	cam.make_current()
	get_viewport().disable_3d = true
	for i in int(secs * 60.0):
		await get_tree().physics_frame
		act.call(i / 60.0)
		for side in 2:
			var v : Array = sides[side].call()
			eyes[side].global_position = v[0]
			eyes[side].look_at(v[1])
		cam.global_transform = eyes[0].global_transform          # (what is done only near the camera asks this one)
		if i % EVERY == 0:
			for e in eyes:
				(e.get_viewport() as SubViewport).render_target_update_mode = SubViewport.UPDATE_ONCE
			await RenderingServer.frame_post_draw
			for side in 2:
				eyes[side].get_viewport().get_texture().get_image().save_jpg("%s/%s_%s_%04d.jpg" % [out, name_, "ab"[side], i / EVERY], 0.85)
	get_viewport().disable_3d = false
	for e in eyes:
		e.get_viewport().queue_free()


func _put(at: Vector3) -> void:
	p.velocity = Vector3.ZERO
	p.global_position = at


func _one(at: Vector3, kind: String, look: Vector3) -> Infected:
	var inf := pop.spawn_at(at)
	if inf and kind != "":
		inf.settings = load("res://game/characters/infected/variants/%s.tres" % kind)
		inf.apply_settings()
	if inf:
		inf.global_position = at
		inf.look_at(Vector3(look.x, inf.global_position.y, look.z))
	return inf


func _hit(inf: Infected, away: Vector3) -> void:
	var info := DamageInfo.new(900.0, DamageInfo.Type.BLUNT, p)
	info.at(inf.global_position + Vector3(0, 1.2, 0), away.normalized())
	inf.damageable.apply_damage(info)


func _ground(at: Vector3, from := 3.0) -> float:
	var q := PhysicsRayQueryParameters3D.create(at + Vector3(0, from, 0), at - Vector3(0, 12, 0), 1)
	var h := cam.get_world_3d().direct_space_state.intersect_ray(q)
	return h.position.y if !h.is_empty() else at.y


func run() -> void:
	out = OS.get_environment("FILM") if OS.get_environment("FILM") != "" else out
	DirAccess.make_dir_recursive_absolute(out)
	var hands := preload("res://tools/qa/visual/hands_off.gd").new()
	hands.size = Vector2i(640, 360)
	get_tree().root.add_child.call_deferred(hands)
	var only := Array(OS.get_environment("FILM_ONLY").split(",", false))
	var want := func(s: String) -> bool: return only.is_empty() or only.has(s)
	var region := OS.get_environment("FILM_REGION") if OS.get_environment("FILM_REGION") != "" else "taipei"
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	Damageable.god_mode = true
	await open_scene(get_node("/root/RegionManager").get_definition(StringName(region)).scene_path)
	await seconds(2.0)
	p = find_player()
	p.set_physics_process(false)
	for l in get_tree().root.find_children("*", "T101Lighting", true, false):
		l.set_time_of_day(11.0)
	for c in get_tree().root.find_children("*", "CanvasLayer", true, false) + get_tree().root.find_children("Player_HUD", "", true, false):
		c.visible = false
	cam = Camera3D.new()
	cam.fov = 60.0
	cam.far = 3000.0
	get_tree().current_scene.add_child(cam)
	pop = PopulationManager.find(get_tree())
	var nop := func(_t: float) -> void: pass

	for name_ : String in ["fall_street", "fall_wall", "fall_stairs", "fall_scooters"]:
		if !want.call(name_):
			continue
		var at := Vector3(-60.0, 0.2, 80.0)          # the middle of the road
		var along := Vector3(2.6, 0, 0)
		var push := Vector3(0, 0, 1)
		var eyes := [Vector3(1.0, 1.5, 6.5), Vector3(-6.5, 1.9, -3.5)]
		if name_ == "fall_wall":
			var wall := _wall()
			at = wall[0] + wall[1] * 0.95
			push = -wall[1]
			along = wall[1].cross(Vector3.UP) * 2.4
			along *= 0.6
			eyes = [wall[1] * 1.3 + along.normalized() * 5.6 + Vector3(0, 1.5, 0), wall[1] * 1.3 - along.normalized() * 5.6 + Vector3(0, 1.4, 0)]      # (within the arcade: its pillars hide what one films from the road)
		elif name_ == "fall_scooters":            # Xinyi South's row by the kerb, half of them thrown at it and half with it behind them (WP-237)
			at = Vector3(-75.0, 0.2, 95.75)
			along = Vector3(1.5, 0, 0)
			eyes = [Vector3(1.0, 2.6, -4.6), Vector3(-4.6, 2.2, -2.2)]
		elif name_ == "fall_stairs":
			var s := MrtStation.STAIR
			var down := -1.0      # from the concourse in the east to the platform
			at = Vector3(s.get_center().x - down * 3.4, 0, s.get_center().y)
			along = Vector3(down * 1.7, 0, 0)
			push = Vector3(down, 0, 0)
			var slope := (MrtStation.CON_FLOOR - MrtStation.PLAT_FLOOR) / s.size.x
			eyes = [Vector3(down * 5.6, -5.6 * slope + 1.7, 0.7), Vector3(-down * 5.0, 5.0 * slope + 1.7, -0.7)]
			for k in 3:             # (only for the film: the station has no power)
				var l := OmniLight3D.new()
				l.omni_range = 11.0
				l.light_energy = 1.6
				get_tree().current_scene.add_child(l)
				l.global_position = Vector3(at.x + down * (k * 4.0 - 2.0), lerpf(MrtStation.PLAT_FLOOR, MrtStation.CON_FLOOR, (at.x + down * (k * 4.0 - 2.0) - s.position.x) / s.size.x) + 2.6, at.z)
		_put(at - push * 14.0 + Vector3(0, 1.0 if name_ != "fall_stairs" else MrtStation.CON_FLOOR + 1.0, 0))
		await seconds(1.2)
		var pack : Array[Infected] = []
		var zs := []
		for k in 4:
			var q := at + along * (k - 1.5 if name_ != "fall_stairs" else float(k)) + (Vector3(0, 0, 0.9 * (k % 2) - 0.45) if name_ == "fall_stairs" else Vector3.ZERO)
			if name_ == "fall_stairs":
				q.y = lerpf(MrtStation.PLAT_FLOOR, MrtStation.CON_FLOOR, (q.x - MrtStation.STAIR.position.x) / MrtStation.STAIR.size.x) + 0.6
				q.y = _ground(q, 0.6) + 0.05
			else:
				q.y = _ground(Vector3(q.x, 0.6, q.z), 1.5) + 0.05
			var inf := _one(q, ["", "runner", "brute", ""][k], q + (push if k % 2 else -push))
			if inf:
				inf.perception.set_active(false)         # (or he is off after Zhen before he falls)
				inf.stop()
				pack.append(inf)
				zs.append(q)
		await seconds(0.4)
		var mid : Vector3 = (zs[0] + zs[zs.size() - 1]) * 0.5
		var done := {}
		await _shoot(name_, 6.5, func(t: float) -> void:
			var k := int((t - 0.3) / 0.9)
			if t > 0.3 and k < pack.size() and !done.has(k):
				done[k] = true
				_hit(pack[k], push.rotated(Vector3.UP, 0.35 * (k - 1.5))),
			[func() -> Array: return [mid + eyes[0], mid + Vector3(0, 0.5, 0)], func() -> Array: return [mid + eyes[1], mid + Vector3(0, 0.4, 0)]])
		for k in pack.size():
			var sk : Skeleton3D = pack[k].find_children("*", "Skeleton3D", true, false)[0]
			var low := INF
			var high := -INF
			var which := ["", ""]
			for b in sk.get_bone_count():
				var o := sk.global_transform * sk.get_bone_global_pose(b).origin
				var g := _ground(o, 0.5) if name_ != "fall_stairs" else _ground(o, 0.9)
				if o.y - g < low:
					low = o.y - g
					which[0] = sk.get_bone_name(b)
				if o.y - g > high:
					high = o.y - g
					which[1] = sk.get_bone_name(b)
			print("FILM %s body %d: lowest %.2f (%s), highest %.2f (%s) over what lies under it; turned %s, moved %s" % [name_, k, low, which[0], high, which[1], pack[k].humanoid.visual.rotation_degrees.round(), (pack[k].global_position - zs[k]).snapped(Vector3.ONE * 0.01)])
		pop.kill_all()
		for inf in pack:
			inf.visible = false

	# A pack that walks up the station's stairs, and one down the ward's corridor (the owner saw flashing indoors: KI-100).
	for name_ : String in ["climb", "ward"]:
		if !want.call(name_) or region != "taipei":
			continue
		var s := MrtStation.STAIR
		var from := Vector3(s.position.x - 1.5, MrtStation.PLAT_FLOOR + 0.2, s.get_center().y) if name_ == "climb" else Vector3(-160.0, 25.4, 229.0)
		var to := Vector3(s.end.x + 2.0, MrtStation.CON_FLOOR + 0.2, s.get_center().y) if name_ == "climb" else Vector3(-128.0, 25.4, 229.0)
		_put(to + Vector3(1.5, 1.0, 0))
		await seconds(1.5)
		var pack : Array[Infected] = []
		for k in 6:
			var inf := _one(from + Vector3(-1.1 * (k / 2), 0.05, 0.9 * (k % 2) - 0.45), KINDS[k] if KINDS[k] != "crawler" else "", to)
			if inf:
				inf.perception.set_active(false)
				pack.append(inf)
		await seconds(0.4)
		var ahead := (to - from) * Vector3(1, 0, 1)
		ahead = ahead.normalized()
		var wild := [0.0]
		await _shoot(name_, 7.0, func(t: float) -> void:
			for inf in pack:
				if int(t * 60) % 20 == 0:
					inf.move_to(to)
				var sk : Skeleton3D = inf.humanoid.visual.skeleton()
				for b in (sk.get_bone_count() if sk else 0):
					wild[0] = maxf(wild[0], sk.get_bone_global_pose(b).origin.length() * sk.global_transform.basis.get_scale().y),
			[func() -> Array:
				var m := pack[0].global_position
				return [m + ahead * 3.4 + Vector3(0, 2.6 if name_ == "climb" else 1.7, 0.5), m + Vector3(0, 0.9, 0)],
			func() -> Array:
				var m := pack[pack.size() - 1].global_position
				return [m - ahead * 2.6 + Vector3(0, 1.7, -0.5), m + ahead * 3.0 + Vector3(0, 1.6 if name_ == "climb" else 0.8, 0)]])
		print("FILM %s: %d of them went %.1f m and %.1f m up; no bone further than %.2f m from its body" % [name_, pack.size(), pack[0].global_position.distance_to(from), pack[0].global_position.y - from.y, wild[0]])
		pop.kill_all()
		for inf in pack:
			inf.visible = false

	if want.call("follow"):
		var a := Vector3(-30.0, 1.0, 84.0)
		_put(a)
		await seconds(1.0)
		var sv : Survivor = load("res://game/characters/survivor/survivor.tscn").instantiate()
		get_tree().current_scene.add_child(sv)
		sv.global_position = a + Vector3(2.5, -0.8, 1.0)
		await seconds(0.5)
		sv.set_mode(&"Follow")
		await _shoot("follow", 12.0, func(t: float) -> void:
			var v := 0.0 if t < 1.0 or t > 9.5 else (1.6 if t < 4.5 else 4.2)
			var turn := 0.0 if t < 6.5 else 0.9
			p.global_position += Vector3(-1, 0, 0).rotated(Vector3.UP, turn) * v / 60.0,
			[func() -> Array: return [sv.global_position + Vector3(0.6, 1.3, -4.6), sv.global_position + Vector3(0, 0.9, 0)],
			func() -> Array: return [sv.global_position + Vector3(-4.2, 1.5, 2.2), sv.global_position + Vector3(0, 0.8, 0)]])
		print("FILM follow: %.1f m behind at the end" % sv.global_position.distance_to(p.global_position))
		sv.queue_free()

	if want.call("crowd"):
		var c : Array = CROWD_AT[region]
		var a : Vector3 = c[0]
		var way := ((c[1] as Vector3) - a) * Vector3(1, 0, 1)
		way = way.normalized()
		var side := way.cross(Vector3.UP)
		_put(a + way * 16.0)
		await seconds(1.5)
		var map := cam.get_world_3d().navigation_map
		var pack : Array[Infected] = []
		for k in KINDS.size():
			var q := NavigationServer3D.map_get_closest_point(map, a + side * (1.5 * (k % 4) - 2.2) - way * (2.0 * (k / 4)))
			var inf := _one(q + Vector3(0, 0.05, 0), KINDS[k], a + way * 16.0)
			if inf:
				pack.append(inf)
		await seconds(0.4)
		await _shoot("crowd_" + region, 11.0, func(t: float) -> void:
			if t > 3.5 and absf(t - 3.5) < 0.02:
				for inf in pack:
					inf.perception.notice_hit(p.global_position)
			if t < 3.5 and int(t * 60) % 30 == 0:
				for inf in pack:
					inf.move_to(inf.global_position + way * 3.0)
			if t > 4.0:
				p.global_position += way * 2.0 / 60.0,
			[func() -> Array:
				var m := pack[0].global_position.lerp(pack[2].global_position, 0.5)
				return [m + side * 5.5 + way * 1.5 + Vector3(0, 1.2, 0), m + Vector3(0, 0.8, 0)],
			func() -> Array:
				var m := pack[0].global_position.lerp(pack[2].global_position, 0.5)
				return [m + way * 6.5 + side * 0.3 + Vector3(0, 1.6, 0), m + Vector3(0, 0.8, 0)]])
	check(true, "filmed")


## A house wall by the pavement: [a point on it at the ground, which way it looks].
func _wall() -> Array:
	var space := cam.get_world_3d().direct_space_state
	for x in range(-120, -20, 4):
		var from := Vector3(x, 1.2, 84.0)
		for d : Vector3 in [Vector3(0, 0, 1), Vector3(0, 0, -1)]:
			var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + d * 34.0))
			if h.is_empty() or absf((h.normal as Vector3).dot(d)) < 0.99:
				continue
			var flat := true
			for off : float in [-4.0, -2.0, 2.0, 4.0]:
				var g := space.intersect_ray(PhysicsRayQueryParameters3D.create(from + Vector3(off, 0, 0), from + Vector3(off, 0, 0) + d * 34.0))
				flat = flat and !g.is_empty() and absf(g.position.z - h.position.z) < 0.06
			if flat:
				print("FILM wall ", h.position, " ", h.normal, " ", h.collider)
				return [Vector3(h.position.x, 0.2, h.position.z), h.normal]
	return [Vector3(-60, 0.2, 90), Vector3(0, 0, -1)]
