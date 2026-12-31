class_name Act4Songshan
extends Node
## WP-082 stage 4b (checkpoint 0137, D-150): the plane's needs at Songshan Airport. Added by SongshanRegion in story
## mode; nothing happens before Act 3 is over (a3_done). Mission a4_plane, "The Light Aircraft" (begun by Routes:
## the plane route's mission):
## - Amy Lo has gone ahead to the flight school's hangar (she leaves the Temple Watch's camp when Act 3 ends): Zhen
##   near her, out of danger: what the plane needs, as a hint (flag a4_amy_hangar).
## - Aviation fuel: the fuel farm's hand pump fills a drum (avgas_drum) at a time; with two carried, a4_avgas. The
##   route takes them when the plane leaves.
## - The parts cage in the hangar's corner is padlocked: a crowbar (the hangar's tool cabinet keeps one) forces it
##   (a4_cage_open): the magneto and the plugs.
## - The repair: at the plane's nose, with the cage open, Amy fits the parts and runs the engine up; the noise brings
##   [constant RUNUP_WAVE] infected across the apron; when they are down, the plane is repaired (a4_plane_repaired).
##   A load during the run-up starts it again.
## WP-082 stage 4c (checkpoint 0138, D-151): mission a4_runway, "Clear the Runway", begun once the plane is repaired:
## - Four wrecks on runway 10/28 ([constant WRECKS]: two cars, a baggage train, a catering truck), each pushed off
##   onto the grass north of it (flag a4_wreck_<n>; loud); all four: a4_runway_wreckage.
## - Then, at the engine, Zhen tells Amy the runway is clear: she taxis to runway 10's threshold in three legs and the
##   engine's noise brings three waves of infected (RunwayRaid); when the last is down and the plane is at the
##   threshold, a4_runway_cleared. A load during the hold puts the plane back in the hangar and starts it again;
##   after it, the plane, Amy and the departure post wait at the threshold.
## WP-212 stage 3 (D-285): what lies on the runway drove there after the last flight out. Amy was on it and walked off it: she says so over
##   the handheld while Zhen pushes the cars (a4_wreck.*; flags a4_amy_told_1, a4_amy_told_2). In the catering truck somebody bangs on
##   the door: **Hao,** whose grandmother has had Lulu read his name every night. The door comes first, then the truck ([method let_out];
##   a4_hao_found).
## Amy's words are recorded lines (WP-211: a4_plane, a4_runway).
## [member auto_run] false (tests) waits for evaluate().

static var auto_run := true

const MISSION := &"a4_plane"
const MEET_RANGE := 6.0
const INFECTED_CLEAR := 10.0
## Amy beside the plane's nose, port side, looking at it.
const AMY_SPOT := SongshanRegion.PLANE + Vector3(-2.4, 0.0, -2.6)
## The hand pump on the fuel farm's pump stand; the parts cage in the hangar's south-west corner; the
## engine (an invisible box in front of the propeller).
const PUMP := Vector3(174.0, 1.14, -38.75)   # on a drum at the stand's apron side (the picture check: it hid behind the stand)
const CAGE := Vector3(113.6, 1.2, -7.6)
const ENGINE := SongshanRegion.PLANE + Vector3(0.0, 1.2, -3.55)
const RUNUP_WAVE := 5
## Where the run-up's infected come from: the apron and the taxiway, north and west of the hangar.
## Stage 4c: the wrecks on the runway: [name, where, size, colour, prompt]; each is pushed WRECK_PUSH north onto the
## grass. The baggage train's prompt names it.
const RUNWAY_MISSION := &"a4_runway"
const WRECKS := [["WreckCar", Vector3(-150.0, 0.0, -96.0), Vector3(1.8, 1.4, 4.4), Color(0.75, 0.75, 0.78), "Push the car off the runway"],
	["WreckBaggage", Vector3(-40.0, 0.0, -104.0), Vector3(1.6, 1.3, 9.0), Color(0.85, 0.65, 0.12), "Push the baggage train off the runway"],
	["WreckCar2", Vector3(60.0, 0.0, -92.0), Vector3(1.8, 1.4, 4.4), Color(0.6, 0.12, 0.1), "Push the car off the runway"],
	["WreckCatering", Vector3(170.0, 0.0, -100.0), Vector3(2.4, 2.6, 6.0), Color(0.92, 0.92, 0.9), "Push the catering truck off the runway"]]
const WRECK_PUSH := Vector3(0.0, 0.0, -34.0)
const RUNUP_FROM := [Vector3(90.0, 0.0, -50.0), Vector3(110.0, 0.0, -58.0), Vector3(132.0, 0.0, -60.0), Vector3(150.0, 0.0, -56.0),
	Vector3(100.0, 0.0, -44.0)]

var region : SongshanRegion
var amy : Survivor
var pump : StaticBody3D
var cage : StaticBody3D
var engine : StaticBody3D
## The run-up's infected (tests).
var runup : Array = []
## Stage 4c: the wrecks (in WRECKS' order), the hold.
var wrecks : Array[StaticBody3D] = []
var raid : RunwayRaid
var hao : Survivor
const CATERING := 3
const BANG := "res://assets/Audio/Story/truck_bang.ogg"
const DOOR := "res://assets/Audio/Story/truck_door.ogg"
const HAO_GOES := Vector3(150.0, 0.0, 40.0)   # south, to the gate and the lanes behind it
## Where the story is (tests): "" (Act 3 not over), "waiting", "met", "runup", "repaired", "hold", "cleared".
var stage := ""
var sequence : StorySequence
## Every line spoken so far (tests).
var spoken : Array[String] = []
var _busy := false


func _ready() -> void:
	add_to_group(&"act4_songshan")
	if auto_run:
		evaluate.call_deferred()


func mm() -> Node:
	return get_node_or_null(^"/root/MissionManager")


func flag(f: String) -> bool:
	return bool(mm().get_flag(f, false)) if mm() else false


func evaluate() -> void:
	if _busy or mm() == null:
		return
	_busy = true
	region = get_parent() as SongshanRegion
	while is_inside_tree() and !flag("a3_done"):
		await get_tree().create_timer(1.0).timeout
	if !is_inside_tree() or region == null:
		return
	_place()
	stage = "repaired" if flag("a4_plane_repaired") else "waiting"
	if !flag("a4_amy_hangar"):
		while is_inside_tree():
			var p := StoryKit.player(get_tree())
			if p and is_instance_valid(amy) and p.global_position.distance_to(amy.global_position) < MEET_RANGE and _infected_near(p.global_position) == 0:
				break
			await get_tree().create_timer(0.4).timeout
		if !is_inside_tree():
			return
		StoryKit.face(amy, StoryKit.player(get_tree()).global_position)
		mm().set_flag("a4_amy_hangar", true)
		var first := []
		if !flag("a3_amy_runway"):   # WP-212: she says it here, if they have not met since
			mm().set_flag("a3_amy_runway", true)
			first = ["a3_lastship.04", 0.6]
		say(first + ["a4_plane.01", "a4_plane.02", "a4_plane.03", "a4_plane.04"])
	if stage != "repaired":
		stage = "met"
	if flag("a4_runway_cleared"):
		stage = "cleared"
	elif flag("a4_plane_repaired"):
		_runway_begin()
	_busy = false


## Amy, the pump, the cage and the engine (always there in story mode once Act 3 is over).
func _place() -> void:
	if amy == null:
		amy = StoryKit.npc(region, "AmyLo", "Amy Lo", &"amy_lo", AMY_SPOT, &"character.amy")
		StoryKit.face(amy, SongshanRegion.PLANE + Vector3(0, 0, -2.0))
		var ot := ObjectiveTarget.new()
		ot.target_id = &"a4_amy"
		amy.add_child(ot)
	if pump == null:
		pump = StoryKit.prop(region, "AvgasPump", PUMP, "Fill a drum with avgas", &"a4_avgas_pump", fill_drum, "hand_pump", Vector3(0.5, 0.5, 0.3))
		var drum := StreetKit.single("drum", Color(0.12, 0.27, 0.46), 0.5)   # what it stands on (WP-204: it hung in the air)
		drum.position.y = -PUMP.y
		pump.add_child(drum)
		var round_it := CollisionShape3D.new()
		var cyl := CylinderShape3D.new()
		cyl.radius = 0.3
		cyl.height = 0.88
		round_it.shape = cyl
		round_it.position.y = 0.44 - PUMP.y
		pump.add_child(round_it)
	if cage == null:
		cage = StoryKit.prop(region, "PartsCage", CAGE, "The parts cage", &"a4_parts_cage", open_cage, "cage_parts", Vector3(3.0, 2.4, 2.4), PI)
	if engine == null:
		engine = StoryKit.prop(region, "PlaneEngine", ENGINE, "Work on the engine with Amy", &"a4_engine", repair, "", Vector3(1.2, 1.2, 0.4))   # the plane's own
		engine.reparent(region.plane)   # it taxis with the plane (stage 4c)
	if wrecks.is_empty():
		for i in WRECKS.size():
			var w : Array = WRECKS[i]
			var at : Vector3 = w[1] + (WRECK_PUSH if flag("a4_wreck_%d" % i) else Vector3.ZERO)
			var b := StoryKit.prop(region, w[0], at + Vector3(0, (w[2] as Vector3).y * 0.5, 0), w[4], StringName("a4_wreck_%d" % i), push_wreck.bind(i), "", w[2])
			_wreck_look(b, w[0], w[3], w[2])
			wrecks.append(b)
	if flag("a4_runway_cleared"):
		_at_threshold()
	_refresh()
	if !flag("a4_hao_found"):
		_banging()


func _refresh() -> void:
	_relabel(cage, "The parts cage (open)" if flag("a4_cage_open") else "Force the parts cage")
	var e := "Work on the engine with Amy"
	if flag("a4_runway_cleared"):
		e = "B-07216, at the threshold"
	elif flag("a4_runway_wreckage"):
		e = "Tell Amy the runway is clear"
	elif flag("a4_plane_repaired"):
		e = "B-07216, repaired"
	_relabel(engine, e)
	for i in wrecks.size():
		if flag("a4_wreck_%d" % i):
			_relabel(wrecks[i], "Pushed clear")
		elif i == CATERING:
			_relabel(wrecks[i], "Open the catering truck's door" if flag("a4_plane_repaired") and !flag("a4_hao_found") else String(WRECKS[i][4]))


## The fuel farm's hand pump: a drum of avgas at a time, while Zhen carries fewer than two.
func fill_drum(_pic = null) -> void:
	var n := StoryKit.count(get_tree(), &"avgas_drum")
	if n >= 2:
		StoryKit.hint(get_tree(), "You carry two drums of avgas already.")
		return
	StoryKit.give(get_tree(), &"avgas_drum", 1)
	n += 1
	if n >= 2:
		mm().set_flag("a4_avgas", true)
		StoryKit.hint(get_tree(), "You pump the second drum full. Two drums of avgas: enough to reach Okinawa, Amy says, with a tailwind.")
	else:
		StoryKit.hint(get_tree(), "You work the hand pump until the drum is full of avgas. One more.")


## The parts cage: a crowbar forces it.
func open_cage(_pic = null) -> void:
	if flag("a4_cage_open"):
		StoryKit.hint(get_tree(), "The cage is open. Amy has what she needs from it.")
		return
	if StoryKit.count(get_tree(), &"crowbar") <= 0:
		StoryKit.hint(get_tree(), "A parts cage, padlocked. A crowbar would do it: the hangar's tool cabinet, maybe.")
		return
	mm().set_flag("a4_cage_open", true)
	_refresh()
	StoryKit.hint(get_tree(), "The crowbar bites and the hasp gives. On the shelf: a magneto and a box of plugs, still in their wrapping.")
	var ns := get_node_or_null(^"/root/NoiseSystem")
	if ns:
		ns.emit_noise(CAGE, 20.0, 0.6, NoiseEvent.Type.IMPACT, self)


## The engine: with the parts, Amy fits them and runs the engine up; the noise brings the infected; held, repaired.
func repair(_pic = null) -> void:
	if flag("a4_plane_repaired"):
		_engine_after_repair()
		return
	if stage == "runup":
		return
	if !flag("a4_amy_hangar"):
		StoryKit.hint(get_tree(), "The light aircraft's engine. Amy Lo would know what it needs.")
		return
	if !flag("a4_cage_open"):
		say(["a4_plane.05"])
		return
	stage = "runup"
	say(["a4_plane.06", 1.2, "a4_plane.07"])
	StoryKit.hint(get_tree(), "The engine catches and roars. Every dead thing on the field turns toward it: hold them off while Amy runs it up.")
	var ns := get_node_or_null(^"/root/NoiseSystem")
	if ns:
		ns.emit_noise(SongshanRegion.PLANE, 120.0, 1.0, NoiseEvent.Type.VEHICLE, self)
	runup.clear()
	var pop := PopulationManager.find(get_tree())
	if pop:
		var map := region.get_world_3d().navigation_map
		for k in RUNUP_WAVE:
			var at : Vector3 = RUNUP_FROM[k % RUNUP_FROM.size()]
			var nav := NavigationServer3D.map_get_closest_point(map, at)
			var inf := pop.spawn_at(nav if nav != Vector3.ZERO else at)
			if inf:
				inf.perception.notice_hit(SongshanRegion.PLANE + Vector3(0, 0, -6.0))
				runup.append(inf)
	while is_inside_tree():
		var alive := 0
		for inf in runup:
			if is_instance_valid(inf) and !inf.is_dead and (pop == null or pop.managed.has(inf)):
				alive += 1
		if alive == 0:
			break
		await get_tree().create_timer(0.5).timeout
	if !is_inside_tree():
		return
	mm().set_flag("a4_plane_repaired", true)
	stage = "repaired"
	_refresh()
	say(["a4_plane.08", "a4_plane.09", "a4_plane.10"])
	_runway_begin()


#region Stage 4c: the runway
func _runway_begin() -> void:
	var m := mm()
	if m.is_active(RUNWAY_MISSION) or m.is_completed(RUNWAY_MISSION) or flag("a4_runway_done") or flag("a4_runway_cleared"):
		return
	m.start(RUNWAY_MISSION)


## A wreck on the runway, pushed onto the grass north of it (once Act 3 is over).
func push_wreck(_pic = null, i := 0) -> void:
	if flag("a4_wreck_%d" % i):
		return
	if !flag("a4_plane_repaired"):
		StoryKit.hint(get_tree(), "Wreckage on the runway. It only matters once the plane can fly.")
		return
	if i == CATERING and !flag("a4_hao_found"):
		let_out()
		return
	var b := wrecks[i]
	mm().set_flag("a4_wreck_%d" % i, true)
	_relabel(b, "Pushed clear")
	var to := b.global_position + WRECK_PUSH
	if StorySequence.fast:
		b.global_position = to
	else:
		var tw := b.create_tween()
		tw.tween_property(b, ^"global_position", to, 4.0).set_trans(Tween.TRANS_SINE)
	var ns := get_node_or_null(^"/root/NoiseSystem")
	if ns:
		ns.emit_noise(b.global_position, 35.0, 0.7, NoiseEvent.Type.IMPACT, self)
	var left := 0
	for k in WRECKS.size():
		if !flag("a4_wreck_%d" % k):
			left += 1
	if left == 0:
		mm().set_flag("a4_runway_wreckage", true)
		_refresh()
		say(_amy_tells(i) + ["a4_runway.02"])
		StoryKit.hint(get_tree(), "Runway 10/28 is clear, end to end. Tell Amy.")
	else:
		var words := _amy_tells(i)
		if !words.is_empty():
			say(words)
		StoryKit.hint(get_tree(), "You get your shoulder to it and it rolls onto the grass, scraping. %d left on the runway." % left)


## What Amy has to say about it, over the handheld: the cars drove after a flight she was on. In two parts, a car each.
func _amy_tells(i: int) -> Array:
	if !String(WRECKS[i][0]).begins_with("WreckCar"):
		return []
	if !flag("a4_amy_told_1"):
		mm().set_flag("a4_amy_told_1", true)
		return ["a4_wreck.zhen_1", 0.8, "a4_wreck.amy_1", "a4_wreck.zhen_2", 0.8, "a4_wreck.amy_2", 0.8]
	if !flag("a4_amy_told_2"):
		mm().set_flag("a4_amy_told_2", true)
		return [0.6, "a4_wreck.zhen_3", 1.0, "a4_wreck.amy_3", 1.2]
	return []


## A fist on the inside of a steel door, for as long as nobody opens it.
func _banging() -> void:
	var called := false
	while is_inside_tree() and !flag("a4_hao_found"):
		var p := StoryKit.player(get_tree())
		var b := wrecks[CATERING] if wrecks.size() > CATERING else null
		if flag("a4_plane_repaired") and p and is_instance_valid(b) and p.global_position.distance_to(b.global_position) < 34.0 and stage != "hao":
			_sound(b, BANG)
			if !called and p.global_position.distance_to(b.global_position) < 11.0 and get_tree().get_first_node_in_group(&"story_sequence") == null:
				called = true
				say(["a4_hao.01", 0.5, "a4_hao.zhen_1"], null, {&"hao_truck": b})
			await get_tree().create_timer(6.5).timeout
		else:
			await get_tree().create_timer(0.8).timeout


func _sound(at: Node3D, path: String) -> void:
	var a := AudioStreamPlayer3D.new()
	a.stream = load(path)
	a.unit_size = 7.0
	a.max_distance = 70.0
	a.bus = &"SFX" if AudioServer.get_bus_index(&"SFX") >= 0 else &"Master"
	at.add_child(a)
	a.finished.connect(a.queue_free)
	a.play()


## The catering truck's door. Two weeks of chicken with rice.
func let_out() -> void:
	if stage == "hao" or flag("a4_hao_found"):
		return
	var p := StoryKit.player(get_tree())
	if _infected_near(p.global_position) > 0:
		StoryKit.hint(get_tree(), "Not with them this close. Whoever is in there is safer than you are.")
		return
	var before := stage
	stage = "hao"
	var b := wrecks[CATERING]
	var back : Vector3 = b.global_position + Vector3(0, -(WRECKS[CATERING][2] as Vector3).y * 0.5, 0)
	_sound(b, DOOR)
	var rear := _open_doors(b)
	await StoryKit.wait(get_tree(), 1.0)
	if !is_inside_tree():
		return
	hao = StoryKit.npc(region, "Hao", "Hao", &"hao", back + Vector3(0.0, 0.85, rear - 0.9), &"character.hao")
	hao.set_physics_process(false)
	StoryKit.face(hao, p.global_position)
	var out := back + Vector3(0.1, 0.05, rear + 1.5)
	var t := create_tween()
	t.tween_property(hao, ^"global_position", back + Vector3(0.0, 0.85, rear + 0.1), 0.05 if StorySequence.fast else 0.7)
	t.tween_property(hao, ^"global_position", out, 0.05 if StorySequence.fast else 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished
	if !is_inside_tree():
		return
	hao.set_physics_process(true)
	StoryKit.turn(hao, p.global_position)
	await say(["a4_hao.02", "a4_hao.zhen_2", "a4_hao.03", 0.4, "a4_hao.zhen_3", 0.5, "a4_hao.04", "a4_hao.zhen_4", 1.6, "a4_hao.05", 2.0, "a4_hao.06", 1.4, "a4_hao.07"]).finished
	if !is_inside_tree():
		return
	mm().set_flag("a4_hao_found", true)
	stage = before
	StoryKit.give(get_tree(), &"bento", 2)
	StoryKit.hint(get_tree(), "Hao has pressed two airline meals on you: chicken with rice.")
	_refresh()
	if is_instance_valid(hao):
		hao.walk_to(HAO_GOES)
	_home(hao)
	await StoryKit.wait(get_tree(), 3.0)
	if is_inside_tree() and get_tree().get_first_node_in_group(&"story_sequence") == null:
		say(["a4_hao.amy"])


## The body's back doors stand open: the dark inside, a leaf on each side. Returns how far behind the prop's middle they are.
func _open_doors(b: StaticBody3D) -> float:
	var body := AABB()
	for v in b.find_children("*", "GeometryInstance3D", true, false):   # as it stands there
		var box := (b.global_transform.affine_inverse() * (v as GeometryInstance3D).global_transform) * (v as GeometryInstance3D).get_aabb()
		body = box if body.size == Vector3.ZERO else body.merge(box)
	var rear := body.end.z
	var foot := -(WRECKS[CATERING][2] as Vector3).y * 0.5
	var inside := StandardMaterial3D.new()
	inside.albedo_color = Color(0.025, 0.026, 0.03)
	inside.roughness = 1.0
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.80, 0.80, 0.78)
	skin.roughness = 0.5
	var w := body.size.x * 0.44
	var h := body.end.y - foot - 1.0
	var parts := [[Vector3(w * 2.0, h, 0.02), Vector3(0, foot + 0.86 + h * 0.5, rear + 0.015), 0.0, inside]]
	for side in [-1.0, 1.0]:
		parts.append([Vector3(w, h, 0.035), Vector3(side * (w + w * 0.5 * cos(1.95) * -1.0), foot + 0.86 + h * 0.5, rear + w * 0.5 * sin(1.95)), side * 1.95, skin])
	for q in parts:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = q[0]
		bm.material = q[3]
		mi.mesh = bm
		mi.position = q[1]
		mi.rotation.y = q[2]
		b.add_child(mi)
	return rear


## Over the wall and home.
func _home(who: Survivor) -> void:
	while is_inside_tree() and is_instance_valid(who):
		var p := StoryKit.player(get_tree())
		if who.global_position.distance_to(HAO_GOES) < 4.0 or p and p.global_position.distance_to(who.global_position) > 60.0:
			who.queue_free()
			return
		await get_tree().create_timer(1.0).timeout


## The engine once the plane is repaired: the runway's state, or the hold.
func _engine_after_repair() -> void:
	if flag("a4_runway_cleared"):
		say(["a4_runway.05"])
	elif stage == "hold":
		return
	elif flag("a4_runway_wreckage"):
		hold()
	else:
		say(["a4_runway.01"])


## The hold: Amy taxis to the threshold; RunwayRaid's three waves come for the plane.
func hold() -> void:
	if stage == "hold" or flag("a4_runway_cleared") or !flag("a4_runway_wreckage"):
		return
	stage = "hold"
	say(["a4_runway.03"], region.plane)
	StoryKit.hint(get_tree(), "Amy climbs in and taxis for runway 10's threshold. Across the field the dead turn toward the engine: keep them off the plane.")
	if is_instance_valid(amy):
		amy.visible = false   # in the cockpit
		amy.process_mode = Node.PROCESS_MODE_DISABLED
	raid = RunwayRaid.new()
	raid.name = "RunwayRaid"
	raid.region = region
	raid.plane = region.plane
	raid.fast = StorySequence.fast
	add_child(raid)
	raid.start()
	await raid.raid_won
	if !is_inside_tree():
		return
	mm().set_flag("a4_runway_cleared", true)
	if raid.touched > 0:   # WP-089 (D-154): the dead reached the plane: the plane's bitter ending
		mm().set_flag("a4_runway_breached", true)
	stage = "cleared"
	_at_threshold()
	_refresh()
	say(["a4_runway.04"])


## The plane, Amy and the departure post at the threshold (after the hold, and on a load after it).
func _at_threshold() -> void:
	RunwayRaid.park(region.plane)
	if is_instance_valid(amy):
		amy.visible = true
		amy.process_mode = Node.PROCESS_MODE_INHERIT
		amy.global_position = RunwayRaid.THRESHOLD + Vector3(-3.0, 0.0, 3.0)
		StoryKit.face(amy, RunwayRaid.THRESHOLD)
	if region.departure:
		region.departure.global_position = RunwayRaid.THRESHOLD + Vector3(-6.0, 0.02, 6.0)
#endregion


## A wreck's look: a crashed car, the baggage tug and its carts, the catering truck (WP-204: the city's own models). Local frame: the prop's centre, the ground at -size.y / 2.
func _wreck_look(b: StaticBody3D, kind: String, col: Color, size: Vector3) -> void:
	var foot := Transform3D(Basis.IDENTITY, Vector3(0, -size.y * 0.5, 0))
	match kind:
		"WreckBaggage":
			var train := StreetKit.single("bag_carts", Color.WHITE, 0.5)
			train.transform = foot.rotated_local(Vector3.UP, PI * 0.5)
			b.add_child(train)
		"WreckCatering":
			foot = foot.rotated_local(Vector3.UP, PI)   # its back doors to the south, where Zhen comes from
			VehicleModels.leave(b, null, foot, "delivery", "", col)
			for w : Vector3 in [Vector3(-0.69, 0.34, 1.7), Vector3(0.69, 0.34, 1.7), Vector3(-0.69, 0.34, -1.7), Vector3(0.69, 0.34, -1.7)]:   # that model comes without
				var wheel := MeshInstance3D.new()
				wheel.mesh = VehicleModels.mesh("wheel_steel")
				wheel.position = foot * w
				b.add_child(wheel)
		_:
			VehicleModels.leave(b, null, foot, "sedan", "crash", col)


## Amy and Zhen speak; a new line cuts an old one short. [param amy_at]: where her voice comes from (the plane, once she sits in it).
func say(steps: Array, amy_at: Node3D = null, others := {}) -> StorySequence:
	if sequence and is_instance_valid(sequence):
		sequence.stop()
	var sp := {&"zhen": StoryKit.player(get_tree())}
	var from : Node3D = amy_at if amy_at else amy
	if from and is_instance_valid(from):
		sp[&"amy_lo"] = from
	if hao and is_instance_valid(hao):
		sp[&"hao"] = hao
	sp.merge(others)
	sequence = StorySequence.play(self, steps, sp)
	sequence.line_started.connect(func(id: String): spoken.append(id))
	return sequence


func _infected_near(at: Vector3) -> int:
	var n := 0
	for inf in EntityRegistry.get_entities(&"infected"):
		if inf is Node3D and is_instance_valid(inf) and !bool(inf.get("is_dead")) and (inf as Node3D).global_position.distance_to(at) < INFECTED_CLEAR:
			n += 1
	return n


func _relabel(prop: Node, text: String) -> void:
	if is_instance_valid(prop) and prop.get("interaction_text") != text:
		prop.set("text", text)
		prop.set("interaction_text", text)
		prop.emit_signal(&"object_state_updated", text)
