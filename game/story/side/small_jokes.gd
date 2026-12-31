class_name SmallJokes
extends SideStory
## WP-215: the Easter eggs of the story pack that belong to Taipei; nobody explains any of them.
## - The little green man (side_greenman): one crossing of Xinyi Road whose lights still work. Zhen waits at red, on an empty street. The man walks, and for
##   the last seven seconds he runs ([SignalMan]).
## - Pineapple cakes (side_pineapple) at the nurses' station on the eighth floor: nobody brings those to a night shift.
## - The claw machine (side_claw), guaranteed at two hundred: twenty goes, or the glass.
## - Noodles straight from the bag (side_noodles).

const G := XinyiSouthBuilder.GROUND
const ROAD_X := -188.0                                 # the crossing's middle, east of Shifu Road
const KERBS := [95.0, 55.0]                            # its south kerb and its north one (z)
const CAKES := Vector2(-131.12, 219.64)                  # on the counter of 8F
const CLAWS := [Vector3(-77.76, G, 101.98), Vector3(-76.88, G, 101.98), Vector3(-76.00, G, 101.98), Vector3(-75.12, G, 101.98), Vector3(-74.24, G, 101.98)]   # before the shop west of the 7GO: nobody's way
const LIT := 2
const HOLE := Vector3(0.24, 1.42, 0.20)                # in the machine's own metres: over its hole
const REST := Vector3(-0.02, 1.58, -0.02)
const PRIZE := Vector3(-0.16, 0.90, -0.10)
const GOES := 20

var man : SignalMan
var claw : Node3D
var kit : Node3D
var cable : MeshInstance3D
var glow : OmniLight3D
var _stood := 0.0
var _counter := Vector3.ZERO
var _going := false
var _busy := false


func _init() -> void:
	id = &"small_jokes"


func _ready() -> void:
	super()
	var m := mm()
	if m:
		m.event_reported.connect(_on_event)


func rows() -> Array[Dictionary]:
	return [
		{"id": &"side_pineapple", "done": "side_pineapple_seen", "after": ["side_pineapple_taken", "a2_jun_told", "a2_jun_alive"], "near": [&"jun", 4.0], "home": true, "quiet": 2.0, "when": func(): return StoryKit.count(get_tree(), &"pineapple_cake") > 0,
			"steps": func(): return ["side_pineapple.01", "side_pineapple.02", 1.2, "side_pineapple.03"]},
	]


func sync() -> void:
	if region == null or GameMode.is_free_roam():
		return
	if man == null:
		man = SignalMan.new()
		man.name = "GreenMan"
		man.x = ROAD_X
		region.add_child(man)
	var h := region.find_child("XinyiHospital", true, false)
	if h and h.has_method("level"):
		if _counter == Vector3.ZERO:   # (once: the ray would find the box itself the next time)
			_counter = set_on(Vector3(CAKES.x, h.level(XinyiHospital.TRIAL) + 1.10, CAKES.y)) + Vector3(0, 0.061, 0)
		offer(&"cakes", !flag("side_pineapple_taken"), _counter, "Pineapple cakes", &"side_pineapple", _cakes, "cakes_box", Vector3(0.32, 0.12, 0.24), -PI * 0.5)
	_the_row()


func _cakes(_pic) -> void:
	page("On the lid", "Thank you for the night shift!")
	if StoryKit.give(get_tree(), &"pineapple_cake", 4):
		put("side_pineapple_taken")
		ask_sync()


func _on_event(event: StringName, key: StringName, _n: int, _d: Dictionary) -> void:
	if event != &"eaten" or key != &"instant_noodles" or flag("side_noodles_eaten"):
		return
	await StoryKit.wait(get_tree(), 0.8)
	if scenes.busy() or flag("side_noodles_eaten"):
		return
	put("side_noodles_eaten")
	await say(["side_noodles.01"])
	var hui := scenes.who(&"ah_hui")
	if hui and player() and hui.global_position.distance_to(player().global_position) < 6.0:
		StoryKit.turn(hui, player().global_position)
		await say([0.4, "side_noodles.02"], {&"ah_hui": hui})


func tick(dt: float) -> void:
	var p := player()
	if p == null or man == null:
		return
	# At the kerb.
	var z := p.global_position.z
	var by := absf(p.global_position.x - ROAD_X) < 3.4 and p.global_position.y < 3.0
	if by and !flag("side_greenman_seen"):
		var kerb := (z > KERBS[0] - 0.6 and z < KERBS[0] + 2.8) or (z < KERBS[1] + 0.6 and z > KERBS[1] - 2.8)
		var v : Vector3 = p.get("velocity") if p.get("velocity") is Vector3 else Vector3.ZERO
		_stood = _stood + dt if kerb and !man.green and v.length() < 0.4 else 0.0
		if _stood >= 3.0 and !scenes.busy():
			_stood = 0.0
			put("side_greenman_seen")
			_going = true
			man.wait_a_little()
			say(["side_greenman.01"])
	elif by and _going and man.green and man.left < 7.0 and z > KERBS[1] + 8.0 and z < KERBS[0] - 8.0 and !scenes.busy():
		_going = false
		say(["side_greenman.02"])


#region The claw machine
func _the_row() -> void:
	var broken := flag("side_claw_broken")
	var done := flag("side_claw_done")
	var pane := show_if(&"glass", !broken, "claw_glass", CLAWS[LIT], PI)
	if pane:
		SideStory.see_through(pane, Color(0.80, 0.92, 0.95, 0.10), 0.06)
	if claw == null or !is_instance_valid(claw):
		claw = look("claw_hand", _in(REST), PI)
		cable = MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.004
		cm.bottom_radius = 0.004
		cm.height = 1.0
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.1, 0.1, 0.1)
		cm.material = mat
		cable.mesh = cm
		region.add_child(cable)
		_hang()
		glow = OmniLight3D.new()
		glow.light_color = Color(1.0, 0.70, 0.86)
		glow.light_energy = 1.6
		glow.omni_range = 3.4
		region.add_child(glow)
		glow.global_position = _in(Vector3(0, 1.60, 0.30))
		var rng := RandomNumberGenerator.new()
		rng.seed = 200
		for k in 17:   # a heap of plush pineapples
			var at := Vector3(rng.randf_range(-0.30, 0.10), 0.80 + 0.075 * (k / 9), rng.randf_range(-0.28, 0.24))
			var n := look("plush_pine", _in(at), rng.randf_range(0, TAU))
			n.rotation.x = rng.randf_range(-0.9, 0.9)
	if !done and (kit == null or !is_instance_valid(kit)):
		kit = ItemModels.show(&"first_aid_kit")
		region.add_child(kit)
		kit.global_position = _in(PRIZE)
	elif done and kit and is_instance_valid(kit):
		kit.queue_free()
		kit = null
	var n := int(mm().get_flag("side_claw_goes", 0))
	offer(&"claw", !done and !_busy and !broken, _in(Vector3(0, 0.86, 0.50)), "Ten dollars (the coin tray is open; %d of %d)" % [n * 10, GOES * 10] if n else "Ten dollars a go, guaranteed at 200", &"side_claw", _go, "", Vector3(0.60, 0.24, 0.24))
	offer(&"smash", !done and !_busy and !broken, _in(Vector3(0, 1.36, 0.42)), "Break the glass", &"side_claw_glass", _smash, "", Vector3(0.66, 0.60, 0.06))


func _in(p: Vector3) -> Vector3:
	return CLAWS[LIT] + Basis(Vector3.UP, PI) * p


func _hang() -> void:
	if cable and claw and is_instance_valid(cable) and is_instance_valid(claw):
		var top := CLAWS[LIT].y + 1.69
		var l := maxf(top - claw.global_position.y, 0.02)
		cable.global_position = Vector3(claw.global_position.x, top - l * 0.5, claw.global_position.z)
		cable.scale.y = l


## Down, shut, up; and it lets go, always at the same place, just before the hole. At the twentieth it holds.
func _go(_pic) -> void:
	if _busy:
		return
	_busy = true
	sync()
	var n := int(mm().get_flag("side_claw_goes", 0)) + 1
	put("side_claw_goes", n)
	var speak := {1: "side_claw.01", 5: "side_claw.02", 12: "side_claw.03"}
	if n == 1:
		say(["side_claw.01"])
	var slow := 0.05 if StorySequence.fast else 1.0
	var music := SideStory.sound(region, "res://assets/Audio/Taiwan/claw_machine.ogg", _in(Vector3(0, 1.8, 0.3)), 2.6, -8.0)
	var holds := n >= GOES
	var over := _in(Vector3(PRIZE.x, REST.y, PRIZE.z))
	var down := _in(PRIZE + Vector3(0, 0.17, 0))
	var before := _in(Vector3(HOLE.x - 0.09, REST.y - 0.04, HOLE.z - 0.03))
	var tw := create_tween()
	tw.tween_method(_move, claw.global_position, over, 1.3 * slow)
	tw.tween_method(_move, over, down, 1.1 * slow)
	tw.tween_interval(0.35 * slow)
	tw.tween_method(_carry, down, over, 1.2 * slow)
	tw.tween_method(_carry, over, before, 1.3 * slow)
	if holds:
		tw.tween_method(_carry, before, _in(Vector3(HOLE.x, REST.y - 0.04, HOLE.z)), 0.5 * slow)
	await tw.finished
	var falls := create_tween()
	falls.tween_property(kit, "global_position", _in(Vector3(HOLE.x, 0.70, HOLE.z)) if holds else _in(PRIZE), 0.30).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	falls.parallel().tween_property(kit, "rotation:z", 0.0 if holds else 0.5 * sin(n * 2.0), 0.30)
	await falls.finished
	if music and is_instance_valid(music):
		music.queue_free()
	var home := create_tween()
	home.tween_method(_move, claw.global_position, _in(REST), 0.7 * slow)
	if n in [5, 12]:
		await say([speak[n]])
	if holds:
		_busy = false
		_takes_it("side_claw.04")
		return
	_busy = false
	sync()


func _move(at: Vector3) -> void:
	claw.global_position = at
	_hang()


func _carry(at: Vector3) -> void:
	_move(at)
	if kit and is_instance_valid(kit):
		kit.global_position = at - Vector3(0, 0.17, 0)


func _takes_it(line: String) -> void:
	StoryKit.give(get_tree(), &"first_aid_kit", 1)
	put("side_claw_done")
	sync()
	await say([0.6, line])


## He has it at once, and everything in the street has heard it.
func _smash(_pic) -> void:
	if _busy:
		return
	put("side_claw_broken")
	SideStory.sound(region, "res://assets/Audio/Story/glass_break.ogg", _in(Vector3(0, 1.3, 0.4)), 12.0, 3.0)
	NoiseSystem.emit_noise(_in(Vector3(0, 1.0, 0.4)), 45.0, 1.0, NoiseEvent.Type.IMPACT, player())
	_takes_it("side_claw.05")
#endregion
