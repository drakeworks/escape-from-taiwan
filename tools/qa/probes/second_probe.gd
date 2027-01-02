extends "res://tools/qa/probes/feel_probe.gd"
## QA_TIMEOUT: 6000
## Exploration (not a test): the second look round (WP-252) in numbers. FEEL=guns,recoil,powers,sneak,behind,drive,pad
##   FEEL=guns ONLY=police_pistol <godot> --headless --audio-driver Dummy --fixed-fps 60 --path . res://tools/qa/test_runner.tscn -- res://tools/qa/probes/second_probe.gd
const GUNS := [&"gang_pistol", &"police_pistol", &"police_shotgun", &"nail_gun", &"slingshot", &"speargun", &"pvc_cannon", &"flare_gun"]

func _cam() -> Camera3D:
	return p.get_node("Neck/Head/Eyes/Camera")

## Turns him and his head so that the middle of the view is on [param at].
func _aim(at: Vector3) -> void:
	var from := _cam().global_position
	p.look_at(Vector3(at.x, p.global_position.y, at.z))
	(p.get_node("Neck/Head") as Node3D).rotation.x = atan2(at.y - from.y, Vector2(at.x - from.x, at.z - from.z).length())

func _pitch() -> float:
	return rad_to_deg((p.get_node("Neck/Head") as Node3D).rotation.x)

func _zone(inf: Infected, zone: StringName) -> Vector3:
	for z in inf.hit_zones:
		if HitZone.of(z).zone == zone: return (z as Node3D).global_position
	return inf.global_position + Vector3(0, 1.1, 0)

func _guns() -> void:
	var only := OS.get_environment("ONLY").split(",", false)
	for id in GUNS:
		if !only.is_empty() and !(String(id) in only): continue
		for far in [4.0, 10.0, 20.0, 35.0]:
			var line := ""
			for way in [["hip", false, HitZone.TORSO], ["aimed", true, HitZone.TORSO], ["aimed head", true, HitZone.HEAD]]:
				var shots := 0; var took := 0.0; var dead := 0; var hit := [0]
				var tries := 5
				for r in tries:
					await _clear(); await _stand(); _drop_all()
					var w : Node = await _wield(id)
					if w == null: line = " none"; break
					if r == 0 and !w.impact.is_connected(_count): w.impact.connect(_count)
					hitn = 0
					p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(w.def.ammo_item_id, 30))
					w.item.charge_current = w.def.magazine
					var inf := await _spawn(Vector3(0, 0, -far))
					inf.global_position = Vector3(SPOT.x, inf.global_position.y, SPOT.z - far)
					if way[1]: Input.action_press("action_secondary"); await frames(20)
					var t0 := clock
					var n := 0
					while !inf.is_dead and clock - t0 < 30.0:
						_aim(_zone(inf, way[2]))
						await get_tree().physics_frame
						if w.state == 0 and w._cooldown <= 0.0 and w.projectiles.is_empty():
							if w.item.rounds() > 0:
								press("action_primary"); await frames(2); release("action_primary"); n += 1
							else: w.start_reload()
					Input.action_release("action_secondary")
					shots += n; took += clock - t0; dead += 1 if inf.is_dead else 0; hit[0] += hitn
					await _unwield(id)
				line += "   %s: %d/%d dead, %.1f shots, %.1f s, %.0f%% hit" % [way[0], dead, tries, float(shots) / tries, took / tries, 100.0 * hit[0] / maxf(shots, 1)]
			print("PROBE guns %s at %.0f m%s" % [id, far, line])

var hitn := 0
func _count(_pos, collider, info) -> void:
	if collider and info and info.applied > 0.0: hitn += 1

## Five shots as fast as the gun goes, the hand still: where the view points after each, and a second later.
func _recoil() -> void:
	for id in GUNS:
		await _clear(); await _stand(); _drop_all()
		var w : Node = await _wield(id)
		w.item.charge_current = w.def.magazine
		for aimed in [false, true]:
			(p.get_node("Neck/Head") as Node3D).rotation.x = 0.0
			w.item.charge_current = w.def.magazine
			if aimed: Input.action_press("action_secondary"); await frames(20)
			var fov0 := _cam().fov
			var at := []
			var n := mini(5, w.def.magazine)
			for i in n:
				press("action_primary"); await frames(2); release("action_primary")
				at.append("%.1f" % _pitch())
				while w._cooldown > 0.0: await get_tree().physics_frame
			await frames(60)
			print("PROBE recoil %s %s (view %.0f): up after each shot %s degrees, a second later %.1f" % [id, "aimed" if aimed else "hip", fov0, at, _pitch()])
			Input.action_release("action_secondary"); await frames(20)
			while w.state != 0: await get_tree().physics_frame
		await _unwield(id)

## Five walkers on him from five metres: what each power does for him in the next ten seconds.
func _powers() -> void:
	var caster := p.get_node("PowerCaster") as PowerCaster
	var only := OS.get_environment("ONLY").split(",", false)
	for id in [&"(none)"] + caster.power_ids():
		if !only.is_empty() and !(String(id) in only): continue
		if id != &"(none)": caster.unlock(id); caster.equip(id)
		var lost := 0.0; var killed := 0; var harm := 0.0; var near := [0.0, 0.0, 0.0]; var first := 0.0; var stun := 0.0
		var tries := 4
		for r in range(-1, tries):
			if r == 0: lost = 0.0; killed = 0; harm = 0.0; near = [0.0, 0.0, 0.0]; first = 0.0; stun = 0.0
			await _clear(); await _stand(); _drop_all()
			caster.cooldowns.clear()
			p.get_attribute("health").set_attribute(10000.0, 10000.0)
			if id == &"regenerate": p.get_attribute("health").set_attribute(5000.0, 10000.0)
			p.get_attribute("serum").set_attribute(100.0, 100.0)
			var them : Array[Infected] = []
			for i in 5:
				var a := deg_to_rad(-50.0 + 25.0 * i)
				var inf := await _spawn(Vector3(sin(a) * 5.0, 0, -cos(a) * 5.0), "", false)
				inf.perception.notice_hit(p.global_position)
				them.append(inf)
			_aim(them[2].global_position + Vector3(0, 1.2, 0))
			await frames(20)
			var h0 := 0.0
			for inf in them: h0 += inf.health.value_current
			var hp0 : float = p.get_attribute("health").value_current
			var t0 := clock
			var at := -1.0
			if id != &"(none)": press("power_use"); await frames(2); release("power_use")
			for t in 600:
				await get_tree().physics_frame
				var h := 0.0
				for inf in them: h += maxf(inf.health.value_current, 0.0)
				if at < 0.0 and h < h0: at = clock - t0
				if t in [60, 180, 360]:
					var alive := them.filter(func(x): return !x.is_dead)
					near[[60, 180, 360].find(t)] += float(alive.filter(func(x): return x.global_position.distance_to(p.global_position) < 2.2).size()) / tries
			var h1 := 0.0
			for inf in them: h1 += maxf(inf.health.value_current, 0.0)
			harm += (h0 - h1) / tries; killed += them.filter(func(x): return x.is_dead).size()
			lost += (hp0 - p.get_attribute("health").value_current) / tries; first += at / tries
			p.get_attribute("health").set_attribute(100.0, 100.0)
			p.damageable.is_dead = false
		var d := caster.definition(id)
		print("PROBE powers %s (serum %.0f, again after %.0f s): harm done %.0f of 500, killed %.1f of 5, first harm after %.2f s; within 2.2 m after 1, 3 and 6 s: %.1f %.1f %.1f; health lost in 10 s %.0f" % [id, d.serum_cost if d else 0.0, d.cooldown if d else 0.0, harm, killed / float(tries), first, near[0], near[1], near[2], lost])

## One walker that looks at him, or away: how near does he get before he is suspected, and noticed? He comes from 25 m.
func _sneak() -> void:
	for light in [1.0, 0.0]:
		for away in [false, true]:
			for way in ["crouch", "walk", "sprint"]:
				var sus := 0.0; var saw := 0.0; var never := 0; var tries := 5; var heard := 0
				for r in tries:
					await _clear(); await _stand()
					var start := SPOT + Vector3(0, 0, 0)
					var inf := await _spawn(Vector3(0, 0, -24.0), "", false)
					await frames(5)
					inf.perception.reset(); inf.perception.light_override = light
					inf.state_machine.transition_to(&"Idle"); inf.stop()
					inf.look_toward((Vector3.FORWARD if away else Vector3.BACK)) if inf.has_method("look_toward") else null
					var face : Node3D = inf.facing_node if inf.facing_node else inf
					var stand := Vector3(SPOT.x, inf.global_position.y, SPOT.z - 24.0)
					p.look_at(Vector3(stand.x, p.global_position.y, stand.z))
					var first := -1.0; var full := -1.0
					if way == "crouch": Input.action_press("crouch")
					if way == "sprint": Input.action_press("sprint")
					Input.action_press("forward")
					for t in 60 * 40:
						if first < 0.0:
							inf.global_position = stand
							inf.velocity = Vector3.ZERO
							face.global_rotation.y = 0.0 if away else PI
							p.look_at(Vector3(stand.x, p.global_position.y, stand.z))
						var st = p.get_attribute("stamina")
						st.set_attribute(st.value_max, st.value_max)
						await get_tree().physics_frame
						var d := Vector2(stand.x - p.global_position.x, stand.z - p.global_position.z).length()
						if first < 0.0 and inf.perception.state >= 1: first = d; heard += 1 if !inf.perception.can_see_target else 0
						if inf.perception.state >= 2: full = d; break
						if d < 1.0: break
					for a in ["forward", "crouch", "sprint"]: Input.action_release(a)
					await frames(30)
					if first < 0.0: never += 1
					else: sus += first
					if full >= 0.0: saw += full
				print("PROBE sneak %s, he looks %s, %s: suspected at %.1f m (by ear %d), noticed at %.1f m, not at all %d of %d" % ["by day" if light > 0.5 else "at night", "away" if away else "at him", way, sus / maxi(tries - never, 1), heard, saw / maxi(tries - never, 1), never, tries])

## A blow from behind on somebody who knows of nothing: what is it worth?
func _behind() -> void:
	for id in [&"kitchen_knife", &"baseball_bat", &"crowbar"]:
		var line := ""
		for heavy in [false, true]:
			await _clear(); await _stand(); _drop_all()
			var w : Node = await _wield(id)
			var inf := await _spawn(Vector3(0, 0, -1.15))
			inf.perception.reset()
			(inf.facing_node if inf.facing_node else inf).global_rotation.y = 0.0
			p.get_attribute("stamina").set_attribute(30.0, 30.0)
			var h0 : float = inf.health.value_current
			press("action_primary"); await frames(int(w.def.heavy_hold * 60.0) + 2 if heavy else 2); release("action_primary")
			await frames(60)
			line += "  %s %.0f of %.0f%s" % ["heavy" if heavy else "light", h0 - inf.health.value_current, h0, ", dead" if inf.is_dead else ""]
			await _unwield(id)
		print("PROBE behind %s:%s" % [id, line])

func _run(car: DrivableCar, t: float, throttle: float, steer: float) -> void:
	car.throttle_input = throttle; car.steer_input = steer
	for i in int(t * 60): await get_tree().physics_frame

## How each vehicle goes, on the longest free straight near him.
func _drive() -> void:
	await _clear()
	for kind in [&"sedan", &"delivery", &"scooter"]:
		var car := DrivableCar.new()
		car.body_kind = kind
		car.fuel = 20.0
		get_tree().current_scene.add_child(car)
		var road := Vector3(float(OS.get_environment("RX")), 1.0, float(OS.get_environment("RZ")))
		var dir := Vector3.RIGHT if OS.get_environment("RD") != "-x" else Vector3.LEFT
		car.global_transform = Transform3D(Basis(Vector3.UP, atan2(dir.x, dir.z)), road)
		for i in 90: await get_tree().physics_frame
		place_player(p, car.global_position + Vector3(0, 0, 2.5), car.global_position)
		car.interact(p.player_interaction_component)
		await frames(10)
		car.use_input_actions = false
		var s := car.global_position
		car.throttle_input = 1.0
		var marks := {}
		var top := 0.0
		for i in 60 * 14:
			await get_tree().physics_frame
			var v := car.speed_kmh()
			top = maxf(top, v)
			for m in [20, 40, 60]:
				if v >= m and !marks.has(m): marks[m] = i / 60.0
			if car.global_position.distance_to(s) > 130.0: break
		var v0 := car.speed_kmh(); var b := car.global_position; var t := 0
		car.throttle_input = -1.0
		while car.speed_kmh() > 2.0 and t < 600: await get_tree().physics_frame; t += 1
		print("PROBE drive %s: 20/40/60 km/h after %s s, fastest %.0f km/h over %.0f m; the brake from %.0f km/h: %.1f m, %.1f s; off the line by %.1f m, crashed %.1f" % [kind, marks, top, b.distance_to(s), v0, car.global_position.distance_to(b), t / 60.0, absf((b - s).z), car.last_crash])
		for sp in [15.0, 35.0]:
			car.global_transform = Transform3D(Basis(Vector3.UP, atan2(dir.x, dir.z)), road); car.linear_velocity = Vector3.ZERO; car.angular_velocity = Vector3.ZERO
			car.throttle_input = 0.0; car.steer_input = 0.0
			for i in 60: await get_tree().physics_frame
			for i in 60 * 8:
				car.throttle_input = 1.0 if car.speed_kmh() < sp else 0.0
				if car.speed_kmh() >= sp - 1.0: break
				await get_tree().physics_frame
			var y0 := car.global_rotation.y; var turned := 0.0; var way := 0.0; var last := car.global_position; var time := 0.0
			while turned < PI * 0.5 and time < 8.0:
				car.steer_input = 1.0; car.throttle_input = 0.6 if car.speed_kmh() < sp else 0.0
				await get_tree().physics_frame
				time += 1.0 / 60.0
				turned += absf(wrapf(car.global_rotation.y - y0, -PI, PI)); y0 = car.global_rotation.y
				way += car.global_position.distance_to(last); last = car.global_position
			print("PROBE drive %s round a corner at %.0f km/h: a right angle in %.1f s, radius %.1f m, speed at the end %.0f" % [kind, sp, time, way / maxf(turned, 0.01), car.speed_kmh()])
		car.throttle_input = 0.0; car.steer_input = 0.0; car.handbrake = true
		await frames(60)
		car.interact(p.player_interaction_component)
		await frames(20)
		car.queue_free()
		await frames(10)

func _stick(axis: int, v: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.axis = axis; e.axis_value = v
	send(e)

## The right stick: how fast he turns, how finely he can, aimed and not.
func _pad() -> void:
	await _clear(); await _stand(); _drop_all()
	var w : Node = await _wield(&"police_pistol")
	w.item.charge_current = 12
	for aimed in [false, true]:
		if aimed: Input.action_press("action_secondary"); await frames(20)
		for v in [0.1, 0.2, 0.26, 0.3, 0.5, 0.75, 1.0]:
			var y0 := p.global_rotation.y
			var sum := 0.0
			_stick(JOY_AXIS_RIGHT_X, v)
			for i in 30:
				await get_tree().physics_frame
				sum += absf(wrapf(p.global_rotation.y - y0, -PI, PI)); y0 = p.global_rotation.y
			_stick(JOY_AXIS_RIGHT_X, 0.0); await frames(5)
			print("PROBE pad %s, stick at %.2f: %.0f degrees a second" % ["aimed" if aimed else "not aimed", v, rad_to_deg(sum) * 2.0])
	Input.action_release("action_secondary")
