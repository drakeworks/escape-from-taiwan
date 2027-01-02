class_name TruckRun
extends Node3D
## WP-213, "The Last Truck": evening collection. The yellow truck at the end of Lane A, one can of petrol, and Für Elise all the way down Xinyi Road: the
## dead run after it as everybody always has, and it goes through Penglai's gate. A child of Act2Director from Lulu's news until Zhen is in the lab.
## - The driver's seat: gloves, a card, the keys. A can in the tank: a2_truck_started; the abandoned [GarbageTruck] becomes a [DrivableCar] (body
##   "garbage"), Zhen at the wheel, no faster than [constant TOP] km/h.
## - Lane A: Ah-Hui comes out with two bags (Jun alive).
## - Xinyi Road: the dead come out of the lanes and follow, three, then thirty ([constant CROWD]).
## - The gate on Songren Road: Commander Ko; a barrier; the yard. a2_truck_used, a2_lab_in. The guards are kept busy: they let Zhen be while there are dead
##   in the yard, and the two inside have gone to the gate. The truck plays on until its battery is flat.
## Only the flags are saved: loaded on the way, the truck stands at the kerb again, tank full; loaded later, it stands in the yard, silent.

const TOP := 27.0
const CROWD := 30
const CROWD_SPEED := 5.2
const SEE := 12.0
const GATE := Vector3(345.0, NangangLab.G, -25.0)
const STOP := Vector3(366.0, 0.0, -25.0)
const LANE_A := Vector3(-41.0, 0.15, 113.0)          # where she comes running from
const KERB := Vector3(-40.4, 0.15, 97.2)
const MUSIC := "res://assets/Audio/Ambience/fur_elise_worn.ogg"      # out of tune, and extremely loud
## Where the dead can run after it: nothing walks on the big roads otherwise, so they have no navigation of their own. In cells of [constant CELL] m,
## those that are free (x, z): Xinyi Road, Songren Road as far as the gate.
const ROADS := [Rect2(-70.0, 72.0, 402.0, 32.0), Rect2(304.0, -46.0, 28.0, 118.0)]
const CELL := 2.0
const BATTERY := 420.0                                # seconds it plays on in the yard
## From the roads' cells to the pavements beside them.
const LINKS := [[Vector3(-41.0, 0.06, 95.0), Vector3(-41.0, 0.16, 99.5)], [Vector3(329.0, 0.06, -25.0), Vector3(333.5, NangangLab.G, -25.0)], [Vector3(329.0, 0.06, -23.0), Vector3(333.5, NangangLab.G, -22.5)]]
const POSTS := [Vector3(357.0, NangangLab.G, -33.0), Vector3(361.0, NangangLab.G, -28.5), Vector3(362.5, NangangLab.G, -21.5), Vector3(358.0, NangangLab.G, -16.0), Vector3(368.0, NangangLab.G, -36.0), Vector3(369.0, NangangLab.G, -13.5),
	Vector3(373.0, NangangLab.G, -30.0), Vector3(374.0, NangangLab.G, -19.0)]

var director : Node                                   # Act2Director
var region : Node3D
var old : GarbageTruck
var car : DrivableCar
var seat : Node3D
var music : AudioStreamPlayer3D
var crowd : Array[Infected] = []
var guards : Array = []
var stage := ""                                       # "", "waiting", "driving", "gate", "yard", "done" (tests)
var spawned := 0
var _settings : InfectedSettings
var _late : InfectedSettings
var _t := 0.0
var _spawn_t := 0.0
var _noise_t := 0.0
var _follow_t := 0.0
var _playing_for := 0.0
var _held := false
var _busy := false
var _said := {}
var _barrier : Array[RigidBody3D] = []
var nav : NavigationRegion3D


func _ready() -> void:
	name = "TruckRun"
	var xs := region.find_child("XinyiSouth", true, false) if region else null
	old = xs.get("garbage_truck") if xs else null
	_settings = (load("res://game/characters/infected/walker.tres") as InfectedSettings).duplicate()
	_settings.run_speed = CROWD_SPEED
	_late = _settings.duplicate()
	_late.run_speed = CROWD_SPEED * 1.7
	stage = "waiting"
	if flag("a2_truck_used"):
		if old:
			old.gone()
		_left_in_yard()
		stage = "done"
	elif flag("a2_truck_started"):
		_the_truck()
	elif old:
		_seat()


func mm() -> Node:
	return get_node_or_null(^"/root/MissionManager")


func flag(f: String) -> bool:
	return bool(mm().get_flag(f, false)) if mm() else false


func _say(steps: Array, wait := true, extra := {}) -> void:
	await director.call("_say", steps, wait, extra)


## Says it once, when nobody else is speaking.
func _once(id: String, steps: Array, extra := {}) -> void:
	if _said.has(id) or _busy:
		return
	_said[id] = true
	_busy = true
	await _say(steps, true, extra)
	_busy = false


#region The truck at the kerb
func _seat() -> void:
	# The driver's side, from the road; the cab's step is 0.6 m up.
	seat = StoryKit.prop(self, "TruckSeat", GarbageTruck.POS + Vector3(2.72, 1.42, -1.22), "The driver's seat", &"a2_truck", _use_seat, "", Vector3(1.1, 0.9, 0.5), PI)


func _use_seat(pic) -> void:
	var say := func(t: String):
		if pic and pic.has_method("send_hint"):
			pic.send_hint(null, t)
	if StoryKit.count(get_tree(), &"fuel_can") <= 0:
		say.call("The keys are in it; the tank is empty (one can of petrol). On the seat, work gloves, folded, and a card: \"Monday, Tuesday, Thursday, Friday, Saturday. Lane A: wait for the old man on the fourth floor of number 6. He's slow.\"")
		return
	StoryKit.take(get_tree(), &"fuel_can", 1)
	say.call("Five litres. The key turns, and the loudspeaker with it.")
	start()


func start() -> void:
	mm().set_flag("a2_truck_started", true)
	if seat and is_instance_valid(seat):
		seat.queue_free()
		seat = null
	_the_truck()
	var p := StoryKit.player(get_tree())
	if p:
		await get_tree().physics_frame
		await get_tree().physics_frame
		car.enter(p)
	StoryKit.hint(get_tree(), "East along Xinyi Road, left into Songren Road, and in at the main gate. Slowly: they have to be able to follow.")


func _the_truck() -> void:
	if old:
		old.gone()
	car = DrivableCar.new()
	car.name = "GarbageTruckDriven"
	car.body_kind = &"garbage"
	car.top_speed = TOP
	car.fuel = 25.0
	car.remove_from_group("save_object_state")
	car.position = GarbageTruck.POS + Vector3(0.4, 0.75, 0.0)
	car.rotation.y = PI * 0.5
	region.add_child(car)
	car.remove_from_group("save_object_state")   # the flags say where it is
	_dress(car)
	_music(car)
	_road_nav()
	car.entered.connect(func(_p): _playing_for = 0.0)
	_gate_barrier()
	stage = "driving"


## The city's letters on its sides and the lamp on its roof.
func _dress(on: Node3D) -> void:
	for side : float in [1.0, -1.0]:
		for spec : Array in [["臺北市環保局", 0.10, 64], ["清潔隊  TAIPEI", -0.16, 40]]:
			var l := Label3D.new()
			l.text = spec[0]
			l.font = GarbageTruck.FONT
			l.font_size = spec[2]
			l.pixel_size = 0.004
			l.modulate = Color(0.1, 0.35, 0.2)
			l.outline_size = 0
			l.shaded = true
			l.position = Vector3(side * 1.222, 1.55 + float(spec[1]), -1.75)
			l.rotation.y = side * PI * 0.5
			l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			on.add_child(l)
	var lamp := OmniLight3D.new()
	lamp.name = "Beacon"
	lamp.light_color = Color(1.0, 0.55, 0.1)
	lamp.omni_range = 11.0
	lamp.shadow_enabled = false
	lamp.position = Vector3(0, 2.75, 1.5)
	on.add_child(lamp)


func _music(on: Node3D) -> void:
	music = AudioStreamPlayer3D.new()
	music.name = "Music"
	music.bus = &"World"
	music.stream = load(MUSIC)   # (looped: its import)
	music.position = Vector3(0, 2.3, 1.9)
	music.unit_size = 14.0
	Ear.level(music, -9.0, 2.0)
	music.max_distance = 160.0
	on.add_child(music)
	music.play()


## Lays the navigation over the roads' free cells, a row of cells a frame, and joins it to the pavements of Xinyi South and to the lab's forecourt.
func _road_nav() -> void:
	var space := region.get_world_3d().direct_space_state
	var box := BoxShape3D.new()
	box.size = Vector3(CELL + 0.6, 1.0, CELL + 0.6)
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = box
	q.collision_mask = 1
	if car:
		q.exclude = [car.get_rid()]
	var verts := PackedVector3Array()
	var ids := {}
	var polys : Array[PackedInt32Array] = []
	var id_of := func(ix: int, iz: int) -> int:
		var k := Vector2i(ix, iz)
		if !ids.has(k):
			ids[k] = verts.size()
			verts.append(Vector3(ix * CELL, 0.06, iz * CELL))
		return ids[k]
	var seen := {}
	for r : Rect2 in ROADS:
		for ix in range(int(floor(r.position.x / CELL)), int(ceil(r.end.x / CELL))):
			for iz in range(int(floor(r.position.y / CELL)), int(ceil(r.end.y / CELL))):
				if seen.has(Vector2i(ix, iz)):
					continue
				seen[Vector2i(ix, iz)] = true
				q.transform = Transform3D(Basis(), Vector3((ix + 0.5) * CELL, 0.85, (iz + 0.5) * CELL))
				if space.intersect_shape(q, 1).is_empty():
					polys.append(PackedInt32Array([id_of.call(ix, iz), id_of.call(ix + 1, iz), id_of.call(ix + 1, iz + 1), id_of.call(ix, iz + 1)]))
			if ix % 6 == 0:
				await get_tree().physics_frame
				if !is_inside_tree():
					return
	var mesh := NavigationMesh.new()
	mesh.set_vertices(verts)
	for poly in polys:
		mesh.add_polygon(poly)
	nav = NavigationRegion3D.new()
	nav.name = "RoadNav"
	nav.navigation_mesh = mesh
	add_child(nav)
	for l : Array in LINKS:
		var link := NavigationLink3D.new()
		link.start_position = l[0]
		link.end_position = l[1]
		add_child(link)


## What the guards have put across their gateway: it goes flying.
func _gate_barrier() -> void:
	for i in 4:
		var b := RigidBody3D.new()
		b.name = "GateBarrier%d" % i
		b.mass = 9.0
		b.collision_layer = 1
		b.collision_mask = 1
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(1.9, 0.95, 0.4)
		cs.shape = bs
		cs.position.y = 0.48
		b.add_child(cs)
		b.add_child(StreetKit.single("barricade", Color.WHITE, -0.2))
		b.position = GATE + Vector3(-0.4, 0.05, -3.9 + i * 2.45)
		b.rotation.y = PI * 0.5
		b.freeze = true
		region.add_child(b)
		_barrier.append(b)


## Loaded after it: it stands across the yard, and its battery is flat.
func _left_in_yard() -> void:
	var at = mm().get_flag("a2_truck_at", [STOP.x, STOP.z, 0.6])
	if !(at is Array) or (at as Array).size() < 3:
		at = [STOP.x, STOP.z, 0.6]
	var t := Transform3D(Basis(Vector3.UP, float(at[2])), Vector3(float(at[0]), NangangLab.G - 0.13, float(at[1])))
	var n := Node3D.new()
	n.name = "GarbageTruckLeft"
	region.add_child(n)
	n.global_transform = t
	var mi := MeshInstance3D.new()
	mi.mesh = VehicleModels.mesh("garbage", GarbageTruck.YELLOW)
	n.add_child(mi)
	var body := StaticBody3D.new()
	body.collision_layer = 1
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(GarbageTruck.WIDTH, 3.2, GarbageTruck.LENGTH)
	cs.shape = bs
	cs.position = Vector3(0, 1.6, 0)
	body.add_child(cs)
	n.add_child(body)
#endregion


#region On the road
func _physics_process(delta: float) -> void:
	_t += delta
	var p := StoryKit.player(get_tree())
	if p == null:
		return
	if stage == "waiting":
		if old and p.global_position.distance_to(GarbageTruck.POS) < SEE and !flag("a2_truck_seen"):
			mm().set_flag("a2_truck_seen", true)
			_once("seen", ["a2_truck.01"])
		return
	if car == null or !is_instance_valid(car):
		return
	var lamp := car.get_node_or_null(^"Beacon") as OmniLight3D
	if lamp:
		lamp.light_energy = 3.0 if fmod(_t, 1.2) < 0.45 else 0.0
	if driven():
		_out_of_the_way(delta)
	if stage in ["driving", "gate"]:
		_drive(delta, p)
	elif stage == "yard":
		_in_the_yard(delta, p)


## Nobody at the gate stands still before eight tonnes of garbage truck: whoever of the guards is in front of it steps to the nearer side.
func _out_of_the_way(delta: float) -> void:
	var lab = director.get("lab") if director else null
	if lab == null or car.speed_kmh() < 0.5 and car.throttle_input == 0.0 or car.global_position.x < 300.0:
		return
	for g in lab.guards:
		if !is_instance_valid(g) or g.is_dead:
			continue
		var l : Vector3 = car.global_transform.affine_inverse() * (g as Node3D).global_position
		if l.z > 0.0 and l.z < 12.0 and absf(l.x) < 2.5 and absf(l.y) < 2.5:
			(g as CharacterBody3D).move_and_collide(car.global_basis.x.normalized() * (1.0 if l.x >= 0.0 else -1.0) * 3.4 * delta)


func driven() -> bool:
	return car != null and is_instance_valid(car) and car.is_driving()


func _drive(delta: float, p: Node3D) -> void:
	var at := car.global_position
	# It has to be slow enough for them; the tune falters if he is too fast for it.
	var kmh := car.speed_kmh()
	if music:
		music.pitch_scale = 1.0 if kmh < 25.0 else 1.0 + 0.045 * sin(_t * 9.0)
	_noise(delta, at)
	if !driven():
		return
	_ah_hui(at)
	_spawn_t -= delta
	if _spawn_t <= 0.0 and kmh > 5.0 and at.x > -30.0:
		_spawn_t = 2.6 if spawned < 3 else 1.3
		_one_more(at)
	_follow(delta, at)
	if spawned >= 3 and at.x > 10.0:
		_once("come", ["a2_truck.05"])
	if at.x > 75.0:
		_once("lulu", ["a2_truck.06", 0.8, "a2_truck.07"])
	if stage == "driving" and at.x > 300.0 and at.z < 42.0:
		_hail()
	if at.x > NangangLab.AREA.position.x + 6.0 and NangangLab.AREA.has_point(Vector2(at.x, at.z)):
		_through()


func _noise(delta: float, at: Vector3) -> void:
	_noise_t -= delta
	if _noise_t <= 0.0:
		_noise_t = 3.0
		NoiseSystem.emit_noise(at + Vector3(0, 3.4, 0), 34.0, 0.9, NoiseEvent.Type.ALARM, car)
		_follow_t = 0.0   # (what they hear they walk to; this lot runs)


## Lane A, if her son is alive: she comes running with two bags, and the truck slows down by itself.
func _ah_hui(at: Vector3) -> void:
	if _held or !flag("a2_jun_alive") or at.x < GarbageTruck.POS.x + 1.5 or at.x > KERB.x - 4.0:
		return
	_held = true
	var hui : Survivor = director.call("_hui")
	if hui == null:
		return
	var home := hui.global_position
	var bags : Array[GeometryInstance3D] = []
	var blue := StandardMaterial3D.new()
	blue.albedo_color = Color(0.16, 0.38, 0.80)
	blue.roughness = 0.35
	hui.set_mode(&"Wait")
	hui.global_position = LANE_A
	for s : float in [-1.0, 1.0]:
		var b := StreetKit.single("litter_bag", Color.WHITE, -0.3) as GeometryInstance3D
		b.scale = Vector3.ONE * 0.75
		b.material_override = blue   # Taipei's paid bags
		hui.add_child(b)
		b.position = Vector3(0.34 * s, 0.32, 0.05)
		bags.append(b)
	hui.walk_to(KERB, true)
	car.top_speed = 6.0
	var sp := {&"ah_hui": hui}
	await _say(["a2_truck.02"], true, sp)
	var left := 9.0
	while is_inside_tree() and left > 0.0 and hui.global_position.distance_to(car.global_position) > 5.5:
		await get_tree().create_timer(0.25).timeout
		left -= 0.25
	await _say(["a2_truck.03"], true, sp)
	for b in bags:   # in they go
		if is_instance_valid(b):
			b.reparent(region)
			var to := car.global_transform * Vector3(0.0, 1.6, -4.1)
			var tw := b.create_tween()
			tw.tween_property(b, ^"global_position", (b.global_position + to) * 0.5 + Vector3(0, 1.2, 0), 0.3)
			tw.tween_property(b, ^"global_position", to, 0.3)
			tw.tween_callback(b.queue_free)
	car.top_speed = TOP
	await _say(["a2_truck.04"], true, sp)
	hui.walk_to(LANE_A)
	while is_inside_tree() and is_instance_valid(hui) and hui.global_position.distance_to(StoryKit.player(get_tree()).global_position) < 45.0:
		await get_tree().create_timer(0.7).timeout
	if is_instance_valid(hui):
		hui.global_position = home
		hui.set_mode(&"Wait")


## One more of them, out of a lane or a doorway he is not looking at.
func _one_more(at: Vector3) -> void:
	crowd = crowd.filter(func(i): return is_instance_valid(i) and !i.is_dead)
	if crowd.size() >= CROWD or nav == null:
		return
	var back := -car.global_basis.z
	back.y = 0.0
	back = back.normalized()
	var side := Vector3(back.z, 0, -back.x)
	for k in 8:
		var s := 1.0 if (spawned + k) % 2 == 0 else -1.0
		var spot := at + back * randf_range(9.0, 26.0) + side * s * randf_range(8.0, 13.0)
		spot = NavigationServer3D.map_get_closest_point(car.get_world_3d().navigation_map, spot)
		if spot.distance_to(at) > 40.0 or spot.distance_to(at) < 7.0 or absf(spot.y - at.y) > 1.6 or _in_view(spot):
			continue
		var inf := StoryKit.infected(region, spot + Vector3(0, 0.05, 0)) as Infected
		inf.settings = _settings
		inf.apply_settings()
		crowd.append(inf)
		spawned += 1
		return


func _in_view(spot: Vector3) -> bool:
	var cam := get_viewport().get_camera_3d()
	return cam != null and cam.is_position_in_frustum(spot + Vector3(0, 1.0, 0)) and spot.distance_to(cam.global_position) < 60.0


## They run after it, as everybody always has.
func _follow(delta: float, at: Vector3) -> void:
	_follow_t -= delta
	if _follow_t > 0.0:
		return
	_follow_t = 0.3
	var back := -car.global_basis.z
	for i in crowd.size():
		var inf := crowd[i]
		if !is_instance_valid(inf) or inf.is_dead or inf.current_state() in [&"Attack", &"Stunned", &"Chase"]:
			continue
		var d := inf.global_position.distance_to(at)
		if d > 90.0:   # lost: out of a nearer lane again, unseen
			if !_in_view(inf.global_position):
				inf.queue_free()
				spawned -= 1
			continue
		inf.settings = _late if d > 13.0 else _settings   # who is behind runs harder
		var side := Vector3(back.z, 0, -back.x)
		inf.move_to(at + back * (5.0 + (i * 7 % 10) * 1.3) + side * ((i * 53 % 11 - 5) * 0.75), true)
#endregion


#region The gate and the yard
func _hail() -> void:
	stage = "gate"
	mm().set_flag("a2_lab_ko_hello", true)   # so that the block in which he walks up is not played on this road
	for b in _barrier:
		if is_instance_valid(b):
			b.freeze = false
	var horn := Node3D.new()
	horn.name = "Loudhailer"
	region.add_child(horn)
	horn.global_position = GATE + Vector3(4.0, 3.0, -6.0)
	_busy = false
	await _once("hail", ["a2_truck.08", "a2_truck.09", 1.2, "a2_truck.10"], {&"commander_ko": horn})


func _through() -> void:
	stage = "yard"
	mm().set_flag("a2_truck_used", true)
	mm().set_flag("a2_lab_in", true)
	_guards_to_the_gate()
	StoryKit.hint(get_tree(), "Leave it across the yard, playing, and get in by the loading dock. They have other things to look at.")
	while _busy and is_inside_tree():
		await get_tree().create_timer(0.2).timeout
	_once("teams", [0.4, "a2_truck.11"])


## Every guard of the compound, the two inside as well; the dead first, and Zhen only if he starts it.
func _guards_to_the_gate() -> void:
	var lab = director.get("lab")
	if lab == null:
		return
	guards = (lab.guards as Array).filter(func(g): return is_instance_valid(g) and !g.is_dead)
	for i in guards.size():
		var g : PenglaiGuard = guards[i]
		g.hold_fire = true
		g.patrol = PackedVector3Array()
		g.post = POSTS[i % POSTS.size()]
		g.post_facing = Vector3(-1, 0, 0)
		if g.post.distance_to(g.global_position) > 45.0:   # those inside are there by the time he looks
			g.global_position = g.post + Vector3(10.0, 0.1, 0.0)
		g.stand_down()
		if g.mode == PenglaiGuard.Mode.POST or g.mode == PenglaiGuard.Mode.PATROL:
			g.call("_back")
		g.infected_range = 34.0


func _in_the_yard(delta: float, p: Node3D) -> void:
	var at := car.global_position
	_playing_for += delta
	if _playing_for < BATTERY:
		_noise(delta, at)
		if music and _playing_for > BATTERY - 12.0:   # its battery
			music.pitch_scale = lerpf(0.55, 1.0, (BATTERY - _playing_for) / 12.0)
	elif music and is_instance_valid(music):
		music.queue_free()
		music = null
	_follow_t -= delta
	if _follow_t <= 0.0:
		_follow_t = 0.8
		var living := 0
		for i in crowd.size():
			var inf := crowd[i]
			if !is_instance_valid(inf) or inf.is_dead:
				continue
			living += 1
			if inf.current_state() in [&"Attack", &"Stunned", &"Chase"]:
				continue
			inf.move_to(at + Vector3((i * 37 % 11 - 5) * 0.8, 0, (i * 53 % 11 - 5) * 0.8), inf.global_position.distance_to(at) > 8.0)
		if !driven():
			mm().set_flag("a2_truck_at", [snappedf(at.x, 0.01), snappedf(at.z, 0.01), snappedf(car.global_rotation.y, 0.001)])
		if (living == 0 and _playing_for > 40.0) or flag("a2_lab_said_escape"):
			for g in guards:
				if is_instance_valid(g):
					g.hold_fire = false
			if living == 0 and music == null:
				stage = "done"
#endregion
