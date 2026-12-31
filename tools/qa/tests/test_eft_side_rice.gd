extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1200
## WP-215: There's Rice (side_rice). The house behind Songshan's fence: thirteen pairs of shoes; eleven at a round table, none of them Hao; one cup left in
## the bin; a trolley with squeaking wheels to the catering truck and home through the gap with three cases; a place on a rice bin; what they tell Lulu. And
## an umbrella with a strip of white tape on its handle.

const REGION := "res://game/world/regions/songshan/songshan_region.tscn"

var mm : Node
var region : SongshanRegion
var s : SmallScenes
var c : SideRice
var h : LinHouse
var p : Node3D


func _to(at: Vector3) -> void:
	p.global_position = at + Vector3(0, 1.0, 0)
	if p is CharacterBody3D:
		(p as CharacterBody3D).velocity = Vector3.ZERO


func _until(ok: Callable, seconds_ := 25.0) -> bool:
	var t0 := Time.get_ticks_msec()
	while !ok.call() and Time.get_ticks_msec() - t0 < seconds_ * 1000.0:
		s.tick(1.0)
		await frames(3)
	return ok.call()


func _use(key: StringName) -> void:
	var b : StaticBody3D = c.offers.get(key)
	check(b != null and is_instance_valid(b) and b.collision_layer != 0, "there is something to use: %s" % key)
	if b:
		b.interact(p.player_interaction_component)
		await frames(4)


func _choose(k: int) -> void:
	var ok := await wait_until(func(): return DialogueBox.current(get_tree()) != null and !DialogueBox.current(get_tree()).choice_texts().is_empty(), 20.0)
	check(ok, "a choice is asked for")
	if ok:
		DialogueBox.current(get_tree()).dialogue.choose(k)


## With the trolley before him, along the way the ground's own map gives him.
func _push_to(to: Vector3) -> bool:
	var map : RID = region.get_world_3d().navigation_map
	c.trolley.take()
	await frames(4)
	var path := NavigationServer3D.map_get_path(map, c.trolley.at(), to, true)
	if path.is_empty() or path[-1].distance_to(to) > 2.0:
		check(false, "there is a way for the trolley (%s to %s: %s)" % [c.trolley.at(), to, path[-1] if path.size() else null])
		return false
	for k in range(1, path.size()):
		var a := path[k - 1]
		var b := path[k]
		var n := maxi(int(a.distance_to(b) / 0.35), 1)
		for i in n:
			var at := a.lerp(b, float(i + 1) / n)
			p.global_position = Vector3(at.x, at.y + 1.0, at.z)
			if a.distance_to(b) > 0.2:
				p.global_rotation.y = atan2(-(b.x - a.x), -(b.z - a.z))
			(p as CharacterBody3D).velocity = (b - a).normalized() * 2.0
			await get_tree().physics_frame
	for i in 20:
		await get_tree().physics_frame
	return c.trolley.at().distance_to(p.global_position) < 2.6


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	CogitoSceneManager.start_new_game(REGION)
	await wait_until(func(): return get_tree().get_first_node_in_group(&"songshan_region") != null and StoryKit.player(get_tree()) != null, 120.0)
	region = get_tree().get_first_node_in_group(&"songshan_region") as SongshanRegion
	check(region != null and region.small != null and region.lin != null, "Songshan loads, with the house behind the fence")
	if region == null or region.small == null:
		return
	await wait_until(func(): return region.navigation.navigation_mesh != null and region.navigation.navigation_mesh.get_polygon_count() > 0, 200.0)
	await frames(30)
	mm = get_node("/root/MissionManager")
	p = StoryKit.player(get_tree())
	s = region.small
	h = region.lin
	c = s.stories.story(&"side_rice") as SideRice
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
	var d := get_tree().get_first_node_in_group(&"act4_songshan") as Act4Songshan
	if d.wrecks.is_empty():
		d.region = region   # (as once act 3 is over: act 4's own flags are not set here)
		d._place()
	var way := Vector3((LinHouse.DOOR.x + LinHouse.DOOR.y) * 0.5, 0.0, 31.5)
	_to(way)
	s.tick(1.0)
	await frames(4)
	check(!mm.is_active(&"side_rice") and c.others.is_empty() and !h.steam.emitting, "nothing cooks there before Hao is found")
	mm.set_flag("a4_hao_found", true)
	c.sync()
	s.tick(1.0)
	await frames(6)
	check(c.others.size() == 10 and c.guest != null and c.hao != null and c.grandma != null and h.steam.emitting, "steam from a kitchen window; eleven at the table, Grandma Lin, Hao")
	# The way in.
	var map : RID = region.get_world_3d().navigation_map
	var path := NavigationServer3D.map_get_path(map, Vector3(151.7, 0.0, 22.0), h.kitchen.at(3.0, 2.6), true)
	check(!path.is_empty() and path[-1].distance_to(h.kitchen.at(3.0, 2.6)) < 1.2, "from the airfield through the gap, the lane, the hall, the room to the kitchen (%s)" % [path[-1] if path.size() else null])
	# --- Shoes off ---
	_to(h.hall.at(2.1, 1.6, 0.05))
	var ok := await _until(func(): return mm.get_flag("side_rice_shoes", false))
	check(ok and mm.is_active(&"side_rice") and s.spoken.slice(-2) == ["side_rice.01", "side_rice.02"] and c.shown.has(&"shoes"), "thirteen pairs of shoes (%s)" % [s.spoken.slice(-2)])
	var hungry = p.get_attribute("hunger")
	hungry.value_current = 30.0
	_to(h.room.at(1.4, 2.0, 0.05))
	ok = await _until(func(): return mm.get_flag("side_rice_home", false))
	check(ok and s.spoken.slice(-4) == ["side_rice.03", "side_rice.04", "side_rice.05", "side_rice.06"] and hungry.value_current > 40.0, "a bowl in his hands before he can explain (%s)" % [s.spoken.slice(-4)])
	# --- That's mine ---
	await frames(6)
	await _use(&"umbrella")
	ok = await _until(func(): return mm.get_flag("side_umbrella_back", false))
	check(ok and s.spoken.slice(-3) == ["side_umbrella.02", "side_umbrella.03", "side_umbrella.04"] and !c.offers.has(&"umbrella"), "nine umbrellas, and his (%s)" % [s.spoken.slice(-3)])
	# --- One cup ---
	_to(h.kitchen.at(3.2, 2.4, 0.05))
	ok = await _until(func(): return mm.get_flag("side_rice_empty", false))
	await frames(6)
	check(ok and s.spoken.slice(-5) == ["side_rice.07", "side_rice.08", "side_rice.09", "side_rice.10", "side_rice.11"] and c.hao.mode == &"Follow" and c.trolley.handle != null, "one cup left; Hao comes along (%s)" % [s.spoken.slice(-5)])
	# --- The trolley ---
	var truck := c._truck()
	check(truck != null and truck == d.wrecks[Act4Songshan.CATERING], "the catering truck is the one he sat in")
	var stand := truck.global_position + Vector3(0, -truck.global_position.y, 6.4)
	var heard := [0]
	var hears := func(e): heard[0] += int(e.position.distance_to(c.trolley.at()) < 3.0)
	NoiseSystem.noise_emitted.connect(hears)
	ok = await _push_to(stand)
	check(ok and c.trolley.pushing and !p.CAN_SPRINT, "the trolley goes before him, at a walk, as far as the truck (%s)" % c.trolley.at())
	check(heard[0] > 2, "the dead can hear its wheels (%d)" % heard[0])
	NoiseSystem.noise_emitted.disconnect(hears)
	check(!c.offers.has(&"case"), "no case while his hands are on it")
	c.trolley.leave()
	await frames(6)
	check(p.CAN_SPRINT and mm.get_flag("side_rice_trolley") is Array, "let go of, it stands where it stands")
	for k in 3:
		await _use(&"case")
		check(c.case_.carried(), "case %d in his arms" % (k + 1))
		await _use(&"load")
	check(c.cases() == 3 and c.shown.has(&"load_2") and !c.offers.has(&"case") and !c.case_.carried(), "three cases on the trolley")
	ok = await _push_to(Vector3(LinHouse.DOOR.x - 1.0, 0.0, 31.6))
	check(ok, "home through the gap (%s)" % c.trolley.at())
	# --- Nine vegetarian ---
	s.tick(1.0)
	await _choose(0)
	ok = await _until(func(): return mm.get_flag("side_rice_done", false))
	await frames(10)
	check(ok and s.spoken.slice(-3) == ["side_rice.12", "side_rice.13", "side_rice.14"] and mm.get_flag("side_rice_open", false) and mm.is_completed(&"side_rice"), "the truth: the door's unlocked, and there's chicken (%s)" % [s.spoken.slice(-3)])
	check(!c.trolley.pushing and p.CAN_SPRINT and h.in_room(p.global_position) and c.hao.humanoid.pose == &"sit" and c.hao.global_position.distance_to(LinHouse.TABLE) < 1.6 and c.shown.has(&"table_2") and c.came.size() == 5, "a place for Hao on a rice bin; a second table in the lane (%s, %s, %s, %.2f m, %s)" % [c.trolley.pushing, p.global_position, c.hao.humanoid.pose, c.hao.global_position.distance_to(LinHouse.TABLE), c.shown.keys()])
	# Nobody sits in anybody's lap.
	var tight := []
	var all : Array = c.others + [c.guest, c.hao]
	for i in all.size():
		for j in range(i + 1, all.size()):
			if all[i].global_position.distance_to(all[j].global_position) < 0.45:
				tight.append([all[i].name, all[j].name])
	check(tight.is_empty(), "twelve shoulder to shoulder, not one on another (%s)" % [tight])
	# He leaves; nobody is kept there, and all are back when he comes home.
	_to(Vector3(0.0, 0.0, -20.0))
	s.tick(1.0)
	await frames(6)
	check(c.others.is_empty() and c.grandma == null, "from the far side of the field there is nobody to see")
	_to(way)
	s.tick(1.0)
	await frames(6)
	check(c.others.size() == 10 and c.hao != null and c.hao.humanoid.pose == &"sit", "and everybody is at the table when he comes back")
