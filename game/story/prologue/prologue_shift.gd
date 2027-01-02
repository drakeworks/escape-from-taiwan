class_name PrologueShift
extends Node3D
## WP-258: what Zhen does in his last shift while the others talk. Jobs to do in any order or not at all: a sign on the broken coffee machine, the wet floor
## by the door, the back door, the noodle shelf (its carton is in the back room), and his own umbrella once Auntie Hui has brought it. Then what the people in the shop want of him, each of which the story does itself if he does not: two tea eggs for
## Auntie Hui, the telephone, and the big umbrella from behind the counter. [FamiWayPrologue] says when.
## The steps are the mission's (a1_prologue.tres): the jobs are its optional ones and belong to the time between the tea and the porter.

const MISSION := &"a1_prologue"
const MOP_SECONDS := 4.0
const FILL_SECONDS := 4.0
const SOUNDS := "res://assets/Audio/Story/"
## The module of the shelves whose lowest board is bare (StoreLayout.bare_shelf): the second aisle, the end towards the door.
const BARE_SHELF := 1
const NOODLES := "bowl_pork"
const ON_BOARD := 8
const ON_BOARD_ACROSS := 4
## On the floor inside the door, where people bring the rain in.
const PUDDLE := Vector3(-0.80, 0.0, -1.42)
const PUDDLE_SIZE := Vector2(1.9, 1.25)
## At the end of the shelves, out of the way from the door to the window.
const BUCKET := Vector3(-1.84, 0.0, -3.42)

var store : StoreInstance
var mop : PrologueJob
var shelf : PrologueJob
var eggs : PrologueJob
var phone : PrologueJob
var umbrella : PrologueJob
var coffee : PrologueJob
## His own umbrella on the counter, and the stand it goes into.
var own : PrologueJob
var own_stand : PrologueJob
var own_held : InHands
var own_model : Node3D
var carton : InHands
## The back door can be locked now, and is locked.
var can_lock := false
var locked := false
## The jobs are open.
var on := false

var _puddle : ShaderMaterial
var _mop : Node3D
var _mop_rest := Transform3D.IDENTITY
var _carton_idle : Node3D
var _carton_at := Vector3.ZERO
var _bowls : Array[Node3D] = []
var _sign : Node3D
var _paper : Node3D
var _swish : AudioStreamPlayer3D
var _up := 0


#region The things
func build(s: StoreInstance) -> void:
	name = "Shift"
	store = s
	store.add_child(self)
	_build_mop()
	_build_noodles()
	_build_eggs()
	_build_phone()
	_build_sign()
	_build_own()


func _put(part: String, at: Vector3, yaw := 0.0, solid := Vector3.ZERO) -> Node3D:
	var n := StreetKit.single(part, Color.WHITE, -0.3)
	add_child(n)
	n.position = at
	n.rotation.y = yaw
	if solid != Vector3.ZERO:
		var b := StaticBody3D.new()
		b.name = part.capitalize().replace(" ", "")
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = solid
		cs.shape = bs
		cs.position.y = solid.y * 0.5
		b.add_child(cs)
		n.add_child(b)
	return n


func _build_mop() -> void:
	var water := MeshInstance3D.new()
	water.name = "WetFloor"
	var pm := PlaneMesh.new()
	pm.size = PUDDLE_SIZE
	water.mesh = pm
	_puddle = ShaderMaterial.new()
	_puddle.shader = load("res://game/story/prologue/wet_floor.gdshader")
	_puddle.set_shader_parameter("grime", load(StreetKit.DIR + "walls/grime.png"))
	water.material_override = _puddle
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)
	water.position = PUDDLE + Vector3(0, 0.034, 0)
	_put("st_bucket", BUCKET, 0.06, Vector3(0.5, 0.6, 0.3))
	_put("st_wetsign", Vector3(-0.62, 0, -2.28), -0.5, Vector3(0.28, 0.6, 0.28))
	_mop = StreetKit.single("st_mop", Color.WHITE, -0.3)
	add_child(_mop)
	_mop.transform = Transform3D(Basis.from_euler(Vector3(0.14, 0.7, 0.10)), BUCKET + Vector3(-0.07, 0.10, 0.03))
	_mop_rest = _mop.transform
	mop = PrologueJob.make(self, "MopJob", &"a1_mop", "Mop the wet floor", PUDDLE, Vector3(PUDDLE_SIZE.x, 0.10, PUDDLE_SIZE.y), Vector3(0, 0.05, 0))
	mop.add_shape(Vector3(0.6, 1.5, 0.5), BUCKET - PUDDLE + Vector3(0, 0.75, 0))      # the mop in its bucket is as good to look at
	mop.seconds = MOP_SECONDS
	mop.bar_text = "Mopping the floor…"
	mop.marker_offset = Vector3(0, 0.35, 0)
	mop.work_started.connect(_mop_up)
	mop.worked.connect(_mopping)
	mop.work_stopped.connect(_mop_down)
	mop.done.connect(func():
		_mop_down()
		_tick(&"mop"))


func _build_noodles() -> void:
	var board : Transform3D = store.get_meta(&"bare_shelf", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-1.66, 0.13, -4.2)))
	_carton_at = Vector3(-0.35, 0.0, -store.layout.depth + 0.62)      # in the back room, beside the back door
	_carton_idle = _put("st_carton", _carton_at, 0.35, Vector3(0.46, 0.22, 0.36))
	_fill_carton(_carton_idle)
	carton = InHands.new()
	carton.name = "Noodles"
	carton.region = self
	carton.kept = false
	carton.key = "a1_noodles"
	carton.part = "st_carton"
	carton.words = "Pick up the carton of noodles"
	carton.full = ""
	carton.box = Vector3(0.52, 0.24, 0.42)
	carton.hold = Vector3(0.0, -0.56, -0.66)
	carton.dress = _fill_carton
	add_child(carton)
	shelf = PrologueJob.make(self, "NoodleShelf", &"a1_noodles", "Fill up the shelf", board.origin + board.basis * Vector3(0, 0.2, 0.22), Vector3(0.24, 0.55, 1.0))
	shelf.seconds = FILL_SECONDS
	shelf.bar_text = "Filling up the shelf…"
	shelf.marker_offset = Vector3(0, 0.25, 0)
	for k in ON_BOARD:
		var b := bowl()
		add_child(b)
		b.transform = board * Transform3D(Basis(Vector3.UP, sin(k * 2.3) * 0.12), Vector3((k % ON_BOARD_ACROSS - (ON_BOARD_ACROSS - 1) * 0.5) * 0.225, 0.0, 0.075 - 0.168 * floorf(k / float(ON_BOARD_ACROSS))))
		b.hide()
		_bowls.append(b)
	# What he sets out first is at the back.
	_bowls = _bowls.slice(ON_BOARD_ACROSS) + _bowls.slice(0, ON_BOARD_ACROSS)
	carton.picked_up.connect(func(): if on: shelf.offer())
	carton.put_down.connect(func(): shelf.withdraw())
	shelf.worked.connect(_filling)
	shelf.done.connect(func():
		carton.gone()
		_tick(&"noodles"))


func bowl() -> MeshInstance3D:
	var b := MeshInstance3D.new()
	b.mesh = StoreGoods.mesh(NOODLES)
	b.material_override = StoreGoods.material()
	return b


## The bowls in the carton, two layers of four; as many as are not on the board yet.
func _fill_carton(box: Node3D) -> void:
	for k in ON_BOARD:
		var b := bowl()
		b.name = "Bowl%d" % k
		box.add_child(b)
		b.position = Vector3(0.096 * (1.0 if k % 2 else -1.0), 0.016 + 0.092 * (k / 4), 0.084 * (1.0 if (k / 2) % 2 else -1.0))
		b.rotation.y = k * 1.9
		b.visible = k < ON_BOARD - _up


func _build_eggs() -> void:
	var r : Rect2 = store.areas[&"counter"]
	var pot := Vector3(r.position.x + StoreBuilder.COUNTER.z * 0.5, StoreBuilder.COUNTER.y, r.get_center().y - 0.55)
	eggs = PrologueJob.make(self, "TeaEggs", &"a1_eggs", "Two tea eggs for Auntie Hui", pot, Vector3(0.46, 0.36, 0.46), Vector3(0, 0.16, 0))
	eggs.marker_offset = Vector3(0, 0.45, 0)
	_paper = _put("st_paper", pot + Vector3(-0.22, 0.0, 1.02), PI * 0.5 + 0.2)


func _build_phone() -> void:
	var wall := store.layout.width * 0.5 - StoreBuilder.WALL_T
	var at := Vector3(wall, 1.45, -2.18)
	_put("st_wallphone", at, -PI * 0.5)
	phone = PrologueJob.make(self, "Telephone", &"a1_phone", "Call an ambulance", at, Vector3(0.24, 0.50, 0.44), Vector3(-0.08, -0.04, 0))
	phone.marker_offset = Vector3(-0.1, 0.28, 0)
	phone.done.connect(func():
		umbrella.offer()      # the next thing on the list, at once: first, so the tracker finds its place
		_call())


## 故障: for the machine Mr. Wu asks about.
func _build_sign() -> void:
	var at := Vector3(4.07, 1.18, -2.9)
	for a in store.appliances():
		if (a as StoreAppliance).kind == &"coffee":
			at = (a as StoreAppliance).position
			for i in a.find_children("*", "InteractionComponent", true, false):      # no coffee out of a broken machine
				(i as InteractionComponent).is_disabled = true
	_sign = Node3D.new()
	_sign.name = "OutOfOrder"
	add_child(_sign)
	_sign.position = at + Vector3(-0.2015, 0.117, -0.05)
	_sign.rotation = Vector3(0, -PI * 0.5, 0.03)
	var sheet := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.25, 0.128, 0.002)
	sheet.mesh = bm
	var paper := StandardMaterial3D.new()
	paper.albedo_color = Color(0.90, 0.89, 0.84)
	paper.roughness = 0.9
	sheet.material_override = paper
	_sign.add_child(sheet)
	for t : Array in [["故障", 0.020, 74, Color(0.66, 0.08, 0.06)], ["OUT OF ORDER", -0.040, 26, Color(0.10, 0.10, 0.12)]]:
		var l := Label3D.new()
		l.text = t[0]
		l.font = StreetKit.LETTERS
		l.font_size = t[2]
		l.pixel_size = 0.0009
		l.outline_size = 0
		l.modulate = t[3]
		l.shaded = true
		l.double_sided = false
		l.position = Vector3(0, t[1], 0.0025)
		_sign.add_child(l)
	_sign.hide()
	coffee = PrologueJob.make(self, "CoffeeMachine", &"a1_coffee", "Hang up the sign: out of order", at, Vector3(0.52, 0.66, 0.48))
	coffee.marker_offset = Vector3(-0.1, 0.42, 0)
	coffee.done.connect(func():
		_sign.show()
		SideStory.sound(self, "res://assets/Audio/Kenney/bookPlace1.ogg", _sign.global_position, 3.0, -4.0)
		_tick(&"coffee"))


func _build_own() -> void:
	var r : Rect2 = store.areas[&"counter"]
	var at := Vector3(r.position.x + 0.30, StoreBuilder.COUNTER.y, r.get_center().y + 0.86)
	own_model = StreetKit.single("umbrella_su", Color.WHITE, -0.3)
	add_child(own_model)
	own_model.transform = Transform3D(Basis(Vector3.UP, 0.25) * Basis(Vector3.RIGHT, -PI * 0.5), at + Vector3(0.0, 0.032, 0.42))
	own_model.hide()
	own = PrologueJob.make(self, "HisUmbrella", &"a1_own_umbrella", "Take your umbrella", at, Vector3(0.28, 0.20, 0.95), Vector3(0, 0.08, 0))
	own.marker_offset = Vector3(0, 0.35, 0)
	own_held = InHands.new()
	own_held.name = "UmbrellaInHand"
	own_held.region = self
	own_held.kept = false
	own_held.key = "a1_own_umbrella"
	own_held.part = "umbrella_su"
	own_held.full = ""
	own_held.hold = Vector3(0.24, -0.86, -0.62)
	add_child(own_held)
	own_stand = PrologueJob.make(self, "UmbrellaStand", &"a1_own_umbrella", "Put your umbrella in the stand", LocalThings.stand(store.layout), Vector3(0.42, 0.95, 0.42), Vector3(0, 0.47, 0))
	own_stand.marker_offset = Vector3(0, 0.95, 0)
	own.done.connect(func():
		own_model.hide()
		own_held.take()
		own_stand.offer())
	own_held.put_down.connect(put_own_away)
	own_stand.done.connect(put_own_away)


## The umbrella leaning there ([param shown]) is taken with the same press as anything else.
func build_umbrella(shown: Node3D) -> void:
	var mid := store.to_local(shown.global_position)
	umbrella = PrologueJob.make(self, "BigUmbrella", &"a1_umbrella", "Take the big umbrella", Vector3(mid.x, 0.5, mid.z + 0.2), Vector3(0.6, 1.0, 0.54))
	umbrella.marker_offset = Vector3(0, 0.35, 0)
#endregion


#region The three jobs
func start() -> void:
	if on:
		return
	on = true
	coffee.offer()
	mop.offer()
	_carton_idle.queue_free()
	carton.put_at(store.to_global(_carton_at))
	can_lock = true


## Nobody thinks of them any more: the porter is in the shop. What he carries he sets down.
func stop() -> void:
	if !on:
		return
	on = false
	can_lock = false
	coffee.withdraw()
	put_own_away()
	mop.withdraw()
	shelf.withdraw()
	if carton.carried():
		carton.down()
	var at : Variant = carton.where()
	carton.gone()
	if at is Array:      # it stays where it is, and is no business of his now
		_carton_idle = _put("st_carton", store.to_local(Vector3(at[0], at[1], at[2])), 0.35)
		_fill_carton(_carton_idle)


## Auntie Hui lays it on the counter.
func bring_own() -> void:
	own_model.show()
	if on:
		own.offer()


## His umbrella in the stand by the door: he has put it there, or whoever found it lying about. (Somebody will take it: WP-215.)
func put_own_away() -> void:
	if own_stand.has_meta(&"in"):
		return
	own_stand.set_meta(&"in", true)
	var by_him := own_held.carried()
	own.withdraw()
	own.finished = true
	own_held.gone()
	own_stand.withdraw()
	own_model.show()
	own_model.transform = Transform3D(Basis.from_euler(Vector3(0.10, 0.6, 0.13)), LocalThings.stand(store.layout) + Vector3(0.05, 0.035, 0.02))
	if by_him and on:
		_tick(&"own")


func _tick(step: StringName) -> void:
	var mm := get_node_or_null(^"/root/MissionManager")
	if mm:
		mm.update_objective(MISSION, step)


func _mop_up() -> void:
	add_to_group(&"hands_full")
	var pic = StoryKit.player(get_tree()).get("player_interaction_component")
	if pic and pic.get("equipped_wieldable_item") != null and pic.get("is_changing_wieldables") != true:
		pic.call("change_wieldable_to", null)
	_swish = SideStory.sound(self, SOUNDS + "mop.ogg", mop.global_position, 4.0, -4.0)


func _mop_down() -> void:
	remove_from_group(&"hands_full")
	_mop.transform = _mop_rest
	if _swish and is_instance_valid(_swish):
		_swish.queue_free()
	_swish = null


## (BareHands: a shove lets go of what he holds.)
func set_down() -> void:
	mop.stop()


## Its head on the wet floor before him, to and fro; the other end at his hip, out of his sight.
func _mopping(f: float) -> void:
	_puddle.set_shader_parameter("dry", f)
	var p := StoryKit.player(get_tree())
	var cam := get_viewport().get_camera_3d()
	if p == null or cam == null:
		return
	var eye := to_local(cam.global_position)
	var mid := PUDDLE + Vector3(lerpf(-0.45, 0.45, f) * PUDDLE_SIZE.x, 0, 0)
	var to := Vector3(mid.x - eye.x, 0, mid.z - eye.z)
	var away := clampf(to.length(), 0.7, 1.0)
	to = to.normalized() if to.length() > 0.05 else Vector3.FORWARD
	var side := to.cross(Vector3.UP)
	var swing := sin(f * mop.seconds * TAU * 0.95)
	var head := Vector3(eye.x, 0.015, eye.z) + to * away + side * swing * 0.34
	var hands := eye - to * 0.02 + side * (0.48 + swing * 0.06) + Vector3(0, -0.46, 0)
	var y := (hands - head).normalized()
	var x := y.cross(-to).normalized()
	_mop.transform = Transform3D(Basis(x, y * maxf(head.distance_to(hands) / 1.40, 1.0), x.cross(y)), head)


func _filling(f: float) -> void:
	var n := clampi(int(f * ON_BOARD + 0.35), 0, ON_BOARD)
	while _up < n:
		_bowls[_up].show()
		_up += 1
		SideStory.sound(self, SOUNDS + "cup_down.ogg", _bowls[_up - 1].global_position, 3.0, -6.0).pitch_scale = 0.94 + 0.03 * (_up % 5)
		for k in ON_BOARD:
			var b := carton.held.get_node_or_null("Bowl%d" % k) as Node3D if carton.held and is_instance_valid(carton.held) else null
			if b:
				b.visible = k < ON_BOARD - _up


## The back door's (FamiWayPrologue.on_back_door).
func lock_back_door(door: Node3D) -> void:
	can_lock = false
	locked = true
	SideStory.sound(self, "res://assets/Audio/Taiwan/steel_door_lock.ogg", door.global_position, 5.0)
	_tick(&"lock")


## A bowl off the shelf, in Ting's hand (from the board if it is filled, or one of those over it).
func a_bowl_for(who: Survivor) -> Node3D:
	var b := bowl()
	add_child(b)
	b.global_position = who.global_position + Vector3(0, 0.9, 0)
	if _up > 0:
		b.global_transform = _bowls[_up - 1].global_transform
		_bowls[_up - 1].hide()
	hand(b, who, &"hand_r", IN_HER_HAND)
	return b


static var IN_HER_HAND := Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0.0, 0.16, -0.05))
#endregion


#region What they want of him
func give_eggs(hui: Survivor) -> void:
	if !is_instance_valid(hui):
		return
	var cup := StreetKit.single("st_eggs", Color.WHITE, -0.3)
	add_child(cup)
	cup.global_position = eggs.global_position + Vector3(0, 0.1, 0)
	hand(cup, hui, &"hand_r", EGGS_IN_HAND)
	if is_instance_valid(_paper):
		hand(_paper, hui, &"hand_l", PAPER_IN_HAND)


static var EGGS_IN_HAND := Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0.0, 0.16, -0.04))
static var PAPER_IN_HAND := Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(0.0, 0.16, 0.0))


## Nobody answers at 119 tonight.
func _call() -> void:
	SideStory.sound(self, SOUNDS + "busy_tone.ogg", phone.global_position, 3.0, -4.0)
	StoryKit.hint(get_tree(), "119: every line is busy.")
	_tick(&"call")


## [param thing] goes from where it is into [param who]'s hand.
static func hand(thing: Node3D, who: Survivor, socket: StringName, hold: Transform3D) -> void:
	var h : Node3D = who.humanoid.visual.socket(socket) if who.humanoid and who.humanoid.visual else null
	if h == null:
		thing.queue_free()
		return
	who.humanoid.play_action(&"interact")
	await who.get_tree().create_timer(0.35, false).timeout
	if !is_instance_valid(thing) or !is_instance_valid(h) or !h.is_inside_tree():
		return
	thing.reparent(h)
	thing.create_tween().tween_property(thing, "transform", hold, 0.3)
#endregion
