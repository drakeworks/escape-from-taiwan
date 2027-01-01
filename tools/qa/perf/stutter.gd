extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1500
## Stutter while playing (WP-240): every frame that takes far longer than its neighbours, while Zhen runs and drives through the city, goes into places, and does
## things for the first time (the first shot, fire, blast, power, crowd). frame_times.gd measures standing still; this measures what one feels.
##   PARTS=run,drive,places,firsts,crowd [TWICE=1] tools/qa/visual/drawn.sh 2560x1600 <godot> --path . res://tools/qa/test_runner.tscn -- res://tools/qa/perf/stutter.gd
## A line for each part: frames, median, worst, and how many took longer than 33, 50 and 100 ms; then the long ones: when, where, how long, on the main thread.
const RUN := [Vector3(-40, 1.2, 165), Vector3(-40, 1.2, 100), Vector3(-120, 1.2, 92), Vector3(-230, 1.2, 92), Vector3(-230, 1.2, 0)]
const DRIVE := [Vector3(-230, 1.2, 0), Vector3(-230, 1.2, -200), Vector3(-450, 1.2, -200), Vector3(-660, 1.2, -10), Vector3(-450, 1.2, 100), Vector3(0, 1.2, 100), Vector3(300, 1.2, 100)]
const PLACES := {"street": Vector3(-40, 1.2, 150), "hospital": Vector3(-149, 1.0, 218), "market": Vector3(-660, 1.0, -10), "tower lobby": Vector3(0, 1.4, 20), "tower top": Vector3(0, 393.2, -30), "street again": Vector3(-40, 1.2, 150)}

var p : EFTPlayer
var pop : PopulationManager
var _rec := []                 # [ms, label, position]
var _label := ""
var _last := 0
var _on := false


func _process(_d: float) -> void:
	var now := Time.get_ticks_usec()
	if _on and p:
		_rec.append([(now - _last) / 1000.0, _label, p.global_position, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0])
	_last = now


func _begin(label: String) -> void:
	_label = label
	_rec.clear()
	_on = true


func _end() -> void:
	_on = false
	var t := _rec.map(func(r): return r[0])
	if t.is_empty():
		return
	var s := t.duplicate()
	s.sort()
	print("ST %-22s %5d frames  median %5.1f  worst %6.1f ms | over 33: %d, 50: %d, 100: %d" % [_label, s.size(), s[s.size() / 2], s[-1],
		t.filter(func(x): return x > 33.0).size(), t.filter(func(x): return x > 50.0).size(), t.filter(func(x): return x > 100.0).size()])
	var limit := maxf(33.0, float(s[s.size() / 2]) * 1.8)
	var shown := 0
	for i in _rec.size():
		if t[i] > limit and shown < 14:
			shown += 1
			print("     frame %4d  %6.1f ms  at %s  (script %.1f, physics %.1f)" % [i, t[i], _rec[i][2].round(), _rec[mini(i + 1, _rec.size() - 1)][3], _rec[mini(i + 1, _rec.size() - 1)][4]])


## Moves him along [param pts] at [param v] m/s, looking where he goes: the streaming, lamps and crowds do what they do in play.
func _go(pts: Array, v: float, label: String) -> void:
	p.global_position = pts[0]
	await seconds(4.0)
	_begin(label)
	var last := Time.get_ticks_usec()
	for k in range(1, pts.size()):
		while p.global_position.distance_to(pts[k]) > 0.5:
			await get_tree().process_frame
			var now := Time.get_ticks_usec()
			var d := minf((now - last) / 1e6, 0.1)
			last = now
			var to : Vector3 = pts[k] - p.global_position
			p.rotation.y = lerp_angle(p.rotation.y, atan2(-to.x, -to.z), minf(d * 3.0, 1.0))
			p.global_position += to.normalized() * minf(v * d, to.length())
	_end()


func _once(label: String, what: Callable, sec := 2.0) -> void:
	await seconds(0.7)
	_begin(label)
	await frames(3)
	await what.call()
	await seconds(sec)
	_end()


func _firsts(tag: String) -> void:
	p.global_position = PLACES.street
	p.rotation.y = 0.0
	await seconds(3.0)
	p.set_physics_process(true)
	var at : Vector3 = p.global_position + Vector3(0, -1.0, -7.0)
	var th := p.get_node("Throwing")
	for id in [&"glass_bottle", &"kaoliang_cocktail", &"firecracker_string", &"butane_canister"]:
		p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(id, 1))
		await _once("%s throw %s" % [tag, id], func():
			th.select(id)
			th.begin_aim()
			await frames(20)
			th.release())
	await _once(tag + " gas canister blast", func():
		for c in get_tree().get_nodes_in_group(&"butane_prop"):
			c.explode())
	for id in [&"police_pistol", &"police_shotgun", &"baseball_bat"]:
		p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(id, 1))
		var i := p.inventory_data.inventory_slots.size() - 1
		while i >= 0 and !(p.inventory_data.inventory_slots[i] and EFTItemData.of(p.inventory_data.inventory_slots[i].inventory_item).id == id):
			i -= 1
		var it = p.inventory_data.inventory_slots[i].inventory_item
		if it is RangedWeaponItemPD:
			it.charge_current = 5.0
		await _once("%s take out %s" % [tag, id], func(): p.inventory_data.use_slot_data(i))
		var inf := pop.spawn_at(at + Vector3(0, 0.2, 5.2 if id == &"baseball_bat" else 0.0))
		await _once("%s use %s" % [tag, id], func():
			for w in p.get_node("Neck/Head/Wieldables").get_children():
				if w.visible and w.has_method("fire"):
					w.fire()
				elif w.visible and w.has_method("start_swing") and w.def:
					w.start_swing(false))
		p.inventory_data.use_slot_data(i)
		await seconds(0.6)
		p.inventory_data.inventory_slots[i] = null
		if is_instance_valid(inf):
			pop.kill_all()
	var caster := p.get_node("PowerCaster") as PowerCaster
	for id in [&"divine_slipper", &"beehive_blast", &"tapioca_vortex", &"uncle_rage", &"brute_shove", &"hive_sense", &"lure_scream", &"regenerate"]:
		caster.unlock(id)
		caster.equipped = id
		p.get_attribute("serum").set_attribute(100.0, 100.0)
		await _once("%s power %s" % [tag, id], func(): caster.cast(), 5.0)
	p.set_physics_process(false)


func run() -> void:
	preload("res://tools/qa/visual/hands_off.gd").if_asked(get_tree())
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	StorySequence.fast = true
	CogitoSceneManager.start_new_game("res://game/world/regions/taipei/taipei_region.tscn")
	await wait_for_scene("TaipeiRegion", 120.0)
	await seconds(6.0)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	get_viewport().scaling_3d_scale = 0.5
	GraphicsQuality.set_level(&"medium", false)
	p = find_player() as EFTPlayer
	pop = PopulationManager.find(get_tree())
	for n in ["SurvivalNeeds", "Infection", "Fatigue", "StatusEffects"]:
		p.get_node(n).enabled = false
	get_tree().get_first_node_in_group(&"environment_controller").set_time_of_day(14.0)
	p.set_physics_process(false)
	await seconds(3.0)
	var parts := (OS.get_environment("PARTS") if OS.has_environment("PARTS") else "run,drive,places,firsts,crowd").split(",")
	for round_ in (2 if OS.has_environment("TWICE") else 1):
		var tag := "1st" if round_ == 0 else "2nd"
		if "run" in parts:
			await _go(RUN, 6.5, tag + " run")
		if "drive" in parts:
			await _go(DRIVE, 16.0, tag + " drive")
		if "places" in parts:
			for k in PLACES:
				await _once("%s into %s" % [tag, k], func(): p.global_position = PLACES[k], 4.0)
		if "firsts" in parts:
			pop.auto_spawn = false
			await _firsts(tag)
		if "crowd" in parts:
			pop.auto_spawn = false
			p.global_position = PLACES.street
			await seconds(3.0)
			for many in [10, 20, 40]:
				pop.kill_all()
				await seconds(2.0)
				_begin("%s crowd of %d comes" % [tag, many])
				for k in many:
					var inf := pop.spawn_at(NavigationServer3D.map_get_closest_point(p.get_world_3d().navigation_map, p.global_position + Vector3(-3.0 + 2.0 * (k % 4), 0, -8.0 - 2.5 * (k / 4))))
					if inf:
						inf.perception.target = p
						inf.perception.last_known_position = p.global_position
						inf.perception.has_last_known = true
						inf._go(&"Chase")
					if k % 2 == 1:
						await get_tree().process_frame
				await seconds(6.0)
				_end()
			pop.kill_all()
	check(true, "measured")
