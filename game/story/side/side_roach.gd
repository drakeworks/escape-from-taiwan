class_name SideRoach
extends SideStory
## WP-215: It Flies (story pack, side_roach). One evening in the flat, Ah-Hui and Uncle Kao at the table, a cockroach on the kitchen wall. It opens its wings.
## - Uncle Kao is on the table; the music is the music of the raid; it always flies towards the face. Only the Divine Slipper hits it, whatever else he
##   throws or swings goes past.
## - Not hit within a minute it goes behind the cupboard, and nobody sleeps in the flat until it has come out again (side_roach_hides).
## - Afterwards the print of a slipper on the kitchen wall. Nobody wipes it off.

const HIT := Vector3(3.128, 5.62, 1.62)              # flat_point (u, v) and height: where it ends, on the kitchen's side of the wall
const HIT_YAW := -PI * 0.5
const FROM := Vector3(3.115, 3.72, 1.72)
const HIDES := Vector3(0.35, 3.35, 0.10)             # behind the cupboard
const LASTS := 60.0
const REACH := 0.75
const TABLE := Vector3(1.72, 4.80, 0.765)
const UP_THERE := Vector3(1.43, 4.56, 0.765)       # where Uncle Kao stands on it: his cap clear of the lamp
const POWER := &"divine_slipper"

var roach : Node3D
var wings : Array[Node3D] = []
var flying := false
var _t := 0.0
var _buzz : AudioStreamPlayer3D
var _out_in := 25.0
var _slippers : Array = []
var _thrown := false
var _kao_was := Transform3D()
var _kao_sat := &""
var _kao_up := false
var _wander := Vector3.ZERO


func _init() -> void:
	id = &"side_roach"


func _ready() -> void:
	super()
	set_physics_process(true)


func can_start() -> bool:
	return false   # (its first words start it: rows())


func caster() -> Node:
	return player().get_node_or_null(^"PowerCaster") if player() else null


func evening() -> bool:
	var h := RadioSchedule.hour(get_tree())
	return h >= 18.0 and h < 23.5


func rows() -> Array[Dictionary]:
	return [
		{"id": &"side_roach", "done": "side_roach_heard", "after": ["a2_bowl_given"], "without": ["a4_last_night_started"], "who": [&"ah_hui"], "home": true, "up": true, "funny": true, "quiet": 2.0, "leash": 0.0,
			"when": func(): return evening() and !(flag("a2_kitchen_shut") and !flag("a2_kitchen_open")) and caster() != null and caster().is_unlocked(POWER),
			"steps": func(): return [func(): _on_the_wall(), "side_roach.01", "side_roach.02", 1.0, "side_roach.03", "side_roach.04"],
			"then": func(): _it_flies()},
	]


func at(p: Vector3) -> Vector3:
	return scenes.house().flat_point(p.x, p.y, p.z)


func sync() -> void:
	if region == null or GameMode.is_free_roam() or scenes.house() == null:
		return
	mark(&"side_roach", at(TABLE))
	if flag("side_roach_heard") and !flag("side_roach_done") and !flying and !_playing:
		put("side_roach_hides")   # (a load in the middle of it: it is behind the cupboard)


#region The beast
func _make() -> void:
	if roach and is_instance_valid(roach):
		return
	roach = Node3D.new()
	roach.name = "Cockroach"
	region.add_child(roach)
	roach.scale = Vector3.ONE * 1.25
	roach.add_child(StreetKit.single("roach", Color.WHITE, -0.3))
	wings.clear()
	for s : float in [1.0, -1.0]:
		var hinge := Node3D.new()
		roach.add_child(hinge)
		hinge.position = Vector3(0.004 * s, 0.0125, -0.008)
		hinge.scale.x = s
		hinge.add_child(StreetKit.single("roach_wing", Color.WHITE, -0.3))
		hinge.visible = false
		wings.append(hinge)


func _on_the_wall() -> void:
	_make()
	roach.global_position = at(FROM)
	roach.global_basis = Basis(Vector3.UP, HIT_YAW) * Basis(Vector3.RIGHT, PI * 0.5)
	roach.scale = Vector3.ONE * 1.25
	_look()


func _look() -> void:
	for v : StringName in [&"ah_hui", &"uncle_kao"]:
		var n := scenes.who(v)
		if n:
			StoryKit.turn(n, at(FROM))


## It opens its wings.
func _it_flies() -> void:
	if flying or flag("side_roach_done") or scenes.house() == null:
		return
	_make()
	if !mm().is_active(id) and !over():
		(get_parent() as SideStories).start(id)
	flying = true
	_t = 0.0
	put("side_roach_hides", false)
	for w in wings:
		w.visible = true
	if _buzz == null or !is_instance_valid(_buzz):
		_buzz = AudioStreamPlayer3D.new()
		_buzz.stream = load("res://assets/Audio/Story/roach_wings.ogg")
		_buzz.bus = &"World"
		_buzz.unit_size = 2.2
		roach.add_child(_buzz)
		_buzz.finished.connect(_buzz.play)
	_buzz.play()
	MusicDirector.forced = MusicDirector.Mood.COMBAT
	var c := caster()
	if c:
		if c.equipped != POWER:
			c.equip(POWER)
		c.cooldowns.erase(POWER)
		var serum = c.serum()
		if serum and serum.value_current < c.cost_of(POWER) * 2.0:
			serum.add(c.cost_of(POWER) * 2.0)   # (this once it is on the house)
		if !c.cast_effect.is_connected(_on_cast):
			c.cast_effect.connect(_on_cast)
	_up_with_him()
	say(["side_roach.05", "side_roach.06"], _who())


func _who() -> Dictionary:
	return {&"ah_hui": scenes.who(&"ah_hui"), &"uncle_kao": scenes.who(&"uncle_kao")}


## One would not have thought it of his knees.
func _up_with_him() -> void:
	var kao := scenes.who(&"uncle_kao")
	if kao == null or _kao_up:
		return
	_kao_up = true
	scenes.hold_kao = true
	_kao_was = kao.global_transform
	_kao_sat = kao.humanoid.pose if kao.humanoid else &""
	StoryKit.pose(kao, &"")   # (he stands on it)
	kao.stop()
	kao.set_physics_process(false)
	var tw := kao.create_tween()
	tw.tween_property(kao, "global_position", at(UP_THERE) + Vector3(0, 0.35, 0), 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(kao, "global_position", at(UP_THERE), 0.14)


func _down_with_him() -> void:
	var kao := scenes.who(&"uncle_kao")
	_kao_up = false
	scenes.hold_kao = false
	if kao:
		kao.global_transform = _kao_was
		StoryKit.pose(kao, _kao_sat)
		kao.set_physics_process(true)


func _on_cast(power: StringName, fx: Node) -> void:
	if !flying or power != POWER:
		return
	_slippers.append(fx)
	if !_thrown:
		_thrown = true
		say(["side_roach.07"])


func _physics_process(delta: float) -> void:
	if !flying or roach == null or !is_instance_valid(roach):
		return
	_t += delta
	var p := player()
	if p == null or p.get("is_dead") == true:
		_over()
		return
	var cam := get_viewport().get_camera_3d()
	var face : Vector3 = cam.global_position if cam else p.global_position + Vector3(0, 0.6, 0)
	var ahead : Vector3 = -cam.global_basis.z if cam else -p.global_basis.z
	# Round the room, and every few seconds straight at his face.
	var home : bool = scenes.at_home()
	var dive := fposmod(_t, 4.2) > 2.7
	var goal := face + ahead * 0.55 if dive and home else at(Vector3(2.4 + 1.5 * sin(_t * 1.7), 4.4 + 1.3 * cos(_t * 2.3), 1.75 + 0.35 * sin(_t * 3.9)))
	_wander = _wander.lerp(Vector3(sin(_t * 23.0), sin(_t * 31.0 + 1.0), cos(_t * 27.0)) * 0.12, 0.5)
	var to := goal + _wander - roach.global_position
	var v := to.limit_length(1.0) * (4.6 if dive else 3.0)
	roach.global_position += v * delta
	if v.length() > 0.2:
		roach.global_basis = Basis(Vector3.UP, atan2(-v.x, -v.z)) * Basis(Vector3.RIGHT, 0.5)
		roach.scale = Vector3.ONE * 1.25
	for k in wings.size():
		wings[k].rotation.z = (0.9 * sin(_t * 95.0) + 0.35) * (1.0 if k == 0 else -1.0)
	_slippers = _slippers.filter(func(f): return is_instance_valid(f) and f.phase != &"done" and f.phase != &"return")
	for f in _slippers:   # grandpa's slipper finds its way
		if f.phase != &"throw" or f.slipper == null:
			continue
		if f.target == null:
			f._straight_to = roach.global_position
		if f.slipper.global_position.distance_to(roach.global_position) < REACH:
			_hit(f)
			return
	if _t > LASTS:
		_gone()


## Behind the cupboard.
func _gone() -> void:
	flying = false
	roach.global_position = at(HIDES)
	for w in wings:
		w.visible = false
	_over()
	_out_in = 40.0
	put("side_roach_hides")
	await say(["side_roach.08"], _who())


func _over() -> void:
	flying = false
	MusicDirector.forced = -1
	if _buzz and is_instance_valid(_buzz):
		_buzz.stop()
	if _kao_up:
		_down_with_him()


func _hit(fx: Node) -> void:
	flying = false
	_playing = true
	fx.phase = &"return"
	MusicDirector.forced = -1
	if _buzz and is_instance_valid(_buzz):
		_buzz.stop()
	SideStory.sound(region, "res://assets/Audio/Story/slipper_slap.ogg", at(HIT), 4.0, 2.0)
	if roach and is_instance_valid(roach):
		roach.queue_free()
	roach = null
	put("side_roach_print")
	show_if(&"print", true, "print_slipper", at(HIT), HIT_YAW)
	await say([1.5, "side_roach.09", "side_roach.10"], _who())
	_down_with_him()
	_playing = false
	show_if(&"print", false, "", Vector3.ZERO)   # (from now on it is among the things at home)
	put("side_roach_hides", false)
	put("side_roach_done")


func _exit_tree() -> void:
	if flying:
		MusicDirector.forced = -1
#endregion


func tick(dt: float) -> void:
	if flying or _playing or player() == null or !flag("side_roach_hides") or flag("side_roach_done"):
		return
	if scenes.at_home() and !scenes.busy():
		_out_in -= dt
		if _out_in <= 0.0:   # there it is again
			_make()
			roach.global_position = at(HIDES)
			_it_flies()


## For the bed ([SafehouseBed]).
static func keeps_awake(tree: SceneTree) -> bool:
	var m := tree.root.get_node_or_null(^"MissionManager")
	return m != null and bool(m.get_flag("side_roach_hides", false)) and !bool(m.get_flag("side_roach_done", false))
