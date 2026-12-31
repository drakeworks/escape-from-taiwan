extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1200
## WP-215: the small local things in the north (LocalNorth). Zhen's umbrella: folded in somebody's hand in Keelung's queue; from behind, in the rain, along
## Tamsui's promenade and round a corner; never within reach, and nowhere once he has it back. A green bag on the terminal's generator and one in Amy's plane.

var mm : Node
var s : SmallScenes
var c : LocalNorth
var p : Node3D


func _load(name_: String, group: StringName, flags := []) -> Node3D:
	CogitoSceneManager.start_new_game("res://game/world/regions/%s.tscn" % name_)
	await seconds(1.0)
	await wait_until(func(): return get_tree().get_first_node_in_group(group) != null and StoryKit.player(get_tree()) != null, 120.0)
	var region := get_tree().get_first_node_in_group(group) as Node3D
	await wait_until(func(): return region.navigation.navigation_mesh != null and region.navigation.navigation_mesh.get_polygon_count() > 0, 200.0)
	mm = get_node("/root/MissionManager")
	for f in flags:
		mm.set_flag(f, true)
	await frames(30)
	p = StoryKit.player(get_tree())
	s = region.small
	c = s.stories.story(&"local_north") as LocalNorth
	return region


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	# --- Keelung ---
	var region := await _load("keelung/keelung_region", &"keelung_region", ["a1_done", "a2_done", "a3_road_seen", "a3_road_harbour", "a3_road_done", "a3_keelung_reached"])
	var d := get_tree().get_first_node_in_group(&"act3_keelung") as Act3Keelung
	if d.line == null:
		d.region = region as KeelungRegion
		var l := BlueLine.new()
		d.line = l
		l.setup(d)
	s.tick(1.0)
	await frames(4)
	check(!is_instance_valid(c.held), "nobody has it while it is in the FamiWay's stand")
	mm.set_flag("side_umbrella_gone", true)
	s.tick(1.0)
	await frames(4)
	check(is_instance_valid(c.held) and d.line.long_line[LocalNorth.SOMEBODY].is_ancestor_of(c.held), "folded, in somebody's hand, in the queue")
	mm.set_flag("side_umbrella_back", true)
	s.tick(1.0)
	await frames(4)
	check(!is_instance_valid(c.held), "nobody has it once he has it back")
	# --- Tamsui ---
	region = await _load("tamsui/tamsui_region", &"tamsui_region", ["a1_done", "a2_done", "side_umbrella_gone"])
	p.global_position = Vector3(92.0, 1.0, 37.0)
	p.global_rotation.y = PI * 1.5 + PI   # away from it
	var w := Weather.find(get_tree())
	w.rain = 0.0
	s.tick(1.0)
	await frames(4)
	check(!is_instance_valid(c.walker), "not in the dry")
	w.rain = 1.0
	c._again = 0.0
	p.global_rotation.y = -PI * 0.5   # he looks east
	await frames(6)
	c.tick(0.5)
	check(is_instance_valid(c.walker) and c.walker.global_position.distance_to(p.global_position) > 14.0, "in the rain somebody goes along the promenade, behind his back")
	if !is_instance_valid(c.walker):
		return
	p.global_rotation.y = PI * 0.5   # and turns round
	var v := c.walker
	var before := v.global_position.distance_to(p.global_position)
	Engine.time_scale = 5.0
	for i in 40:
		await seconds(0.25)
		c.tick(0.25)
	check(is_instance_valid(v) and v.global_position.distance_to(p.global_position) > before + 5.0 and mm.get_flag("side_umbrella_seen_2", false), "seen from behind, going away (%.0f m, then %.0f)" % [before, v.global_position.distance_to(p.global_position) if is_instance_valid(v) else -1.0])
	var last := v.global_position if is_instance_valid(v) else Vector3.ZERO
	var t0 := Time.get_ticks_msec()
	while is_instance_valid(v) and Time.get_ticks_msec() - t0 < 60000:
		last = v.global_position
		await frames(5)
	Engine.time_scale = 1.0
	check(!is_instance_valid(v) and last.distance_to(LocalNorth.CORNER[1]) < 3.0, "round the corner of the old street, and gone (%s)" % last)
	c._again = 0.0
	p.global_rotation.y = -PI * 0.5
	c.tick(0.5)
	check(!is_instance_valid(c.walker), "once")
	# --- Songshan ---
	region = await _load("songshan/songshan_region", &"songshan_region", ["a1_done", "a2_done"])
	s.tick(1.0)
	c.sync()
	await frames(4)
	check(is_instance_valid(c.bag) and region.plane.is_ancestor_of(c.bag) and c.bag.global_position.distance_to(SongshanRegion.PLANE) < 3.0, "a green bag in Amy's plane")
