extends "res://tools/qa/test_case.gd"
## WP-060 (D-195): the scooter (DrivableCar, body "scooter").
## - Xinyi South has one beside the car: "Ride"; two wheels to see; storage under the seat (4 slots); it stands
##   upright on its own.
## - Ridden: it pulls away quicker than the car, stays upright at speed and in a turn (the balance assist), and its
##   body leans into the turn.
## - It is quieter than the car.
## - The rider is in the open: an infected that reaches a slow scooter drags him off.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"


func physics_frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _roll(s: DrivableCar) -> float:
	return rad_to_deg(asin(clampf(s.global_transform.basis.x.y, -1.0, 1.0)))


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.start_new_game(TAIPEI)
	await wait_for_scene("TaipeiRegion", 90.0)
	await frames(30)
	var pop := PopulationManager.find(get_tree())
	pop.kill_all()
	pop.set_process(false)
	var found := get_tree().current_scene.find_children("Scooter", "DrivableCar", true, false)
	var s : DrivableCar = found[0] if found.size() > 0 else null
	var car := s.get_parent().get_node_or_null("Car") as DrivableCar if s else null
	await physics_frames(90)
	var wheels_seen := 0
	if s:
		for w in s.wheels:
			for c in w.get_children():
				if c is MeshInstance3D and c.mesh != null:
					wheels_seen += 1
	check(s != null and s.is_two_wheeler() and s.interaction_text == "Ride" and wheels_seen == 2 and s.lean_pivot != null
		and s.boot.slots == 4 and s.boot.inventory_name == "Under the seat" and absf(_roll(s)) < 3.0 and s.linear_velocity.length() < 0.3,
		"Xinyi South's scooter: 'Ride', %d wheels to see, storage under the seat, standing upright (roll %.1f°)" % [wheels_seen, _roll(s) if s else 0.0])

	# Ridden.
	var p := find_player()
	s.use_input_actions = false
	var entered := s.enter(p)
	var start := s.global_position
	s.throttle_input = 1.0
	await physics_frames(120)
	var kmh_2s := s.speed_kmh()
	var roll_straight := absf(_roll(s))
	s.steer_input = 1.0
	var max_roll := 0.0
	var max_lean := 0.0
	var yaw0 := s.global_rotation.y
	for i in 60:
		await get_tree().physics_frame
		max_roll = maxf(max_roll, absf(_roll(s)))
		max_lean = maxf(max_lean, absf(s.lean))
	var turned := absf(wrapf(s.global_rotation.y - yaw0, -PI, PI))
	s.steer_input = 0.0
	s.throttle_input = -1.0
	await physics_frames(90)
	s.throttle_input = 0.0
	check(entered and kmh_2s > 18.0 and roll_straight < 6.0 and max_roll < 12.0 and max_lean > 0.2 and turned > 0.3
		and s.global_position.distance_to(start) > 5.0,
		"ridden: %.0f km/h after 2 s, upright (%.1f°); in a turn it turned %.0f° with the body leaning %.2f rad and the frame within %.1f°"
		% [kmh_2s, roll_straight, rad_to_deg(turned), max_lean, max_roll])

	# Quieter.
	var radii := {}
	var on_noise := func(e: NoiseEvent):
		if e.source == s or e.source == car:
			radii[e.source] = maxf(float(radii.get(e.source, 0.0)), e.radius)
	NoiseSystem.noise_emitted.connect(on_noise)
	s.throttle_input = 1.0
	await physics_frames(40)
	s.throttle_input = 0.0
	NoiseSystem.noise_emitted.disconnect(on_noise)
	var car_loud : float = DrivableCar.NOISE_DRIVING
	check(radii.has(s) and float(radii[s]) < car_loud * 0.75, "quieter: heard %.0f m away (a car %.0f m)" % [float(radii.get(s, 0.0)), car_loud])

	# In the open.
	s.throttle_input = -1.0
	await physics_frames(60)
	s.throttle_input = 0.0
	await physics_frames(30)
	var slow := s.speed_kmh()
	var inf := pop.spawn_at(s.global_position + s.global_transform.basis.x * 1.1)
	inf.set_physics_process(false)
	inf.global_position = s.global_position + s.global_transform.basis.x * 1.1
	await seconds(0.8)
	check(slow < DrivableCar.DRAG_SPEED and s.driver == null and !p.has_meta(&"in_vehicle"),
		"in the open: an infected beside the slow scooter (%.0f km/h) dragged Zhen off" % slow)
