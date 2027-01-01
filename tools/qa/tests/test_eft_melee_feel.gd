extends "res://tools/qa/test_case.gd"
## QA_ARGS: --fixed-fps 60
## WP-244 (D-311, KI-119): how fighting hand to hand feels, as far as numbers can say it (the look: tools/qa/visual/action_films.gd).
## - No click is lost: one during a swing follows it; held on, it becomes a heavy blow; a raised guard comes back after a blow.
## - Each sort of weapon is swung in its own way, light blows from one side and then the other.
## - What the crosshair is on is hit: the head only if he aims at it.
## - Weapon and victim stop for a moment on contact, heavy weapons and blows longer; the view kicks and is back where it was; not at all with reduced motion.
## - A heavy blow is worth it with every weapon: a walker is down at least as soon as with light ones, for less breath; it drives the walker back, and not off an edge; a brute is not held for good.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-40.5, 1.2, 140.0)
const ALL := [&"baseball_bat", &"nailed_bat", &"kitchen_knife", &"chef_cleaver", &"taped_cleaver", &"metal_pipe", &"electrified_pipe", &"golf_umbrella",
	&"steering_wheel_lock", &"crowbar", &"mrt_hammer", &"bamboo_spear", &"wok", &"fire_extinguisher"]

var p : EFTPlayer
var melee : MeleeWieldable
var inf : Infected
var hits := []
var swings := []
var beside := -INF


func _wield(id: StringName) -> void:
	var inv := p.inventory_data
	for i in inv.inventory_slots.size():
		inv.inventory_slots[i] = null
	inv.pick_up_slot_data(ItemDatabase.make_slot(id, 1))
	for i in inv.inventory_slots.size():
		if inv.inventory_slots[i]:
			inv.use_slot_data(i)
			break
	await seconds(1.0)
	await wait_until(func(): return melee.state == MeleeWieldable.Mode.IDLE and melee.item != null, 3.0)


func _rest() -> void:
	p.get_attribute("stamina").set_attribute(30.0, 30.0)
	await wait_until(func(): return melee.state == MeleeWieldable.Mode.IDLE, 3.0)
	await seconds(1.1)
	hits.clear()
	swings.clear()


func _on_hit(_target, info: DamageInfo) -> void:
	hits.append(info)
	if inf == null or !is_instance_valid(inf):
		return
	var off := INF      # from the nearest part of its body: the blood is where the blow is
	for a in inf.hit_zones:
		off = minf(off, (a as Area3D).global_position.distance_to(info.hit_position) - (((a as Area3D).get_child(0) as CollisionShape3D).shape as SphereShape3D).radius)
	beside = maxf(beside, off)


## Clicks every [param gap] seconds for [param span]; how many swings came of it.
func _clicking(gap: float, span: float) -> Array:
	await _rest()
	var n := 0
	var t := 0
	var next := 0.0
	while t / 60.0 < span:
		p.get_attribute("stamina").set_attribute(30.0, 30.0)
		if t / 60.0 >= next:
			press("action_primary")
			n += 1
			next += gap
		elif t / 60.0 >= next - gap + 0.06 and Input.is_action_pressed("action_primary"):
			release("action_primary")
		await get_tree().physics_frame
		t += 1
	release("action_primary")
	await wait_until(func(): return melee.state == MeleeWieldable.Mode.IDLE, 3.0)
	return [n, swings.size()]


## He looks [param down] radians below level at the infected, 1.3 m before him.
func _before(target: Vector3) -> void:
	place_player(p, SPOT, Vector3(SPOT.x, SPOT.y, SPOT.z - 5.0))
	await frames(3)
	(p.get_node("Neck/Head") as Node3D).rotation.x = 0.0
	(p.get_node("Neck/Head/Eyes/Camera") as Camera3D).look_at(target)
	await frames(2)


func _zone(z: StringName) -> Vector3:
	for a in inf.hit_zones:
		if HitZone.of(a).zone == z:
			return (a as Area3D).global_position
	return Vector3.ZERO


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	melee = p.get_node("Neck/Head/Wieldables/Melee") as MeleeWieldable
	var cam := p.get_node("Neck/Head/Eyes/Camera") as Camera3D
	melee.swing_started.connect(func(h): swings.append([h, melee.move_name]))
	melee.swing_hit.connect(_on_hit)
	place_player(p, SPOT, SPOT + Vector3(0, 0, -5))
	await wait_until(func(): return p.is_on_floor(), 3.0)
	await _wield(&"baseball_bat")
	var bat := melee.def

	# Clicks.
	var most := int(floorf(5.0 / (bat.light_time * MeleeWieldable.CHAIN)))
	var fast := await _clicking(0.2, 5.0)
	var mid := await _clicking(0.4, 5.0)
	var slow := await _clicking(0.7, 5.0)
	check(fast[1] >= most and mid[1] >= most - 1 and slow[1] == slow[0],
		"no click is lost: every 0.2 s %d clicks are %d blows, every 0.4 s %d are %d (the bat can do %d), every 0.7 s %d are %d" % [fast[0], fast[1], mid[0], mid[1], most, slow[0], slow[1]])
	var sides := swings.map(func(s): return s[1])
	check(sides.slice(0, 4) == [&"across", &"back", &"across", &"back"], "a bat goes across and back again (%s)" % [sides.slice(0, 4)])

	# Held on through a swing: heavy. A guard held through a blow: up again.
	await _rest()
	press("action_primary"); await frames(3); release("action_primary"); await frames(6)
	press("action_primary"); await seconds(0.9); release("action_primary")
	await wait_until(func(): return melee.state == MeleeWieldable.Mode.IDLE, 3.0)
	check(swings.size() == 2 and !swings[0][0] and swings[1] == [true, &"overhead"], "pressed during a blow and held, the next is a heavy one (%s)" % [swings])
	await _rest()
	press("action_secondary"); await frames(6)
	var up := melee.is_blocking()
	press("action_primary"); await frames(3); release("action_primary"); await frames(4)
	var struck := melee.state == MeleeWieldable.Mode.SWINGING
	await seconds(0.8)
	check(up and struck and melee.is_blocking(), "from behind his guard he can strike, and the guard comes up again")
	release("action_secondary"); await frames(4)
	check(!melee.is_blocking(), "and down when he lets go")

	# Somebody before him.
	inf = (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
	get_tree().current_scene.add_child(inf)
	inf.global_position = SPOT + Vector3(0, -0.9, -1.35)
	await seconds(0.8)
	inf.get_node("StateMachine").process_mode = Node.PROCESS_MODE_DISABLED
	inf.perception.set_active(false)
	inf.stop()
	inf.facing_node.rotation.y = PI
	await frames(4)
	var got := {}
	for z in [HitZone.HEAD, HitZone.TORSO, HitZone.LIMB]:
		got[z] = []
		for k in 4:
			inf.health.set_attribute(1000.0, 1000.0)
			inf.global_position = SPOT + Vector3(0, -0.9, -1.35)
			inf.velocity = Vector3.ZERO
			await _rest()
			var at := _zone(z)
			if z == HitZone.LIMB:
				at = inf.global_position + Vector3(0, 0.45, 0)
			elif z == HitZone.TORSO:
				at = inf.global_position + Vector3(0, 1.05, 0)
			await _before(at)
			melee.start_swing(k == 3)
			while hits.is_empty() and melee.state == MeleeWieldable.Mode.SWINGING:      # (the head sways: he keeps his eye on it)
				if z == HitZone.HEAD: cam.look_at(_zone(z))
				await get_tree().physics_frame
			await wait_until(func(): return melee.state == MeleeWieldable.Mode.IDLE, 2.0)
			got[z].append(hits[0].hit_zone if hits.size() else &"none")
	check(got.keys().all(func(z): return got[z].all(func(g): return g == z)), "he hits what he aims at: head, body, legs (%s)" % [got])

	check(beside < 0.02, "and the blow meets the body, not the air beside it (%.2f m)" % beside)

	# No gap between his face and the end of its reach: a ball the size of a head, all along the line he looks along.
	inf.global_position = SPOT + Vector3(0, -0.9, -12.0)
	var ball := StaticBody3D.new()
	var bs := CollisionShape3D.new()
	bs.shape = SphereShape3D.new()
	(bs.shape as SphereShape3D).radius = 0.13
	ball.add_child(bs)
	var hp := CogitoHealthAttribute.new()
	hp.value_max = 1000000.0
	hp.value_start = 1000000.0
	ball.add_child(hp)
	var bd := Damageable.new()
	bd.name = "Damageable"
	ball.add_child(bd)
	get_tree().current_scene.add_child(ball)
	ball.collision_layer = 1
	var through := []
	var met := {}
	for id in ALL:
		await _wield(id)
		var far := 0.55
		while far < melee.def.reach:
			p.get_attribute("stamina").set_attribute(30.0, 30.0)
			hits.clear()
			melee.start_swing(false)
			while hits.is_empty() and melee.state == MeleeWieldable.Mode.SWINGING:      # (the view leans with the blow: it stays in the middle)
				ball.global_position = cam.global_position - cam.global_transform.basis.z * far
				await get_tree().physics_frame
			if hits.is_empty(): through.append("%s %.2f m" % [id, far])
			else: met[id] = int(met.get(id, 0)) + 1
			await wait_until(func(): return melee.state == MeleeWieldable.Mode.IDLE, 3.0)
			far += 0.25
	check(through.is_empty() and met.size() == ALL.size(), "no weapon has a gap between his face and the end of its reach (missed: %s)" % [through])
	ball.queue_free()
	inf.global_position = SPOT + Vector3(0, -0.9, -1.35)
	await _wield(&"baseball_bat")

	# The stop, and the view.
	inf.health.set_attribute(1000.0, 1000.0)
	var stops := {}
	for heavy in [false, true]:
		await _rest()
		inf.global_position = SPOT + Vector3(0, -0.9, -1.35)
		await _before(inf.global_position + Vector3(0, 1.1, 0))
		var was := cam.rotation
		melee.start_swing(heavy)
		await wait_until(func(): return hits.size() > 0, 2.0)
		var stood := 0
		var body := 0
		var moved := 0.0
		for i in 20:
			var t0 := melee._t
			await get_tree().physics_frame
			await get_tree().process_frame
			if melee._t == t0 and melee.state == MeleeWieldable.Mode.SWINGING: stood += 1
			if inf.humanoid._hold > 0.0: body += 1
			moved = maxf(moved, (cam.rotation - was).length())
		await seconds(1.0)
		stops[heavy] = [stood, body, rad_to_deg(moved), rad_to_deg((cam.rotation - was).length())]
	check(stops[false][0] >= 2 and stops[true][0] > stops[false][0] and stops[true][0] <= 9 and stops[false][1] >= 1 and stops[true][1] > stops[false][1],
		"on contact weapon and victim stand still: %d and %d frames in a light blow, %d and %d in a heavy one" % [stops[false][0], stops[false][1], stops[true][0], stops[true][1]])
	check(stops[false][2] > 0.25 and stops[true][2] > stops[false][2] and stops[true][2] < 6.0 and stops[true][3] < 0.05,
		"the view goes with it, %.1f and %.1f degrees, and is back where it was (%.2f)" % [stops[false][2], stops[true][2], stops[true][3]])
	var acc := get_node(^"/root/Accessibility")
	var reduced : bool = acc.reduced_motion
	acc.reduced_motion = true
	p.get_node("CombatFeedback").kick(Vector3(5, 5, 5))
	await frames(4)
	check(p.get_node("CombatFeedback")._kick == Vector3.ZERO, "with reduced motion the view stays still")
	acc.reduced_motion = reduced

	# Driven back: by a heavy blow more than by a light one; not off an edge; and its back gives way.
	var way := {}
	for heavy in [false, true]:
		await _rest()
		inf.global_position = SPOT + Vector3(0, -0.9, -1.35)
		await _before(inf.global_position + Vector3(0, 1.1, 0))
		var from := inf.global_position
		melee.start_swing(heavy)
		await wait_until(func(): return melee.state == MeleeWieldable.Mode.IDLE, 2.0)
		await seconds(0.4)
		way[heavy] = Vector2(inf.global_position.x - from.x, inf.global_position.z - from.z).length()
	check(way[false] > 0.05 and way[false] < 0.3 and way[true] > 0.4 and way[true] < 0.9 and inf.humanoid.jolt != null,
		"a light blow drives a walker back %.2f m, a heavy one %.2f m" % [way[false], way[true]])
	var ledge := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	cs.shape = BoxShape3D.new()
	(cs.shape as BoxShape3D).size = Vector3(4, 0.4, 2)
	ledge.add_child(cs)
	get_tree().current_scene.add_child(ledge)
	ledge.global_position = SPOT + Vector3(0, 30, 0)
	inf.global_position = ledge.global_position + Vector3(0, 0.25, -0.5)
	await frames(10)
	inf.knock(Vector3(0, 0, -1), 3.0)
	await frames(40)
	check(inf.global_position.y > ledge.global_position.y and inf.is_on_floor(), "nobody is knocked off an edge (%.2f m above it)" % (inf.global_position.y - ledge.global_position.y))
	# A quick blow of 30 does not throw a walker out of its stride; a shot, a thrown thing or a car of the same strength does.
	var thrown_by := {}
	inf.get_node("StateMachine").process_mode = Node.PROCESS_MODE_INHERIT
	for quick in [true, false]:
		inf.health.set_attribute(1000.0, 1000.0)
		inf.state_machine.transition_to(&"Idle")
		var b := DamageInfo.new(30.0, DamageInfo.Type.BLUNT, p)
		b.quick = quick
		inf.damageable.apply_damage(b)
		thrown_by[quick] = [inf.current_state() == &"Stunned", inf.humanoid.current_action]
		await seconds(0.3)
	check(thrown_by == {true: [false, &"hit"], false: [true, &"stagger"]}, "a quick blow of 30 does not throw a walker out of its stride, anything else of that strength does (%s)" % [thrown_by])
	inf.queue_free()
	ledge.queue_free()

	# A brute: one stagger, then it stands for a while.
	var brute := (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
	brute.settings = load("res://game/characters/infected/variants/brute.tres")
	get_tree().current_scene.add_child(brute)
	brute.global_position = SPOT + Vector3(0, -0.9, -6.0)
	await seconds(0.5)
	var thrown := []
	var looks := []
	for i in 5:
		var info := DamageInfo.new(40.0, DamageInfo.Type.BLUNT, p)
		info.stagger = true
		if brute.current_state() != &"Stunned": brute.state_machine.transition_to(&"Idle")
		brute.damageable.apply_damage(info)
		thrown.append(brute.current_state() == &"Stunned")
		looks.append(brute.humanoid.current_action == &"stagger")
		await seconds(1.0)
	check(thrown[0] and !thrown[1] and !thrown[2] and thrown.slice(3).any(func(x): return x) and looks == thrown, "a brute is thrown out of its stride, and then not for a while (%s)" % [thrown])
	brute.queue_free()

	# Every weapon: a style, and heavy blows worth their while (body blows, a walker of 100).
	var bad := []
	var ways := {}
	for id in ALL:
		var d := (ItemDatabase.get_item(id) as MeleeWeaponItemPD).weapon
		if !MeleeMoves.STYLES.has(d.style):
			bad.append("%s has no style" % id)
			continue
		ways[d.style] = true
		var nl := ceili(100.0 / d.light_damage)
		var nh := ceili(100.0 / d.heavy_damage)
		var tl := nl * d.light_time * MeleeWieldable.CHAIN
		var th := nh * (d.heavy_hold + d.heavy_time * d.heavy_active_end)      # (held down again while the last one comes to rest)
		if th > tl * 1.02 or nh * d.heavy_stamina >= nl * d.light_stamina:
			bad.append("%s: light %.1f s and %.0f breath, heavy %.1f s and %.0f" % [id, tl, nl * d.light_stamina, th, nh * d.heavy_stamina])
	var styles := MeleeMoves.STYLES.keys().filter(func(s): return s != &"fists")      # (test_eft_bare_hands)
	check(bad.is_empty() and ways.size() == styles.size(), "with every weapon heavy blows kill a walker as soon as light ones, for less breath; %d ways to swing (%s)" % [ways.size(), bad])
	# Where the tip goes: no two sorts alike.
	var paths := {}
	for s in styles:
		var m := MeleeMoves.move(MeleeMoves.STYLES[s].light[0])
		paths[s] = [0.0, 0.25, 0.5, 0.75, 1.0].map(func(k): return MeleeMoves.along(m, k) * Vector3(0, 0, -0.6))
	var alike := []
	for a in paths:
		for b in paths:
			if a < b and range(5).map(func(i): return (paths[a][i] as Vector3).distance_to(paths[b][i])).max() < 0.15 and MeleeMoves.STYLES[a].light[0] != MeleeMoves.STYLES[b].light[0]:
				alike.append([a, b])
	check(alike.is_empty() and styles.size() == 6, "no two sorts of weapon go the same way (%s)" % [alike])
