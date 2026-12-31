class_name LocalThings
extends SideStory
## WP-215: the small local things (story pack, part D). Not in the journal, never explained: who does not know them sees an ordinary scene or a useful
## thing. Each is a flag or two.
## - The parcel for Auntie Hui on the FamiWay's shelf, and the warm belt in it. The green bag of coconut puffs on every machine that matters, and what a
##   generator does under one that is out of date. The umbrella that is always somewhere else. Mr. Wu's receipt, and the draw. No eating in the station. A
##   large iced milk tea in the mornings: three minutes without tiring, and then what comes of it.
## - "Welcome to FamiWay" is among [Remarks] (the shop's chime, in every region).
## Of those that speak by themselves not more than one in five minutes.

const TEA_LASTS := 180.0
const TEA_THEN := 120.0
const TEA_PAYS := 60.0
const BAG := &"coconut_puffs"

var parcel : StaticBody3D
var belt : Node3D
var receipt : StaticBody3D
var drum : Node3D
var tea : StaticBody3D
var bags := {}                  # place -> StaticBody3D
var bag_looks := {}
## The tea in him: seconds since he drank it (-1: none).
var tea_t := -1.0
var _tea_paid := false
var _said := {}                 # line -> the clock when it was last said
var _clock := 0.0
var _busy := false
var _stamina : Object
var _passes := false


func _init() -> void:
	id = &"local_things"


func _ready() -> void:
	super()
	var m := mm()
	if m:
		m.event_reported.connect(_on_event)


func _exit_tree() -> void:
	_legs_back()


func shop() -> StoreInstance:
	var xs := region.find_child("XinyiSouth", true, false) if region else null
	return xs.get("store") as StoreInstance if xs else null


func rows() -> Array[Dictionary]:
	return [
		{"id": &"side_parcel", "done": "side_parcel_done", "after": ["side_parcel_found"], "near": [&"ah_hui", 4.0], "home": true, "quiet": 1.0,
			"when": func(): return !(flag("a2_kitchen_shut") and !flag("a2_kitchen_open")),
			"steps": func(): return ["side_parcel.02", "side_parcel.03", "side_parcel.04", 2.0] + (["side_parcel.05", "side_parcel.06", "side_parcel.07"] if flag("a2_jun_alive") else ["side_parcel.08"])},
	]


## One line, once in [param again] seconds at most.
func _once(line: String, again := 1.0e9) -> bool:
	if _busy or (_said.has(line) and _clock - float(_said[line]) < again):
		return false
	_busy = true
	_said[line] = _clock
	var ok := await say([line])
	_busy = false
	return ok


#region Where they stand
func sync() -> void:
	if region == null or GameMode.is_free_roam():
		return
	var s := shop()
	if s and s.is_inside_tree() and s.layout:
		_in_the_shop(s)
	_belt()
	_bags()


func _in_the_shop(s: StoreInstance) -> void:
	var l := s.layout
	var hw := l.width * 0.5
	var bench := hw - StoreBuilder.WALL_T - 0.225
	# The parcels nobody came for: one of them has a name on it Zhen knows.
	var want := flag("a2_hospital_done") and !flag("side_parcel_found") and (!flag("a2_jun_gone") or flag("a2_kitchen_open"))
	if want and parcel == null:
		var at := s.to_global(Vector3(bench - 0.03, 1.02, -4.1 - StoreBuilder.SHELF.x * 0.5))
		parcel = StoryKit.prop(region, "ParcelHui", at + Vector3(0, 0.06, 0), "A parcel for Auntie Hui", &"side_parcel", _the_parcel, "parcel_hui", Vector3(0.30, 0.12, 0.22), s.global_rotation.y - PI * 0.5)
		parcel.collision_layer = 3
	elif !want and parcel:
		parcel.queue_free()
		parcel = null
	# By the till, since the first night.
	want = flag("a1_fever_done") and !flag("side_receipt_kept")
	if want and receipt == null:
		# (On the customers' side of the counter, between the card reader and the shop's log.)
		var c := s.to_global(Vector3(hw - StoreBuilder.WALL_T - 0.45 - StoreBuilder.STAFF_GAP - StoreBuilder.COUNTER.z + 0.13, StoreBuilder.COUNTER.y, -2.82))
		receipt = StoryKit.prop(region, "ReceiptWu", c + Vector3(0, 0.025, 0), "A receipt", &"side_receipt", _the_receipt, "receipt_wu", Vector3(0.12, 0.05, 0.20), 0.6)
		receipt.collision_layer = 3
	elif !want and receipt:
		receipt.queue_free()
		receipt = null
	if drum == null:
		drum = look("umbrella_drum", s.to_global(stand(l)))
		drum.name = "UmbrellaStand"


## The umbrella stand, by the shop's door, inside (the shop's own metres).
static func stand(l: StoreLayout) -> Vector3:
	return Vector3(l.door_x - l.door_width * 0.5 - 0.42, 0.0, -0.42)


## She wears it from now on, over her apron.
func _belt() -> void:
	if !flag("side_parcel_done") or (belt and is_instance_valid(belt)):
		return
	var hui := scenes.who(&"ah_hui")
	var h : HumanoidCharacter = hui.humanoid if hui else null
	var sk := h.visual.find_children("*", "Skeleton3D", true, false) if h and h.visual else []
	if sk.is_empty():
		return
	var s := sk[0] as Skeleton3D
	var bone := ""
	for b in ["Abdomen", "Hips", "Torso", "Spine"]:
		if s.find_bone(b) >= 0:
			bone = b
			break
	if bone == "":
		return
	belt = BoneFollow.attach(s, bone, "WarmBelt")
	var n := StreetKit.single("belt_hui", Color.WHITE, -0.3)
	belt.add_child(n)
	# The bone's own turn undone: the belt lies level at her waist as she stands at rest.
	var rest := s.get_bone_global_rest(s.find_bone(bone))
	n.transform = rest.affine_inverse() * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.06), Vector3(rest.origin.x, rest.origin.y + 0.02, rest.origin.z))


## The machines and the bags on them.
func _bags() -> void:
	_bag(&"studio", "bag_good", _studio_bag(), -PI * 0.5 + 0.3)
	_bag(&"lab", "bag_good", set_on(NangangLab.PANEL + Vector3(0.10, 0.35, 0.62)), PI * 0.5 - 0.2)
	var acc := T101Access.find(get_tree())
	if acc and acc.generator and acc.generator.is_inside_tree():
		_bag(&"b2", "bag_good" if flag("side_snack_b2") else "bag_old", acc.generator.global_position + Vector3(0.34, 1.02, 0.06), 0.4)


func _studio_bag() -> Vector3:
	var y : float = AnheLanes.walkup_levels(4)[3]
	return Vector3(AnheLanes.STUDIO.end.x - 0.50, y + 0.81, AnheLanes.STUDIO_DESK_Z + 1.82) if flag("side_cat_done") else Vector3(AnheLanes.STUDIO.end.x - 0.40, y + 1.805, AnheLanes.STUDIO_DESK_Z + 3.10)


func _bag(at: StringName, part: String, pos: Vector3, yaw: float) -> void:
	if pos == Vector3.INF:
		return
	var is_ : Variant = bag_looks.get(at)
	if is_ == [part, pos]:
		return
	if bags.has(at) and is_instance_valid(bags[at]):
		bags[at].queue_free()
	var b := StoryKit.prop(region, "GreenBag_" + String(at), pos + Vector3(0, 0.05, 0), "Change the bag" if part == "bag_old" else "A green bag", StringName("green_bag_" + String(at)), _the_bag.bind(at), part, Vector3(0.15, 0.10, 0.20), yaw)
	b.collision_layer = 2
	bags[at] = b
	bag_looks[at] = [part, pos]
#endregion


#region What one does with them
func _the_parcel(_pic) -> void:
	if await _once("side_parcel.01", 30.0):
		put("side_parcel_found")


func _the_receipt(_pic) -> void:
	if await _once("side_receipt.01", 30.0) and StoryKit.give(get_tree(), &"wu_receipt", 1):
		put("side_receipt_kept")


## The bag on a machine. In B2: nothing is said about why.
func _the_bag(_pic, at: StringName) -> void:
	match at:
		&"b2":
			if flag("side_snack_b2"):
				hint("Green, and in date.")
				return
			if !_said.has("side_snack.01"):
				await _once("side_snack.01")
			if StoryKit.take(get_tree(), BAG, 1) > 0:
				put("side_snack_b2")
				hint("A fresh one. Coconut.")
			else:
				hint("It wants a fresh one: green, coconut, in date. The FamiWay has them.")
		&"studio":
			var lin := scenes.who(&"dr_lin_room")
			if flag("a2_studio_done") and scenes.who(&"dj_lulu_room") and near(scenes.who(&"dj_lulu_room").global_position, 9.0) and (!_said.has("side_snack.02") or lin == null or !near(lin.global_position, 9.0)):
				_once("side_snack.02", 60.0)
			elif lin and near(lin.global_position, 9.0):   # (she has heard it twice now)
				StoryKit.turn(lin, player().global_position)
				_once("side_snack.04", 60.0)
			else:
				hint("A green bag of coconut puffs. In date.")
		&"lab":
			if !flag("a2_batch14_seen") or !await _once("side_snack.03"):
				hint("A green bag of coconut puffs. In date.")


func _on_event(event: StringName, key: StringName, _n: int, _d: Dictionary) -> void:
	if event == &"looked_at" and key == &"wu_receipt":
		if flag("side_receipt_drawn") and !flag("side_receipt_won"):
			if await _once("side_receipt.03", 5.0):
				put("side_receipt_won")
	elif event == &"eaten" and !flag("side_mrt_said") and _underground() and scenes.aside_free():
		await StoryKit.wait(get_tree(), 1.2)
		if !scenes.busy() and await _once("side_mrt.01", 60.0):
			scenes.aside_said()
			put("side_mrt_said")


## In the station, its halls and its tunnels.
func _underground() -> bool:
	var p := player()
	return p != null and p.global_position.y < -2.5 and Rect2(-560.0, 55.0, 440.0, 70.0).has_point(Vector2(p.global_position.x, p.global_position.z))
#endregion


#region By themselves
func tick(dt: float) -> void:
	_clock += dt
	var p := player()
	if p == null:
		return
	_the_umbrella(p)
	_the_generator(p)
	_milk_tea(p)
	if flag("side_parcel_done") and (belt == null or !is_instance_valid(belt)):
		_belt()


## Somebody has taken it. After that it is seen once going round a corner in the camp.
func _the_umbrella(p: Node3D) -> void:
	var s := shop()
	if flag("a1_fever_done") and !flag("side_umbrella_gone") and !_busy and s and s.has_customer(p) and scenes.aside_free() and !scenes.busy() \
			and p.global_position.distance_to(s.to_global(stand(s.layout) + Vector3(0, 1, 0))) < 2.6:
		if await _once("side_umbrella.01", 60.0):
			scenes.aside_said()
			put("side_umbrella_gone")
	if flag("side_umbrella_gone") and flag("a2_market_lead") and !flag("side_umbrella_seen_1") and !_passes:
		var d := p.global_position.distance_to(UMBRELLA_WAY[0])
		if d < 24.0 and d > 9.0 and absf(p.global_position.y - 1.0 - UMBRELLA_WAY[0].y) < 3.0:
			_passes = true
			put("side_umbrella_seen_1")
			umbrella_goes_by(region, UMBRELLA_WAY)


## In the camp: along the stalls and round the corner of the temple's wall.
const UMBRELLA_WAY := [Vector3(-664.0, NightMarket.G, -16.2), Vector3(-667.4, NightMarket.G, -17.6), Vector3(-667.4, NightMarket.G, -24.0)]


## Somebody goes along [param way] under Zhen's umbrella, and is gone. Nothing can be done about it.
static func umbrella_goes_by(parent: Node3D, way: Array, who := &"character.neighbour", pace := 1.35) -> void:
	var v := (load("res://game/characters/humanoid/humanoid_visual.tscn") as PackedScene).instantiate() as HumanoidVisual
	v.name = "UmbrellaMan"
	v.catalog_id = who
	parent.add_child(v)
	v.global_position = way[0]
	v.play(&"walk", 0.0)
	var over := Node3D.new()
	v.add_child(over)
	over.position = Vector3(0.10, 1.12, -0.10)
	over.rotation = Vector3(0.10, 0, 0.06)
	over.add_child(StreetKit.single("umbrella_open", Color.WHITE, -0.3))
	var skin := StreetKit.single("umbrella_skin", Color.WHITE, -0.3)
	var clear := StandardMaterial3D.new()
	clear.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	clear.cull_mode = BaseMaterial3D.CULL_DISABLED
	clear.albedo_color = Color(0.86, 0.92, 0.95, 0.30)
	clear.roughness = 0.12
	(skin as GeometryInstance3D).material_override = clear
	over.add_child(skin)
	for i in range(1, way.size()):
		var d : Vector3 = way[i] - way[i - 1]
		var turn := v.create_tween()
		turn.tween_property(v, "rotation:y", v.rotation.y + angle_difference(v.rotation.y, atan2(-d.x, -d.z)), 0.35 if i > 1 else 0.01)
		var tw := v.create_tween()
		tw.tween_property(v, "global_position", way[i], d.length() / pace)
		await tw.finished
		if !is_instance_valid(v):
			return
	v.queue_free()


## Once a day, while Zhen is somewhere else, the building generator of Taipei 101 coughs and stops. Under a fresh bag it runs.
func _the_generator(p: Node3D) -> void:
	if flag("side_snack_b2") or !flag("a1_done"):
		return
	var acc := T101Access.find(get_tree())
	if acc == null or !acc.power:
		return
	var last := float(mm().get_flag("side_snack_ran", -1.0))
	if last < 0.0:
		put("side_snack_ran", scenes.hours())
	elif scenes.hours() - last >= 24.0 and Vector2(p.global_position.x, p.global_position.z).length() > 95.0:
		put("side_snack_ran", scenes.hours())
		acc.stall()


## Ah-Hui's mornings: a cup on the table, one a day.
func _milk_tea(p: Node3D) -> void:
	var day := int(Household.state().get("day", 0))
	var h := RadioSchedule.hour(get_tree())
	var hui := scenes.who(&"ah_hui")
	var want : bool = flag("a2_market_done") and (!flag("a2_jun_gone") or flag("a2_kitchen_open")) and h >= 5.5 and h < 11.0 and int(mm().get_flag("side_milktea_day", -1)) != day and hui != null
	if want and tea == null and scenes.house():
		var at : Vector3 = set_on(scenes.house().flat_point(1.98, 5.06, 0.80))
		tea = StoryKit.prop(region, "MilkTea", at + Vector3(0, 0.12, 0), "A large iced milk tea", &"side_milktea", _drink, "milk_tea", Vector3(0.12, 0.25, 0.12))
		tea.collision_layer = 2
	elif !want and tea:
		tea.queue_free()
		tea = null


func _drink(_pic) -> void:
	if tea_t >= 0.0:
		hint("One is enough. You can feel that.")
		return
	put("side_milktea_day", int(Household.state().get("day", 0)))
	var p := player()
	var thirst = p.get_attribute("thirst") if p and p.has_method("get_attribute") else null
	if thirst:
		thirst.add(25.0)
	tea_t = 0.0
	_tea_paid = false
	if !flag("side_milktea_had"):
		await _once("side_milktea.01")


func _process(delta: float) -> void:
	if tea_t < 0.0:
		return
	tea_t += delta
	var p := player()
	if p == null:
		return
	if tea_t < TEA_LASTS:
		if _stamina == null or !is_instance_valid(_stamina):
			_stamina = p.get("stamina_attribute")
		if _stamina and _stamina.value_current < _stamina.value_max:
			_stamina.add(_stamina.value_max - _stamina.value_current)
	elif tea_t >= TEA_LASTS + TEA_THEN:
		if !_tea_paid:
			_tea_paid = true
			SideStory.sound(p, "res://assets/Audio/Story/stomach.ogg", p.global_position, 4.0)
			if "CAN_SPRINT" in p:
				p.CAN_SPRINT = false
			_regrets()
		elif tea_t >= TEA_LASTS + TEA_THEN + TEA_PAYS or HomeKit.toilets.any(func(t): return near(t + Vector3(0, 1.0, 0), 1.5)):
			if tea_t < TEA_LASTS + TEA_THEN + TEA_PAYS:
				hint("Just in time.")
			tea_t = -1.0
			_legs_back()


func _regrets() -> void:
	await StoryKit.wait(get_tree(), 1.6)
	if !flag("side_milktea_had") and await _once("side_milktea.02"):
		put("side_milktea_had")


func _legs_back() -> void:
	var p := StoryKit.player(get_tree()) if is_inside_tree() else null
	if _tea_paid and p and "CAN_SPRINT" in p:
		p.CAN_SPRINT = true
	_tea_paid = false
#endregion
