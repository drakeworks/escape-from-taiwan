class_name SideLu
extends SideStory
## WP-215: Old Lu's Post (story pack, side_lu). Uncle Kao wants his two hundred dollars back from the guard of Taipei 101 whose note Zhen found.
## - Three patrol boxes with a card in them that the guard signs (the lobby by the fire stairs, 89F, B2), put up as the floors are streamed in; the guards'
##   room in B2, against the north wall by the generator: a wall with a steel door, wired glass and a hatch for keys; behind it a lamp, and a man in uniform
##   with his back to the glass. He was there from the first day; nothing opens that door.
## - Uncle Kao's question, the answer and the choice (the order from the bridge, or only the cap) are played in the hall ([SmallScenes]); afterwards the
##   cap hangs by the letter boxes and he straightens it. Done, he can leave his building (KaoAlong); done after act 2 he leaves it now.

const FLOORS := {"T:1": 1, "T:89": 2, "K:-2": 3}
const CARDS := {1: "Day 2. Lobby. 12 behind the stairs door. Locked. Lu.", 2: "Day 3. 89F. Locked. Lu.", 3: "Day 4. B2. Locked. From the inside. Lu."}
## The guards' room (world x, z): its north-west inner corner region; the front looks south, onto the car park's aisle.
const ROOM := Rect2(-136.6, -81.2, 3.0, 2.9)
const LAST_PAGE := "The last page, in the same careful hand as all the others:\n\n\"All floors locked. One guard inside. Handover: nobody to hand over to.\"\n\nIn the envelope: two hundred dollars, and an old army paper.\n\n\"BRIDGE POST: WITHDRAW AT ONCE. Received 21:40, first night.\"\n\nUnder it, in newer ink: \"You were so proud, Kao. By the second day I couldn't tell you.\""
const HOOK := Vector3(-30.62, SafehouseInterior.GROUND + 1.66, 162.25)

var streamer : T101FloorStreamer
var boxes := {}                 # number -> StaticBody3D
var hatch : StaticBody3D
var lu : HumanoidVisual
var cap : Node3D
var _put_off := false
var _speaking := false
var _straight := 60.0           # until he looks after the cap again
var _busy_kao := false


func _init() -> void:
	id = &"side_lu"


func _ready() -> void:
	super()
	_watch.call_deferred()


func _watch() -> void:
	streamer = get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	if streamer == null:
		return
	streamer.floor_loaded.connect(_dress, CONNECT_DEFERRED)
	for k in streamer.loaded:
		_dress(k)


func can_start() -> bool:
	return flag("a1_lu_note") and flag("a1_stool_seen") and !flag("a2_kao_along")


func rows() -> Array[Dictionary]:
	return [
		{"id": &"side_lu_ask", "done": "side_lu_asked", "after": ["a1_stool_seen"], "mission": id, "near": [&"uncle_kao", 5.0], "home": "lobby", "quiet": 1.5,
			"steps": func(): return ["side_lu.01", "side_lu.02", "side_lu.03"]},
		{"id": &"side_lu_back", "done": "side_lu_done", "after": ["side_lu_found"], "near": [&"uncle_kao", 5.0], "home": "lobby", "quiet": 0.5, "when": func(): return !_put_off,
			"steps": _answer, "then": _over},
	]


#region The tower
func _dress(key: String) -> void:
	if !FLOORS.has(key) or streamer == null or !streamer.loaded.has(key):
		return
	var root : Node3D = streamer.loaded[key]
	var n : int = FLOORS[key]
	var place : Array[Vector3] = box_place(n) if n == 3 else ([] as Array[Vector3])
	for i in 200:   # (its walls are there to be asked for a moment later: two seconds, on a slow machine)
		for k in 3:
			await get_tree().physics_frame
			if !is_inside_tree():
				return
		if !is_instance_valid(root) or !root.is_inside_tree() or root.has_node("PatrolBox"):
			return
		if place.is_empty():
			place = _on_the_core(root, n)
		if !place.is_empty():
			break
	if place.is_empty():
		push_warning("SideLu: no wall for patrol box %d" % n)
		place = box_place(n)
	var y := T101Spec.elevation(int(key.get_slice(":", 1)))
	if n == 3:
		_guards_room(root, y)
	var at := place[0]
	var facing := place[1]
	var b := StoryKit.prop(root, "PatrolBox", root.global_transform * (at + facing * 0.05), "The patrol box", StringName("side_lu_box_%d" % n), _sign.bind(n), "", Vector3(0.24, 0.32, 0.12) if absf(facing.z) > 0.5 else Vector3(0.12, 0.32, 0.24))
	b.collision_layer = 3
	var mi := StreetKit.single("patrol_box", Color.WHITE, -0.3)
	b.add_child(mi)
	mi.position = -facing * 0.05
	mi.rotation.y = atan2(facing.x, facing.z)
	boxes[n] = b


## On the core of box [param n]'s floor, where there is a wall to hang it on: beside the fire stairs if it can be. A wall: flat, and as high as a man
## (not a shelf, not a pane before the atrium). Empty: there is none (yet).
func _on_the_core(root: Node3D, n: int) -> Array[Vector3]:
	var y := box_place(n)[0].y
	var space := region.get_world_3d().direct_space_state
	var best : Array[Vector3] = []
	var least := INF
	for q : int in [T101LiftPlan.FACE_NORTH, 3, 1, 0]:
		var out := T101LiftPlan.face_normal(q)
		var t := T101LiftPlan.face_tangent(q)
		var near : float = T101LiftPlan.SLOT_OFFSETS[0] + 1.05
		for k in 45:
			var off := near + 0.6 * ((k + 1) / 2) * (1.0 if k % 2 else -1.0)
			if absf(off) > T101Spec.CORE_HALF + 0.5:
				continue
			var hits : Array[Vector3] = []
			for at : Vector2 in [Vector2(0, 0), Vector2(-0.34, 0), Vector2(0.34, 0), Vector2(0, -1.0), Vector2(0, 0.75)]:
				var from : Vector3 = root.global_transform * (out * (T101Spec.CORE_HALF + 2.4) + t * (off + at.x) + Vector3(0, y + at.y, 0))
				var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, from - out * 9.0, 1))
				if hit.is_empty() or (hit.normal as Vector3).dot(out) < 0.95 or (!hits.is_empty() and absf((hits[0] - hit.position).dot(out)) > 0.03):
					break
				hits.append(hit.position)
			if hits.size() == 5:
				var cost := absf(off - near) + 4.0 * q + 1.5 * absf(hits[0].distance_to(root.global_transform * (out * T101Spec.CORE_HALF + t * off + Vector3(0, y, 0))))
				if q == T101LiftPlan.FACE_NORTH:
					cost -= 4.0 * q
				if cost < least:
					least = cost
					best = [root.global_transform.affine_inverse() * hits[0] + out * 0.004, out] as Array[Vector3]
	return best


## Where box [param n] hangs in the tower's own metres, and which way it looks.
static func box_place(n: int) -> Array[Vector3]:
	if n == 3:
		return [Vector3(ROOM.position.x - 0.13, T101Spec.elevation(-2) + 1.45, ROOM.end.y - 0.75), Vector3.LEFT]
	var f := 1 if n == 1 else 89   # beside the fire stairs' door, on the core's north face
	var slot := 0 if !T101LiftPlan.occupied_slots(f).has(Vector2i(T101LiftPlan.FACE_NORTH, 0)) else 5
	var facing := T101LiftPlan.face_normal(T101LiftPlan.FACE_NORTH)
	return [facing * (T101Spec.CORE_HALF + 0.03) + T101LiftPlan.face_tangent(T101LiftPlan.FACE_NORTH) * (float(T101LiftPlan.SLOT_OFFSETS[slot]) + 1.05) + Vector3(0, T101Spec.elevation(f) + 1.45, 0), facing]


func _sign(_pic, n: int) -> void:
	page("The patrol card", CARDS[n])
	if !flag("a1_lu_note") or _speaking or flag("side_lu_box_%d" % n):
		return
	var first := ![1, 2, 3].any(func(k): return flag("side_lu_box_%d" % k))
	_speaking = true
	if first:
		await say(["side_lu.04"])
	if n == 3:
		await say(["side_lu.05"])
	_speaking = false
	put("side_lu_box_%d" % n)


## Against the north wall of B2, a few steps from the generator.
func _guards_room(root: Node3D, y: float) -> void:
	var room := Node3D.new()
	room.name = "GuardsRoom"
	root.add_child(room)
	var k := MeshKit.new()
	var wall := StandardMaterial3D.new()
	wall.albedo_color = Color(0.52, 0.52, 0.50)
	wall.roughness = 0.95
	k.set_material("wall", wall)
	var h := 2.5
	var c := ROOM.get_center()
	for s : float in [-1.0, 1.0]:
		k.box("wall", Vector3(c.x + s * (ROOM.size.x * 0.5 + 0.06), y + h * 0.5, c.y), Vector3(0.12, h, ROOM.size.y))
	k.box("wall", Vector3(c.x, y + h + 0.06, c.y), Vector3(ROOM.size.x + 0.24, 0.12, ROOM.size.y + 0.1))
	k.solid_box("wall", Vector3(c.x, y + h * 0.5, ROOM.end.y - 0.08), Vector3(ROOM.size.x, h, 0.16))
	k.build_into(room, "Walls", true, 1)
	look("guard_front", root.global_transform * Vector3(c.x, y, ROOM.end.y), 0.0, Color.WHITE, room)
	look("guard_desk", root.global_transform * Vector3(c.x + 0.35, y, ROOM.position.y + 0.42), 0.0, Color.WHITE, room)
	look("office_chair", root.global_transform * Vector3(c.x + 0.38, y, ROOM.position.y + 1.18), PI, Color.WHITE, room)
	var pane := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(1.3, 0.9)
	pane.mesh = q
	var glass := StandardMaterial3D.new()
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(0.66, 0.74, 0.72, 0.16)
	glass.roughness = 0.15
	glass.metallic_specular = 0.7
	pane.material_override = glass
	room.add_child(pane)
	pane.global_position = root.global_transform * Vector3(c.x + 0.45, y + 1.57, ROOM.end.y - 0.05)
	var lamp := OmniLight3D.new()
	lamp.name = "DeskLamp"
	lamp.light_color = Color(1.0, 0.86, 0.62)
	lamp.light_energy = 1.7
	lamp.omni_range = 3.4
	lamp.shadow_enabled = true
	room.add_child(lamp)
	lamp.global_position = root.global_transform * Vector3(c.x + 0.80, y + 1.12, ROOM.position.y + 0.52)
	# He sits very straight, and does not turn round.
	lu = (load("res://game/characters/humanoid/humanoid_visual.tscn") as PackedScene).instantiate() as HumanoidVisual
	lu.name = "OldLu"
	lu.catalog_id = &"character.lu"
	room.add_child(lu)
	lu.global_position = root.global_transform * Vector3(c.x + 0.38, y + 0.10, ROOM.position.y + 1.10)
	lu.play(&"sit", 0.0, 0.0)
	_hatch(root)


func _hatch(root: Node3D) -> void:
	hatch = null
	if flag("side_lu_found") or !flag("side_lu_called"):
		return
	var y := T101Spec.elevation(-2)
	hatch = StoryKit.prop(root, "KeyHatch", root.global_transform * Vector3(ROOM.get_center().x + 0.43, y + 0.90, ROOM.end.y + 0.06), "Open the hatch", &"side_lu_hatch", _open_hatch, "", Vector3(0.44, 0.26, 0.10))
	hatch.collision_layer = 3
	look("logbook", hatch.global_position + Vector3(-0.02, -0.09, 0.02), 0.1, Color.WHITE, hatch)


func _open_hatch(_pic) -> void:
	if _speaking or flag("side_lu_found"):
		return
	_speaking = true
	sound(region, "res://assets/Audio/Story/truck_door.ogg", hatch.global_position, 3.0, -10.0)
	page("The guards' logbook", LAST_PAGE)
	StoryKit.give(get_tree(), &"guard_cap", 1)
	hint("You take the logbook, his cap and an envelope: \"For Kao, when he stops showing off.\"")
	if is_instance_valid(hatch):
		hatch.queue_free()
		hatch = null
	put("side_lu_found")
	await say(["side_lu.07"])
	_speaking = false


## At the glass.
func tick(dt: float) -> void:
	_kao_and_the_cap(dt)
	if flag("side_lu_done"):
		return
	if _put_off and !scenes.in_lobby():
		_put_off = false
	if _speaking or !flag("side_lu_asked") or !flag("side_lu_box_3") or flag("side_lu_called") or flag("side_lu_found") or scenes.busy():
		return
	if streamer and streamer.loaded.has("K:-2") and near(Vector3(ROOM.get_center().x + 0.4, T101Spec.elevation(-2) + 1.0, ROOM.end.y + 1.0), 1.9):
		_speaking = true
		if await say(["side_lu.06", 3.0]):
			put("side_lu_called")
			_hatch(streamer.loaded["K:-2"])
		_speaking = false
#endregion


#region Uncle Kao
func _answer() -> Array:
	var talk := ["side_lu.08", "side_lu.09", "side_lu.10", 2.0, func(): put("side_lu_told")]
	return ([] if flag("side_lu_told") else talk) + [_ask]


func _ask() -> void:
	var q := scenes.sequence
	var pick := await choose("Uncle Kao", "From which side?", [["order", "Give him the envelope: the order from the bridge."], ["cap", "Give him the cap. Keep the paper to yourself."]])
	if !is_instance_valid(q):
		return
	if pick == "":
		_put_off = true
		q.stop()
		return
	put("side_lu_" + pick)
	StoryKit.take(get_tree(), &"guard_cap", 1)
	var kao := scenes.who(&"uncle_kao")
	if kao:
		sound(kao, "res://assets/Audio/Story/notes_count.ogg", kao.global_position + Vector3(0, 1.0, 0), 2.5)
	if pick == "order":
		q.steps.append_array([1.5, "side_lu.11", "side_lu.12", 1.2, "side_lu.13", 1.5, "side_lu.14"])
	else:
		q.steps.append_array([0.8, "side_lu.15", 1.0, "side_lu.16", "side_lu.17", "side_lu.18"])


func _over() -> void:
	if flag("a2_done"):
		put("a2_kao_left")


## The cap by the letter boxes, the order pinned under it.
func sync() -> void:
	var want := "" if !flag("side_lu_done") else "cap_paper" if flag("side_lu_order") else "cap_hook"
	var is_ := String(cap.get_meta(&"as")) if cap and is_instance_valid(cap) else ""
	if want == is_:
		return
	if cap and is_instance_valid(cap):
		cap.queue_free()
	cap = null
	if want != "" and region:
		cap = look(want, HOOK, -PI * 0.5)
		cap.name = "LuCap"
		cap.set_meta(&"as", want)


## He straightens it when he goes by.
func _kao_and_the_cap(dt: float) -> void:
	if !flag("side_lu_done") or _busy_kao or !scenes.in_lobby() or scenes.busy():
		return
	_straight -= dt
	var kao := scenes.who(&"uncle_kao")
	if _straight > 0.0 or kao == null or kao.mode != &"Wait" or kao.global_position.distance_to(SmallScenes.KAO_DOWN) > 1.2:
		return
	_busy_kao = true
	_straight = 420.0
	StoryKit.pose(kao, &"")
	kao.walk_to(HOOK + Vector3(-0.75, -1.6, 0.1))
	await _until_there(kao, HOOK, 1.2)
	if is_instance_valid(kao) and is_instance_valid(cap):
		StoryKit.turn(kao, HOOK)
		StoryKit.pose(kao, &"talk")
		await get_tree().create_timer(0.7).timeout
		var tw := create_tween()
		tw.tween_property(cap, "rotation:x", 0.10, 0.35)
		tw.tween_property(cap, "rotation:x", 0.0, 0.5)
		await tw.finished
		if is_instance_valid(kao):
			StoryKit.pose(kao, &"")
			kao.walk_to(SmallScenes.KAO_DOWN)
			await _until_there(kao, SmallScenes.KAO_DOWN, 0.5)
	_busy_kao = false


func _until_there(who: Node3D, at: Vector3, r: float) -> void:
	for i in 60:
		await get_tree().create_timer(0.2).timeout
		if !is_instance_valid(who) or Vector2(who.global_position.x - at.x, who.global_position.z - at.z).length() < r:
			return
#endregion
