extends "res://tools/qa/test_case.gd"
## WP-061 (D-184): the car and the infected.
## - Driven into an infected (stunned, standing in the road) at speed: it is hurt in proportion to the speed (a walker dies at about 40 km/h), thrown
##   along the car's way and up, bleeds (ImpactFx); the car loses a little speed, takes no crash damage, and makes an
##   impact noise; the same body is not hit twice in one pass.
## - Crept into at walking pace: nothing happens to it.
## - The horn (sprint while driving): a vehicle noise of 45 m that an infected 30 m away hears; not twice within
##   0.8 s. A dead body is not hit again.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"
const START := Vector3(-610.0, 0.9, 75.0)   # Xinyi Road's west end: open, east-west
var SLOT := "qa_vehicle_ram_%d" % OS.get_process_id()

var car : DrivableCar
var p : Node3D


func _infected(at: Vector3) -> Infected:
	var inf := (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
	get_tree().current_scene.add_child(inf)
	# On the road's surface under [param at] (the navmesh's nearest point here can be underground).
	var space := (get_tree().current_scene as Node3D).get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(Vector3(at.x, 6.0, at.z), Vector3(at.x, -3.0, at.z), 1)
	var hit := space.intersect_ray(q)
	inf.global_position = (hit.position as Vector3) if !hit.is_empty() else at
	return inf


func _reset(at := START) -> void:
	car.global_position = at
	car.global_rotation = Vector3(0, PI * 0.5, 0)   # facing east (+x)
	car.linear_velocity = Vector3.ZERO
	car.angular_velocity = Vector3.ZERO
	car.throttle_input = 0.0
	car.handbrake = true
	await seconds(0.6)
	car.handbrake = false


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.start_new_game(TAIPEI)
	var region := await wait_for_scene("TaipeiRegion", 90.0)
	await frames(30)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	p = find_player()
	car = (region.find_child("XinyiSouth", true, false) as XinyiSouth).car
	car.use_input_actions = false
	car.fuel = 40.0
	car.engine = 100.0
	car.enter(p)
	await frames(3)
	var noises := []
	NoiseSystem.noise_emitted.connect(func(e: NoiseEvent): noises.append(e))

	# At speed.
	await _reset()
	var inf := _infected(START + Vector3(45.0, 0, 0))
	await frames(5)
	inf.stun(30.0, inf.global_position + Vector3(10, 0, 0))   # it stands in the road
	var hp0 : float = inf.health.value_current
	var hits := []
	car.rammed.connect(func(t, s): hits.append([t, s]))
	ImpactFx.counts.clear()
	var x0 := inf.global_position.x
	car.throttle_input = 1.0
	await wait_until(func(): return !hits.is_empty() or car.global_position.x > x0 + 10.0, 10.0)
	var at_hit := car.speed_kmh()
	await physics_frames(3)
	var after_hit := car.speed_kmh()
	var flew : bool = inf.flying or inf.is_dead
	await seconds(1.0)
	car.throttle_input = 0.0
	car.handbrake = true
	var speed : float = hits[0][1] if !hits.is_empty() else 0.0
	var lost : float = hp0 - (inf.health.value_current if !inf.is_dead else 0.0)
	var impact_noise := noises.any(func(e): return e.type == NoiseEvent.Type.IMPACT)
	check(hits.size() == 1 and hits[0][0] == inf and speed > DrivableCar.RAM_FROM and (inf.is_dead or lost >= (speed - DrivableCar.RAM_FROM) * DrivableCar.RAM_PER * 0.9)
		and flew and inf.global_position.x > x0 + 1.0 and ImpactFx.counts.get(&"blood", 0) >= 1 and car.engine == 100.0 and impact_noise,
		"an infected run into at %.1f m/s (%.0f km/h): hurt (%.0f, dead %s), thrown %.1f m on, bleeding; the car undamaged, one hit"
		% [speed, at_hit, lost, inf.is_dead, inf.global_position.x - x0])
	check(after_hit <= at_hit + 0.5, "the car loses a little speed (%.0f -> %.0f km/h)" % [at_hit, after_hit])
	inf.queue_free()

	# At walking pace.
	await _reset()
	var slow := _infected(START + Vector3(5.0, 0, 0))
	await frames(5)
	slow.stun(30.0, slow.global_position + Vector3(10, 0, 0))
	var hp1 : float = slow.health.value_current
	hits.clear()
	car.throttle_input = 0.25
	await seconds(1.4)
	car.throttle_input = 0.0
	car.handbrake = true
	await seconds(0.5)
	check(hits.is_empty() and slow.health.value_current == hp1 and !slow.is_dead, "crept into at walking pace: nothing happens to it")
	slow.queue_free()

	# The horn.
	car.handbrake = true
	var listener := _infected(car.global_position + Vector3(30.0, 0, 6.0))
	await frames(5)
	listener.stop()   # (stunned it would not listen)
	var heard := []
	listener.perception.noise_heard.connect(func(e, c): heard.append(e.type))
	noises.clear()
	var first := car.honk()
	var second := car.honk()
	await physics_frames(5)
	var horn : Array = noises.filter(func(e): return e.type == NoiseEvent.Type.VEHICLE and is_equal_approx(e.radius, DrivableCar.HORN_RADIUS))
	check(first and !second and horn.size() == 1 and heard.has(NoiseEvent.Type.VEHICLE) and car.audio.counts.get(&"horn", 0) == 1
		and ResourceLoader.exists(VehicleAudio.DIR + "horn.ogg"),
		"the horn: a %.0f m noise that an infected 30 m away hears; not twice at once" % DrivableCar.HORN_RADIUS)
	listener.queue_free()
	car.exit()
	CogitoSceneManager.delete_save_slot(SLOT)


func physics_frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame
