class_name SideOrder
extends SideStory
## WP-215: Order 2291 (story pack, side_order). A rider's scooter leans against a wall in the lanes off Anhe Road, its box clean and empty, his phone in the
## holder: two minutes away, since Thursday.
## - His mother on the phone; fourteen deliveries after the lights went out, and an empty bag with a note on each of those doors (three to be read).
## - Ah-Hui's congee, no scallions: hot for two hours; then she makes another and says nothing.
## - The fifth floor of No. 21: a chair just inside the door. What Zhen tells her (side_order_told or side_order_phone_only); ten minutes beside her, the bowl
##   between them, both looking at the door.
## - Afterwards: her window is lit and steams, full bags hang on the fourteen doors; she leans out, and once a day there is a congee at her gate. If she was
##   only given the phone, it lies on her sill, plugged in. It still says two minutes.

const HOT := 2.0                  # game hours
const AWAY := 70.0                # metres from her house, to have been away
## The doors: [x of the gate or the shutter's edge, the front's z, which way it looks]. The first three are the ones on the list in these lanes.
const DOORS := [[-608.9, 148.0, 1.0], [-632.9, 148.0, 1.0], [-593.9, 158.0, -1.0], [-669.9, 148.0, 1.0], [-691.9, 148.0, 1.0], [-571.9, 148.0, 1.0], [-680.9, 105.0, -1.0], [-643.9, 105.0, -1.0],
	[-593.9, 105.0, -1.0], [-672.5, 148.0, 1.0], [-645.6, 148.0, 1.0], [-622.6, 148.0, 1.0], [-612.6, 158.0, -1.0], [-584.7, 158.0, -1.0]]
const NOTES := ["Thank you, rider. The baby ate.", "We are four. It was enough for six.", "Tell us your name next time."]
const LIST := "KUAI SONG DAO. Rider: A-JIE. ORDER 2291: congee, no scallions. 2 minutes away.\n\nDelivered since Thursday, 19:20 (no network): 14. Lane 78, No. 6. Lane 78, No. 12. Lane 78, No. 15 …\nPaid: 0. Paid: 0. Paid: 0 …"

var listen : StaticBody3D
var notes : Array[StaticBody3D] = []
var bags : Array[Node3D] = []
var bell : StaticBody3D
var gate : StaticBody3D               # the bag at her own gate, once a day
var fang : Survivor
var sill : Node3D
var steam : CPUParticles3D
var glow : MeshInstance3D
var seat : Seated
var _set : Array[Node3D] = []         # the second chair, the stool, the bowl
var _bags_full := -1
var _under := 0.0


func _init() -> void:
	id = &"side_order"


func can_start() -> bool:
	return mm().is_completed(&"a3_temple") and lanes() != null and near(AnheLanes.RIDER, 34.0)


func lanes() -> AnheLanes:
	return region.get("anhe") as AnheLanes if region else null


func rows() -> Array[Dictionary]:
	return [
		{"id": &"side_order_congee", "done": "side_order_congee", "after": ["side_order_doors"], "near": [&"ah_hui", 3.2], "home": true, "quiet": 1.0,
			"steps": _congee},
	]


func _congee() -> Array:
	return ["side_order.04", _she_gives, 0.6]


func _she_gives() -> void:
	if StoryKit.give(get_tree(), &"hot_congee", 1):
		put("side_order_hot_at", hours())
		hint("A congee, no scallions, still hot. It will be for two hours.")


func hot() -> bool:
	return StoryKit.count(get_tree(), &"hot_congee") > 0 and hours() - float(mm().get_flag("side_order_hot_at", -99.0)) < HOT


## Her door, inside and out.
func _floor() -> float:
	return AnheLanes.walkup_levels(5)[4]


func _landing(x := -0.9) -> Vector3:
	return Vector3(AnheLanes.STAIR_5F.end.x + x, _floor(), (AnheLanes.FANG_DOOR.x + AnheLanes.FANG_DOOR.y) * 0.5)


func _in_her_room(u: float, v: float, y := 0.0) -> Vector3:
	return lanes().fang.at(u, v, y)


#region What stands where
func sync() -> void:
	var l := lanes()
	if l == null or l.fang == null or _playing:
		return
	var ready_ : bool = mm().is_completed(&"a3_temple")
	var done := flag("side_order_done")
	# The phone in its holder: its screen; from act 3 on, somebody listens.
	if l.rider_phone:
		l.rider_phone.visible = !flag("side_order_phone")
	if listen == null and l.rider_mark:
		listen = StoryKit.prop(region, "RiderPhoneListen", l.rider_mark.global_position, "Listen", &"side_order_scooter", _listen, "", Vector3(0.30, 0.22, 0.30))
	if listen:
		listen.collision_layer = 3 if ready_ and !flag("side_order_phone") else 0
		var dd = player().get_node_or_null(^"Discoveries") if player() else null
		if dd and dd.props.has(&"p_rider") and is_instance_valid(dd.props[&"p_rider"]):
			(dd.props[&"p_rider"] as CollisionObject3D).collision_layer = 0 if ready_ or flag("side_order_phone") else 3
	# The bags.
	var full := int(done and flag("side_order_lit"))
	if full != _bags_full:
		_bags_full = full
		_hang(full == 1)
	for k in notes.size():
		notes[k].collision_layer = 3 if flag("side_order_phone") and !full else 0
	# Her bell.
	if bell == null:
		bell = StoryKit.prop(region, "FangBell", Vector3(AnheLanes.STAIR_5F.end.x - 0.03, _floor() + 1.35, AnheLanes.FANG_DOOR.y + 0.22), "Ring the bell", &"side_order_bell", _ring, "", Vector3(0.10, 0.20, 0.16))
		var b := StreetKit.single("switch_wall", Color.WHITE, -0.3)
		b.rotation.y = -PI * 0.5
		b.position = Vector3(0.018, -1.28, 0)
		bell.add_child(b)
	bell.collision_layer = 3 if flag("side_order_congee") and !done else 0
	_her_window(done and flag("side_order_lit"))
	if flag("side_order_phone_only") and done and sill == null:
		sill = look("phone_sill", Vector3(AnheLanes.FANG_WINDOWS[0].x + 0.75, _floor() + 0.965, AnheLanes.FANG.position.y - 0.02), PI + 0.15)
	if done and flag("side_order_lit"):
		_her_by_the_stove()
	if l.fang_door and done and !l.fang_door.is_locked and l.fang_door.is_open == false:
		l.fang_door.interaction_text = "Lane 78, No. 21, 5F: Auntie Fang"
	_her_gate()


func _hang(full: bool) -> void:
	for b in bags:
		if is_instance_valid(b):
			b.queue_free()
	bags.clear()
	for n in notes:
		if is_instance_valid(n):
			n.queue_free()
	notes.clear()
	for k in DOORS.size():
		var d : Array = DOORS[k]
		var at := Vector3(d[0], AnheLanes.G + 1.48, float(d[1]) + float(d[2]) * 0.10)
		var yaw := 0.0 if float(d[2]) > 0.0 else PI
		if k < 3 and !full:
			var n := StoryKit.prop(region, "RiderNote%d" % k, at + Vector3(0, -0.26, float(d[2]) * 0.03), "Read the note", &"side_order_door", _read.bind(k), "", Vector3(0.30, 0.40, 0.12))
			var part := StreetKit.single("bag_note_%d" % k, Color.WHITE, -0.3)
			part.position = Vector3(0, 0.26, -float(d[2]) * 0.03)
			part.rotation.y = yaw
			n.add_child(part)
			notes.append(n)
			if flag("side_order_door_%d" % k):
				_off_the_list(k)
		else:
			bags.append(look("bag_meal" if full else "bag_note_3", at, yaw))


## Dim behind the curtain until somebody has rung; afterwards lit, and it steams.
func _her_window(lit: bool) -> void:
	var l := lanes()
	for k in l.fang.lights.size():
		(l.fang.lights[k] as OmniLight3D).light_energy = [1.1, 1.5][k % 2] if lit or _playing else [0.35, 0.0][k % 2]
	var w : Vector2 = AnheLanes.FANG_WINDOWS[1]
	if glow == null:
		glow = MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(w.y - w.x, 1.3)
		glow.mesh = q
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color(1.0, 0.76, 0.42, 0.62)
		glow.material_override = m
		region.add_child(glow)
		glow.global_position = Vector3((w.x + w.y) * 0.5, _floor() + 1.6, AnheLanes.FANG.position.y - 0.17)
		glow.rotation.y = PI
	glow.visible = lit
	if lit and steam == null:
		steam = CPUParticles3D.new()
		steam.amount = 44
		steam.lifetime = 3.2
		steam.preprocess = steam.lifetime      # (all have risen: one that has not is a black ball, WP-240)
		steam.direction = Vector3(0, 1, -0.35)
		steam.spread = 14.0
		steam.gravity = Vector3(0, 0.25, 0)
		steam.initial_velocity_min = 0.25
		steam.initial_velocity_max = 0.55
		steam.scale_amount_min = 0.5
		steam.scale_amount_max = 1.3
		steam.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		steam.emission_box_extents = Vector3(0.6, 0.05, 0.05)
		var q := QuadMesh.new()
		q.size = Vector2(0.55, 0.55)
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		m.vertex_color_use_as_albedo = true
		m.albedo_texture = _puff()
		m.proximity_fade_enabled = true
		q.material = m
		steam.mesh = q
		var fade := Gradient.new()
		fade.colors = PackedColorArray([Color(1, 0.96, 0.9, 0.0), Color(1, 0.96, 0.9, 0.34), Color(1, 0.97, 0.94, 0.0)])
		fade.offsets = PackedFloat32Array([0.0, 0.25, 1.0])
		steam.color_ramp = fade
		region.add_child(steam)
		steam.global_position = Vector3((w.x + w.y) * 0.5, _floor() + 2.1, AnheLanes.HOUSE_5F.position.y - 0.12)
		steam.visibility_range_end = 60.0
	if steam:
		steam.emitting = lit


static func _puff() -> GradientTexture2D:
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(0.5, 0.0)
	t.width = 64
	t.height = 64
	return t


func _her(at: Vector3) -> Survivor:
	if fang == null or !is_instance_valid(fang):
		fang = StoryKit.npc(region, "AuntieFang", "Auntie Fang", &"rider_mother", at, &"character.fang")
	else:
		fang.global_position = at
	return fang


func _her_by_the_stove() -> void:
	if fang == null or !is_instance_valid(fang):
		_her(_in_her_room(5.9, 1.15, 0.05))
		StoryKit.face.call_deferred(fang, _in_her_room(5.9, -2.0))


## Order 2292: a bag at her gate, once a day.
func _her_gate() -> void:
	var there : bool = flag("side_order_done") and flag("side_order_called") and hours() - float(mm().get_flag("side_order_meal_at", -99.0)) >= 24.0
	if there and gate == null:
		var at := Vector3(AnheLanes.HOUSE_5F.position.x + 0.42, AnheLanes.G + 1.48, AnheLanes.HOUSE_5F.position.y - 0.10)
		gate = StoryKit.prop(region, "Order2292", at + Vector3(0, -0.2, -0.05), "Order 2292: a hot congee", &"side_order_meal", _take_meal, "", Vector3(0.30, 0.36, 0.26))
		var part := StreetKit.single("bag_meal", Color.WHITE, -0.3)
		part.position = Vector3(0, 0.2, 0.05)
		part.rotation.y = PI
		gate.add_child(part)
	elif !there and gate:
		gate.queue_free()
		gate = null


func _take_meal(_pic) -> void:
	if StoryKit.give(get_tree(), &"hot_congee", 1):
		put("side_order_meal_at", hours())
#endregion


#region What happens
func _listen(_pic) -> void:
	if _playing or flag("side_order_phone"):
		return
	_playing = true
	if !mm().is_active(id) and !over():
		(get_parent() as SideStories).start(id)
	Discoveries.find(get_tree(), &"p_rider")
	var l := lanes()
	var heard := await say(["side_order.01", 0.8, "side_order.02"], {&"rider_mother_phone": l.rider_mark})
	_playing = false
	if heard:
		put("side_order_phone")
		page("The list on the phone", LIST)
	ask_sync()


func _read(_pic, k: int) -> void:
	page("On the door", "Under a clip, on an empty bag, folded:\n\n" + NOTES[k])
	if _playing or flag("side_order_door_%d" % k):
		return
	put("side_order_door_%d" % k)
	_off_the_list(k)
	var n := [0, 1, 2].filter(func(i): return flag("side_order_door_%d" % i)).size()
	if n == 2:
		_playing = true
		await say(["side_order.03"])
		_playing = false
	if n == 3:
		put("side_order_doors")
	ask_sync()


## A door that has been read is no longer looked for.
func _off_the_list(k: int) -> void:
	if k < notes.size():
		for t in notes[k].find_children("*", "", true, false):
			if t is ObjectiveTarget:
				t.queue_free()


func _ring(_pic) -> void:
	if _playing or flag("side_order_done"):
		return
	if !hot():
		hint("Nobody delivers a cold congee. Ah-Hui will make another." if StoryKit.count(get_tree(), &"hot_congee") > 0 else "Not with empty hands.")
		return
	_playing = true
	var l := lanes()
	var p := player()
	SideStory.sound(region, "res://assets/Audio/Taiwan/door_buzzer.ogg", bell.global_position, 4.0, -4.0)
	_her(_in_her_room(1.0, 0.75, 0.05))
	StoryKit.face.call_deferred(fang, _landing())
	await StoryKit.wait(get_tree(), 1.2)
	await say(["side_order.05", 0.9])
	l.fang_door.is_locked = false
	l.fang_door.open_door(fang)
	_her_window(false)   # (it is only that one sees in now)
	StoryKit.face(fang, p.global_position)
	var steps := ["side_order.06", "side_order.07", 1.0, "side_order.08", "side_order.09"]
	if flag("side_order_told") or flag("side_order_phone_only"):   # (he went away in the middle)
		steps = []
	if !steps.is_empty():
		await say(steps, {&"rider_mother": fang})
		var picked := ""
		while picked == "" and is_inside_tree():
			if !near(_landing(0.4), 5.0):
				break
			picked = await choose("Auntie Fang", "You've got his phone.", [["told", "He's not coming, Auntie."], ["phone_only", "I only found his phone."]])
			if picked == "":
				await StoryKit.wait(get_tree(), 1.5)
		if picked == "":
			_let_be()
			return
		if picked == "told":
			await say(["side_order.10", 2.5, "side_order.11", "side_order.12", 1.2, "side_order.13"], {&"rider_mother": fang})
			put("side_order_told")
		else:
			await say(["side_order.14", 1.5, "side_order.15"], {&"rider_mother": fang})
			put("side_order_phone_only")
	await StoryKit.wait(get_tree(), 1.0)
	await say(["side_order.16"], {&"rider_mother": fang})
	await _ten_minutes()
	put("side_order_at", hours())
	_playing = false
	put("side_order_done")
	ask_sync()


## He walked off in the middle: she shuts the door, and he may ring again.
func _let_be() -> void:
	var d = lanes().fang_door
	if d.is_open:
		d.close_door(fang)
	d.is_locked = true
	_playing = false
	ask_sync()


## Two chairs by the door, a stool between them, one bowl. Nobody comes.
func _ten_minutes() -> void:
	var l := lanes()
	var p := player()
	var chair := AnheLanes.FANG_CHAIR
	var hers := Vector2(chair.x, chair.y + 1.30)
	StoryKit.take(get_tree(), &"hot_congee", 1)
	await dark(func():
		_set.append(look("chair_wood", _in_her_room(hers.x, hers.y, 0.012), -PI * 0.5, HomeKit.CUSHIONS[4]))
		_set.append(look("stool_whole", _in_her_room(chair.x - 0.08, chair.y + 0.65, 0.012)))
		_set.append(look("bowl_congee", _in_her_room(chair.x - 0.08, chair.y + 0.65, 0.475), 0.6))
		fang.collision_layer = 0
		fang.set_physics_process(false)
		fang.global_position = _in_her_room(hers.x + 0.02, hers.y, 0.03)
		StoryKit.face(fang, _in_her_room(-2.0, hers.y - 0.3))
		StoryKit.pose(fang, &"sit")
		if l.fang_door.is_open:
			l.fang_door.close_door(p)
		seat = Seated.down(p, _in_her_room(chair.x - 0.05, chair.y, 1.0), _in_her_room(chair.x - 0.75, chair.y + 0.75, 1.0)), 1.2, 1.8)
	await say([1.2, 2.0, "side_order.17", 2.4], {&"rider_mother": fang})
	await dark(func():
		TimeSkip.skip(get_tree(), 0.17)
		if seat and is_instance_valid(seat):
			seat.up()
			seat = null
		p.global_position = _in_her_room(0.75, chair.y, 1.0)
		for n in _set:
			n.queue_free()
		_set.clear()
		StoryKit.pose(fang, &"")
		fang.set_physics_process(true)
		fang.collision_layer = 1
		fang.global_position = _in_her_room(2.6, 2.0, 0.05)
		StoryKit.face(fang, p.global_position), 1.0, 1.4)


func tick(dt: float) -> void:
	if flag("side_order_congee") and !flag("side_order_done") and !hot() and !_playing:   # it went cold, or he ate it: she makes another and says nothing
		var hui := scenes.who(&"ah_hui")
		if hui and near(hui.global_position, 3.2) and !scenes.busy() and scenes.at_home():
			StoryKit.take(get_tree(), &"hot_congee", StoryKit.count(get_tree(), &"hot_congee"))
			_she_gives()
	if !flag("side_order_done") or _playing or lanes() == null:
		return
	var p := player()
	if p == null:
		return
	var house := AnheLanes.HOUSE_5F.get_center()
	var far := Vector2(p.global_position.x - house.x, p.global_position.z - house.y).length()
	if !flag("side_order_lit"):
		if far > AWAY:
			put("side_order_lit")
		return
	# Under her window.
	var w : Vector2 = AnheLanes.FANG_WINDOWS[1]
	var below := absf(p.global_position.x - (w.x + w.y) * 0.5) < 9.0 and p.global_position.z < 158.0 and p.global_position.z > 148.0 and p.global_position.y < 3.0
	_under = _under + dt if below else 0.0
	if _under >= 0.5 and hours() - float(mm().get_flag("side_order_called_at", -99.0)) >= 24.0 and !scenes.busy():
		_playing = true
		put("side_order_called_at", hours())
		_her_by_the_stove()
		await say(["side_order.18"], {&"rider_mother": fang})
		_playing = false
		put("side_order_called")
	_her_gate()
#endregion
