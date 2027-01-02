class_name SideClass
extends SideStory
## WP-215: Class 3-2 (story pack, side_class). Thirty-one bowls stand upside down at the Watch's kitchen; the class that was coming is still at school.
## - Yonghe High, chained from the inside; one gets in over the bicycle shed. The dead stand about the court and look up at the loudspeakers: a register is
##   being read, and as long as he speaks they do not move. Then the tape winds back, and for twenty seconds they do.
## - Class 3-2 behind its curtains, heads on their arms; after every number a hand goes up. Pei-shan. It is a tape; they know.
## - The rack by the broadcast room's door: side B (side_class_tape), or Zhen tells them himself and keeps the tape (side_class_zhen).
## - Two rows on one skipping rope across Zhulin Road ([RopeLine]); Master Wang asks the gods, who laugh twice.
## - Afterwards: thirty-one jackets on the temple's lines, two rows on its steps in the morning, a number that goes on counting down; the other side of the tape.

const TIMES := "res://game/story/side/register_times.json"
const PAUSE := 21.0                    # the tape winds back
const EXAM := 23
const TABLE := Vector3(-254.35, 0.0, 36.9)
const HEARD := 62.0                    # metres from the court
const DEAD := [Vector3(-125.0, 0, 50.0), Vector3(-121.5, 0, 56.5), Vector3(-117.0, 0, 48.0), Vector3(-114.0, 0, 58.5), Vector3(-110.5, 0, 52.0), Vector3(-107.0, 0, 60.0), Vector3(-104.5, 0, 47.0), Vector3(-119.0, 0, 62.0),
	Vector3(-103.0, 0, 55.5)]
const NEAR_THEM := 3.0                 # closer than this they notice, whoever is speaking
const WAY := [Vector3(-137.6, 0.0, 48.1), Vector3(-141.0, 0.0, 48.1), Vector3(-164.0, 0.0, 48.0), Vector3(-183.4, 0.0, 48.0)]
const LINES := [Vector3(-206.5, 2.05, 36.2), Vector3(-206.5, 2.05, 38.2), Vector3(-206.5, 2.05, 40.2), Vector3(-206.5, 2.05, 42.2)]   # where their jackets dry (each line's middle, along x)
const YARD_BOARD := Vector3(-212.6, 0.0, 58.8)

var klass : SchoolClass
var dead : Array[Infected] = []
var line : RopeLine
var deck : StaticBody3D
var unchain : StaticBody3D
var bowls : Node3D
var pei : Survivor                     # in the yard, afterwards
var laughing := 0                      # throws that were laughed at (tests)
var speaking := false
var tape_at := -1.0                    # seconds into the register; -1: not playing
var _times := {}
var _next := 0
var _voices : Array[AudioStreamPlayer3D] = []
var _loud := 0.0
var _yard : Array[Node3D] = []
var _rows : Array[HumanoidVisual] = []
var _morning : AudioStreamPlayer3D
var _met_dead := false
var _turning := false                  # somebody has his hand on the tape


func _init() -> void:
	id = &"side_class"


func _ready() -> void:
	super()
	_times = JSON.parse_string(FileAccess.get_file_as_string(TIMES))
	var ns := get_node_or_null(^"/root/NoiseSystem")
	if ns:
		ns.noise_emitted.connect(func(e: NoiseEvent):
			if e.radius >= 24.0 and e.position.distance_to(YongheHigh.COURT.get_center().x * Vector3.RIGHT + YongheHigh.COURT.get_center().y * Vector3.BACK) < 60.0:
				_loud = 6.0)


func high() -> YongheHigh:
	return region.get("high") as YongheHigh if region else null


func director() -> Node:
	return get_tree().get_first_node_in_group(&"act3_director")


func can_start() -> bool:
	return mm().is_completed(&"a3_temple") and near(TABLE, 13.0) and !_night() and !flag("a4_last_night_started")


## The Watch has other things on its hands: from dusk by the hives until the night of the fireworks is over.
func _night() -> bool:
	return flag("a3_dusk") and !flag("a3_sleeve")


func rows() -> Array[Dictionary]:
	return [
		{"id": &"side_class_ask", "done": "side_class_asked", "after": ["a3_temple_in"], "mission": id, "near": [&"watch_auntie", 4.5], "quiet": 0.8, "when": func(): return !_night(),
			"steps": func(): return ["side_class.01"]},
		{"id": &"side_class_b", "done": "side_class_b_said", "after": ["side_class_done", "side_class_zhen"], "near": [&"pei_shan", 4.0], "quiet": 1.0,
			"when": func(): return hours() - float(mm().get_flag("side_class_at", 0.0)) >= 6.0, "steps": func(): return ["side_class.18"],
			"then": func(): StoryKit.take(get_tree(), &"tape_side_b", 1)},
	]


#region What stands where
func sync() -> void:
	var h := high()
	if h == null or _playing:
		return
	_auntie()
	if bowls == null and mm().is_completed(&"a3_temple") and !flag("side_class_done"):
		var k := look("rest_table", TABLE, PI * 0.5)
		bowls = k
		var b := StreetKit.single("bowls_down", Color.WHITE, -0.4)
		k.add_child(b)
		b.position.y = _top(k)
	elif bowls and flag("side_class_done"):
		bowls.queue_free()
		bowls = null
	if flag("side_class_gate"):
		h.open_gate(true)
	mark(&"side_class_chin", TABLE + Vector3(1.2, 1.0, 0))
	mark(&"side_class_room", Vector3(-88.4, YongheHigh.F2 + 1.0, 53.4))
	mark(&"side_class_temple", Vector3(-184.0, 1.0, 48.0))
	if unchain == null:
		unchain = StoryKit.prop(region, "GateChain", h.gate.global_position + Vector3(0.18, 1.1, 0), "Take the chain off", &"side_class_gate", _unchain, "", Vector3(0.24, 0.6, 1.0))
	unchain.collision_layer = 3 if flag("side_class_asked") and !flag("side_class_gate") else 0
	if deck == null:
		deck = StoryKit.prop(region, "TapeRack", YongheHigh.RACK + Vector3(-0.24, 0.9, 0), "Look at the tape", &"side_class_rack", _at_the_deck, "", Vector3(0.12, 0.5, 0.56))
		var c := StreetKit.single("tape_case", Color.WHITE, -0.3)
		c.name = "Case"
		deck.add_child(c)
		c.position = Vector3(0.20, 0.405, 0.10)
		c.rotation.y = -PI * 0.5 + 0.2
	deck.collision_layer = 3 if flag("side_class_met") and !flag("side_class_tape") and !flag("side_class_zhen") else 0
	(deck.get_node(^"Case") as Node3D).visible = !flag("side_class_zhen")
	h.number.text = str(EXAM - 1 if flag("side_class_out") else EXAM)
	if flag("side_class_out") and !flag("side_class_done"):
		_the_line()
	if flag("side_class_done"):
		_afterwards()


## The top of a piece of furniture.
func _top(n: Node3D) -> float:
	var m := n as MeshInstance3D
	return m.get_aabb().end.y if m and m.mesh else 0.75


## The one of the Watch by the pot is Auntie Chin.
func _auntie() -> void:
	var d := director()
	if d and d.watch.size() > 2 and is_instance_valid(d.watch[2]) and d.watch[2].voice_character == &"":
		d.watch[2].voice_character = &"watch_auntie"
		d.watch[2].display_name = "Auntie Chin"


func _unchain(_pic) -> void:
	var p := player()
	if p and p.global_position.x < YongheHigh.SITE.position.x:
		hint("It is chained from the inside.")
		return
	high().open_gate()
	put("side_class_gate")
#endregion


#region The tape and the dead
func _play_tape(from := 0.0) -> void:
	if _voices.is_empty():
		var h := high()
		for k in h.horns.size():
			var a := AudioStreamPlayer3D.new()
			a.name = "Horn%d" % k
			a.stream = load("res://assets/Audio/Story/register.ogg")
			a.bus = &"World"
			a.unit_size = 9.0 if k < h.horns.size() - 1 else 3.0
			a.max_distance = 95.0 if k < h.horns.size() - 1 else 18.0
			Ear.level(a, -9.0)
			region.add_child(a)
			a.global_position = h.horns[k]
			_voices.append(a)
	for k in _voices.size():
		_voices[k].play(from)
	tape_at = from
	_next = 0
	while _next < 31 and float(_times.calls[_next]) < from:
		_next += 1


func _stop_tape() -> void:
	for v in _voices:
		v.stop()
	tape_at = -1.0
	speaking = false


func _tape(dt: float) -> void:
	var on := flag("side_class_heard") and !flag("side_class_out") and !flag("side_class_tape") and !flag("side_class_zhen") and _by_school() and !_met_dead and !_turning
	if !on:
		if tape_at >= 0.0:
			_stop_tape()
		return
	if tape_at < 0.0:
		_play_tape(float(_times.from))
	tape_at += dt
	speaking = tape_at >= 0.0 and tape_at < float(_times.to)
	while _next < 31 and tape_at >= float(_times.calls[_next]):
		_next += 1
		if klass and is_instance_valid(klass):
			klass.lift(_next)
	if tape_at >= float(_times.length) + PAUSE:
		_play_tape(0.0)


func _by_school() -> bool:
	var p := player()
	return p != null and Vector2(p.global_position.x - YongheHigh.COURT.get_center().x, p.global_position.z - YongheHigh.COURT.get_center().y).length() < HEARD


## Nine of them, with their faces up. They come when he comes near the first time.
func _raise() -> void:
	if !dead.is_empty() or flag("side_class_dead"):
		return
	for at : Vector3 in DEAD:
		var inf := StoryKit.infected(region, at + Vector3(0, 0.05, 0)) as Infected
		dead.append(inf)
		inf.infected_died.connect(func(_i, _d): _count())
	_held.clear()


func _count() -> void:
	if dead.all(func(i): return !is_instance_valid(i) or i.is_dead):
		put("side_class_dead")


var _held := {}                        # infected -> held


func _listen(dt: float) -> void:
	_loud = maxf(_loud - dt, 0.0)
	var p := player()
	for inf in dead:
		if !is_instance_valid(inf) or inf.is_dead:
			continue
		var hold : bool = speaking and _loud <= 0.0 and p != null and inf.global_position.distance_to(p.global_position) > NEAR_THEM + 1.0 and !(inf.current_state() in [&"Attack", &"Chase", &"Stunned", &"Dead"])
		if hold == bool(_held.get(inf, false)):
			continue
		_held[inf] = hold
		inf.set_physics_process(!hold)
		if inf.state_machine:
			inf.state_machine.process_mode = Node.PROCESS_MODE_DISABLED if hold else Node.PROCESS_MODE_INHERIT
		if inf.perception:
			inf.perception.set_active(!hold)
		if hold:
			inf.stop()
			inf.velocity = Vector3.ZERO
			StoryKit.face(inf, high().horns[int(inf.global_position.x) % 2])
#endregion


func _process(delta: float) -> void:
	if region == null or !is_inside_tree() or mm() == null or GameMode.is_free_roam():
		return
	_tape(delta)
	if !dead.is_empty():
		_listen(delta)


func tick(_dt: float) -> void:
	if _playing or high() == null:
		return
	_auntie()
	if open() and flag("side_class_asked") and !flag("side_class_out") and _by_school():
		_raise()
		if klass == null:
			klass = SchoolClass.make(high())
		if !flag("side_class_heard"):
			_first_time()
		elif !flag("side_class_met") and _in_class():
			_meeting()
	elif klass and is_instance_valid(klass) and !_by_school():
		klass.queue_free()
		klass = null
	if line and is_instance_valid(line) and !flag("side_class_done"):
		_leading()
	if flag("side_class_done"):
		_mornings()


func _in_class() -> bool:
	var p := player()
	return p != null and p.global_position.x > YongheHigh.ROOM_X.x and p.global_position.x < YongheHigh.ROOM_X.y and p.global_position.z > YongheHigh.CLASS_Z.x and p.global_position.z < YongheHigh.CLASS_Z.y \
		and p.global_position.y > YongheHigh.F2 and p.global_position.y < YongheHigh.F2 + 2.6


## A loudspeaker near Zhen, to speak from.
func _horn() -> Node3D:
	var at := player().global_position
	var best : Vector3 = high().horns[0]
	for h : Vector3 in high().horns:
		if h.distance_to(at) < best.distance_to(at):
			best = h
	var n := Node3D.new()
	n.name = "Horn"
	region.add_child(n)
	n.global_position = best
	return n


func _first_time() -> void:
	_playing = true
	var horn := _horn()
	SideStory.sound(region, "res://assets/Audio/Taiwan/temple_gong.ogg", horn.global_position, 10.0, -4.0)
	await StoryKit.wait(get_tree(), 2.6)
	speaking = true
	var ok := await say(["side_class.02", 1.6, "side_class.03", 1.0, "side_class.04"], {&"teacher_peng": horn})
	horn.queue_free()
	_playing = false
	if ok:
		put("side_class_heard")
		_play_tape(float(_times.calls[6]))   # he goes on: eight, nine
		hint("As long as he speaks, they do not move. Keep off the court.")


func _meeting() -> void:
	_playing = true
	for v in _voices:
		v.volume_db = -19.0
	klass.pei.play(&"talk", 0.3)
	var ok := await say(["side_class.05", 1.0, "side_class.06", "side_class.07", "side_class.08", 1.2, "side_class.09", "side_class.10", "side_class.11"], {&"pei_shan": klass.pei})
	if klass and is_instance_valid(klass):
		klass.pei.play(&"idle", 0.3)
	for v in _voices:
		v.volume_db = -9.0
	_playing = false
	if ok:
		put("side_class_met")
	ask_sync()


func _at_the_deck(_pic) -> void:
	if _playing or flag("side_class_tape") or flag("side_class_zhen"):
		return
	page("A cassette's case", "In a teacher's small, upright hand:\n\nSide A: every morning.\nSide B: when somebody comes.")
	_playing = true
	var picked := await choose("Zhen", "The door is locked. Behind the frosted glass it is dark and still.", [["tape", "Turn the tape over."], ["zhen", "Leave it, and tell them yourself."]])
	if picked == "":
		_playing = false
		return
	_turning = true
	_stop_tape()
	SideStory.sound(region, "res://assets/Audio/Story/tape_turn.ogg", YongheHigh.RACK + Vector3(-0.3, 0.85, 0), 3.0, 0.0)
	await StoryKit.wait(get_tree(), 2.4)
	if picked == "tape":
		put("side_class_tape")
		var horn := Node3D.new()
		region.add_child(horn)
		horn.global_position = high().horns[-1]
		for k in 40:   # (he may go back to them first)
			if _in_class() or StorySequence.fast:
				break
			await StoryKit.wait(get_tree(), 0.25)
		await say(["side_class.12", "side_class.13"], {&"teacher_peng": horn})
		horn.queue_free()
	else:
		StoryKit.give(get_tree(), &"tape_side_b", 1)
		put("side_class_zhen")
		hint("Tell them. The front of the class is where one says it.")
		while is_inside_tree() and !(_in_class() and near(Vector3(-88.4, YongheHigh.F2 + 1.0, YongheHigh.CLASS_Z.x + 1.6), 3.4)):
			await StoryKit.wait(get_tree(), 0.3)
		await say(["side_class.14"])
	await _dismissed()


## The way every lesson ends.
func _dismissed() -> void:
	if klass == null or !is_instance_valid(klass):
		klass = SchoolClass.make(high())
	await StoryKit.wait(get_tree(), 2.0)
	klass.pei.play(&"talk", 0.2)
	await say(["side_class.15"], {&"pei_shan": klass.pei})
	klass.stand()
	await StoryKit.wait(get_tree(), 1.5)
	await klass.bow()
	await StoryKit.wait(get_tree(), 1.0)
	var board := Vector3(-87.35, YongheHigh.F2 + 0.012, YongheHigh.CLASS_Z.x + 0.62)
	await klass.walk_pei(board + Vector3(0, 0.16, 0), board + Vector3(0, 0, -2.0))
	SideStory.sound(region, "res://assets/Audio/Story/chalk.ogg", board + Vector3(0, 1.4, -0.5), 3.0)
	await StoryKit.wait(get_tree(), 1.3)
	high().number.text = ""
	await StoryKit.wait(get_tree(), 1.3)
	high().number.text = str(EXAM - 1)
	await StoryKit.wait(get_tree(), 1.2)
	await dark(func():
		klass.queue_free()
		klass = null
		_playing = false
		put("side_class_out")
		_playing = true
		_the_line()
		_met_dead = true
		var p := player()
		if _in_class() or p.global_position.y > 2.0:
			p.global_position = Vector3(-139.0, 1.0, 45.0)
			var to := Vector3(-137.8, 1.0, 48.0) - p.global_position
			p.global_rotation.y = atan2(-to.x, -to.z), 1.2, 1.6)
	_playing = false
	ask_sync()
	hint("Two rows, one rope. Take the chain off, and go ahead of them: they stop when they lose sight of you.")


#region Across the road
func _the_line() -> void:
	if line and is_instance_valid(line):
		return
	line = RopeLine.make(region, PackedVector3Array(WAY))
	_leading()
	line.arrived.connect(_at_the_gate)


func _leading() -> void:
	line.held = !flag("side_class_gate") or _night()


func _wang() -> Survivor:
	var d := director()
	return d.wang if d and is_instance_valid(d.wang) else null


func _at_the_gate() -> void:
	if _playing or flag("side_class_done"):
		return
	_playing = true
	var wang := _wang()
	var spot := Vector3(-185.1, 0.05, 48.0)
	if wang:
		wang.set_mode(&"Wait") if wang.has_method("set_mode") else null
		wang.global_position = Act3Director.WANG_GATE + Vector3(0.3, 0.05, 0)
		wang.walk_to(spot)
		await StoryKit.wait(get_tree(), 1.6)
		wang.global_position = spot if wang.global_position.distance_to(spot) > 1.2 else wang.global_position
		StoryKit.face(wang, line.head())
	var blocks : Array[Node3D] = [StreetKit.single("moon_block", Color.WHITE, -0.2), StreetKit.single("moon_block", Color.WHITE, -0.2)]
	for b in blocks:
		region.add_child(b)
		b.visible = false
	var at := Vector3(-184.35, 0.0, 47.5)
	await say(["side_class.16"], {&"master_wang": wang})
	await _throw(blocks, wang, at, [true, true])
	await StoryKit.wait(get_tree(), 1.5)
	await _throw(blocks, wang, at + Vector3(0.10, 0, 0.15), [true, true])
	await StoryKit.wait(get_tree(), 0.8)
	await _throw(blocks, wang, at + Vector3(-0.05, 0, 0.30), [true, false])
	await StoryKit.wait(get_tree(), 1.5)
	await say(["side_class.17"], {&"master_wang": wang})
	for b in blocks:
		b.queue_free()
	put("side_class_at", hours())
	put("side_class_done")
	await dark(func():
		line.queue_free()
		line = null, 1.2, 1.5)
	if wang and is_instance_valid(wang):
		wang.walk_to(Act3Director.WANG_PLAZA)
	_playing = false
	ask_sync()


## The two blocks, thrown: [param up] whether each comes to lie with its flat side up. Two flat sides: the gods are laughing.
func _throw(blocks: Array[Node3D], from: Node3D, at: Vector3, up: Array) -> void:
	at = set_on(at, 0.8, 0.8)
	var hand : Vector3 = (from.global_position if from else at + Vector3(-0.8, 0, 0.4)) + Vector3(0, 1.05, 0)
	SideStory.sound(region, "res://assets/Audio/Taiwan/moon_blocks_%d.ogg" % mini(laughing, 2), at + Vector3(0, 0.1, 0), 4.0, 2.0)
	for k in 2:
		var b := blocks[k]
		var to := at + Vector3(-0.10 + 0.24 * k + randf_range(-0.03, 0.03), 0.022 + (0.034 if up[k] else 0.0), 0.12 * k + randf_range(-0.05, 0.05))
		var yaw := randf_range(-1.2, 1.2) + k * 1.9
		b.visible = true
		var rest := Basis(Vector3.UP, yaw) * (Basis(Vector3.RIGHT, PI) if up[k] else Basis.IDENTITY)
		var tw := b.create_tween()
		tw.tween_method(func(t: float):
			var y := lerpf(hand.y, to.y, t * t) + 0.35 * sin(t * PI) * (1.0 - t)
			b.global_transform = Transform3D(Basis(Vector3(0.6, 0.2, 0.77).normalized(), (1.0 - t) * (9.0 + 2.0 * k)) * rest, Vector3(lerpf(hand.x, to.x, t), y, lerpf(hand.z, to.z, t))), 0.0, 1.0, 0.62)
		if up[k]:   # on its round back it rocks, and is still
			tw.tween_method(func(t: float): b.global_transform.basis = Basis(rest.x.normalized(), 0.32 * sin(t * 15.0) * (1.0 - t)) * rest, 0.0, 1.0, 1.1)
	if up[0] and up[1]:
		laughing += 1
	await StoryKit.wait(get_tree(), 1.8)
#endregion


#region Afterwards
func _afterwards() -> void:
	if _yard.is_empty():
		for k in 4:
			var j := look("jackets_8" if k < 3 else "jackets_7", LINES[k])
			_yard.append(j)
			for s : float in [-2.0, 2.0]:
				var m := MeshInstance3D.new()
				var c := CylinderMesh.new()
				c.top_radius = 0.025
				c.bottom_radius = 0.03
				c.height = 2.1
				c.radial_segments = 8
				var mt := StandardMaterial3D.new()
				mt.albedo_color = Color(0.46, 0.38, 0.22)
				c.material = mt
				m.mesh = c
				region.add_child(m)
				m.global_position = LINES[k] + Vector3(s, -1.0, 0)
				m.visibility_range_end = 60.0
				_yard.append(m)
		var b := look("board_exam", YARD_BOARD + Vector3(0, 0.75, 0), PI)
		b.scale = Vector3.ONE * 0.62
		_yard.append(b)
		for x : float in [-0.95, 0.95]:   # on two trestles
			var leg := MeshInstance3D.new()
			var bx := BoxMesh.new()
			bx.size = Vector3(0.06, 0.80, 0.42)
			var wood := StandardMaterial3D.new()
			wood.albedo_color = Color(0.36, 0.25, 0.15)
			bx.material = wood
			leg.mesh = bx
			region.add_child(leg)
			leg.global_position = YARD_BOARD + Vector3(x, 0.40, 0.08)
			_yard.append(leg)
		var n := Label3D.new()
		n.name = "YardNumber"
		n.font = load("res://assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf")
		n.font_size = 64
		n.pixel_size = 0.0050
		n.outline_size = 0
		n.shaded = true
		n.double_sided = false
		n.modulate = Color(0.90, 0.92, 0.88)
		region.add_child(n)
		n.global_position = YARD_BOARD + Vector3(-0.58, 1.02, -0.03)
		n.rotation.y = PI
		_yard.append(n)
	(_yard[-1] as Label3D).text = str(maxi(EXAM - 1 - int((hours() - float(mm().get_flag("side_class_at", 0.0))) / 24.0), 0))
	if pei == null:
		pei = StoryKit.npc(region, "PeiShan", "Pei-shan", &"pei_shan", Vector3(-210.2, 0.05, 57.4), &"character.pei_shan")
		StoryKit.face.call_deferred(pei, YARD_BOARD)


## In the morning they stand in two rows on the temple's steps, and somebody calls the numbers.
func _mornings() -> void:
	var hour := RadioSchedule.hour(get_tree())
	var on : bool = hour >= 6.4 and hour < 8.6 and near(Vector3(-230.0, 1.0, 58.0), 55.0) and !mm().is_active(&"a3_fireworks")
	if on and _rows.is_empty():
		for k in 14:
			var v := (load("res://game/characters/humanoid/humanoid_visual.tscn") as PackedScene).instantiate() as HumanoidVisual
			v.catalog_id = SchoolClass.LOOKS[(k * 3 + k / 7) % SchoolClass.LOOKS.size()]
			region.add_child(v)
			v.global_position = Vector3(-235.2 + (k % 7) * 1.3, 0.30 if k < 7 else 0.0, 62.75 if k < 7 else 61.6)
			v.rotation.y = 0.0
			v.play(&"idle", 0.0)
			if v.animation_player:
				v.animation_player.advance(0.4 * k)
			_rows.append(v)
		_morning = SideStory.sound(region, "res://assets/Audio/Story/register_yard.ogg", Vector3(-231.0, 1.6, 60.0), 6.0, -2.0)
	elif !on and !_rows.is_empty():
		for v in _rows:
			v.queue_free()
		_rows.clear()
		if _morning and is_instance_valid(_morning):
			_morning.queue_free()
		_morning = null
#endregion
