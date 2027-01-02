class_name HarvestHold
extends Node3D
## The Golden Harvest's hold (WP-210): what lies on its hatch and what is under it. TamsuiRegion hangs it on the boat, so its
## coordinates are the boat's own (bow +x, the deck at 1.47).
## - The cover and the two beams that keep it shut, the crew's four pairs of boots by the wheelhouse, four bowls of rice
##   beside the hatch: there from the start, for who looks.
## - [method knock]: three knocks from inside; [method open_up] / [method close_up]; the lamp; [member son], who stands
##   at the foot of the ladder; [method climb]: one of the crew comes up it.
## Act3Tamsui plays the scene; in free roam it is a boat with a shut hatch.

const SOUNDS := "res://assets/Audio/Boat/"
const DECK := 1.47
const HATCH := Vector3(3.3, 1.79, 0.0)
const FLOOR := -0.42
## Where the crew come out: up the ladder at the hatch's after side, and onto the deck behind it.
const LADDER := Vector3(2.86, FLOOR, 0.0)
const OUT := Vector3(1.85, DECK, 0.0)
## Then a few steps aft, past the mast: one to the left, one to the right, one between.
const STEPS_OUT := [Vector3(0.45, DECK, 0.95), Vector3(0.45, DECK, -0.95), Vector3(0.2, DECK, 0.6)]
const CREW_LOOKS := [&"character.infected_base", &"character.infected_vendor", &"character.infected_student"]
const SON_LOOK := &"character.infected_student"

var cover : Node3D
var beams : Node3D
var boots : Node3D
var bowls : Node3D
var lamp : Node3D
var light : OmniLight3D
var son : HumanoidVisual
var below : OmniLight3D
var opened := false
var knocks := 0            # tests
var _out : AudioStreamPlayer3D
var _guard : StaticBody3D


func _ready() -> void:
	name = "Hold"
	cover = _part("hatch_cover", HATCH)
	beams = _part("hatch_beams", HATCH + Vector3(0, 0.10, 0))
	boots = _part("boots_four", Vector3(-2.98, DECK, 0.75), PI * 0.5)
	bowls = _part("bowls_four", Vector3(3.3, DECK, 1.12), 0.06)
	_out = AudioStreamPlayer3D.new()
	_out.position = HATCH - Vector3(0, 0.6, 0)
	_out.unit_size = 5.0
	_out.max_distance = 45.0
	_out.bus = &"SFX" if AudioServer.get_bus_index(&"SFX") >= 0 else &"Master"
	add_child(_out)


func _part(part: String, at: Vector3, yaw := 0.0) -> Node3D:
	var n := StreetKit.single(part, Color.WHITE, 0.35)
	n.name = part
	n.position = at
	n.rotation.y = yaw
	add_child(n)
	return n


## One of the boat's sounds, from the hatch (or [param at], the boat's own coordinates). Returns its length.
func sound(what: String, db := 0.0, at := HATCH - Vector3(0, 0.6, 0)) -> float:
	var s := load(SOUNDS + what + ".ogg") as AudioStream
	if s == null or !is_inside_tree():
		return 0.0
	_out.position = at
	_out.stream = s
	Ear.level(_out, db, 3.0)
	_out.play()
	return s.get_length()


## Three knocks. [param tell]: also as a subtitle, for who does not hear them.
func knock(tell := false) -> float:
	knocks += 1
	if tell and is_inside_tree():
		var sub := Subtitles.get_or_make(get_tree())
		if sub:
			sub.show_line("", "(Three knocks, from inside the hull.)")
	return sound("hold_knock_open" if opened else "hold_knock", 4.0)


## A lamp set down on the coaming's corner.
func set_lamp(on: bool, at := Vector3(4.24, 1.80, 0.70)) -> void:
	if on and lamp == null:
		lamp = _part("lantern_camp", at)
		light = OmniLight3D.new()
		light.light_color = Color(1.0, 0.80, 0.52)
		light.light_energy = 1.3
		light.omni_range = 7.5
		light.omni_attenuation = 1.3
		light.position = Vector3(0, 0.34, 0)
		lamp.add_child(light)
		var glow := MeshInstance3D.new()
		var m := CylinderMesh.new()
		m.top_radius = 0.034
		m.bottom_radius = 0.034
		m.height = 0.10
		m.radial_segments = 10
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(1.0, 0.86, 0.6)
		mat.emission_enabled = true
		mat.emission = Color(1.0, 0.80, 0.50)
		mat.emission_energy_multiplier = 3.0
		m.material = mat
		glow.mesh = m
		glow.position = Vector3(0, 0.115, 0)
		lamp.add_child(glow)
	elif !on and lamp:
		lamp.queue_free()
		lamp = null
		light = null
	if lamp:
		lamp.position = at


## The beams come off and the cover is dragged to the side; a rail nobody sees keeps the player from falling in.
func open_up(fast := false) -> void:
	if opened:
		return
	opened = true
	var aside := HATCH + Vector3(0, DECK + 0.02 - HATCH.y, -1.76)
	if fast:
		cover.position = aside
		_lay_beams()
	else:
		sound("cover", 3.0)
		_lay_beams()
		var t := create_tween()
		t.tween_property(cover, ^"position", HATCH + Vector3(0, 0.05, -0.9), 0.9).set_trans(Tween.TRANS_SINE)
		t.tween_property(cover, ^"position", aside, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_guard = StaticBody3D.new()
	_guard.name = "HatchRail"
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(1.7, 1.3, 1.6)
	cs.shape = b
	_guard.add_child(cs)
	_guard.position = HATCH + Vector3(0, 0.55, 0)
	add_child(_guard)
	StoryKit.see_through(_guard)


func _lay_beams() -> void:
	beams.position = Vector3(6.0, DECK, 1.7)   # out of the way, by the forecastle
	beams.rotation.y = 0.3


## The cover back on, the beams left where they are: nothing has to be kept in any more.
func close_up() -> void:
	opened = false
	cover.position = HATCH
	_lay_beams()
	hide_son()
	if _guard:
		_guard.queue_free()
		_guard = null


#region Who is in there
## A-Hai, at the foot of the ladder, looking up into the light.
func show_son() -> void:
	if son:
		return
	son = (load("res://game/characters/humanoid/humanoid_visual.tscn") as PackedScene).instantiate() as HumanoidVisual
	son.catalog_id = SON_LOOK
	add_child(son)
	son.position = Vector3(3.30, FLOOR, 0.05)
	son.rotation = Vector3(0.0, PI * 0.5 + 0.35, 0.0)
	if son.animation_player and son.animation_player.has_animation("Idle_Stand"):
		son.animation_player.play("Idle_Stand", -1, 0.5)   # not as the others stand
	son.rotate_object_local(Vector3.RIGHT, 0.24)
	below = OmniLight3D.new()   # what the lamp on the coaming sends down
	below.light_color = Color(1.0, 0.80, 0.52)
	below.light_energy = 1.2
	below.omni_range = 3.2
	below.position = Vector3(2.75, 1.62, 0.35)
	add_child(below)


func hide_son() -> void:
	if son:
		son.queue_free()
		below.queue_free()
	son = null


## One of the crew ([param i] 0 to 2) comes up the ladder and out onto the deck, where he is an infected like any other.
func climb(i: int, parent: Node) -> Infected:
	var inf := (load(StoryKit.INFECTED_SCENE) as PackedScene).instantiate() as Infected
	inf.name = ["AhFu", "Rico", "Budi"][i]
	inf.keep_look(CREW_LOOKS[i])
	parent.add_child(inf)
	inf.global_position = to_global(LADDER)
	inf.global_rotation.y = global_rotation.y + PI * 0.5   # facing aft, to the ladder
	_hold_still(inf, true)
	sound("ladder", 1.0)
	inf.humanoid.play_action(&"attack_1")
	var t := inf.create_tween()
	for k in 3:   # rung by rung
		t.tween_property(inf, ^"global_position", to_global(LADDER + Vector3(0, (HATCH.y - FLOOR + 0.05) * (k + 1) / 3.0, 0)), 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_callback(func():
			if !inf.is_dead:
				inf.humanoid.play_action(&"attack_1"))
		t.tween_interval(0.16)
	var side := signf((STEPS_OUT[i] as Vector3).z) * 0.55
	t.tween_property(inf, ^"global_position", to_global(OUT + Vector3(0, 0.06, side)), 0.6).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func(): inf.velocity = global_basis.x * -1.1)   # (his legs go by it)
	t.tween_property(inf, ^"global_position", to_global(STEPS_OUT[i] + Vector3(0, 0.06, 0)), 1.25)
	t.tween_callback(func():
		inf.velocity = Vector3.ZERO
		_hold_still(inf, false))
	inf.damageable.died.connect(func(_x):   # shot on the ladder: he drops from there
		t.kill()
		inf.velocity = Vector3.ZERO
		_hold_still(inf, false)
		get_tree().create_timer(1.1).timeout.connect(_off_the_hatch.bind(inf)))
	return inf


## Nobody is left lying across the open hatch: who fell over it slips down beside the coaming, on the side he is nearest to.
func _off_the_hatch(inf) -> void:
	if !is_instance_valid(inf) or !(inf as Infected).is_inside_tree():
		return
	var sk := (inf as Infected).humanoid.visual.skeleton()
	var worst := 0.0
	var dir := -1.0 if to_local((inf as Node3D).global_position).x < HATCH.x else 1.0
	for b in ["Head", "Torso", "Hips", "Foot.L", "Foot.R", "Wrist.L", "Wrist.R"]:
		var k := sk.find_bone(b) if sk else -1
		if k < 0:
			continue
		var at := to_local(sk.global_transform * sk.get_bone_global_pose(k).origin)
		if absf(at.z) < 1.0 and absf(at.x - HATCH.x) < 1.0:
			worst = maxf(worst, 1.08 - (at.x - HATCH.x) * dir)
	if worst > 0.0:
		var n := inf as Node3D
		n.create_tween().tween_property(n, ^"global_position", n.global_position + global_basis.x * dir * worst, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _hold_still(inf: Infected, on: bool) -> void:
	if !is_instance_valid(inf):
		return
	inf.set_physics_process(!on)
	if inf.state_machine:
		inf.state_machine.process_mode = Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT
	if inf.perception and !inf.is_dead:
		inf.perception.set_active(!on)
		if !on:
			var p := StoryKit.player(get_tree())
			if p:
				inf.perception.notice_hit(p.global_position)
#endregion
