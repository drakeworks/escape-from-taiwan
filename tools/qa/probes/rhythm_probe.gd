extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 6000
## Exploration (WP-250): the rhythm of the streets. A robot with a bat walks a route over the walkable ground, fights who comes, rests when nobody is near, and everything that
## happens to it is written down: when somebody came after it, how many, from how many sides, how long it lasted, what it cost, how long it was quiet after.
##   ROUTE=taipei_a [MINUTES=6] [HEALTH=real] <godot> --headless --audio-driver Dummy --fixed-fps 60 --path . res://tools/qa/test_runner.tscn -- res://tools/qa/probes/rhythm_probe.gd
const ROUTES := {
	"taipei_a": ["taipei", [Vector3(-18, 1, 140), Vector3(-150, 1, 62), Vector3(-400, 1, 60), Vector3(-640, 1, 0)]],
	"taipei_b": ["taipei", [Vector3(-18, 1, 140), Vector3(60, 1, 66), Vector3(84, 1, -40), Vector3(60, 1, 66), Vector3(-90, 1, 66), Vector3(-205, 1, 75), Vector3(-205, 1, 185)]],
	"taipei_c": ["taipei", [Vector3(-640, 1, 0), Vector3(-634, 1, 150), Vector3(-640, 1, 0), Vector3(-400, 1, 60), Vector3(-150, 1, 62)]],
	"new_taipei": ["new_taipei", [Vector3(-20, 1, 0), Vector3(-150, 1, 0), Vector3(-152, 1, -110), Vector3(-372, 1, 30), Vector3(-150, 1, 0)]],
	"tamsui": ["tamsui", [Vector3(150, 1, 0), Vector3(-100, 1, 0), Vector3(-6, 1, 39), Vector3(-190, 1, -34), Vector3(150, 1, 0)]],
	"keelung": ["keelung", [Vector3(-60, 1, 0), Vector3(30, 1, -20), Vector3(100, 1, -200), Vector3(30, 1, -20), Vector3(60, 1, 110)]],
	"songshan": ["songshan", [Vector3(0, 1, 56), Vector3(-66, 1, 14), Vector3(0, 1, -54), Vector3(155, 1, -40), Vector3(0, 1, 56)]]}
var p : EFTPlayer
var pop : PopulationManager
var clock := 0.0
func _physics_process(d: float) -> void: clock += d

func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	EFTSave.autosave_on_region_change = false
	PopulationManager.default_auto_spawn = true
	var r : Array = ROUTES[OS.get_environment("ROUTE")]
	for f in ["a1_fever_done", "a1_done"] + Array(OS.get_environment("FLAGS").split(",", false)): MissionManager.set_flag(f, true)
	CogitoSceneManager.start_new_game(RegionManager.get_definition(StringName(r[0])).scene_path)
	var t0 := Time.get_ticks_msec()
	while !(get_tree().current_scene != null and RegionManager.current_id == StringName(r[0]) and find_player() != null and !CogitoSceneManager.is_loading) and Time.get_ticks_msec() - t0 < 90000:
		OS.delay_msec(16); await get_tree().process_frame
	StreetDirector.auto_run = true
	for f in ["a1_fever_done", "a1_done"] + Array(OS.get_environment("FLAGS").split(",", false)): MissionManager.set_flag(f, true)      # (a new game has cleared them)
	await frames(60)
	p = find_player() as EFTPlayer
	pop = PopulationManager.find(get_tree())
	for n in ["SurvivalNeeds", "Infection", "Fatigue"]: p.get_node(n).enabled = false
	var map := p.get_world_3d().navigation_map
	var at : Vector3 = r[1][0]
	place_player(p, NavigationServer3D.map_get_closest_point(map, at) + Vector3(0, 1.0, 0), r[1][1]); await seconds(2.0)
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"baseball_bat", 1))
	for i in p.inventory_data.inventory_slots.size():
		var s = p.inventory_data.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == &"baseball_bat": p.inventory_data.use_slot_data(i); break
	await frames(60)
	var w : Node = null
	for c in p.get_node("Neck/Head/Wieldables").get_children():
		if c.visible and c.get("item"): w = c
	var hp := p.get_attribute("health")
	hp.set_attribute(100.0, 100.0)
	var start := clock
	var until := clock + 60.0 * maxf(OS.get_environment("MINUTES").to_float(), 6.0)
	var goal := 1
	var path := PackedVector3Array(); var k := 0; var planned := -10.0
	var was := p.global_position; var stuck := 0.0; var hops := 0; var walked := 0.0; var gone := p.global_position
	var fights := []; var cur := {}; var calm_since := clock; var heard := []; var died := 0; var lost := 0.0; var hp_was := 100.0; var alive_most := 0; var off_nav := 0; var checks := 0
	var dir := p.get_node_or_null("StreetDirector")
	if dir: dir.happened.connect(func(what, n): heard.append("%s%d@%.0f" % [what, n, clock - start]))
	var held := 0
	while clock < until and goal < r[1].size():
		await get_tree().physics_frame
		var near : Infected = null; var after := 0; var bears := []
		for inf in pop.managed:
			if !is_instance_valid(inf) or inf.is_dead or !inf.is_inside_tree(): continue
			var d : float = inf.global_position.distance_to(p.global_position)
			if d > 30.0 or !(inf.current_state() in [&"Chase", &"Attack", &"Stunned"]) or absf(inf.global_position.y - p.global_position.y) > 4.0: continue
			after += 1
			bears.append(atan2(inf.global_position.x - p.global_position.x, inf.global_position.z - p.global_position.z))
			if near == null or d < near.global_position.distance_to(p.global_position): near = inf
		if Engine.get_physics_frames() % 30 == 0: alive_most = maxi(alive_most, pop.alive_total)
		var h : float = hp.value_current
		if h < hp_was: lost += hp_was - h
		if h < 25.0: died += 1; h = 100.0; hp.set_attribute(100.0, 100.0)
		hp_was = h
		if after > 0:
			if cur.is_empty(): cur = {"at": clock - start, "quiet": clock - calm_since, "most": 0, "sides": 1, "hp": lost}
			cur.most = maxi(cur.most, after); cur["last"] = clock
			if !cur.has("who"): cur["who"] = "%s of %s, %.0f m off" % [near.infected_settings().variant_id, near.get_meta(&"spawn_zone", &"-"), near.global_position.distance_to(p.global_position)]
			if clock - start - float(cur.at) > 25.0 and !cur.has("long"):
				cur["long"] = true
				var eye : Vector3 = p.global_position + Vector3(0, 0.6, 0)
				var between = p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(eye, near.global_position + Vector3(0, 1.2, 0), 1, [p.get_rid()]))
				print("PROBE   he cannot get at him: %s in zone %s at %s, he at %s, %s, sees him %s, held %d, between them: %s, goes to %s, over %s" % [near.infected_settings().variant_id, near.get_meta(&"spawn_zone", &"-"), near.global_position.snapped(Vector3.ONE * 0.1), p.global_position.snapped(Vector3.ONE * 0.1), near.current_state(), near.perception.can_see_target, near.times_held, between.collider.get_path() if !between.is_empty() else "nothing", near.nav_agent.target_position.snapped(Vector3.ONE * 0.1), near._over])
			var spread := 0.0
			for a in bears:
				for b in bears: spread = maxf(spread, absf(wrapf(a - b, -PI, PI)))
			if spread > deg_to_rad(70.0): cur.sides = 2
		elif !cur.is_empty() and clock - float(cur.last) > 3.0:
			cur["secs"] = float(cur.last) - start - float(cur.at); cur["cost"] = lost - float(cur.hp); fights.append(cur); cur = {}; calm_since = clock - 3.0
		if near and w:
			var to := near.global_position - p.global_position
			p.look_at(Vector3(near.global_position.x, p.global_position.y, near.global_position.z))
			var d := Vector2(to.x, to.z).length()
			if d < 9.0:
				release("forward")
				var st : float = p.get_attribute("stamina").value_current
				if st < w.def.light_stamina and d < 2.6: Input.action_press("back")
				else: Input.action_release("back")
				if w.state == 0 and d < w.def.reach and st >= w.def.light_stamina: press("action_primary"); held = 0
				elif w.state == 1: release("action_primary")
				was = p.global_position; stuck = 0.0
				continue
		Input.action_release("back"); release("action_primary")
		if after == 0 and h < 100.0 and Engine.get_physics_frames() % 60 == 0: hp.add(1.0)
		if clock - planned > 1.0 or k >= path.size():
			var over : PackedVector3Array = AIAgent.way_over.call(p.global_position, r[1][goal]) if AIAgent.way_over.is_valid() else PackedVector3Array()
			path = NavigationServer3D.map_get_path(map, p.global_position, r[1][goal] if over.is_empty() else over[0], true); k = 1; planned = clock
			if !over.is_empty(): path.append(over[1]); path.append(over[1] + (over[1] - over[0]).normalized() * 1.5)
			checks += 1
			if NavigationServer3D.map_get_closest_point(map, p.global_position).distance_to(p.global_position) > 2.5: off_nav += 1
		while k < path.size() and Vector2(path[k].x - p.global_position.x, path[k].z - p.global_position.z).length() < 0.8: k += 1
		var to_goal := Vector2(r[1][goal].x - p.global_position.x, r[1][goal].z - p.global_position.z).length()
		if to_goal < 4.0: goal += 1; planned = -10.0; continue
		var aim : Vector3 = path[k] if k < path.size() else r[1][goal]
		p.look_at(Vector3(aim.x, p.global_position.y, aim.z)); press("forward")
		walked += Vector2(p.global_position.x - gone.x, p.global_position.z - gone.z).length(); gone = p.global_position
		stuck += 1.0 / 60.0
		if stuck > 1.0:
			if p.global_position.distance_to(was) < 0.8:
				hops += 1
				p.global_position += (Vector3(aim.x, p.global_position.y, aim.z) - p.global_position).normalized() * 2.5 + Vector3(0, 0.5, 0)
			was = p.global_position; stuck = 0.0
	release("forward")
	if !cur.is_empty(): cur["secs"] = clock - start - float(cur.at); cur["cost"] = lost - float(cur.hp); fights.append(cur)
	var t := clock - start
	print("PROBE rhythm %s: %.0f s, %.0f m walked, goal %d of %d, hops %d, off the walkable ground %d of %d looks, alive at most %d of %d" % [OS.get_environment("ROUTE"), t, walked, goal, r[1].size() - 1, hops, off_nav, checks, alive_most, pop.global_budget])
	for f in fights: print("PROBE   at %4.0f s after %3.0f s of quiet: %d after him from %d side%s, %.0f s, cost %.0f health (%s)" % [f.at, f.quiet, f.most, f.sides, "s" if f.sides > 1 else "", f.secs, f.cost, f.who])
	var q := fights.map(func(f): return f.quiet); q.append(clock - calm_since if cur.is_empty() else 0.0); q.sort()
	print("PROBE   %d encounters, one every %.0f s; quiet stretches %s; health lost %.0f, down %d times; director %s" % [fights.size(), t / maxi(fights.size(), 1), q.map(func(x): return roundi(x)), lost, died, heard])
	check(true, "done")
