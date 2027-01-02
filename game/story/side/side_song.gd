class_name SideSong
extends SideStory
## WP-215: One Last Song (story pack, side_song). Forty of the dead stand in the lane under Mrs. Tseng's window; next door, on the roof, lives a man with a
## karaoke machine and thirty-one letters of complaint, all from her.
## - From the garage's roof opposite she whispers; over two planks and past the washing is Uncle Bao's tin room.
## - A loudspeaker on the yard's wall, a cable to its generator, a can of petrol, the gate pulled open: the hint ticks them off.
## - He sings, from the roof over the yard (side_song_live), or the machine plays by itself down there and does not come back (side_song_machine).
## - The forty go up the lane, round the corner and through the gate ([member crowd], along [constant TO_THE_YARD]); Zhen brings her down the stair, past the
##   last of them, at a walk, and pushes the gate shut from outside. A hundred points.
## - Afterwards: an empty lane; the dead in the yard sway until the petrol is gone; in the evening three knocks on a wall, or a man on his step, and somebody
##   singing without a machine.

const FORTY := 40
const PETROL := 8.0                    # hours of game time the generator runs
const NEAR_ENOUGH := 34.0              # metres from the lane, for the story to begin
const AWAKE := 95.0                    # metres: farther off, the forty are not there at all
const TO_THE_YARD := [Vector3(-305.0, 0, 35.8), Vector3(-300.6, 0, 39.0), Vector3(-299.8, 0, 52.0), Vector3(-299.8, 0, 64.5), Vector3(-302.6, 0, 69.0), Vector3(-308.0, 0, 70.0)]
const TASKS := [["side_song_speaker", "loudspeaker"], ["side_song_cable", "cable"], ["side_song_petrol", "petrol"], ["side_song_gate", "gate"]]
const BAR := 2.48                      # seconds (tools/voice/sing_rain.py)
const HER_ROOM := Vector3(-312.15, OldHouses.F3, 38.25)   # at the window
const HIS_CHAIR := Vector2(4.65, 5.1)  # beside the machine (u, v in his room)
const HIS_STEP := Vector3(-328.2, 0.05, 36.7)

var crowd : Array[Infected] = []
var tseng : Survivor
var bao : Survivor
var box : InHands                      # the loudspeaker, on its way
var machine : Node3D
var lace : Node3D
var song : AudioStreamPlayer3D
var singing := false                   # the forty are on their way, or there
var stopped_once := false              # she has listened
var shut_now := false
var points : Node3D
var _props := {}                       # name -> StaticBody3D
var _put := {}                         # name -> Node3D
var _on_way := {}                      # infected -> how far along TO_THE_YARD
var _held := {}
var _loud := 0.0
var _step_t := 0.0
var _evening := false


func _init() -> void:
	id = &"side_song"


func _ready() -> void:
	super()
	box = InHands.new()
	box.name = "Loudspeaker"
	box.region = region
	box.key = "side_song_box"
	box.part = "speaker_wall"
	box.words = "Pick up the loudspeaker"
	box.full = "Both hands are full of loudspeaker."
	box.box = Vector3(0.5, 0.74, 0.42)
	box.hold = Vector3(0.0, -0.72, -0.86)
	box.hold_yaw = PI
	box.slow = true
	add_child(box)
	var ns := get_node_or_null(^"/root/NoiseSystem")
	if ns:
		ns.noise_emitted.connect(func(e: NoiseEvent):
			if e.radius >= 20.0 and !(singing and e.type == NoiseEvent.Type.SCREAM) and e.position.distance_to(Vector3(-320.0, 0, 40.0)) < 55.0:
				_loud = 5.0)


func old() -> OldHouses:
	return region.get("old") as OldHouses if region else null


func can_start() -> bool:
	return (mm().is_active(&"a3_industrial") or mm().is_completed(&"a3_industrial") or flag("a3_industrial_done")) and !flag("a4_last_night_started") and _from_lane() < NEAR_ENOUGH


func _from_lane() -> float:
	var p := player()
	return Vector2(p.global_position.x + 320.0, p.global_position.z - 36.0).length() if p else 1.0e6


#region What stands where
func sync() -> void:
	var o := old()
	if o == null or _playing or GameMode.is_free_roam():
		return
	mark(&"side_song_window", Vector3(-312.0, OldHouses.ROOF + 1.0, 31.8))
	mark(&"side_song_bao", o.hut.at(3.5, 3.5, 1.0))
	mark(&"side_song_yard", OldHouses.GENSET + Vector3(0, 1.0, 1.0))
	mark(&"side_song_gate", Vector3(OldHouses.YARD.end.x + 1.4, 1.0, 69.0))
	var done := flag("side_song_done")
	var went := flag("side_song_live") or flag("side_song_machine")
	o.set_gate(1.0 if done or !flag("side_song_gate") else 0.0)
	# The two of them.
	if tseng == null or !is_instance_valid(tseng):
		tseng = StoryKit.npc(region, "MrsTseng", "Mrs. Tseng", &"mrs_tseng", HER_ROOM + Vector3(0, 0.05, 0), &"character.mrs_tseng")
		StoryKit.face.call_deferred(tseng, HER_ROOM + Vector3(0, 0, -5.0))
	if bao == null or !is_instance_valid(bao):
		bao = StoryKit.npc(region, "UncleBao", "Uncle Bao", &"uncle_bao", _his_place(), &"character.bao")
	_seat_bao()
	# The machine, under its lace until somebody asks.
	var where := &"yard" if flag("side_song_machine") else &"room"
	if machine == null or !is_instance_valid(machine) or machine.get_meta(&"at", &"") != where:
		if machine and is_instance_valid(machine):
			machine.queue_free()
		var u := OldHouses.KARAOKE
		machine = look("karaoke", o.hut.at(u.x, u.y - 0.05, 0.012) if where == &"room" else Vector3(-319.0, 0.02, 65.2), PI if where == &"room" else 0.35)
		machine.set_meta(&"at", where)
		lace = null
	if lace == null:
		lace = StreetKit.single("lace_kara", Color.WHITE, 0.0)
		machine.add_child(lace)
		lace.position = Vector3(0, 1.475, -0.01)
	lace.visible = !flag("side_song_bao") or (went and !flag("side_song_live")) or flag("side_song_machine")
	# What there is to do.
	_prop(&"take_box", o.hut.at(5.5, 1.9, 0.38), "Take the loudspeaker", &"side_song_yard", _take_box, "speaker_wall", Vector3(0.5, 0.74, 0.42), -PI * 0.5 + 0.3, flag("side_song_bao") and !flag("side_song_speaker") and !_carrying() and mm().get_flag("side_song_box", null) == null)
	_prop(&"hang_box", OldHouses.SPEAKER + Vector3(0, 0.0, 0.25), "Set the loudspeaker on its shelf", &"side_song_yard", _hang_box, "", Vector3(0.9, 0.9, 0.6), 0.0, flag("side_song_bao") and !flag("side_song_speaker") and _carrying())
	_look_at(&"hung", "speaker_wall", OldHouses.SPEAKER + Vector3(0, -0.385, -0.02), 0.0, flag("side_song_speaker"))
	_prop(&"take_cable", o.hut.at(6.4, 0.75, 0.18), "Take the drum of cable", &"side_song_yard", _take_cable, "cable_drum", Vector3(0.6, 0.36, 0.4), 0.6, flag("side_song_bao") and !flag("side_song_cable_has") and !flag("side_song_cable"))
	var g := OldHouses.GENSET
	_look_at(&"drum", "cable_drum", g + Vector3(0.86, 0.0, 0.30), 2.6, flag("side_song_cable"))
	_prop(&"genset", g + Vector3(0, 0.45, 0.36), _genset_words(), &"side_song_yard", _at_the_genset, "", Vector3(0.94, 0.8, 0.2), 0.0, flag("side_song_bao") and !flag("side_song_ready"))
	_prop(&"gate", Vector3(OldHouses.YARD.end.x - 0.30, 1.1, 69.0), "Pull the gate open", &"side_song_yard", _open_gate, "", Vector3(0.5, 1.4, 4.4), 0.0, flag("side_song_bao") and !flag("side_song_gate") and !done)
	_prop(&"machine", machine.global_position + machine.global_basis.z.normalized() * 0.34 + Vector3(0, 0.95, 0), "The machine", &"side_song_bao", _at_the_machine, "", Vector3(0.9, 0.9, 0.36) , machine.rotation.y, flag("side_song_ready") and !went)
	_prop(&"shut", Vector3(OldHouses.YARD.end.x + 0.75, 1.1, 73.2), "Push the gate shut", &"side_song_gate", _shut_gate, "", Vector3(0.7, 1.4, 3.0), 0.0, went and !done and singing)
	if went and !done and !singing:
		_begin_again.call_deferred()
	if done:
		_afterwards()


func _carrying() -> bool:
	return box.carried()


## One prop of the story's, there and in reach while [param on].
func _prop(key: StringName, at: Vector3, words: String, target: StringName, act: Callable, part: String, size: Vector3, yaw: float, on: bool) -> void:
	var b : StaticBody3D = _props.get(key)
	if on and (b == null or !is_instance_valid(b)):
		b = StoryKit.prop(region, "Song_" + String(key), at, words, target, act, part, size, yaw)
		if part == "" and absf(yaw) > 0.01:
			b.rotation.y = yaw
		b.collision_layer = 3 if part != "" else 2
		_props[key] = b
	elif !on and b and is_instance_valid(b):
		b.queue_free()
		_props.erase(key)
	elif on and b.get("text") != words:
		b.set("text", words)
		b.set("interaction_text", words)
		b.emit_signal(&"object_state_updated", words)


func _look_at(key: StringName, part: String, at: Vector3, yaw: float, on: bool) -> void:
	var n : Node3D = _put.get(key)
	if on and (n == null or !is_instance_valid(n)):
		_put[key] = look(part, at, yaw)
	elif !on and n and is_instance_valid(n):
		n.queue_free()
		_put.erase(key)


func _his_place() -> Vector3:
	return old().hut.at(HIS_CHAIR.x, HIS_CHAIR.y, 0.03)


func _seat_bao() -> void:
	if bao == null or singing or _evening:
		return
	_sings(false)
	if flag("side_song_done") and flag("side_song_machine"):
		return
	var at := _his_place()
	bao.set_physics_process(false)
	bao.collision_layer = 0
	bao.global_position = at
	StoryKit.face.call_deferred(bao, at + Vector3(-0.55, 0, -0.8) * 3.0)
	StoryKit.pose.call_deferred(bao, &"sit")
#endregion


#region The forty
func _make_crowd(in_yard := false) -> void:
	if !crowd.is_empty():
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 40
	for k in FORTY:
		var at := Vector3(-332.0 + (k / 2) * 1.34 + rng.randf_range(-0.2, 0.2), 0.05, (35.25 if k % 2 == 0 else 36.45) + rng.randf_range(-0.22, 0.22))
		if in_yard:
			at = _yard_spot(k)
		var inf := StoryKit.infected(region, at) as Infected
		crowd.append(inf)
		_still(inf, true)
		StoryKit.face.call_deferred(inf, Vector3(-311.8, 0, 37.4) if !in_yard else OldHouses.SPEAKER)


func _yard_spot(k: int) -> Vector3:
	return Vector3(-327.5 + (k % 10) * 1.75 + 0.4 * sin(k * 2.1), 0.05, 66.6 + (k / 10) * 1.9 + 0.4 * cos(k * 1.7))


func _no_crowd() -> void:
	for i in crowd:
		if is_instance_valid(i):
			i.queue_free()
	crowd.clear()
	_held.clear()
	_on_way.clear()


func alive() -> Array[Infected]:
	return crowd.filter(func(i): return is_instance_valid(i) and !i.is_dead)


func _still(inf: Infected, on: bool) -> void:
	if bool(_held.get(inf, false)) == on or !is_instance_valid(inf):
		return
	_held[inf] = on
	inf.set_physics_process(!on)
	if inf.state_machine:
		inf.state_machine.process_mode = Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT
	if inf.perception:
		inf.perception.set_active(!on)
	if on:
		inf.stop()   # (else the avoidance goes on walking it with what it last wanted)
		inf.velocity = Vector3.ZERO
		inf.nav_agent.velocity = Vector3.ZERO


## They stand and look up at her. Whoever gets into the lane with them, or makes a noise, has forty of them.
func _stand(dt: float) -> void:
	_loud = maxf(_loud - dt, 0.0)
	var p := player()
	for inf in alive():
		var d := inf.global_position.distance_to(p.global_position)
		var wake : bool = (d < 3.6 and p.global_position.y < 3.0) or (_loud > 0.0 and d < 30.0)
		if wake and bool(_held.get(inf, false)):
			_still(inf, false)
			inf.perception.notice_hit(p.global_position)
		elif !wake and !bool(_held.get(inf, false)) and inf.current_state() in [&"Idle", &"Wander", &"Return"]:
			_still(inf, true)


## On its way: it walks where the song is and has no mind of its own (else it would stroll off, look round, go home).
func _drawn(inf: Infected, on: bool) -> void:
	_still(inf, false)
	inf.state_machine.process_mode = Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT
	inf.perception.set_active(!on)
	if on:
		inf.perception.reset()


## They go where the song is. Zhen is nobody to them, unless he runs among them or shoots; and whoever loses him hears the song again.
func _go(dt: float) -> void:
	_loud = maxf(_loud - dt, 0.0)
	_step_t -= dt
	if _step_t > 0.0:
		return
	_step_t = 0.35
	var p := player()
	var running : bool = p is CharacterBody3D and Vector2((p as CharacterBody3D).velocity.x, (p as CharacterBody3D).velocity.z).length() > 4.4
	var k := -1
	for inf in crowd:
		k += 1
		if !is_instance_valid(inf) or inf.is_dead:
			continue
		var d := inf.global_position.distance_to(p.global_position)
		var wake : bool = d < 1.2 or (running and d < 8.0) or (_loud > 0.0 and d < 24.0)
		if wake and !inf.perception.active:
			_drawn(inf, false)
			inf.perception.notice_hit(p.global_position)
		if inf.perception.active:
			if wake or inf.current_state() in [&"Attack", &"Chase", &"Stunned", &"Dead", &"BreakDoor", &"Search", &"Investigate"]:
				continue
			_drawn(inf, true)
			_on_way[inf] = _nearest(inf.global_position)
		if bool(_held.get(inf, false)):
			continue   # there, and listening
		var i : int = _on_way.get(inf, 0)
		if i >= TO_THE_YARD.size():
			var spot := _yard_spot(k)
			if inf.global_position.distance_to(spot) < 1.6:
				_still(inf, true)
				StoryKit.face(inf, OldHouses.SPEAKER)
			else:
				inf.move_to(spot, false)
			continue
		var to : Vector3 = TO_THE_YARD[i]
		if Vector2(inf.global_position.x - to.x, inf.global_position.z - to.z).length() < 2.6 or (i == 0 and inf.global_position.x > -303.5):
			_on_way[inf] = i + 1
			continue
		inf.move_to(to + Vector3(0, 0, 0.5 * sin(k * 1.9)) if i in [0, 4, 5] else to + Vector3(1.4 * sin(k * 1.9), 0, 0), false)


func _nearest(at: Vector3) -> int:
	if OldHouses.in_yard(at):
		return TO_THE_YARD.size()
	var best := 0
	for i in TO_THE_YARD.size():
		if at.distance_to(TO_THE_YARD[i]) < at.distance_to(TO_THE_YARD[best]):
			best = i
	return best


func inside() -> int:
	return alive().filter(func(i): return OldHouses.in_yard(i.global_position)).size()
#endregion


func _process(delta: float) -> void:
	if region == null or crowd.is_empty() or player() == null:
		return
	if singing and !shut_now:
		_go(delta)
	elif !flag("side_song_done") and !shut_now:
		_stand(delta)
	if singing or flag("side_song_done"):
		_sway()


## Whoever is there sways, as long as something plays; so does he.
func _sway() -> void:
	var on := song != null and is_instance_valid(song) and song.playing
	var t := Time.get_ticks_msec() * 0.001 * TAU / (BAR * 2.0)
	for k in crowd.size():
		var inf := crowd[k]
		if is_instance_valid(inf) and !inf.is_dead and bool(_held.get(inf, false)) and inf.humanoid:
			inf.humanoid.rotation.z = sin(t + 0.35 * sin(k * 2.3)) * 0.075 if on else 0.0
	if bao and is_instance_valid(bao) and bao.humanoid and bao.humanoid.has_node(^"Mic"):
		bao.humanoid.rotation.z = sin(t) * 0.045


func tick(_dt: float) -> void:
	if old() == null or player() == null:
		return
	var close := _from_lane() < AWAKE
	if close and crowd.is_empty() and (open() or flag("side_song_done")):
		_make_crowd(flag("side_song_done"))
	elif !close and !crowd.is_empty() and !singing:
		_no_crowd()
	if _playing:
		return
	var p := player().global_position
	if open() and !flag("side_song_asked"):
		if p.y > OldHouses.ROOF - 0.5 and p.z < 35.5 and Vector2(p.x + 311.8, p.z - 37.4).length() < 11.0:
			_whisper()
	elif open() and !flag("side_song_bao"):
		if old().hut.has(player().global_position, -0.1):
			_thirty_one()
	elif singing:
		_her_way()
	if flag("side_song_done"):
		_evenings()


#region What is said
func _whisper() -> void:
	_playing = true
	StoryKit.pose(tseng, &"talk")
	var ok := await say(["side_song.01", "side_song.02"], {&"mrs_tseng": tseng})
	StoryKit.pose(tseng, &"")
	_playing = false
	if ok:
		put("side_song_asked")


func _thirty_one() -> void:
	_playing = true
	var ok := await say(["side_song.03", "side_song.04", "side_song.05", "side_song.06", 1.0, "side_song.07"], {&"uncle_bao": bao})
	_playing = false
	if ok:
		put("side_song_bao")
		_ticks()


## The journal ticks them off.
func _ticks() -> void:
	var out := []
	for t : Array in TASKS:
		out.append(("✓ " if flag(t[0]) else "– ") + String(t[1]))
	hint("For the yard: " + ", ".join(out) + ".")
	if TASKS.all(func(t): return flag(t[0])) and !flag("side_song_ready"):
		put("side_song_ready")
		hint("Loudspeaker, cable, petrol, gate. Go back up to Uncle Bao.")


func _take_box(_pic) -> void:
	box.take()
	ask_sync()


func _hang_box(_pic) -> void:
	if !_carrying():
		return
	box.gone()
	put("side_song_speaker")
	SideStory.sound(region, "res://assets/Audio/Story/tape_turn.ogg", OldHouses.SPEAKER, 3.0, -2.0)
	_ticks()


func _take_cable(_pic) -> void:
	put("side_song_cable_has")
	hint("Forty metres of cable. One end is in the wall behind the machine; the other goes to the generator.")


func _genset_words() -> String:
	if flag("side_song_cable_has") and !flag("side_song_cable"):
		return "Connect the cable"
	return "Fill the generator (a can of petrol)" if !flag("side_song_petrol") else "The generator: it wants its cable"


func _at_the_genset(_pic) -> void:
	if flag("side_song_cable_has") and !flag("side_song_cable"):
		put("side_song_cable")
		_ticks()
		return
	if flag("side_song_petrol"):
		hint("The cable is on a drum in Uncle Bao's room.")
		return
	if StoryKit.count(get_tree(), &"fuel_can") <= 0:
		hint("Its tank is dry. One can of petrol would do.")
		return
	StoryKit.take(get_tree(), &"fuel_can", 1)
	SideStory.sound(region, "res://assets/Audio/Story/genset_cough.ogg", OldHouses.GENSET + Vector3(0, 0.6, 0), 4.0)
	put("side_song_petrol")
	_ticks()


func _open_gate(_pic) -> void:
	_playing = true
	SideStory.sound(region, "res://assets/Audio/Taiwan/shutter_up.ogg", Vector3(OldHouses.YARD.end.x, 1.2, 69.0), 5.0, -8.0)
	var tw := create_tween()
	tw.tween_method(old().set_gate, 1.0, 0.0, 1.6).set_trans(Tween.TRANS_SINE)
	await StoryKit.wait(get_tree(), 1.7)
	tw.kill()
	_playing = false
	put("side_song_gate")
	_ticks()


func _at_the_machine(_pic) -> void:
	if _playing:
		return
	_playing = true
	var picked := await choose("Uncle Bao", "It's all there: the loudspeaker, the cable, the petrol, the gate.", [["live", "Sing, from the roof over the yard. I'll bring her out."], ["machine", "Leave the machine down there, playing by itself. It won't come back."]])
	if picked == "":
		_playing = false
		return
	if picked == "machine":
		await say(["side_song.14"], {&"uncle_bao": bao})
	put("side_song_" + picked)
	await _curtain(picked)
	_playing = false
	ask_sync()


## In the dark: he on the roof over the yard with the microphone in both hands, or the machine down there by itself; and it begins.
func _curtain(how: String) -> void:
	await dark(func():
		_playing = false
		sync()
		_playing = true
		if how == "live":
			_on_the_roof(), 1.2, 1.6)
	hint("When the last of them has gone by, bring Mrs. Tseng down, and push the gate shut from outside. At a walk: they only like noise.")
	_sing(how)


func _begin_again() -> void:   # (loaded in the middle of it)
	if singing or _playing or !is_inside_tree():
		return
	var how := "live" if flag("side_song_live") else "machine"
	if how == "live":
		_on_the_roof()
	_sing(how)


func _on_the_roof() -> void:
	StoryKit.pose(bao, &"")
	bao.global_position = OldHouses.SONG_SPOT + Vector3(0, 0.05, 0)
	StoryKit.face(bao, OldHouses.SONG_SPOT + Vector3(0, 0, 8.0))
	_sings.call_deferred(true)


## The microphone in both hands, before his mouth.
func _sings(on: bool) -> void:
	var h : HumanoidCharacter = bao.humanoid if is_instance_valid(bao) else null
	if h == null or h.visual == null or h.has_node(^"Mic") == on:
		return
	if h.tree:
		h.tree.active = !on
	h.set_physics_process(!on)
	h.rotation.z = 0.0
	if !on:
		h.get_node(^"Mic").free()
		return
	var pose := BodyPose.new(h.visual, &"idle", 0.4)
	if pose.sk == null:
		return
	var f := pose.forward()
	var r := pose.right()
	pose.bend("Neck", r, 6.0)
	pose.bend("Head", r, 7.0)
	for s : Array in [["R", 1.0], ["L", -1.0]]:
		pose.aim("UpperArm." + s[0], "LowerArm." + s[0], f * 0.52 + Vector3.DOWN * 0.80 + r * float(s[1]) * 0.30)
		pose.aim("LowerArm." + s[0], "Wrist." + s[0], f * 0.34 + Vector3.UP * 0.74 - r * float(s[1]) * 0.58)
		pose.aim("Wrist." + s[0], "Middle1." + s[0], f * 0.30 + Vector3.UP * 0.62 - r * float(s[1]) * 0.72)
		for finger : String in ["Index", "Middle", "Ring", "Pinky"]:
			for k in [1, 2]:
				pose.bend("%s%d.%s" % [finger, k, s[0]], Vector3.UP, 52.0 * float(s[1]))
	var held := Vector3.ZERO
	for b : String in ["Middle1.R", "Middle1.L"]:
		held += pose.sk.global_transform * pose.sk.get_bone_global_pose(pose.sk.find_bone(b)).origin * 0.5
	var mouth := pose.sk.global_transform * pose.sk.get_bone_global_pose(pose.sk.find_bone("Head")).origin + f * 0.13 + Vector3.UP * 0.05
	var mic := StreetKit.single("mic_hand", Color.WHITE, 0.0)
	mic.name = "Mic"
	h.add_child(mic)
	var up := (mouth - held).normalized()
	var side := up.cross(f).normalized()
	mic.global_transform = Transform3D(Basis(side, up, side.cross(up)), held - up * 0.07 + f * 0.02)


func _player_of(file: String, at: Vector3, size: float, reach: float, db: float) -> AudioStreamPlayer3D:
	var a := AudioStreamPlayer3D.new()
	a.stream = load("res://assets/Audio/Story/" + file)
	a.bus = &"World"
	a.unit_size = size
	a.max_distance = reach
	Ear.level(a, db, 3.0)
	region.add_child(a)
	a.global_position = at
	return a


func _sing(how: String) -> void:
	singing = true
	shut_now = false
	stopped_once = false
	if crowd.is_empty():
		_make_crowd()
	old().door.is_locked = false
	var horn := Node3D.new()
	horn.name = "Loudspeaker"
	region.add_child(horn)
	horn.global_position = OldHouses.SPEAKER + Vector3(0, 0.2, 0.3)
	if song and is_instance_valid(song):
		song.queue_free()
	song = _player_of("rain_song.ogg" if how == "live" else "other_song.ogg", horn.global_position, 16.0, 170.0, 0.0)
	if how == "live":
		await say(["side_song.08"], {&"uncle_bao": horn})
		_echoes(horn)
	for inf in crowd:   # it takes them a moment
		_wake(inf)
	await StoryKit.wait(get_tree(), 1.0)
	song.play()
	song.finished.connect(func(): if singing and is_instance_valid(song): song.play(24 * BAR))
	ask_sync()
	if how == "live":
		await get_tree().create_timer(0.05 if StorySequence.fast else 4 * BAR - 0.14).timeout
		await _verse("side_song.09", horn)
		await get_tree().create_timer(0.05 if StorySequence.fast else maxf(8 * BAR - 20.9, 0.05)).timeout
		await _verse("side_song.10", horn)
	if is_instance_valid(horn):
		horn.queue_free()


func _verse(line: String, horn: Node3D) -> void:
	if singing and is_inside_tree():
		await say([line], {&"uncle_bao": horn})


## The echo says it three more times.
func _echoes(horn: Node3D) -> void:
	var s := VoiceLibrary.stream("side_song.08")
	if s == null or StorySequence.fast:
		return
	for k in 3:
		await get_tree().create_timer(0.62).timeout
		if !is_instance_valid(horn):
			return
		var a := AudioStreamPlayer3D.new()
		a.stream = s
		a.bus = &"World"
		a.unit_size = 14.0
		a.max_distance = 120.0
		Ear.level(a, -7.0 - 6.0 * k)
		horn.add_child(a)
		a.play(maxf(s.get_length() - 1.5, 0.0))


func _wake(inf: Infected) -> void:
	await get_tree().create_timer(randf_range(0.2, 3.2)).timeout
	if is_instance_valid(inf) and !inf.is_dead:
		_on_way[inf] = 0
		_drawn(inf, true)


## She waits behind her door until he comes for her; out in the lane she stops, once.
func _her_way() -> void:
	if tseng == null or !is_instance_valid(tseng) or flag("side_song_out"):
		return
	var p := player().global_position
	if tseng.mode != &"Follow" and tseng.global_position.y > 4.0:
		if absf(p.y - 1.0 - OldHouses.F3) < 1.2 and Vector2(p.x - tseng.global_position.x, p.z - tseng.global_position.z).length() < 5.0:
			var d = old().flat_door
			if !d.is_open:
				d.open_door(tseng)
			tseng.set_mode(&"Follow")
		return
	if tseng.global_position.y < 1.0 and tseng.global_position.z < 37.3 and !stopped_once:
		stopped_once = true
		_she_listens()


func _she_listens() -> void:
	_playing = true
	tseng.set_mode(&"Wait")
	StoryKit.turn(tseng, Vector3(-318.0, 0, 62.0))
	if flag("side_song_live"):
		await say([1.0, "side_song.11", 1.0, "side_song.12", 2.0], {&"mrs_tseng": tseng})
	else:
		await StoryKit.wait(get_tree(), 2.5)
	_playing = false
	put("side_song_out")
	if is_instance_valid(tseng):
		tseng.set_mode(&"Follow")
	ask_sync()


func _shut_gate(_pic) -> void:
	if _playing or !singing:
		return
	var out := alive().size() - inside()
	if out > 0:
		hint("Not yet: %s still outside." % ("one of them is" if out == 1 else "%d of them are" % out))
		return
	if !flag("side_song_out"):
		hint("Not without Mrs. Tseng.")
		return
	_playing = true
	var o := old()
	var t := 0.0
	SideStory.sound(region, "res://assets/Audio/Taiwan/shutter_down.ogg", Vector3(OldHouses.YARD.end.x, 1.2, 70.0), 5.0, -8.0)
	while t < 1.0 and is_inside_tree():   # hold to push
		var push : bool = StorySequence.fast or Input.is_action_pressed(&"interact")
		t = clampf(t + (0.02 if push else -0.03), 0.0, 1.0)
		o.set_gate(t)
		if !push and t <= 0.0:
			_playing = false
			hint("Hold to push.")
			return
		await get_tree().create_timer(0.05).timeout
	o.set_gate(1.0)
	shut_now = true
	for i in alive():
		_still(i, true)
		StoryKit.face(i, OldHouses.SPEAKER)
	await _the_end()


func _the_end() -> void:
	var live := flag("side_song_live")
	if song and is_instance_valid(song) and live:
		var tw := create_tween()
		tw.tween_property(song, "volume_db", -40.0, 1.6)
		await StoryKit.wait(get_tree(), 1.7)
		song.stop()
	if live:
		SideStory.sound(region, "res://assets/Audio/Story/kara_fanfare.ogg", OldHouses.SPEAKER, 14.0, 0.0)
		points = StreetKit.single("kara_score", Color.WHITE, -0.4)
		machine.add_child(points)
		points.position = Vector3(0, 1.30, 0.137)
		await StoryKit.wait(get_tree(), 3.0)
		await say(["side_song.13"], {&"uncle_bao": bao})
	else:
		await StoryKit.wait(get_tree(), 1.5)
		StoryKit.turn(tseng, Vector3(-325.0, 0, 40.0))
		await say(["side_song.15"], {&"mrs_tseng": tseng})
	put("side_song_at", hours())
	singing = false
	_playing = false
	put("side_song_done")
	if is_instance_valid(tseng):
		tseng.set_mode(&"Wait")
	await _until_unseen()
	ask_sync()


## Everybody goes home when he does not look.
func _until_unseen() -> void:
	for k in 60:
		var p := player()
		if p == null or StorySequence.fast or p.global_position.distance_to(tseng.global_position) > 14.0:
			break
		await get_tree().create_timer(0.5).timeout
	if is_instance_valid(tseng):
		tseng.global_position = HER_ROOM + Vector3(0, 0.05, 0)
		StoryKit.face(tseng, HER_ROOM + Vector3(0, 0, -5.0))
	if old().door.is_open:
		old().door.close_door(tseng)


func _afterwards() -> void:
	var on := hours() - float(mm().get_flag("side_song_at", 0.0)) < PETROL
	if on and (song == null or !is_instance_valid(song) or !song.playing):
		if song and is_instance_valid(song):
			song.queue_free()
		song = _player_of("other_song.ogg", OldHouses.SPEAKER + Vector3(0, 0.2, 0.3), 7.0, 80.0, -8.0)
		song.play()
	elif !on and song and is_instance_valid(song):
		song.queue_free()
		song = null
	if flag("side_song_machine") and !_evening:   # on his step, where there is nothing to do any more
		bao.set_physics_process(true)
		bao.collision_layer = 1
		StoryKit.pose(bao, &"")
		if bao.global_position.y > 2.0:
			bao.global_position = HIS_STEP
			StoryKit.face(bao, HIS_STEP + Vector3(0.6, 0, -3.0))


## The dead in the yard sway as long as there is petrol. In the evening, from the lane: three knocks on a wall, or his step.
func _evenings() -> void:
	var on := hours() - float(mm().get_flag("side_song_at", 0.0)) < PETROL
	if !on and song and is_instance_valid(song):
		_afterwards()
	var hour := RadioSchedule.hour(get_tree())
	var p := player().global_position
	var here := _from_lane() < 17.0 and p.y < 9.0
	if flag("side_song_machine") and !flag("side_song_told") and near(HIS_STEP + Vector3(0, 1, 0), 4.5):
		_playing = true
		if await say(["side_song.17"], {&"uncle_bao": bao}):
			put("side_song_told")
		_playing = false
		return
	if hour >= 18.0 and hour < 22.5 and here and hours() - float(mm().get_flag("side_song_evening", -99.0)) >= 20.0 and !scenes.busy():
		_playing = true
		_evening = true
		put("side_song_evening", hours())
		if flag("side_song_live") and !flag("side_song_told"):
			SideStory.sound(region, "res://assets/Audio/Story/knocks.ogg", Vector3(-319.0, 7.2, 40.5), 5.0, 2.0)
			await StoryKit.wait(get_tree(), 2.2)
			var wall := Node3D.new()
			region.add_child(wall)
			wall.global_position = Vector3(-318.4, 7.6, 40.5)
			if await say(["side_song.16"], {&"mrs_tseng": wall}):
				put("side_song_told")
			wall.queue_free()
		var a := _player_of("rain_alone.ogg", old().hut.at(3.4, 5.0, 1.5) if !flag("side_song_machine") else bao.global_position + Vector3(0, 1.5, 0), 5.0, 40.0, 0.0)
		a.finished.connect(func():
			a.queue_free()
			_evening = false)
		a.play()
		_playing = false
#endregion
