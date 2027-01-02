extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 6000
## Exploration (not a test): how wide and bare a region is (WP-253). On a grid over the ground one can walk on: how far is the nearest thing that stands
## there, and at night the nearest lamp that burns? Prints the widest empty circles, none inside another.
##   REGION=taipei <godot> --headless --audio-driver Dummy --fixed-fps 60 --path . res://tools/qa/test_runner.tscn -- res://tools/qa/probes/empty_probe.gd
## Only places he can walk to from where he arrives are named. GRID=6 (m), TOP=16, BOX=x0,z0,x1,z1 (only there), START=x,y,z (walk from there instead).
const STEPS := [4.0, 6.0, 8.0, 10.0, 12.0, 14.0, 16.0, 18.0, 20.0, 23.0, 26.0, 30.0, 35.0, 40.0, 50.0, 60.0]


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	StreetDirector.auto_run = false
	var id := OS.get_environment("REGION")
	CogitoSceneManager.start_new_game(RegionManager.get_definition(StringName(id)).scene_path)
	await _ready_by_clock(func(): return get_tree().current_scene != null and RegionManager.current_id == StringName(id) and find_player() != null and !CogitoSceneManager.is_loading)
	await _ready_by_clock(func(): return get_tree().current_scene.find_children("*", "NavigationAutoBaker", true, false).all(func(b): return b.is_baked))
	await seconds(4.0)
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	env.set_time_of_day(23.5)
	await seconds(2.0)
	var p := find_player()
	var space := p.get_world_3d().direct_space_state
	var map := p.get_world_3d().navigation_map
	var box := Rect2()
	for r: NavigationRegion3D in get_tree().root.find_children("*", "NavigationRegion3D", true, false):
		if r.navigation_mesh == null or !r.enabled: continue
		for v in r.navigation_mesh.get_vertices():
			var g := r.global_transform * v
			if absf(g.y) < 8.0:
				box = Rect2(g.x, g.z, 0, 0) if box.size == Vector2.ZERO and box.position == Vector2.ZERO else box.expand(Vector2(g.x, g.z))
	var b := OS.get_environment("BOX").split_floats(",", false)
	if b.size() == 4: box = Rect2(b[0], b[1], b[2] - b[0], b[3] - b[1])
	var lamps : Array[Vector3] = []
	for l: Light3D in get_tree().root.find_children("*", "Light3D", true, false):
		if !(l is DirectionalLight3D) and l.is_visible_in_tree() and l.light_energy > 0.05 and absf(l.global_position.y) < 30.0 and !p.is_ancestor_of(l): lamps.append(l.global_position)
	var grid := maxf(OS.get_environment("GRID").to_float(), 0.0)
	if grid == 0.0: grid = 6.0
	var q := PhysicsShapeQueryParameters3D.new()
	var cyl := CylinderShape3D.new()
	cyl.height = 1.0
	q.shape = cyl
	q.collision_mask = 1
	q.exclude = [(p as CollisionObject3D).get_rid()]
	var found := []
	var n := 0
	var sum := 0.0
	var wide := 0
	var dark := 0
	var x := box.position.x
	while x < box.end.x:
		var z := box.position.y
		while z < box.end.y:
			var at := NavigationServer3D.map_get_closest_point(map, Vector3(x, 0.3, z))
			if Vector2(at.x - x, at.z - z).length() < 1.0 and at.y > -3.0 and at.y < 8.0:
				n += 1
				var far := 60.0
				for r in STEPS:
					cyl.radius = r
					q.transform = Transform3D(Basis(), at + Vector3(0, 1.15, 0))
					if !space.intersect_shape(q, 1).is_empty():
						far = r
						break
				var lamp := 999.0
				for l in lamps: lamp = minf(lamp, Vector2(l.x - at.x, l.z - at.z).length())
				sum += far
				if far >= 20.0: wide += 1
				if lamp > 40.0: dark += 1
				found.append([far, at, lamp])
			z += grid
		x += grid
	found.sort_custom(func(a, c): return a[0] > c[0])
	print("PROBE empty %s: %d places on a %.0f m grid in %s, nearest thing %.1f m off on average; %d %% have nothing within 20 m; %d %% no lamp within 40 m at night (%d lamps burn)" % [id, n, grid, box, sum / maxf(n, 1), 100 * wide / maxi(n, 1), 100 * dark / maxi(n, 1), lamps.size()])
	var kept := []
	var s := OS.get_environment("START").split_floats(",", false)
	var start := Vector3(s[0], s[1], s[2]) if s.size() == 3 else p.global_position
	for f in found:
		var way := NavigationServer3D.map_get_path(map, start, f[1], true)
		if way.is_empty() or way[way.size() - 1].distance_to(f[1]) > 3.0: continue      # (nobody gets there: inside a block of houses)
		if kept.all(func(k): return Vector2(k[1].x - f[1].x, k[1].z - f[1].z).length() > maxf(k[0], 24.0)):
			kept.append(f)
			print("PROBE empty %s   %.0f m round (%.0f, %.1f, %.0f), nearest lamp at night %.0f m" % [id, f[0], f[1].x, f[1].y, f[1].z, f[2]])
		if kept.size() >= maxi(OS.get_environment("TOP").to_int(), 16): break
	check(true, "probe done")


func _ready_by_clock(c: Callable) -> void:
	var t := Time.get_ticks_msec()
	while !c.call() and Time.get_ticks_msec() - t < 90000:
		OS.delay_msec(16)
		await get_tree().process_frame
	print("PROBE loaded in %.1f s" % ((Time.get_ticks_msec() - t) / 1000.0))
