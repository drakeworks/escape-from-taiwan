extends Node
## WP-193 stage 2: the shot grid. The same systematic views of every region on every run, so a checkpoint's
## images compare one by one with the last (tools/qa/visual/image_checks.py flags faults and changes).
##   VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json xvfb-run -a -s "-screen 0 1280x720x24" \
##     godot --path . --resolution 1280x720 res://tools/qa/visual/shot_grid.tscn -- <out_dir> \
##     [--only <region>[,<region>]] [--quick] [--res 640x360] [--no-interiors] [--no-grid] [--max <n>]
## Views, per region:
## - grid: eye points every SPACING m over the region's map_rect (RegionDefinition), snapped to walkable ground with
##   rays down (not on a roof, not under one, not against a wall; a point that fails is nudged, then dropped), at a
##   person's height, four headings (n e s w), slightly down;
## - raised: RAISED points (the grid points with the most around them) 8 m up, four headings, looking down;
## - interiors: every StoreInstance (two views each) and the curated rooms below (INTERIORS), one view each.
## Conditions: noon (12:00, clear) for every view; night (21:00, clear) and rain (12:00, rain, wet) for every
## SUBSET-th grid point (two headings), every raised point (two headings) and every interior.
## Writes <region>__<condition>__<view>.jpg, manifest.json (one record per image) and, with python3 and
## tools/qa/visual/shot_grid_sheets.py, sheets/<region>__<condition>.jpg contact sheets.
## --places (WP-198): also every place a player can use something (places.json, from the coverage map by
##   place_list.py) and every mission's places: two views each from where a person can stand, at the thing and at the
##   room. --only-places leaves out the rest. --part i/n takes every n-th place (an hour's chunk at a time);
##   --named a,b only those whose names begin so; --noon without the rain.
## --torch (WP-246): night, and night again with Zhen's torch (Torch.make_beam), instead of noon and rain.
## --quick doubles the spacing (about a quarter of the grid) and keeps one view per interior.

const REGIONS := [
	["taipei", "res://game/world/regions/taipei/taipei_region.tscn", "res://game/world/regions/taipei/region.tres"],
	["keelung", "res://game/world/regions/keelung/keelung_region.tscn", "res://game/world/regions/keelung/region.tres"],
	["new_taipei", "res://game/world/regions/new_taipei/new_taipei_landing.tscn", "res://game/world/regions/new_taipei/region.tres"],
	["songshan", "res://game/world/regions/songshan/songshan_region.tscn", "res://game/world/regions/songshan/region.tres"],
	["tamsui", "res://game/world/regions/tamsui/tamsui_region.tscn", "res://game/world/regions/tamsui/region.tres"],
]
## Grid spacing (m) per region: chosen so a full run stays near an hour on the software renderer (WP-193 notes).
const SPACING := {"taipei": 250.0, "keelung": 130.0, "new_taipei": 100.0, "songshan": 110.0, "tamsui": 75.0}
## Raised views per region.
const RAISED := {"taipei": 4, "keelung": 3, "new_taipei": 2, "songshan": 1, "tamsui": 1}
const SUBSET := 3
const EYE_H := 1.65
const RAISED_H := 8.0
const HEADINGS := [["n", Vector3(0, 0, -1)], ["e", Vector3(1, 0, 0)], ["s", Vector3(0, 0, 1)], ["w", Vector3(-1, 0, 0)]]
## condition -> [hour, Weather.State, wetness]
const CONDITIONS := {"noon": [12.0, 0, 0.0], "night": [21.0, 0, 0.0], "rain": [12.0, 2, 1.0], "torch": [21.0, 0, 0.0]}
const WORLD_MASK := 1
## Frames drawn after a change of hour or weather for the sky's light map to follow.
const SKY_FRAMES := 20
## Real seconds of settling (drawing off) after a move, and 0.6 of it after a change of light.
const SETTLE_S := 1.0
## Curated interiors: [name, a point near the floor (snapped down to it), look at]. Positions from the region shot
## drivers (tools/qa/shots/*_shots.gd); the eye is put EYE_H over the floor found under the point.
const INTERIORS := {
	"taipei": [
		["hospital_lobby", Vector3(-149.0, 1.0, 218.0), Vector3(-166.0, 1.5, 223.0)],
		["hospital_er", Vector3(-134.0, 1.0, 223.0), Vector3(-144.0, 1.0, 216.0)],
		["hospital_ward_8f", Vector3(-125.0, 26.2, 229.0), Vector3(-165.0, 26.95, 229.0)],
		["hospital_trial_lab", Vector3(-161.9, 26.2, 232.0), Vector3(-166.0, 26.65, 240.0)],
		["lab_lobby", Vector3(383.0, 1.0, -46.5), Vector3(392.0, 1.55, -62.0)],
		["lab_containment", Vector3(421.0, 1.0, -61.8), Vector3(423.0, 1.15, -74.0)],
		["lab_hall", Vector3(439.5, 1.0, -46.5), Vector3(445.0, 3.15, -70.0)],
		["lab_office", Vector3(436.5, 5.6, -67.0), Vector3(430.0, 5.25, -77.0)],
		["mrt_concourse", Vector3(-160.0, -4.3, 70.0), Vector3(-200.0, -3.6, 78.0)],
		["mrt_platform", Vector3(-135.0, -11.3, 73.0), Vector3(-200.0, -10.6, 77.0)],
		["mrt_train", Vector3(-212.0, -11.3, 82.1), Vector3(-195.0, -11.2, 82.1)],
		["mrt_service_room", Vector3(-342.3, -12.4, 77.5), Vector3(-348.5, -12.4, 74.0)],
		["market_pharmacy", Vector3(-639.0, 1.0, -15.0), Vector3(-639.0, 1.0, -24.0)],
		["market_temple", Vector3(-679.0, 1.0, -26.0), Vector3(-679.0, 2.0, -34.0)],
		["market_clinic", Vector3(-687.0, 1.0, -8.0), Vector3(-687.0, 0.8, 3.0)],
		["anhe_breakfast", Vector3(-666.5, 1.0, 104.0), Vector3(-666.5, 1.5, 110.0)],
		["anhe_laundromat", Vector3(-655.5, 1.0, 150.0), Vector3(-655.5, 1.2, 143.0)],
		["anhe_garage", Vector3(-660.0, 1.0, 161.0), Vector3(-680.0, 1.2, 185.0)],
		["anhe_walkup_stair", Vector3(-624.6, 1.0, 158.9), Vector3(-624.6, 1.6, 166.5)],
		["commercial_pharmacy", Vector3(-97.5, 1.0, 103.6), Vector3(-86.0, 0.9, 109.5)],
		["commercial_corridor", Vector3(-95.0, 1.0, 111.5), Vector3(-95.0, 1.2, 125.0)],
		["apartment_stairs", Vector3(-90.0, 1.0, 155.6), Vector3(-90.6, 2.6, 159.5)],
	],
	"keelung": [
		["tunnel_inside", Vector3(-310.0, 1.0, 3.0), Vector3(-220.0, 2.0, 0.0)],
		["port_hall", Vector3(-72.0, 1.0, -172.0), Vector3(-130.0, 2.0, -160.0)],
		["crew_office", Vector3(118.0, 2.2, -36.0), Vector3(130.0, 2.5, -51.0)],
	],
	"songshan": [
		["terminal_hall", Vector3(-125.0, 1.0, 22.0), Vector3(-40.0, 2.0, 10.0)],
		["hangar", Vector3(124.0, 1.0, -52.0), Vector3(132.0, 1.5, -20.0)],
	],
	"tamsui": [],
	"new_taipei": [
		["yonghe_temple_hall", Vector3(-230.0, 1.45, 70.4), Vector3(-230.0, 2.4, 82.0)],
		["yonghe_pharmacy", Vector3(-220.0, 1.0, 9.5), Vector3(-220.0, 1.2, 20.0)],
		["industrial_warehouse", Vector3(-383.0, 1.0, 22.0), Vector3(-368.0, 3.0, 45.0)],
		["industrial_office", Vector3(-393.0, 1.0, 49.0), Vector3(-394.0, 1.0, 58.0)],
		["south_school_corridor", Vector3(-283.0, 1.0, -88.0), Vector3(-283.0, 2.0, -130.0)],
		["south_classroom", Vector3(-267.0, 1.0, -134.6), Vector3(-268.0, 1.2, -145.0)],
		["south_er_hall", Vector3(-122.5, 1.0, -119.0), Vector3(-100.0, 1.0, -129.0)],
		["south_tunnel", Vector3(-152.0, 1.0, -158.0), Vector3(-152.0, 2.0, -196.0)],
	],
}

var out := "/tmp/shot_grid"
var only : Array = []
var quick := false
var res := Vector2i(640, 360)
var do_grid := true
var do_interiors := true
var max_views := -1
var do_places := false
var named : PackedStringArray = []
var noon_only := false
var torch := false
var beam : Node3D
var part := Vector2i(0, 1)
var cam : Camera3D
var player : Node3D
var manifest : Array = []
var frame_ms : Array = []   # ms per captured image (render + read back + save)
var t_start := 0


func _ready() -> void:
	preload("res://tools/qa/visual/hands_off.gd").if_asked(get_tree())
	_run.call_deferred()


func _parse_args() -> void:
	var args := OS.get_cmdline_user_args()
	var i := 0
	while i < args.size():
		var a : String = args[i]
		if a == "--only" and i + 1 < args.size():
			only = Array(args[i + 1].split(","))
			i += 1
		elif a == "--quick":
			quick = true
		elif a == "--res" and i + 1 < args.size():
			var p : PackedStringArray = args[i + 1].split("x")
			res = Vector2i(p[0].to_int(), p[1].to_int())
			i += 1
		elif a == "--no-grid":
			do_grid = false
		elif a == "--places" or a == "--only-places":
			do_places = true
			if a == "--only-places":
				do_grid = false
				do_interiors = false
		elif a == "--part" and i + 1 < args.size():
			part = Vector2i(args[i + 1].get_slice("/", 0).to_int(), args[i + 1].get_slice("/", 1).to_int())
			i += 1
		elif a == "--named" and i + 1 < args.size():
			named = args[i + 1].split(",")
			i += 1
		elif a == "--noon":
			noon_only = true
		elif a == "--torch":
			torch = true
		elif a == "--no-interiors":
			do_interiors = false
		elif a == "--max" and i + 1 < args.size():
			max_views = args[i + 1].to_int()
			i += 1
		elif !a.begins_with("--"):
			out = a
		i += 1


func _run() -> void:
	_parse_args()
	t_start = Time.get_ticks_msec()
	DirAccess.make_dir_recursive_absolute(out)
	_keep_other_regions()
	if get_window().size != res:
		get_window().size = res
	seed(193)
	# The QA harness's switches (tools/qa/test_runner.gd): no infected, no story scenes, a fixed clock.
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	XinyiSouth.auto_start_missions = false
	FamiWayPrologue.auto_run = false
	Act1Director.auto_run = false
	Act2Director.auto_run = false
	Act3Director.auto_run = false
	Act3Tamsui.auto_run = false
	Act3Keelung.auto_run = false
	TaipeiRegion.story_clock = false
	var save := get_node_or_null(^"/root/EFTSave")
	if save:
		save.set("autosave_on_region_change", false)
	for reg in REGIONS:
		if !only.is_empty() and !only.has(reg[0]):
			continue
		await _region(reg)
	_write_manifest()
	_sheets()
	var total := (Time.get_ticks_msec() - t_start) / 1000.0
	var mean := 0.0
	for m in frame_ms:
		mean += m
	mean = mean / maxf(1.0, frame_ms.size())
	print("SHOT GRID %d images in %.0f s (%.0f ms per image incl. settle share; %.0f ms mean capture) -> %s" % [
		frame_ms.size(), total, total * 1000.0 / maxf(1.0, frame_ms.size()), mean, out])
	get_tree().quit()


func _region(reg: Array) -> void:
	var rid : String = reg[0]
	var t0 := Time.get_ticks_msec()
	var scene := (load(reg[1]) as PackedScene).instantiate()
	add_child(scene)
	get_tree().current_scene = scene
	RegionManager._set_current(RegionManager.region_for_scene(reg[1]))
	RenderingServer.render_loop_enabled = false   # loading needs frames, not drawing (drawing is the slow part)
	for i in 56:
		await get_tree().process_frame
	RenderingServer.render_loop_enabled = true
	for i in 4:
		await get_tree().process_frame
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	for e in scene.find_children("*", "TravelExit", true, false):
		e.set_physics_process(false)
		e.set_process(false)
	player = get_tree().get_first_node_in_group("Player") as Node3D
	player.set_physics_process(false)
	if player is CollisionObject3D:   # no trigger, ambush, exit or safe zone sees the player as it jumps around
		(player as CollisionObject3D).collision_layer = 0
		(player as CollisionObject3D).collision_mask = 0
	var pcam := get_viewport().get_camera_3d()
	cam = Camera3D.new()
	cam.name = "ShotGridCamera"
	add_child(cam)
	if pcam:
		cam.fov = pcam.fov
		cam.near = pcam.near
		cam.far = pcam.far
		cam.attributes = pcam.attributes
		cam.environment = pcam.environment
		cam.cull_mask = pcam.cull_mask
	cam.make_current()
	var w := Weather.find(get_tree())
	if w:
		w.running = false
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	if env:
		env.set("day_night_cycle", false)
	await _condition("noon")
	print("shot grid: %s loaded in %d ms" % [rid, Time.get_ticks_msec() - t0])
	var views := _plan(rid, scene)
	print("shot grid: %s plan %d views (%d points)" % [rid, views.size(), _count_points(views)])
	# Each point: noon headings, then (subset) night and rain, back to noon. Points are in serpentine order, so
	# streaming moves little between them.
	var cur := "noon"
	var base := "night" if torch else "noon"
	if torch:
		if !named.is_empty() and !do_places:      # only these rooms
			views = views.filter(func(v): return Array(named).any(func(n): return String(v.name).contains(n)))
		for v in views:
			v.conds = ["night", "torch"]
			v.sub_looks = v.looks.size()
	for v in views:
		if max_views >= 0 and frame_ms.size() >= max_views:
			break
		_move(v.feet)
		await _settle()
		for cond in v.conds:
			if cond != cur:
				await _condition(cond)
				cur = cond
			for k in v.looks.size():
				if cond != "noon" and k >= v.sub_looks:
					break
				var l : Array = v.looks[k]
				await _capture(rid, cond, "%s_%s" % [v.name, l[0]], l[1], l[2], v.kind, k == 0)
		if cur != base:
			await _condition(base)
			cur = base
	await _probes(rid)
	remove_child(cam)
	cam.queue_free()
	remove_child(scene)
	scene.queue_free()
	for i in 10:
		await get_tree().process_frame
	_write_manifest()
	print("shot grid: %s done in %d s" % [rid, (Time.get_ticks_msec() - t0) / 1000])


func _count_points(views: Array) -> int:
	return views.size()


## The views of a region: [{name, kind, feet, looks: [[heading, eye, look]], conds, sub_looks}].
func _plan(rid: String, scene: Node) -> Array:
	var views := []
	var space := get_viewport().get_world_3d().direct_space_state
	var def := load(REGIONS.filter(func(r): return r[0] == rid)[0][2]) as RegionDefinition
	var rect : Rect2 = def.map_rect
	var spacing : float = SPACING.get(rid, 60.0) * (2.0 if quick else 1.0)
	var nx := maxi(1, int(rect.size.x / spacing))
	var nz := maxi(1, int(rect.size.y / spacing))
	var ox := rect.position.x + (rect.size.x - (nx - 1) * spacing) * 0.5
	var oz := rect.position.y + (rect.size.y - (nz - 1) * spacing) * 0.5
	var points := []   # [ix, iz, feet, density]
	var dropped := 0
	if do_grid:
		for iz in nz:
			for j in nx:
				var ix := j if iz % 2 == 0 else nx - 1 - j   # serpentine
				var c := Vector3(ox + ix * spacing, 0.0, oz + iz * spacing)
				var feet = _find_ground(space, c, spacing * 0.35)
				if feet == null:
					dropped += 1
					continue
				points.append([ix, iz, feet, _density(space, feet)])
	print("shot grid: %s grid %dx%d at %.0f m: %d points, %d dropped (no walkable open ground)" % [rid, nx, nz, spacing, points.size(), dropped])
	var n := 0
	for p in points:
		var feet : Vector3 = p[2]
		var eye := feet + Vector3(0, EYE_H, 0)
		var looks := []
		for h in HEADINGS:
			looks.append([h[0], eye, eye + (h[1] as Vector3) * 40.0 + Vector3(0, -2.5, 0)])
		var sub := n % SUBSET == 0
		if sub:   # night and rain take two opposite headings, alternating pairs from point to point
			var pair := (n / SUBSET) % 2
			looks = [looks[pair], looks[pair + 2], looks[1 - pair], looks[3 - pair]]
		views.append({"name": "g%02d_%02d" % [p[0], p[1]], "kind": "grid", "feet": feet, "looks": looks,
			"conds": ["noon", "night", "rain"] if sub else ["noon"], "sub_looks": 2})
		n += 1
	# Raised: the densest points (most within 30 m around), spread out (at least 3 spacings apart).
	if do_grid:
		var by_density := points.duplicate()
		by_density.sort_custom(func(a, b): return a[3] > b[3] if a[3] != b[3] else (a[1] * 1000 + a[0]) < (b[1] * 1000 + b[0]))
		var picked := []
		var want : int = RAISED.get(rid, 2) if !quick else maxi(1, RAISED.get(rid, 2) / 2)
		for p in by_density:
			if picked.size() >= want:
				break
			var ok := true
			for q in picked:
				if (q[2] as Vector3).distance_to(p[2]) < spacing * 2.5:
					ok = false
			var up := PhysicsRayQueryParameters3D.create(p[2] + Vector3(0, 0.3, 0), p[2] + Vector3(0, RAISED_H + 1.0, 0), WORLD_MASK)
			if ok and space.intersect_ray(up).is_empty():
				picked.append(p)
		for p in picked:
			var eye : Vector3 = p[2] + Vector3(0, RAISED_H, 0)
			var looks := []
			for h in HEADINGS:
				looks.append([h[0], eye, eye + (h[1] as Vector3) * 30.0 + Vector3(0, -RAISED_H, 0)])
			views.append({"name": "r%02d_%02d" % [p[0], p[1]], "kind": "raised", "feet": p[2], "looks": looks,
				"conds": ["noon", "night", "rain"], "sub_looks": 2})
	if do_interiors:
		for iv in _interior_views(rid, scene, space):
			views.append(iv)
	if do_places:
		var n2 := 0
		var missed := []
		for q in _places(rid):
			n2 += 1
			if (n2 - 1) % part.y != part.x or (!named.is_empty() and !Array(named).any(func(t: String) -> bool: return String(q[0]).begins_with(t))):
				continue
			var v := _place_view(space, String(q[0]), Vector3(q[1], q[2], q[3]))
			if v.is_empty():
				missed.append(q[0])
				continue
			v.conds = ["noon", "night", "rain"] if (n2 - 1) / part.y % SUBSET == 0 and !noon_only else ["noon"]
			views.append(v)
		print("shot grid: %s %d places, no room to stand at %d: %s" % [rid, n2, missed.size(), missed])
	return views


## [name, x, y, z] of every place to picture in region [param rid]: places.json and the missions' own.
func _places(rid: String) -> Array:
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://tools/qa/visual/places.json"))
	var out_ : Array = d.get(rid, []) if d is Dictionary else []
	var story := {}
	match rid:
		"taipei":
			for k in ObjectivePlaces.TAIPEI:
				story[k] = ObjectivePlaces.position_of(k)
			story[&"a4_lulu"] = ObjectivePlaces.position_of(&"a4_lulu")
			story[&"a1_escape"] = Act1Director.ESCAPE
			story[&"a2_no9"] = Act2Director.NO9_GATE
			story[&"a2_kitchen"] = Act2Director.HUI_KITCHEN
			story[&"a2_schedule"] = NangangLab.SCHEDULE + Vector3(0, 0.8, 0)
			story[&"a2_laptop"] = NangangLab.LAPTOP + Vector3(0, 0.8, 0)
			story[&"a2_panel"] = NangangLab.PANEL + Vector3(0, 1.3, 0)
			story[&"mrt_winch"] = MrtStation.WINCH
		"new_taipei":
			for k in [["gate", Act3Director.GATE_AREA], ["plaza", Act3Director.PLAZA_AREA], ["incense_shop", Act3Director.INCENSE_SHOP], ["cot", Act3Director.COT], ["hsu", Act3Director.HSU],
					["hives", Act3Director.HIVES_AREA], ["hold", Act3Director.HOLD_AREA], ["amy", Act3Director.AMY], ["park", Act3Director.PARK_AREA], ["pump", Act3Director.PUMP_CAN], ["spares", Act3Director.SPARES]]:
				story["a3_" + k[0]] = (k[1] as Vector3) + Vector3(0, 0.8, 0)
		"keelung":
			for k in [["tunnel", Act3Keelung.TUNNEL_AREA], ["harbour", Act3Keelung.HARBOUR_AREA], ["ho", Act3Keelung.HO_SPOT], ["berth", Act3Keelung.BERTH_SPOT], ["fei", Act3Keelung.FEI_SPOT],
					["victor", Act3Keelung.VICTOR_SPOT], ["searchlight", Act3Keelung.SWITCH]]:
				story["a3_" + k[0]] = (k[1] as Vector3) + Vector3(0, 0.8, 0)
		"tamsui":
			story["a3_chen"] = TamsuiRegion.BOAT + Vector3(0, 1.0, 0)
		"songshan":
			story["a4_plane"] = SongshanRegion.PLANE + Vector3(0, 1.2, 0)
			for w in Act4Songshan.WRECKS:
				story["a4_" + String(w[0]).to_lower()] = (w[1] as Vector3) + Vector3(0, 1.0, 0)
	for k in story:
		var at : Vector3 = story[k]
		out_.append(["m_" + String(k), at.x, at.y, at.z, 1])
	return out_


## Is [param n], or what it belongs to, something a player uses?
func _usable(n: Node) -> bool:
	for i in 4:
		if n == null:
			return false
		if n is LootContainer or n is CharacterBody3D or !n.find_children("*", "InteractionComponent", false, false).is_empty():
			return true
		n = n.get_parent()
	return false


## Two views of the thing at [param at]: from where a person can stand and see it (the farthest such spot within 4.5 m,
## so the room shows too), at it, and from the same spot the way the room is longest. {} if there is none.
func _place_view(space: PhysicsDirectSpaceState3D, name_: String, at: Vector3) -> Dictionary:
	var body := CapsuleShape3D.new()
	body.radius = 0.28
	body.height = 1.5
	var best := []
	for d in [3.6, 4.5, 2.6, 1.8, 1.2]:
		for k in 16:
			var p : Vector3 = at + Vector3(sin(k * TAU / 16.0), 0, cos(k * TAU / 16.0)) * d
			var down := space.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, 0.9, 0), p + Vector3(0, -2.6, 0), WORLD_MASK))
			if down.is_empty() or (down.normal as Vector3).y < 0.75:
				continue
			var feet : Vector3 = down.position
			# Where people walk (the navigation mesh), not the hollow behind a wall.
			var nav := NavigationServer3D.map_get_closest_point(get_viewport().world_3d.navigation_map, feet)
			if feet.distance_to(nav) > 0.6:
				continue
			var fit := PhysicsShapeQueryParameters3D.new()
			fit.shape = body
			fit.transform.origin = feet + Vector3(0, 0.95, 0)
			fit.collision_mask = WORLD_MASK | 2
			if !space.intersect_shape(fit, 1).is_empty():
				continue
			var eye := feet + Vector3(0, EYE_H, 0)
			var see := space.intersect_ray(PhysicsRayQueryParameters3D.create(eye, at, WORLD_MASK | 2))
			if !see.is_empty() and (see.position as Vector3).distance_to(at) > (0.5 if _usable(see.collider) else 0.12):   # not the back of the wall it stands at
				continue
			best = [feet, eye]
			break
		if !best.is_empty():
			break
	if best.is_empty():
		return {}
	var eye : Vector3 = best[1]
	var far := -1.0
	var way := Vector3.FORWARD
	var to := Vector3(at.x - eye.x, 0, at.z - eye.z).normalized()
	for k in 16:
		var dir := Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 16.0)
		if dir.dot(to) > 0.5:
			continue
		var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(eye, eye + dir * 30.0, WORLD_MASK))
		var l : float = 30.0 if h.is_empty() else (h.position as Vector3).distance_to(eye)
		if l > far:
			far = l
			way = dir
	return {"name": "p_%s" % name_, "kind": "place", "feet": best[0], "looks": [["at", eye, at], ["room", eye, eye + way * 6.0 + Vector3(0, -0.6, 0)]], "conds": ["noon"], "sub_looks": 1}


## Walkable open ground near [param c] (x, z): the topmost surface under the sky, level enough to stand on, with
## no floor more than 2.2 m under it (a roof, a deck: what is under it is a building) unless underground (y < -2.5,
## the MRT), nothing over it (an arcade, a building without a roof collider) and no wall within 0.6 m at eye
## height. Tries the point, then eight nudges; null if none passes.
func _find_ground(space: PhysicsDirectSpaceState3D, c: Vector3, nudge: float):
	var tries := [Vector2.ZERO]
	for k in 8:
		tries.append(Vector2.from_angle(k * TAU / 8.0) * nudge * (0.5 if k % 2 == 0 else 1.0))
	for t in tries:
		var f = _ground_at(space, c.x + t.x, c.z + t.y)
		if f != null:
			return f
	return null


func _ground_at(space: PhysicsDirectSpaceState3D, x: float, z: float):
	var hits := []
	var from := Vector3(x, 400.0, z)
	for i in 10:
		var q := PhysicsRayQueryParameters3D.create(from, Vector3(x, -40.0, z), WORLD_MASK)
		var h := space.intersect_ray(q)
		if h.is_empty():
			break
		hits.append(h)
		from = h.position - Vector3(0, 0.05, 0)
	if hits.is_empty():
		return null
	var top : Dictionary = hits[0]
	if (top.normal as Vector3).y < 0.8:
		return null
	var feet : Vector3 = top.position
	for k in range(1, hits.size()):
		var y : float = hits[k].position.y
		if feet.y - y > 2.2 and y > -2.5:
			return null
	var up := PhysicsRayQueryParameters3D.create(feet + Vector3(0, 0.3, 0), feet + Vector3(0, 40.0, 0), WORLD_MASK)
	up.hit_back_faces = true
	if !space.intersect_ray(up).is_empty():
		return null
	var eye := feet + Vector3(0, EYE_H, 0)
	for k in 8:
		var d := Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 8.0) * 0.6
		var q := PhysicsRayQueryParameters3D.create(eye, eye + d, WORLD_MASK)
		if !space.intersect_ray(q).is_empty():
			return null
	return feet


## How much stands round [param feet]: of 16 rays at 3 m out to 30 m, how many hit something.
func _density(space: PhysicsDirectSpaceState3D, feet: Vector3) -> int:
	var n := 0
	var at := feet + Vector3(0, 3.0, 0)
	for k in 16:
		var d := Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 16.0) * 30.0
		if !space.intersect_ray(PhysicsRayQueryParameters3D.create(at, at + d, WORLD_MASK)).is_empty():
			n += 1
	return n


func _interior_views(rid: String, scene: Node, space: PhysicsDirectSpaceState3D) -> Array:
	var views := []
	var k := 0
	for s in scene.find_children("*", "StoreInstance", true, false):
		var st := s as StoreInstance
		var w := 9.0
		var d := 12.0
		var back := 3.0
		if st.layout:
			w = st.layout.width
			d = st.layout.depth
			back = st.layout.back_room_depth
		var t := st.global_transform
		var floor_y := st.global_position.y
		var a_eye := t * Vector3(-w * 0.3, 0.0, -1.4)
		var a_look := t * Vector3(w * 0.15, 0.0, -(d - back) + 0.3)
		var b_eye := t * Vector3(w * 0.25, 0.0, -(d - back) + 1.2)
		var b_look := t * Vector3(-w * 0.15, 0.0, 0.5)
		a_eye.y = floor_y + EYE_H
		a_look.y = floor_y + 1.0
		b_eye.y = floor_y + EYE_H
		b_look.y = floor_y + 1.3
		var looks := [["in", a_eye, a_look]]
		if !quick:
			looks.append(["out", b_eye, b_look])
		var sid := String(st.layout.store_id) if st.layout else "store%d" % k
		views.append({"name": "i_store_%s" % sid.replace("/", "_"), "kind": "interior", "feet": st.global_position,
			"looks": looks, "conds": ["noon", "night", "rain"], "sub_looks": 2})
		k += 1
	var curated : Array = INTERIORS.get(rid, [])
	for j in curated.size():
		if quick and j % 2 == 1:
			continue
		var c : Array = curated[j]
		var p : Vector3 = c[1]
		var q := PhysicsRayQueryParameters3D.create(p + Vector3(0, 0.6, 0), p + Vector3(0, -3.5, 0), WORLD_MASK)
		var h := space.intersect_ray(q)
		var floor_y : float = h.position.y if !h.is_empty() else p.y - 1.0
		if h.is_empty():
			print("shot grid: %s interior %s: no floor under the point, eye from its height" % [rid, c[0]])
		var eye := Vector3(p.x, floor_y + EYE_H, p.z)
		views.append({"name": "i_%s" % c[0], "kind": "interior", "feet": Vector3(p.x, floor_y, p.z),
			"looks": [["v", eye, c[2]]], "conds": ["noon", "night", "rain"], "sub_looks": 1})
	return views


## Sky probes: the bare sky from 500 m under the region (nothing drawn there), level and 45 degrees down, per
## condition. image_checks.py reads the colour of the sky's lower half by elevation from them: a hole in the ground
## shows exactly that colour at that elevation. The player stays where it is (the MRT's underground light reads it).
func _probes(rid: String) -> void:
	var feet := player.global_position - Vector3(0, 1.0, 0)
	for cond in CONDITIONS:
		await _condition(cond)
		var eye := Vector3(feet.x, -500.0, feet.z)
		await _capture(rid, cond, "probe_e0", eye, eye + Vector3(0, 0, -40.0), "probe")
		await _capture(rid, cond, "probe_e45", eye, eye + Vector3(0, -40.0, -40.0), "probe")
	await _condition("noon")


func _move(feet: Vector3) -> void:
	player.global_position = feet + Vector3(0, 1.0, 0)   # streaming, culling and the weather's roof check follow it
	cam.global_position = feet + Vector3(0, EYE_H, 0)


## Lets streaming and loading catch up after a move, without drawing (drawing is the slow part here).
func _settle() -> void:
	RenderingServer.render_loop_enabled = false
	for i in 12:
		await get_tree().process_frame
	var streamer := get_tree().get_first_node_in_group(&"t101_streamer")
	var guard := 0
	while streamer and guard < 600 and (streamer.call("is_building") or !(streamer.get("_queue") as Array).is_empty()):
		await get_tree().process_frame
		guard += 1
	# Real time, too: Taipei's street-lamp pool (T101Life, every 0.4 s), the hospital's and the market's polls run
	# on timers; with drawing off a frame takes milliseconds, so frames alone leave them where they were.
	await get_tree().create_timer(SETTLE_S).timeout
	for i in 4:
		await get_tree().process_frame
	RenderingServer.render_loop_enabled = true


func _condition(cond: String) -> void:
	var c : Array = CONDITIONS[cond]
	var w := Weather.find(get_tree())
	if w:
		w.set_state(c[1], true, c[2])
	if cond == "torch" and !is_instance_valid(beam):
		beam = Torch.make_lights()
		beam.position = Torch.AT
		cam.add_child(beam)
	if is_instance_valid(beam):
		beam.visible = cond == "torch"
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	if env:
		env.call("set_time_of_day", c[0])
	RenderingServer.render_loop_enabled = false   # the lamp pool follows the hour on its timer (see _settle)
	await get_tree().create_timer(SETTLE_S * 0.6).timeout
	RenderingServer.render_loop_enabled = true
	# The sky's soft light follows a change of hour over a dozen drawn frames (its light map is filled in steps); this
	# tool draws one or two, and noon was lit by the night before it. Drawn in with nothing else in view (cheap).
	# (Sky.PROCESS_MODE_QUALITY does not help: in Keelung it stayed dark.)
	if cam:
		var mask := cam.cull_mask
		cam.cull_mask = 0
		for i in SKY_FRAMES:
			await RenderingServer.frame_post_draw
		cam.cull_mask = mask
	# Rain streaks need simulated time to fill the air round the camera.
	for i in (3 if cond == "rain" else 1):
		await RenderingServer.frame_post_draw


func _hide_ui() -> void:
	for c in get_tree().root.find_children("*", "CanvasLayer", true, false):
		(c as CanvasLayer).visible = false
	for c in get_tree().root.find_children("*", "Control", true, false):
		if !((c as Control).get_parent() is Control):
			(c as Control).visible = false


func _capture(rid: String, cond: String, view: String, eye: Vector3, look: Vector3, kind: String, first := true) -> void:
	var t0 := Time.get_ticks_msec()
	cam.global_position = eye
	if eye.distance_to(look) > 0.01:
		cam.look_at(look, Vector3.UP if absf((look - eye).normalized().y) < 0.99 else Vector3.FORWARD)
	_hide_ui()
	# The first view after a move or a change of light draws one frame more (shadows, culling); the next headings
	# from the same place are drawn once (nothing in this renderer accumulates over frames).
	if first:
		await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img.get_size() != res:
		img.resize(res.x, res.y, Image.INTERPOLATE_BILINEAR)
	var file := "%s__%s__%s.jpg" % [rid, cond, view]
	img.save_jpg(out.path_join(file), 0.9)
	var ms := Time.get_ticks_msec() - t0
	frame_ms.append(ms)
	manifest.append({"file": file, "region": rid, "condition": cond, "view": view, "kind": kind,
		"eye": [snappedf(eye.x, 0.01), snappedf(eye.y, 0.01), snappedf(eye.z, 0.01)],
		"look": [snappedf(look.x, 0.01), snappedf(look.y, 0.01), snappedf(look.z, 0.01)],
		"fov": snappedf(cam.fov, 0.01), "pitch": snappedf(rad_to_deg(asin(clampf((look - eye).normalized().y, -1.0, 1.0))), 0.01),
		"hour": CONDITIONS[cond][0], "weather": Weather.STATE_NAMES[CONDITIONS[cond][1]], "ms": ms})
	if manifest.size() % 10 == 0:
		print("shot grid: %d images, %s (%d ms)" % [manifest.size(), file, ms])


## A run with --only adds to the folder: the manifest keeps the records of the regions not rendered now.
func _keep_other_regions() -> void:
	var path := out.path_join("manifest.json")
	if only.is_empty() or !FileAccess.file_exists(path):
		return
	var old = JSON.parse_string(FileAccess.get_file_as_string(path))
	if old is Dictionary and old.get("images") is Array:
		for r in old.images:
			if !only.has(r.get("region", "")):
				manifest.append(r)
		print("shot grid: kept %d records of other regions from %s" % [manifest.size(), path])


func _write_manifest() -> void:
	var f := FileAccess.open(out.path_join("manifest.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify({"wp": "WP-193", "resolution": [res.x, res.y], "quick": quick,
		"spacing": SPACING, "subset": SUBSET, "images": manifest}, " "))


## Contact sheets with labels (python3 + OpenCV, shot_grid_sheets.py); skipped quietly without them.
func _sheets() -> void:
	var script := ProjectSettings.globalize_path("res://tools/qa/visual/shot_grid_sheets.py")
	var o := []
	var code := OS.execute("python3", [script, out], o, true)
	print("shot grid: sheets (exit %d) %s" % [code, "".join(o).strip_edges()])
