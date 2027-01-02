extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 6000
## Exploration (not a test): how the fighting works in numbers. FEEL=keys,clicks,ttk,trade,bouts,spots,squeeze,stays
##   FEEL=keys,clicks,ttk,trade,bouts [BOUT=walker3 WAY=light|heavy] <godot> --headless --audio-driver Dummy --path . res://tools/qa/test_runner.tscn -- res://tools/qa/probes/feel_probe.gd
## Add --fixed-fps 60 to run faster than the clock (since WP-243 infected are as sharp then). FIRST_PLAYTHROUGH_PLAN.md.
const SPOT := Vector3(-40.0, 1.2, 142.0)
var p : EFTPlayer
var pop : PopulationManager
var parts := OS.get_environment("FEEL").split(",", false)
var hits := []       # [time, applied]
var clock := 0.0

func _physics_process(d: float) -> void:
	clock += d

func _index(id: StringName) -> int:
	for i in p.inventory_data.inventory_slots.size():
		var s : InventorySlotPD = p.inventory_data.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			return i
	return -1

func _stand() -> void:
	place_player(p, SPOT, SPOT + Vector3(0, 0, -20))
	p.velocity = Vector3.ZERO
	(p.get_node("Neck/Head") as Node3D).rotation.x = -0.08
	for n in ["health", "stamina", "hunger", "thirst", "fatigue"]:
		var a = p.get_attribute(n)
		if a: a.set_attribute(a.value_max, a.value_max)
	await frames(10)

func _spawn(off: Vector3, kind := "", calm := true) -> Infected:
	var inf := pop.spawn_at(NavigationServer3D.map_get_closest_point(p.get_world_3d().navigation_map, SPOT + off))
	if kind != "":
		inf.settings = load("res://game/characters/infected/variants/%s.tres" % kind)
		inf.apply_settings()
	await frames(3)
	if calm:
		inf.perception.set_active(false)
		inf.state_machine.transition_to(&"Idle")
		inf.stop()
	return inf

func _clear() -> void:
	pop.kill_all()
	for c in get_tree().get_nodes_in_group(&"infected"):
		if c is Node3D:
			(c as Node3D).global_position.y -= 300.0
	await frames(5)

func _drop_all() -> void:
	for i in p.inventory_data.inventory_slots.size():
		p.inventory_data.inventory_slots[i] = null

func _wield(id: StringName) -> Node:
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(id, 1))
	var i := _index(id)
	p.inventory_data.use_slot_data(i)
	await frames(60)
	for c in p.get_node("Neck/Head/Wieldables").get_children():
		if c.visible and c.get("item"):
			return c
	return null

func _unwield(id: StringName) -> void:
	var i := _index(id)
	if i >= 0:
		p.inventory_data.use_slot_data(i)
	await frames(45)
	_drop_all()

func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = false
	PopulationManager.default_auto_spawn = false
	CogitoSceneManager.start_new_game("res://game/world/regions/taipei/taipei_region.tscn")
	await _ready_by_clock(func(): return get_tree().current_scene != null and get_tree().current_scene.name == "TaipeiRegion" and find_player() != null and !CogitoSceneManager.is_loading)
	await frames(60)
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Infection", "Fatigue"]:
		p.get_node(n).enabled = false
	pop = get_tree().current_scene.find_children("*", "PopulationManager", true, false)[0]
	p.damageable.damaged.connect(func(i): hits.append([clock, i.applied]))
	for part in ["keys", "clicks", "ttk", "trade", "bouts", "spots", "squeeze", "stays"]:
		if part in parts:
			await call("_" + part)
	check(true, "probe done")

## Taps [param action] five times with the infected held 1.2 m before him; what it cost the infected.
func _five(action: String, inf: Infected) -> float:
	var spot := p.global_position - p.global_transform.basis.z * 1.2
	var before : float = inf.health.value_current
	for i in 5:
		tap(action)
		for k in 45:
			inf.global_position = Vector3(spot.x, inf.global_position.y, spot.z)
			await get_tree().physics_frame
	return before - inf.health.value_current


func _keys() -> void:
	await _stand()
	var pic = p.player_interaction_component
	var inf := await _spawn(Vector3(0, 0, -1.3))
	print("PROBE keys in hand: %s" % pic.equipped_wieldable_item)          # nothing was ever taken in hand here
	print("PROBE keys bare hands, 5 clicks: infected lost %.0f" % await _five("action_primary", inf))
	print("PROBE keys bare hands, 5 times melee (V): infected lost %.0f, now %.1f m off" % [await _five("melee", inf), inf.global_position.distance_to(p.global_position)])
	var lights := func(): return p.find_children("*", "Light3D", true, false).filter(func(l): return l.is_visible_in_tree() and l.light_energy > 0.0).size()
	var n0 : int = lights.call()
	tap("flashlight"); await frames(30)
	print("PROBE keys flashlight (T): lights on him before %d, after %d" % [n0, lights.call()])
	await _wield(&"baseball_bat")
	print("PROBE keys in hand: %s" % pic.equipped_wieldable_item.name)
	print("PROBE keys bat, 5 times melee (V): infected lost %.0f" % await _five("melee", inf))
	print("PROBE keys bat, 5 clicks (the check that this can see a hit): infected lost %.0f" % await _five("action_primary", inf))


func _clicks() -> void:
	for every in [12, 18, 24, 30, 40]:     # frames between clicks
		await _stand()
		var w : Node = await _wield(&"baseball_bat")
		var n := [0]
		var f := func(_h): n[0] += 1
		w.swing_started.connect(f)
		p.get_attribute("stamina").set_attribute(500.0, 500.0)
		var clicks := 0
		for i in range(0, 360, every):
			press("action_primary"); await get_tree().physics_frame
			for k in 4: await get_tree().physics_frame
			release("action_primary"); clicks += 1
			for k in every - 5: await get_tree().physics_frame
		await frames(60)
		print("PROBE clicks one every %.2f s: %d clicks, %d swings" % [every / 60.0, clicks, n[0]])
		w.swing_started.disconnect(f)
		p.get_attribute("stamina").set_attribute(30.0, 30.0)
		await _unwield(&"baseball_bat")

func _ttk() -> void:
	for id in [&"kitchen_knife", &"chef_cleaver", &"baseball_bat", &"nailed_bat", &"metal_pipe", &"crowbar", &"steering_wheel_lock", &"wok", &"mrt_hammer", &"golf_umbrella", &"bamboo_spear", &"fire_extinguisher", &"electrified_pipe"]:
		if OS.get_environment("ONLY") != "" and !(String(id) in OS.get_environment("ONLY").split(",")): continue
		var line := ""
		for heavy in [false, true]:
			await _clear(); await _stand()
			var w : Node = await _wield(id)
			if w == null:
				line = " none"; break
			var inf := await _spawn(Vector3(0, 0, -1.15))
			var land := [-1.0]
			var hitc := [0]
			var zones := []
			w.swing_hit.connect(func(_t, i): hitc[0] += 1; zones.append("%s %.0f" % [i.hit_zone, i.applied]); if land[0] < 0.0: land[0] = clock)
			var used := 0.0
			var t0 := clock
			var swings := 0
			while !inf.is_dead and swings < 30:
				var st = p.get_attribute("stamina")
				st.set_attribute(30.0, 30.0)
				press("action_primary")
				if heavy: await frames(int(w.def.heavy_hold * 60.0) + 2)
				else: await frames(2)
				release("action_primary")
				used += w.def.heavy_stamina if heavy else w.def.light_stamina
				swings += 1
				var had : int = hitc[0]
				var far := Vector2(inf.global_position.x - p.global_position.x, inf.global_position.z - p.global_position.z).length()
				while w.state != 0: await get_tree().physics_frame
				if hitc[0] == had and OS.get_environment("ONLY") != "": zones.append("missed at %.2f m, %s" % [far, inf.hit_zones.map(func(z): return "%s %.2f" % [HitZone.of(z).zone, w._beside(z)]).slice(0, 3)])
				inf.global_position = SPOT + Vector3(0, -1.0, -1.15)
			line += "  %s: %d swings, %.1f s, %.0f stamina of 30, first hit %.2f s after the button %s" % ["heavy" if heavy else "light", swings, clock - t0, used, land[0] - t0, zones if OS.get_environment("ONLY") != "" else ""]
			await _unwield(id)
		print("PROBE ttk walker %s%s" % [id, line])
	for kind in ["runner", "brute", "crawler"]:
		await _clear(); await _stand()
		var w : Node = await _wield(&"baseball_bat")
		var inf := await _spawn(Vector3(0, 0, -1.15), kind)
		var swings := 0
		while !inf.is_dead and swings < 40:
			p.get_attribute("stamina").set_attribute(30.0, 30.0)
			if kind == "crawler": (p.get_node("Neck/Head") as Node3D).rotation.x = -0.7
			press("action_primary"); await frames(2); release("action_primary")
			swings += 1
			while w.state != 0: await get_tree().physics_frame
			inf.global_position = SPOT + Vector3(0, -1.0, -1.15)
		print("PROBE ttk %s bat light: %d swings = %d stamina" % [kind, swings, swings * 5])
		await _unwield(&"baseball_bat")

## A blow given while an infected winds up its own: does his still land, and what does he show?
func _trade() -> void:
	for heavy in [OS.get_environment("HEAVY") != ""]:
		var landed := 0
		var shown := {}
		var tries := 12
		for i in tries:
			await _clear(); await _stand()
			var w : Node = await _wield(&"baseball_bat")
			var inf := await _spawn(Vector3(0, 0, -1.2), "", false)
			inf.perception.notice_hit(p.global_position)
			var started := [false]
			inf.attack_started.connect(func(_k): started[0] = true)
			if heavy: press("action_primary")
			var t := 0
			while !started[0] and t < 400:
				await get_tree().physics_frame; t += 1
			hits.clear()
			var t_att := clock
			var log_ := []
			var on_hit := func(_x, i): log_.append("my blow %+.2f (%.0f, zone %s, stagger %s)" % [clock - t_att, i.applied, i.hit_zone, i.stagger])
			w.swing_hit.connect(on_hit)
			var on_state := func(n): log_.append("he goes %s %+.2f" % [n, clock - t_att])
			if inf.state_machine.has_signal("state_changed"): inf.state_machine.state_changed.connect(func(a, b): on_state.call("%s>%s" % [a, b]))
			inf.attack_started.connect(func(k): log_.append("he starts %s %+.2f" % [k, clock - t_att]))
			inf.attack_landed.connect(func(_b, i): log_.append("HE LANDS %+.2f (%.0f)" % [clock - t_att, i.applied]))
			if !heavy: press("action_primary"); await get_tree().physics_frame
			release("action_primary")
			var h0 : float = inf.health.value_current
			await frames(75)
			if hits.size() > 0: landed += 1
			print("PROBE trade  try %d: %s" % [i, "; ".join(log_)])
			var a := String(inf.humanoid.current_action)
			shown[a] = int(shown.get(a, 0)) + 1
			if i == 0: print("PROBE trade his health %.0f -> %.0f" % [h0, inf.health.value_current])
			await _unwield(&"baseball_bat")
		print("PROBE trade %s blow into his wind-up: his attack still landed %d of %d; last clip %s" % ["heavy" if heavy else "light", landed, tries, shown])

func _bouts() -> void:
	var want := OS.get_environment("BOUT").split(",", false)
	for cfg in [["walker", 1], ["walker", 2], ["walker", 3], ["walker", 4], ["runner", 1], ["runner", 2], ["crawler", 1], ["brute", 1]]:
		if !want.is_empty() and !("%s%d" % cfg in want): continue
		for way in OS.get_environment("WAY").split(","):
			var why := []
			var won := 0
			var left := 0.0
			var took := 0.0
			var tired := 0.0
			var tries := maxi(OS.get_environment("TRIES").to_int(), 4)
			for r in range(-1, tries):       # the first one only warms up: the streets are still arriving
				if r == 0: won = 0; left = 0.0; took = 0.0; tired = 0.0; why.clear()
				await _clear(); await _stand()
				# He cannot die of it (a death would spoil the rounds after it): what he loses is added up, 100 is a death.
				p.get_attribute("health").set_attribute(10000.0, 10000.0)
				var w : Node = await _wield(&"baseball_bat")
				var them : Array[Infected] = []
				for i in cfg[1]:
					var inf := await _spawn(Vector3((i - (cfg[1] - 1) / 2.0) * 1.6, 0, -7.0), "" if cfg[0] == "walker" else cfg[0], false)
					inf.perception.notice_hit(p.global_position)
					them.append(inf)
				var t := 0
				var held := 0
				var no := 0
				while t < 60 * 25 and p.get_attribute("health").value_current > 9900.0:
					var near : Infected = null
					for inf in them:
						if !inf.is_dead and (near == null or inf.global_position.distance_to(p.global_position) < near.global_position.distance_to(p.global_position)):
							near = inf
					if near == null: break
					var to := near.global_position - p.global_position
					p.body_yaw_to(to) if p.has_method("body_yaw_to") else p.look_at(Vector3(near.global_position.x, p.global_position.y, near.global_position.z))
					if cfg[0] == "crawler": (p.get_node("Neck/Head") as Node3D).rotation.x = -0.75
					var d := Vector2(to.x, to.z).length()
					var st : float = p.get_attribute("stamina").value_current
					var cost : float = w.def.heavy_stamina if way == "heavy" else w.def.light_stamina
					if st < cost:
						no += 1
						if d < 2.6: Input.action_press("back")
						else: Input.action_release("back")
					else:
						Input.action_release("back")
					# Knocked away, he steps in again while it has not its breath back (WP-250).
					if d > w.def.reach * 0.85 and d < 4.0 and st >= cost and near.has_method("is_spent") and near.is_spent(): Input.action_press("forward")
					else: Input.action_release("forward")
					if w.state == 0 and d < w.def.reach and st >= cost:
						press("action_primary"); held = 0
					elif w.state == 1:
						held += 1
						if way == "light" or held > 23: release("action_primary")
					await get_tree().physics_frame
					t += 1
				Input.action_release("back"); Input.action_release("forward"); release("action_primary")
				var hp : float = maxf(p.get_attribute("health").value_current - 9900.0, 0.0)
				p.get_attribute("health").set_attribute(100.0, 100.0)
				if them.all(func(x): return x.is_dead) and hp > 0.0:
					won += 1; left += hp; took += t / 60.0
				else: why.append("%s, health %.0f, still standing %d, nearest %.1f m" % ["time up" if t >= 1500 else "killed", hp, them.filter(func(x): return !x.is_dead).size(), them.filter(func(x): return !x.is_dead).map(func(x): return x.global_position.distance_to(p.global_position)).min()])
				tired += no / 60.0
				if p.damageable.is_dead:
					p.damageable.is_dead = false
				get_tree().paused = false
				await _unwield(&"baseball_bat")
			print("PROBE bout %d %s, bat %s: won %d of %d, health left %.0f of 100, %.0f s, out of breath %.1f s %s" % [cfg[1], cfg[0], way, won, tries, left / maxi(won, 1), took / maxi(won, 1), tired / tries, why])

## He stands still for 20 s with three walkers on him and only shoves, or only punches, or does nothing: what does it cost?
func _stays() -> void:
	for way in OS.get_environment("WAY").split(","):
		var lost := 0.0
		var dead := 0
		var tries := maxi(OS.get_environment("TRIES").to_int(), 4)
		for r in range(-1, tries):
			if r == 0: lost = 0.0; dead = 0
			await _clear(); await _stand()
			p.get_attribute("health").set_attribute(10000.0, 10000.0)
			var them : Array[Infected] = []
			for i in 3:
				var inf := await _spawn(Vector3((i - 1) * 1.6, 0, -5.0), "", false)
				inf.perception.notice_hit(p.global_position)
				them.append(inf)
			for t in 60 * 20:
				var near : Infected = null
				for inf in them:
					if !inf.is_dead and (near == null or inf.global_position.distance_to(p.global_position) < near.global_position.distance_to(p.global_position)): near = inf
				if near == null: break
				p.look_at(Vector3(near.global_position.x, p.global_position.y, near.global_position.z))
				var d := near.global_position.distance_to(p.global_position)
				if way == "shove" and d < 1.9 and t % 6 == 0: tap("melee")
				if way == "fists" and d < 1.7:
					if t % 12 == 0: press("action_primary")
					elif t % 12 == 3: release("action_primary")
				await get_tree().physics_frame
			release("action_primary")
			lost += 10000.0 - p.get_attribute("health").value_current
			dead += them.filter(func(x): return x.is_dead).size()
			p.get_attribute("health").set_attribute(100.0, 100.0)
			p.damageable.is_dead = false
			get_tree().paused = false
		print("PROBE stays 20 s with three walkers, %s: health lost %.0f, killed %.1f" % [way, lost / tries, float(dead) / tries])


## Empty hands, a passage WIDE m wide, a walker before him and one behind: does he get out past the first? WAY=run only runs, WAY=shove uses V on whoever is in his way.
func _squeeze() -> void:
	var wide := maxf(OS.get_environment("WIDE").to_float(), 1.4)
	var walls := []
	for x in [-wide * 0.5 - 0.15, wide * 0.5 + 0.15]:
		var b := StaticBody3D.new()
		var c := CollisionShape3D.new()
		c.shape = BoxShape3D.new()
		(c.shape as BoxShape3D).size = Vector3(0.3, 3.0, 18.0)
		b.add_child(c)
		get_tree().current_scene.add_child(b)
		b.global_position = SPOT + Vector3(x, 0.6, 0)
		walls.append(b)
	for way in OS.get_environment("WAY").split(","):
		var out := 0
		var lost := 0.0
		var took := 0.0
		var said := []
		var tries := maxi(OS.get_environment("TRIES").to_int(), 4)
		for r in range(-1, tries):
			if r == 0: out = 0; lost = 0.0; took = 0.0; said.clear()
			await _clear(); await _stand()
			p.get_attribute("health").set_attribute(10000.0, 10000.0)
			var them : Array[Infected] = []
			for z in [-2.2, 2.2]:
				var inf := await _spawn(Vector3(0, 0, z), "", false)
				inf.global_position = SPOT + Vector3(0, -1.0, z)
				inf.perception.notice_hit(p.global_position)
				them.append(inf)
			p.look_at(p.global_position + Vector3(0, 0, -5))
			await seconds(0.7)      # (they are upon him)
			var t := 0
			var wait := 0
			Input.action_press("forward"); Input.action_press("sprint")
			while t < 60 * 10 and p.global_position.z > SPOT.z - 7.0:
				var d := them[0].global_position - p.global_position
				wait -= 1
				if way == "shove" and wait <= 0 and d.z < 0.3 and Vector2(d.x, d.z).length() < 1.5:
					tap("melee"); wait = 50
				if way == "shove" and absf(d.x) < 0.9 and d.z < 0.0:      # past him on the wider side
					Input.action_press("left" if d.x > 0.0 else "right"); Input.action_release("right" if d.x > 0.0 else "left")
				elif way == "run" and absf(d.x) < 0.9 and d.z < 0.0:
					Input.action_press("left" if d.x > 0.0 else "right"); Input.action_release("right" if d.x > 0.0 else "left")
				else:
					Input.action_release("left"); Input.action_release("right")
				await get_tree().physics_frame
				t += 1
			for a in ["forward", "sprint", "left", "right"]: Input.action_release(a)
			var gone : float = 10000.0 - p.get_attribute("health").value_current
			lost += gone
			if t < 600: out += 1; took += t / 60.0
			said.append("%.0f" % gone)
			p.get_attribute("health").set_attribute(100.0, 100.0)
			p.damageable.is_dead = false
			get_tree().paused = false
		print("PROBE squeeze %.1f m, %s: out %d of %d within 10 s, in %.1f s, health lost %.0f (%s)" % [wide, way, out, tries, took / maxi(out, 1), lost / tries, ", ".join(said)])
	for w in walls: w.queue_free()


func _ready_by_clock(c: Callable) -> void:
	var t := Time.get_ticks_msec()
	while !c.call() and Time.get_ticks_msec() - t < 90000:
		OS.delay_msec(16)
		await get_tree().process_frame
	print("PROBE loaded in %.1f s" % ((Time.get_ticks_msec() - t) / 1000.0))

## The same place, one infected at a time from nine spots across the street: who gets to him?
func _spots() -> void:
	var xs := OS.get_environment("XS").split_floats(",")
	for x in xs:
		await _clear(); await _stand()
		Damageable.god_mode = true
		var inf := await _spawn(Vector3(x, 0, -7.0), "", false)
		var from := inf.global_position
		inf.perception.notice_hit(p.global_position)
		var t := 0
		while t < 60 * 9 and inf.global_position.distance_to(p.global_position) > 2.0:
			await get_tree().physics_frame; t += 1
		print("PROBE spot x %+.1f: from %s, after %.1f s %.1f m off at %s, %s, sees him %s" % [x, from.snapped(Vector3.ONE * 0.1), t / 60.0, inf.global_position.distance_to(p.global_position), inf.global_position.snapped(Vector3.ONE * 0.1), inf.current_state(), inf.perception.can_see_target])
