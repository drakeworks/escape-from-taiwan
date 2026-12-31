extends Node
## WP-193 stage 3: camera-path clips. Fixed camera paths in each region (walk down a main street, drive a road, turn
## on the spot, walk into and out of a store, approach Taipei 101), stepped at a fixed simulated rate and captured
## frame by frame, so faults that only show in motion (pop-in, flicker, z-fighting, frozen or black frames) can be
## found by tools/qa/visual/clips_check.py. The HUD is hidden, the infected are gone, the weather is a clear day and
## the hour is fixed, so two runs of the same build give the same frames.
## Run it with --fixed-fps (the game's clock then advances exactly 1/fps per frame, however slow the renderer):
##   godot --path . --resolution 640x360 --fixed-fps 15 res://tools/qa/visual/clips.tscn -- <out_dir> \
##       [--fps 15] [--seconds 8] [--hour 11] [--size 640x360] [--only taipei,keelung/walk_arrival] [--no-mp4]
## Writes <out_dir>/<region>_<clip>/f_0000.jpg..., poses.json (eye, look-at and fov per frame), <region>_<clip>.mp4
## (ffmpeg, if found) and clips.json (the list). --fps must match --fixed-fps.

const REGIONS := [
	["res://game/world/regions/taipei/taipei_region.tscn", "taipei"],
	["res://game/world/regions/songshan/songshan_region.tscn", "songshan"],
	["res://game/world/regions/keelung/keelung_region.tscn", "keelung"],
	["res://game/world/regions/tamsui/tamsui_region.tscn", "tamsui"],
	["res://game/world/regions/new_taipei/new_taipei_landing.tscn", "new_taipei"],
]

## Taipei's paths (world space). kind: line (eye a -> b, looking ahead), look (a -> b looking at c), turn (a, 360
## degrees from facing c), inout (a -> b, turn round, back to a). Eye heights as in the look sweep (1.7 m).
const TAIPEI_CLIPS := [
	{"name": "walk_lane_a", "kind": "line", "a": Vector3(-40.0, 1.7, 152.0), "b": Vector3(-40.0, 1.7, 141.0)},
	{"name": "drive_keelung_rd", "kind": "line", "a": Vector3(-508.0, 1.3, -300.0), "b": Vector3(-511.0, 1.3, -400.0)},
	{"name": "turn_xinyi_rd", "kind": "turn", "a": Vector3(-40.0, 1.7, 96.0), "c": Vector3(0.0, 1.7, 0.0)},
	{"name": "store_famiway", "kind": "inout", "a": Vector3(-37.0, 1.7, 110.0), "b": Vector3(-50.5, 1.7, 110.0)},
	{"name": "approach_101", "kind": "look", "a": Vector3(-40.0, 1.7, 96.0), "b": Vector3(-24.0, 1.7, 56.0), "c": Vector3(0.0, 60.0, 0.0)},
]

var out := "/tmp/visual_stage3/clips"
var fps := 15
var seconds := 8.0
var hour := 11.0
var only : Array = []        # "region" or "region/clip"
var make_mp4 := true
var size := Vector2i(640, 360)
var cam : Camera3D
var listing : Array = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run.call_deferred()


func _args() -> void:
	var a := OS.get_cmdline_user_args()
	var i := 0
	while i < a.size():
		var s : String = a[i]
		match s:
			"--fps": fps = int(a[i + 1]); i += 1
			"--seconds": seconds = float(a[i + 1]); i += 1
			"--hour": hour = float(a[i + 1]); i += 1
			"--only": only = Array(a[i + 1].split(",")); i += 1
			"--no-mp4": make_mp4 = false
			"--size":
				var wh : PackedStringArray = a[i + 1].split("x")
				size = Vector2i(int(wh[0]), int(wh[1])); i += 1
			_:
				if !s.begins_with("--"):
					out = s
		i += 1


func _wanted(region: String, clip := "") -> bool:
	if only.is_empty():
		return true
	for o in only:
		if o == region or (clip == "" and o.begins_with(region + "/")) or (clip != "" and o == region + "/" + clip):
			return true
	return false


func _flat(v: Vector3) -> Vector3:
	v.y = 0.0
	return v.normalized() if v.length() > 0.01 else Vector3.FORWARD


## Clips for a region other than Taipei, from its own data (as the look sweep frames it): walk ahead from its first
## arrival, turn on the spot there, drive its first dressed road, walk into and out of its first store.
func _region_clips(scene: Node) -> Array:
	var v := []
	var connectors = scene.get("connectors")
	if connectors is Array and !connectors.is_empty():
		var c := connectors[0] as Node3D
		var fwd := _flat(-c.global_transform.basis.z)
		var eye := c.global_position + Vector3(0, 1.7, 0)
		v.append({"name": "walk_arrival", "kind": "line", "a": eye, "b": eye + fwd * 1.4 * seconds})
		v.append({"name": "turn_arrival", "kind": "turn", "a": eye, "c": eye + fwd * 10.0})
	var found := scene.find_children("*", "RouteDressing", true, false)
	var d : RouteDressing = found[0] if !found.is_empty() else null
	if d != null and !d.roads.is_empty():
		var f := RouteDressing.road_frame(d.roads[0].rect)
		var y : float = d.roads[0].get("y", 0.0) + 1.3
		var len : float = f.to - f.from
		var s0 : float = lerpf(f.from, f.to, 0.1)
		var s1 : float = minf(f.to - 2.0, s0 + minf(len * 0.8, 12.0 * seconds))
		var across : float = f.centre + f.half * 0.25
		var a := Vector3(s0, y, across) if f.axis == "x" else Vector3(across, y, s0)
		var b := Vector3(s1, y, across) if f.axis == "x" else Vector3(across, y, s1)
		v.append({"name": "drive_road", "kind": "line", "a": a, "b": b})
	var st := _first_store(scene)
	if st:
		v.append(_store_clip(st, "store"))
	return v


func _first_store(scene: Node) -> Node3D:
	for s in scene.find_children("*", "StoreInstance", true, false):
		if (s as Node3D).is_visible_in_tree():
			return s as Node3D
	return null


## Into a store through its door (store space: the front faces +Z, the shop floor is -Z) and out again.
func _store_clip(st: Node3D, name: String) -> Dictionary:
	var l = st.get("layout")
	var dx : float = l.door_x if l else 0.0
	var deep : float = (l.depth - l.back_room_depth) * 0.55 if l else 5.0
	return {"name": name, "kind": "inout", "a": st.to_global(Vector3(dx, 1.65, 7.0)), "b": st.to_global(Vector3(dx, 1.65, -deep))}


## Eye and look-at point at t in [0, 1].
func _pose(c: Dictionary, t: float) -> Array:
	var a : Vector3 = c.a
	match c.kind:
		"line":
			var e := a.lerp(c.b, t)
			return [e, e + _flat(c.b - a) * 20.0]
		"look":
			return [a.lerp(c.b, t), c.c]
		"turn":
			var f := _flat(c.c - a)
			var yaw := t * TAU
			return [a, a + f.rotated(Vector3.UP, yaw) * 20.0]
		"inout":
			var b : Vector3 = c.b
			var f := _flat(b - a)
			if t < 0.45:
				var e := a.lerp(b, t / 0.45)
				return [e, e + f * 20.0]
			if t < 0.55:
				var k := (t - 0.45) / 0.1
				return [b, b + f.rotated(Vector3.UP, k * PI) * 20.0]
			var e2 := b.lerp(a, (t - 0.55) / 0.45)
			return [e2, e2 - f * 20.0]
	return [a, a + Vector3.FORWARD]


func _hide_ui() -> void:
	for c in get_tree().root.find_children("*", "CanvasLayer", true, false):
		(c as CanvasLayer).visible = false
	for c in get_tree().root.find_children("*", "Control", true, false):
		if !((c as Control).get_parent() is Control):
			(c as Control).visible = false


func _settle(n: int) -> void:
	RenderingServer.render_loop_enabled = false   # the world settles without drawing (llvmpipe is slow)
	for i in n:
		await get_tree().process_frame
	RenderingServer.render_loop_enabled = true
	for i in 3:
		await RenderingServer.frame_post_draw


func _place(p: Node3D, pose: Array) -> void:
	if p:
		p.global_position = pose[0] - Vector3(0, 1.5, 0)   # the player follows, so streaming and culling see it here
	cam.global_position = pose[0]
	if (pose[1] - pose[0]).length() > 0.01:
		cam.look_at(pose[1], Vector3.UP)


func _run() -> void:
	_args()
	DirAccess.make_dir_recursive_absolute(out)
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED   # the 3D view at the window's own size
	get_window().size = size   # the options file may have set another size at start-up
	await get_tree().process_frame
	print("clips: viewport ", get_viewport().get_visible_rect().size, " window ", get_window().size)
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	var t0 := Time.get_ticks_msec()
	for reg in REGIONS:
		if !_wanted(reg[1]):
			continue
		var scene := (load(reg[0]) as PackedScene).instantiate()
		add_child(scene)
		get_tree().current_scene = scene
		RegionManager._set_current(RegionManager.region_for_scene(reg[0]))
		await _settle(60)
		var pop := PopulationManager.find(get_tree())
		if pop:
			pop.kill_all()
			pop.set_process(false)
		var w := Weather.find(get_tree())
		if w:
			w.set_state(Weather.State.CLEAR, true)
			w.set_process(false)
		var env := get_tree().get_first_node_in_group(&"environment_controller")
		if env:
			env.set("day_night_cycle", false)
			env.call("set_time_of_day", hour)
		var p := get_tree().get_first_node_in_group("Player") as Node3D
		var pcam := get_viewport().get_camera_3d()
		if p:
			p.set_physics_process(false)
		cam = Camera3D.new()
		cam.name = "ClipCamera"
		add_child(cam)
		if pcam:
			cam.fov = pcam.fov
			cam.near = pcam.near
			cam.far = pcam.far
			cam.cull_mask = pcam.cull_mask
			cam.attributes = pcam.attributes
			cam.environment = pcam.environment
		cam.make_current()
		var clips : Array = []
		if scene is TaipeiRegion:
			clips = TAIPEI_CLIPS.duplicate(true)
			var st := _first_store(scene)
			if st:
				clips.append(_store_clip(st, "store_auto"))
		else:
			clips = _region_clips(scene)
		for c in clips:
			if !_wanted(reg[1], c.name):
				continue
			await _clip(reg[1], c, p)
		cam.queue_free()
		remove_child(scene)
		scene.queue_free()
		for i in 5:
			await get_tree().process_frame
	var f := FileAccess.open(out.path_join("clips.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify({"fps": fps, "seconds": seconds, "hour": hour, "clips": listing}, "  "))
	f = null
	print("CLIPS %d clips in %.0f s -> %s" % [listing.size(), (Time.get_ticks_msec() - t0) / 1000.0, out])
	get_tree().quit()


func _clip(region: String, c: Dictionary, p: Node3D) -> void:
	var name := "%s_%s" % [region, c.name]
	var dir := out.path_join(name)
	DirAccess.make_dir_recursive_absolute(dir)
	var n := int(round(seconds * fps))
	_place(p, _pose(c, 0.0))
	await _settle(45)   # streaming, shadows, probes
	var poses := []
	var t0 := Time.get_ticks_msec()
	for i in n:
		var pose := _pose(c, float(i) / float(maxi(1, n - 1)))
		_place(p, pose)
		if i % 5 == 0:
			_hide_ui()
		await RenderingServer.frame_post_draw   # this frame drawn with the pose set before it
		var img := get_viewport().get_texture().get_image()
		img.save_jpg(dir.path_join("f_%04d.jpg" % i), 0.92)
		poses.append({"i": i, "eye": [pose[0].x, pose[0].y, pose[0].z], "at": [pose[1].x, pose[1].y, pose[1].z]})
	var pf := FileAccess.open(dir.path_join("poses.json"), FileAccess.WRITE)
	pf.store_string(JSON.stringify({"clip": name, "kind": c.kind, "fps": fps, "fov": cam.fov, "frames": poses}))
	pf = null
	var mp4 := ""
	if make_mp4:
		var outp := []
		var code := OS.execute("ffmpeg", ["-y", "-loglevel", "error", "-framerate", str(fps), "-i", ProjectSettings.globalize_path(dir.path_join("f_%04d.jpg")),
			"-c:v", "libx264", "-preset", "veryfast", "-pix_fmt", "yuv420p", ProjectSettings.globalize_path(out.path_join(name + ".mp4"))], outp, true)
		mp4 = name + ".mp4" if code == 0 else ""
	listing.append({"name": name, "region": region, "clip": c.name, "kind": c.kind, "frames": n, "dir": name, "mp4": mp4})
	print("clip %s: %d frames in %.0f s%s" % [name, n, (Time.get_ticks_msec() - t0) / 1000.0, "" if mp4 != "" else " (no mp4)"])
