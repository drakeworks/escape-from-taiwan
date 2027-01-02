class_name SideScreens
extends SideStory
## WP-215: Fix Your Window Screens (story pack, side_screens). A small blue van goes round the home streets at a walk, a loudspeaker on its roof, the same
## tape every twelve seconds, and behind it, at the same pace, five of the dead. Nobody has ever stopped it.
## - Its loudspeaker is dying. Two batteries; it is his own voice on the tape, of 1988, and he had a cold; he says it once without the machine.
## - He follows Zhen home and mends the windows: nothing breaks in through them any more, and what one does in the flat is heard half as far
##   ([method SafehouseUpgrades.screened]). Every third morning the van goes by.

const G := XinyiSouthBuilder.GROUND
## Along Lane B from the west, round the corner, up Lane A to Xinyi Road.
const WAY := [Vector3(-97.5, G, 150.0), Vector3(-46.5, G, 150.0), Vector3(-43.0, G, 149.3), Vector3(-40.8, G, 147.0), Vector3(-40.2, G, 143.5), Vector3(-40.2, G, 99.0)]
const PACE := 1.25
const DEAD := 5
const EVERY := 12.0                          # seconds between one tape and the next
const PARKED := Vector3(-39.6, G, 166.0)     # before No. 8, while he works
const NEEDS := 2
const FAR := 95.0                            # with nobody nearer than this it stands: its dead would fall behind

var van : AnimatableBody3D
var chiu : Survivor
var dead : Array = []
var _tape : AudioStreamPlayer3D
var _engine : AudioStreamPlayer3D
var _along := 0.0
var _stands := false
var _t := 0.0
var _call := 0.0
var _dying := 0
var _wait := 0.0


func _init() -> void:
	id = &"side_screens"


func _hour() -> float:
	return RadioSchedule.hour(get_tree())


func _day() -> int:
	return int(Household.state().get("day", 0))


func by_day() -> bool:
	return _hour() >= 7.5 and _hour() < 18.0


func ready_() -> bool:
	return flag("a1_stool_seen") and !(flag("a2_kitchen_shut") and !flag("a2_kitchen_open"))


func can_start() -> bool:
	return ready_() and van != null and player() != null and player().global_position.distance_to(van.global_position) < 45.0


## He is about: until he has been stopped by day, and afterwards on every third morning.
func about() -> bool:
	if flag("side_screens_done"):
		return _day() % 3 == 0 and _hour() >= 7.5 and _hour() < 10.5
	return ready_() and by_day() or flag("side_screens_met")


func length() -> float:
	var l := 0.0
	for i in range(1, WAY.size()):
		l += WAY[i - 1].distance_to(WAY[i])
	return l


func at(along: float) -> Transform3D:
	for i in range(1, WAY.size()):
		var l : float = WAY[i - 1].distance_to(WAY[i])
		if along <= l or i == WAY.size() - 1:
			var d : Vector3 = (WAY[i] - WAY[i - 1]).normalized()
			return Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), WAY[i - 1] + d * minf(along, l))
		along -= l
	return Transform3D()


#region The van
func sync() -> void:
	if region == null or _playing or GameMode.is_free_roam():
		return
	var met := flag("side_screens_met")
	var batteries := flag("side_screens_batteries")
	var done := flag("side_screens_done")
	if about() and scenes.house():
		if van == null or !is_instance_valid(van):
			_make()
	elif van and is_instance_valid(van) and _unseen(van.global_position):
		_unmake()
	_stands = met and !done
	mark(&"side_screens_van", (van.global_position if van and is_instance_valid(van) else WAY[2]) + Vector3(0, 1.2, 0))
	mark(&"side_screens_home", Vector3(-34.6, G + 1.2, 160.0))
	if _marks.has(&"side_screens_van") and van and is_instance_valid(van):
		_marks[&"side_screens_van"].global_position = van.global_position + Vector3(0, 1.2, 0)
	if chiu and is_instance_valid(chiu):
		offer(&"batteries", met and !batteries, chiu.global_position + Vector3(0, 1.1, 0), "Give him two batteries (%d)" % StoryKit.count(get_tree(), &"batteries"), &"side_screens_van", _batteries, "", Vector3(0.7, 1.0, 0.7))
		offer(&"windows", batteries and !done, chiu.global_position + Vector3(0, 1.1, 0), "Come and look at our windows", &"side_screens_van", _windows, "", Vector3(0.7, 1.0, 0.7))
	else:
		offer(&"batteries", false, Vector3.ZERO, "", &"", _batteries)
		offer(&"windows", false, Vector3.ZERO, "", &"", _windows)
	_new_windows(done)


func _make() -> void:
	van = AnimatableBody3D.new()
	van.name = "ScreensVan"
	van.sync_to_physics = false
	van.collision_layer = 1
	for b : Array in VehicleModels.SOLID["van"]:
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = b[1]
		cs.shape = bs
		cs.position = b[0]
		van.add_child(cs)
	region.add_child(van)
	VehicleModels.leave(van, null, Transform3D(), "van", "", Color(0.07, 0.22, 0.46))
	var rack := StreetKit.single("van_screens", Color.WHITE, 0.1)
	van.add_child(rack)
	rack.position = Vector3(0, 1.985, -0.35)
	_tape = AudioStreamPlayer3D.new()
	_tape.bus = &"World"
	_tape.unit_size = 16.0
	_tape.max_distance = 170.0
	_tape.max_db = 0.0
	van.add_child(_tape)
	_tape.position = Vector3(0, 2.3, 0.6)
	_engine = AudioStreamPlayer3D.new()
	_engine.stream = load("res://assets/Audio/Taiwan/scooter_idle.ogg")
	_engine.pitch_scale = 0.62
	_engine.bus = &"World"
	_engine.unit_size = 4.0
	Ear.level(_engine, -8.0)
	van.add_child(_engine)
	_engine.finished.connect(_engine.play)
	_engine.play()
	var stopped : Variant = mm().get_flag("side_screens_at", null)
	_along = float(stopped) if stopped != null and flag("side_screens_met") and !flag("side_screens_done") else 0.0
	van.global_transform = at(_along)
	_driver()


## At the wheel; or, once he has been stopped, beside his door.
func _driver() -> void:
	if chiu and is_instance_valid(chiu):
		chiu.queue_free()
	var out := flag("side_screens_met") and !flag("side_screens_done")
	var here := van.global_transform * (Vector3(1.45, 0.02, 0.9) if out else Vector3(0.42, 0.12, 1.02))
	chiu = StoryKit.npc(region, "UncleChiu", "Uncle Chiu", &"uncle_chiu", here, &"character.chiu")
	if !out:
		chiu.set_physics_process(false)
		chiu.collision_layer = 0
		StoryKit.pose.call_deferred(chiu, &"sit")
		chiu.reparent(van)
		chiu.rotation = Vector3(0, PI, 0)   # (the van's nose is its +z, a person's front his -z)
	else:
		StoryKit.face.call_deferred(chiu, here + van.global_basis.x * 3.0)


func _unmake() -> void:
	for i in dead:
		if is_instance_valid(i) and !i.is_dead and _unseen(i.global_position):
			i.queue_free()
	dead.clear()
	if chiu and is_instance_valid(chiu):
		chiu.queue_free()
	chiu = null
	van.queue_free()
	van = null


func _unseen(p: Vector3) -> bool:
	var cam := get_viewport().get_camera_3d()
	if cam == null or StorySequence.fast:
		return true
	return cam.global_position.distance_to(p) > 60.0 or cam.global_position.distance_to(p) > 22.0 and !cam.is_position_in_frustum(p + Vector3(0, 1.2, 0))


## Five of them, a little way behind.
func _followers() -> void:
	var had := dead.size()
	dead = dead.filter(func(i): return is_instance_valid(i) and !i.is_dead)
	if had > 0 and dead.is_empty():   # he has killed them all: nobody comes after the van any more
		put("side_screens_dead")
	if flag("side_screens_met") or flag("side_screens_done") or dead.size() > 0 or flag("side_screens_dead"):
		return
	var pop := PopulationManager.find(get_tree())
	if pop == null:
		return
	var behind := -van.global_basis.z
	for k in DEAD:
		var inf := pop.spawn_at(van.global_position + behind * (4.6 + 1.3 * k) + van.global_basis.x * (0.8 * (k % 3 - 1)))
		if inf:
			dead.append(inf)


func _physics_process(delta: float) -> void:
	if van == null or !is_instance_valid(van) or get_tree().paused:
		return
	_t += delta
	_tapes(delta)
	if _stands or _playing:
		return
	var p := player()
	if p == null or p.global_position.distance_to(van.global_position) > FAR:
		return
	if p:   # he brakes for people
		var q := van.global_transform.affine_inverse() * p.global_position
		if q.z > 0.0 and q.z < 5.0 and absf(q.x) < 1.35:
			return
	if _along >= length():
		_wait += delta
		if _wait > 6.0 and _unseen(van.global_position) and _unseen(WAY[0]) or StorySequence.fast:
			_wait = 0.0
			_along = 0.0
			for i in dead:
				if is_instance_valid(i) and !i.is_dead:
					i.queue_free()
			dead.clear()
			van.global_transform = at(0.0)
		return
	_along += PACE * delta
	var to := at(_along)
	van.global_position = to.origin
	van.global_basis = Basis(Quaternion(van.global_basis.orthonormalized()).slerp(Quaternion(to.basis), clampf(delta * 1.6, 0.0, 1.0)))


func _tapes(delta: float) -> void:
	_call -= delta
	if _call > 0.0 or _tape.playing or flag("side_screens_met") and !flag("side_screens_batteries"):
		return
	_call = EVERY
	var p := player()
	var close := p != null and p.global_position.distance_to(van.global_position) < 15.0
	var dies := close and !flag("side_screens_batteries")
	_tape.stream = VoiceLibrary.stream("side_screens.02" if dies else "side_screens.01")
	_tape.pitch_scale = maxf(1.0 - 0.09 * _dying, 0.66) if dies else 1.0
	_dying += int(dies)
	_tape.play()
#endregion


func tick(dt: float) -> void:
	if player() == null:
		return
	var here := van != null and is_instance_valid(van)
	if about() != here:
		sync()
		here = van != null and is_instance_valid(van)
	if !here or _playing:
		return
	var p := player().global_position
	if !flag("side_screens_met"):
		if (dead.is_empty() or dead.all(func(i): return !is_instance_valid(i) or i.is_dead)) and p.distance_to(van.global_position) < 80.0:
			_followers()
		for i in dead:
			if is_instance_valid(i) and !i.is_dead and i.perception.state != Perception.Alert.ALERTED:
				if i.global_position.distance_to(van.global_position) > 16.0 and _unseen(i.global_position) and _unseen(van.global_position - van.global_basis.z * 9.0):
					i.global_position = van.global_position - van.global_basis.z * 9.0 + van.global_basis.x * (0.8 * (dead.find(i) % 3 - 1))
				i.perception.notice_hit(van.global_position - van.global_basis.z * 4.0)
		if (open() or can_start()) and p.distance_to(van.global_position) < 4.2 and _quiet(p):
			_your_loudspeaker()
	elif flag("side_screens_met") and !flag("side_screens_done") and Engine.get_process_frames() % 4 == 0:
		sync()   # (how many batteries he has)


## Nobody after him just now.
func _quiet(p: Vector3) -> bool:
	return !EntityRegistry.get_entities(&"infected").any(func(i): return is_instance_valid(i) and !i.is_dead and i.global_position.distance_to(p) < 14.0 and i.current_state() in MusicDirector.COMBAT_STATES)


## Fine new wire in its frame: from a step away only a greyness.
func _wire(s: Node3D) -> void:
	if s == null or s.get_child_count() > 0:
		return
	s.scale = Vector3(1.4, 1.3, 1.0)
	var q := MeshInstance3D.new()
	var m := QuadMesh.new()
	m.size = Vector2(0.94, 0.94)
	q.mesh = m
	s.add_child(q)
	SideStory.see_through(q, Color(0.10, 0.115, 0.12, 0.42), 0.8)


#region What happens
func _your_loudspeaker() -> void:
	_playing = true
	if !mm().is_active(id) and !over():
		(get_parent() as SideStories).start(id)
	_tape.stop()
	var ok := await say(["side_screens.03", "side_screens.04", "side_screens.05", "side_screens.06"], {&"uncle_chiu": chiu})
	_playing = false
	if ok:
		put("side_screens_at", snappedf(_along, 0.1))
		put("side_screens_met")
		await dark(func():
			_driver()
			await StoryKit.wait(get_tree(), 0.3), 0.6, 0.8)
	ask_sync()


func _batteries(_pic) -> void:
	if _playing:
		return
	if StoryKit.count(get_tree(), &"batteries") < NEEDS:
		hint("Two, he says. The FamiWay sells them.")
		return
	_playing = true
	StoryKit.take(get_tree(), &"batteries", NEEDS)
	StoryKit.turn(chiu, player().global_position)
	var who := {&"uncle_chiu": chiu}
	SideStory.sound(region, "res://assets/Audio/Story/tape_turn.ogg", van.global_position + Vector3(0, 2, 0), 3.0, -4.0)
	var ok := await say([0.8, "side_screens.07", "side_screens.08", "side_screens.09", "side_screens.10", "side_screens.11", 1.2, "side_screens.12", 2.0, "side_screens.13", "side_screens.14"], who)
	_playing = false
	if ok:
		put("side_screens_batteries")
		_dying = 0
		_call = 3.0
	else:
		StoryKit.give(get_tree(), &"batteries", NEEDS)
	ask_sync()


## Ten minutes, and a neat wooden bar.
func _windows(_pic) -> void:
	if _playing:
		return
	_playing = true
	var h = scenes.house()
	await dark(func():
		TimeSkip.skip(get_tree(), 0.4)
		put("side_screens_at", null)
		player().global_position = h.flat_point(5.2, 3.6, 1.0)
		player().global_rotation.y = 0.0
		_playing = false
		put("side_screens_done")
		if van and is_instance_valid(van):
			_unmake()
		sync()
		_playing = true
		await StoryKit.wait(get_tree(), 1.0), 1.4, 2.0)
	var hui := scenes.who(&"ah_hui")
	if hui and hui.global_position.distance_to(player().global_position) < 14.0:
		await say([1.0, "side_screens.15"], {&"ah_hui": hui})
		put("side_screens_said")
	_playing = false
	hint("New wire, new glass, a neat wooden bar on every window. Nothing comes in through these.")
	ask_sync()


func rows() -> Array[Dictionary]:
	return [
		{"id": &"side_screens", "done": "side_screens_said", "after": ["side_screens_done"], "near": [&"ah_hui", 5.0], "home": true, "quiet": 1.0, "steps": func(): return ["side_screens.15"]},
	]


## On every window of the flat, inside.
func _new_windows(on: bool) -> void:
	var h = scenes.house()
	if h == null:
		return
	var r : Rect2 = XinyiSouthBuilder.BUILDINGS["safehouse"].rect
	var y : float = h.level(SafehouseInterior.STOREY) + 1.5
	var n := 0
	var ce := int(r.size.y / 3.5)
	for k in ce:
		var t := r.position.y + (k + 0.5) * r.size.y / ce
		if t > SafehouseInterior.Z_IN + 0.8 and t < SafehouseInterior.Z_END - 0.8:
			var s := show_if(StringName("screen_%d" % n), on, "screen_new", Vector3(SafehouseInterior.X_OUT - 0.055, y, t), -PI * 0.5)
			_wire(s)
			n += 1
	var open_x : float = XinyiSouthBuilder.BUILDINGS["safehouse"].openings[0].t0
	var cn := int(r.size.x / 3.5)
	for k in cn:
		var t := r.position.x + (k + 0.5) * r.size.x / cn
		if t > SafehouseInterior.UNIT_X + 0.8 and t + 0.7 < open_x:
			var s := show_if(StringName("screen_%d" % n), on, "screen_new", Vector3(t, y, SafehouseInterior.Z_IN + 0.055), 0.0)
			_wire(s)
			n += 1
#endregion
