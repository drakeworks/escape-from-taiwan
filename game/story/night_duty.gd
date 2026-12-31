class_name NightDuty
extends Node
## A night in the terminal's infirmary (WP-212 stage 3, D-285; documentation/design/STORYLINE.md): how Zhen comes by Colonel Ho's
## papers. A child of Act3Keelung; mission a4_papers. Ho will not write a name from a list again: go and be of use until morning.
## - Behind the screens in the hall's south-west corner: nine beds, and Maya, who came because they asked for a nurse. She needs two
##   first-aid kits (a4_ho_medicine) and the lights ([member genset] outside the hall's south door: a can of petrol, a4_ho_fuel).
## - Bed nine: **Chen Mei-hui,** who drove Keelung's 103 for nineteen years. A blue band; it is her tenth day, and she knows. She does
##   not want medicine, she wants somebody to sit. She says the stops of her line ([method night]), and does not come to the last.
##   Zhen stays beside her for what has to be done then (a4_night_stayed), or goes out (a4_night_out). a4_night_done.
## - In the morning Ho asks what her name was, and writes the papers (a4_ship_papers).

const G := KeelungRegion.G
## The beds: six cots stand along the hall's south wall (KeelungRegion); three more are put up behind the screens, the ninth apart.
const COTS := [Vector3(-144.0, G, -127.4), Vector3(-141.4, G, -127.4)]
const NINE := Vector3(-136.6, G, -127.8)
const IN_BED := [[Vector3(-144.0, G, -122.0), &"character.survivor_c", Color(0.30, 0.34, 0.26)], [Vector3(-139.2, G, -122.0), &"character.neighbour", Color(0.45, 0.30, 0.26)],
	[Vector3(-134.4, G, -122.0), &"character.clerk", Color(0.30, 0.34, 0.26)], [Vector3(-141.4, G, -127.4), &"character.neighbour_woman", Color(0.52, 0.47, 0.38)]]
const MAYA := Vector3(-138.9, G, -125.0)
const CART := Vector3(-137.8, G, -124.6)
const GENSET := Vector3(-100.6, G, -117.9)
const HO_MORNING := Vector3(-135.75, G, -127.2)
const RANGE := 4.5
const KITS := 2

var k : Act3Keelung
var maya : Survivor
var mei : HumanoidVisual
var cover_nine : Array = []      # her blanket; the straps once they are done up
var cart : StaticBody3D
var genset : StaticBody3D
var bed : StaticBody3D
var lamps : Array[OmniLight3D] = []
var cam : Camera3D
var box : DialogueBox
var spoken : Array[String] = []
## "", "waiting" (Ho has not sent him yet), "work", "ready", "night", "done" (tests).
var stage := ""
var _busy := false
var _set : Node3D
var _mouth : Node3D
var _t := 0.0


func setup(d: Act3Keelung) -> void:
	k = d
	name = "NightDuty"
	d.add_child(self)
	_build()
	_run()


func flag(f: String) -> bool:
	return k.flag(f)


func player() -> Node3D:
	return StoryKit.player(get_tree())


func speakers() -> Dictionary:
	var out := {}
	if maya and is_instance_valid(maya):
		out[&"maya"] = maya
	if mei and is_instance_valid(mei):
		out[&"bus_driver"] = _mouth   # (not herself: who speaks turns to whom they speak to, and she lies)
	return out


#region The place
func _build() -> void:
	_set = Node3D.new()
	_set.name = "Infirmary"
	k.region.add_child(_set)
	for at : Vector3 in COTS + [NINE]:
		_part("cot", at)
		var b := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(0.8, 0.5, 1.9)
		cs.shape = bs
		cs.position.y = 0.25
		b.add_child(cs)
		_set.add_child(b)
		b.global_position = at
	for s in [[Vector3(-131.4, G, -123.2), PI * 0.5], [Vector3(-131.4, G, -126.4), PI * 0.5], [Vector3(-145.8, G, -129.6), 0.0], [Vector3(-142.6, G, -129.6), 0.0], [Vector3(-134.9, G, -127.5), PI * 0.5], [Vector3(-136.6, G, -129.9), 0.0]]:
		_part("curtain_ward", s[0], s[1])
	for at in [Vector3(-143.3, G, -121.6), Vector3(-138.5, G, -121.7), Vector3(-140.7, G, -127.9)]:
		_part("iv_stand", at)
	_part("vitals", Vector3(-133.7, G, -121.6))
	_part("s_drawer_unit", Vector3(-135.72, G, -128.62), -PI * 0.5)
	_part("lantern_camp", Vector3(-135.72, G + 0.72, -128.62))
	_part("st_stool", Vector3(-137.35, G, -127.6))
	_part("blanket_fold", Vector3(-145.6, G, -125.0))
	for q in IN_BED:
		_lie(q[1], q[0], q[2])
	if !flag("a4_night_done"):
		mei = _lie(&"character.mei_hui", NINE, Color(0.36, 0.42, 0.50))
		_mouth = Node3D.new()
		_set.add_child(_mouth)
		_mouth.global_position = NINE + Vector3(0, -1.0, -0.7)   # (a voice comes from 1.6 m over its node)
		cover_nine = [_part("blanket_lie", NINE + Vector3(0, 0.455, 0.12), PI * 0.5, Color(0.36, 0.42, 0.50))]
	maya = StoryKit.npc(k.region, "MayaNurse", "Maya", &"maya", MAYA, &"character.maya")
	StoryKit.face(maya, IN_BED[1][0])
	k.line._target(maya, &"a4_infirmary")
	cart = StoryKit.prop(k.region, "InfirmaryCart", CART + Vector3(0, 0.5, 0), "The nurse's trolley", &"a4_cart", give_kits, "med_cart", Vector3(0.8, 1.0, 0.55), PI * 0.5)
	genset = StoryKit.prop(k.region, "TerminalGenset", GENSET + Vector3(0, 0.55, 0), "The terminal's generator", &"a4_genset", give_fuel, "genset", Vector3(2.2, 1.1, 1.0))
	bed = StoryKit.prop(k.region, "BedNine", NINE + Vector3(0, 0.62, 0), "Bed nine", &"a4_bed_nine", sit, "", Vector3(0.86, 0.5, 1.9))
	for w in [[Vector3(-140.0, 2.6, -124.6), 7.0, 1.3], [Vector3(-135.9, 0.95, -128.2), 4.2, 1.1]]:
		var o := OmniLight3D.new()
		o.light_color = Color(1.0, 0.84, 0.62)
		o.light_energy = w[2]
		o.omni_range = w[1]
		o.omni_attenuation = 1.2
		o.set_meta(&"full", w[2])
		_set.add_child(o)
		o.global_position = w[0]
		lamps.append(o)
	var work := OmniLight3D.new()   # the generator's own bulb
	work.light_color = Color(1.0, 0.80, 0.52)
	work.light_energy = 0.9
	work.omni_range = 5.0
	_set.add_child(work)
	work.global_position = GENSET + Vector3(0.7, 1.9, 1.0)
	_prompts()


func _part(part: String, at: Vector3, yaw := 0.0, own := Color.WHITE) -> Node3D:
	var n := StreetKit.single(part, own, 0.3)
	_set.add_child(n)
	n.global_position = at
	n.rotation.y = yaw
	return n


## Somebody lying in the cot at [param at], covered, their head on the pillow (at -z).
func _lie(look: StringName, at: Vector3, wool := Color.WHITE) -> HumanoidVisual:
	var v := (load("res://game/characters/humanoid/humanoid_visual.tscn") as PackedScene).instantiate() as HumanoidVisual
	v.catalog_id = look
	_set.add_child(v)
	NightDuty.lay(v, at + Vector3(0, 0.545, 0.0))
	if look != &"character.mei_hui":
		_part("blanket_lie", at + Vector3(0, 0.455, 0.12), PI * 0.5, wool)
	return v


## On their back at [param at], their arms beside them, breathing: who stands at ease, laid down.
static func lay(v: HumanoidVisual, at: Vector3) -> void:
	v.play(&"idle", 0.0)
	if v.animation_player:
		v.animation_player.speed_scale = 0.55
		v.animation_player.advance(randf() * 2.0)
	v.global_transform = Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, PI * 0.5), at + Vector3(0, 0, 0.76))


func _prompts() -> void:
	var on := flag("a4_ho_asked") and !flag("a4_night_done")
	k._relabel(cart, "Give Maya two first-aid kits" if on and !flag("a4_ho_medicine") else "The nurse's trolley")
	k._relabel(genset, "Fill the generator (a can of petrol)" if on and !flag("a4_ho_fuel") else "The terminal's generator")
	k._relabel(bed, "Sit down beside her" if on and flag("a4_night_ready") else "Bed nine")


## The lights are going until somebody feeds the generator.
func _process(delta: float) -> void:
	if stage == "" or flag("a4_ho_fuel"):
		return
	_t += delta
	var dip := 0.42 + 0.20 * sin(_t * 2.1) + (0.25 if fmod(_t, 5.3) < 0.18 else 0.0)
	for o in lamps:
		if is_instance_valid(o):
			o.light_energy = float(o.get_meta(&"full")) * dip


func _full() -> void:
	for o in lamps:
		if is_instance_valid(o):
			o.light_energy = float(o.get_meta(&"full"))
#endregion


## Maya's part of the evening: she speaks when Zhen comes to her, once for what she needs, once when it is there.
func _run() -> void:
	stage = "waiting"
	if flag("a4_ho_fuel"):
		_full()
	while is_inside_tree() and !flag("a4_ho_asked"):
		await get_tree().create_timer(0.5).timeout
	if !is_inside_tree():
		return
	stage = "work"
	_prompts()
	while is_inside_tree() and !flag("a4_night_ready"):
		if !k._saying and !_busy and _near(maya):
			if !flag("a4_maya_met"):
				await _say(["a4_night.maya_1", "a4_night.zhen_1", "a4_night.maya_2"])
				if is_inside_tree():
					k.mm().set_flag("a4_maya_met", true)
			elif flag("a4_ho_medicine") and flag("a4_ho_fuel"):
				await _say(["a4_night.maya_4", 0.8, "a4_night.maya_5"] + (["a4_night.maya_nobody"] if flag("a3_line_nobody") else []) + [0.6, "a4_night.maya_6"])
				if is_inside_tree():
					k.mm().set_flag("a4_night_ready", true)
					_prompts()
		await get_tree().create_timer(0.4).timeout
	if is_inside_tree():
		stage = "ready"


func _near(n: Node3D) -> bool:
	return n != null and is_instance_valid(n) and player() != null and player().global_position.distance_to(n.global_position) < RANGE


func give_kits(_pic = null) -> void:
	if !flag("a4_ho_asked") or flag("a4_ho_medicine"):
		StoryKit.hint(get_tree(), "Gauze, a kidney dish, and a jar of thermometers in spirit. Everything has been counted.")
		return
	if StoryKit.count(get_tree(), &"first_aid_kit") < KITS:
		StoryKit.hint(get_tree(), "Maya needs two first-aid kits. You have %d." % StoryKit.count(get_tree(), &"first_aid_kit"))
		return
	StoryKit.take(get_tree(), &"first_aid_kit", KITS)
	k.mm().set_flag("a4_ho_medicine", true)
	_prompts()
	_say(["a4_night.maya_3"])


func give_fuel(_pic = null) -> void:
	if flag("a4_ho_fuel"):
		StoryKit.hint(get_tree(), "It runs. It will run until morning.")
		return
	if !flag("a4_ho_asked"):
		StoryKit.hint(get_tree(), "The terminal's generator, coughing. Somebody has written the hours on it in chalk.")
		return
	if StoryKit.count(get_tree(), &"fuel_can") < 1:
		StoryKit.hint(get_tree(), "The tank is nearly dry. It wants a can of petrol.")
		return
	StoryKit.take(get_tree(), &"fuel_can", 1)
	k.mm().set_flag("a4_ho_fuel", true)
	_full()
	_prompts()
	StoryKit.hint(get_tree(), "The generator clears its throat, and settles. In the hall the lights stop trembling.")


#region Bed nine
func sit(_pic = null) -> void:
	if _busy or k._saying:
		return
	if !flag("a4_night_ready") or flag("a4_night_done"):
		StoryKit.hint(get_tree(), "A woman in a bus driver's blouse, lying very straight. She is moving her lips, as if she were counting." if !flag("a4_night_done") else "The blanket is folded. The straps are folded on it.")
		return
	night()


## From evening to morning, in the light of one lamp.
func night() -> void:
	_busy = true
	k._saying = true
	stage = "night"
	add_to_group(&"quiet_scene")   # the tracker and the rest of the screen step back
	var p := player()
	var pace := 0.04 if StorySequence.fast else 1.0
	var cover := StoryKit.overlay(get_tree(), Color(0, 0, 0, 0), "NightOverlay")
	await StoryKit.fade(cover, Color(0, 0, 0, 1), 0.9 * pace)
	if !is_inside_tree():
		return
	_hold(true)
	p.global_position = Vector3(-137.6, G + 0.1, -126.2)
	maya.stop()
	maya.global_position = Vector3(-135.5, G, -126.9)
	StoryKit.face(maya, NINE)
	_hour(21.5)
	_look(Vector3(-137.55, 1.18, -127.15), 0)
	await StoryKit.fade(cover, Color(0, 0, 0, 0), 1.0 * pace)
	await _say(["a4_night.mei_1", 0.6, "a4_night.zhen_2", "a4_night.mei_2", 0.5, "a4_night.zhen_3", 0.6, "a4_night.mei_3", 0.8, _strap, 1.2, "a4_night.mei_4", 1.0])
	if !is_inside_tree():
		return
	await _hours(cover, 0.7, Vector3(-137.35, 1.10, -127.45), 1, pace)
	await _say([0.6, "a4_night.mei_5", 1.4])
	if !is_inside_tree():
		return
	await _hours(cover, 3.6, Vector3(-137.2, 1.02, -127.7), 2, pace)
	await _say([1.0, "a4_night.mei_6", _still, 3.0, "a4_night.zhen_4", 2.2])
	if !is_inside_tree():
		return
	maya.global_position = Vector3(-135.35, G, -127.6)
	StoryKit.face(maya, NINE)
	await _say(["a4_night.maya_7"])
	var pick := ""
	while is_inside_tree() and pick == "":
		pick = await _choose()
		if pick == "" and is_inside_tree():
			await get_tree().create_timer(0.6).timeout
	if !is_inside_tree():
		return
	await _say(["a4_night.zhen_5", 0.6, "a4_night.maya_8", 0.8] if pick == "stay" else ["a4_night.zhen_6", 0.8])
	if !is_inside_tree():
		return
	await StoryKit.fade(cover, Color(0, 0, 0, 1), 1.4 * pace)
	if pick == "stay":
		k.mm().set_flag("a4_night_stayed", true)
	else:
		k.mm().set_flag("a4_night_out", true)
	await _morning(cover, pace)


## The screens grey, the bed made. Colonel Ho has come himself.
func _morning(cover: CanvasLayer, pace: float) -> void:
	if mei and is_instance_valid(mei):
		mei.queue_free()
	mei = null
	for n in cover_nine:
		if is_instance_valid(n):
			n.queue_free()
	cover_nine.clear()
	_made()
	_hour(6.2)
	_hold(false)
	_look(Vector3.ZERO, -1)
	var p := player()
	if p:
		p.global_position = Vector3(-138.2, G + 0.1, -125.9)
		p.look_at(Vector3(HO_MORNING.x, p.global_position.y, HO_MORNING.z))
	if is_instance_valid(k.ho):
		k.ho.stop()
		k.ho.global_position = HO_MORNING
		StoryKit.face(k.ho, p.global_position)
	maya.global_position = MAYA
	StoryKit.face(maya, IN_BED[3][0])
	await StoryKit.wait(get_tree(), 2.4)
	await StoryKit.fade(cover, Color(0, 0, 0, 0), 1.6 * pace)
	if is_instance_valid(cover):
		cover.queue_free()
	if !is_inside_tree():
		return
	await _say([0.6, "a4_night.ho_3", 0.8, "a4_night.zhen_7", 1.6, "a4_night.ho_4", 1.2, "a4_night.ho_5"])
	remove_from_group(&"quiet_scene")
	k._saying = false
	_busy = false
	if !is_inside_tree():
		return
	var m := k.mm()
	m.set_flag("a4_night_done", true)
	m.set_flag("a4_ship_papers", true)
	stage = "done"
	_prompts()
	StoryKit.hint(get_tree(), "The papers are written by hand. Under the stamp he has put the name of a bus driver, as if she had vouched for you.")
	if is_instance_valid(k.ho):
		k.ho.walk_to(Act3Keelung.HO_SPOT)


func _strap() -> void:
	cover_nine.append(_part("straps_bed", NINE + Vector3(0, 0.455, 0.12), PI * 0.5))


## She has stopped, in the middle of the hill.
func _still() -> void:
	if mei and is_instance_valid(mei) and mei.animation_player:
		mei.animation_player.pause()


## The ninth cot, made: a blanket folded square, the straps on it.
func _made() -> void:
	_part("blanket_fold", NINE + Vector3(0, 0.46, 0.35))


## A fade through black to [param hour], and the seat a little nearer.
func _hours(cover: CanvasLayer, hour: float, seat: Vector3, n: int, pace: float) -> void:
	await StoryKit.fade(cover, Color(0, 0, 0, 1), 1.3 * pace)
	if !is_inside_tree():
		return
	_hour(hour)
	_look(seat, n)
	await StoryKit.wait(get_tree(), 1.2)
	await StoryKit.fade(cover, Color(0, 0, 0, 0), 1.3 * pace)


func _hour(h: float) -> void:
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	if env and env.has_method("set_time_of_day"):
		env.set_time_of_day(h)


## Zhen on the stool: his eyes at [param seat], on her face. [param n] below 0: his own eyes again.
func _look(seat: Vector3, n: int) -> void:
	if n < 0:
		if cam:
			cam.queue_free()
			cam = null
		var own := player().find_children("*", "Camera3D", true, false) if player() else []
		if !own.is_empty():
			(own[0] as Camera3D).current = true
		return
	if cam == null:
		cam = Camera3D.new()
		cam.fov = 48.0
		k.region.add_child(cam)
	cam.current = true
	cam.global_position = seat
	cam.look_at(NINE + Vector3(0.0, 0.62, -0.50))


func _hold(on: bool) -> void:
	var p := player()
	if p and "is_movement_paused" in p:
		p.is_movement_paused = on
	if p:
		p.visible = !on
		var hud := p.get_node_or_null(p.player_hud) as CanvasItem if "player_hud" in p else null   # nothing of the screen between them
		if hud:
			hud.visible = !on


func _choose() -> String:
	var got := await k.line._choose("Maya", "Go and get some air, Zhen. I've done this before.", [["stay", "\"I said all of them.\" Stay beside her."], ["out", "Go out, and look at the harbour."]])
	_hold(true)   # (the box gives the player back his feet)
	return got
#endregion


func _say(steps: Array) -> void:
	k._saying = true
	await k._say(steps)
	for s in steps:
		if s is String:
			spoken.append(s)
	if !_busy:
		k._saying = false


## Left in the middle of the night (another region loaded): nothing of it stays.
func _exit_tree() -> void:
	if cam and is_instance_valid(cam):
		cam.queue_free()
