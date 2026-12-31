class_name SideCat
extends SideStory
## WP-215: Fed Until Friday (story pack, side_cat). Mrs. Chou of the third floor left a cat behind; it sings at night, and the dead listen.
## - Ah-Hui sends Zhen; the note on the door; the General on the table like a landlord; the bowl; the chair in the dark until half past ten, when Uncle Kao
##   comes up three floors with a saucer (played here, he is fetched and sent home).
## - What Zhen writes under the note (side_cat_note_safe or side_cat_note_kao); the General in a shopping basket, both hands full ([InHands]), a shout every
##   half minute; Lulu's studio, where he takes the warm transmitter and her own cat is under the desk for the first time in its life.
## - Afterwards: he sleeps on the transmitter; a small radio by Uncle Kao's chair at night, or his report and one word more on the door.
## Until he is gone he sings at night, and somebody comes up the stairs to hear it.

const BASKET := "side_cat_basket"
const NOTES := {"side_cat_note_safe": "Your cat is safe. Listen to Midnight Taipei.", "side_cat_note_kao": "Uncle Kao came up three floors every night."}
const EVERY := 30.0

var cat : HouseCat
var basket : InHands
var note : StaticBody3D
var bowl : StaticBody3D
var seat : StaticBody3D
var crate : StaticBody3D                # the shopping basket, empty, by the door
var eyes : Node3D
var radio : Node3D
var empty : Node3D
var _written : Array[Node3D] = []
var _sing_in := 12.0
var _purr : AudioStreamPlayer3D
var _at_home_since := 0.0


func _init() -> void:
	id = &"side_cat"


func _ready() -> void:
	super()
	basket = InHands.new()
	basket.name = "Basket"
	basket.region = region
	basket.key = BASKET
	basket.part = "basket_cat"
	basket.words = "Pick up the General"
	basket.full = "Both hands are full of cat."
	basket.box = Vector3(0.5, 0.42, 0.36)
	basket.hold = Vector3(0.02, -0.55, -0.74)
	basket.hold_yaw = -PI * 0.5 + 0.35
	add_child(basket)


func can_start() -> bool:
	return flag("a2_studio_done") and flag("a1_stool_seen") and !flag("a2_kao_along") and !(flag("a2_kitchen_shut") and !flag("a2_kitchen_open"))


func rows() -> Array[Dictionary]:
	return [
		{"id": &"side_cat_ask", "done": "side_cat_asked", "after": ["a2_studio_done"], "mission": id, "near": [&"ah_hui", 4.0], "home": true, "quiet": 2.0,
			"steps": func(): return ["side_cat.01"]},
		{"id": &"side_cat_news", "done": "heard_side_cat_news", "after": ["side_cat_done", "side_cat_note_safe"], "near": [&"uncle_kao", 5.0], "home": "lobby", "when": scenes.night, "quiet": 1.0,
			"steps": func(): return ["side_cat.15"]},
		{"id": &"side_cat_report", "done": "heard_side_cat_report", "after": ["side_cat_done", "side_cat_note_kao"], "near": [&"uncle_kao", 5.0], "home": "lobby", "quiet": 1.0,
			"when": func(): return scenes.hours() - float(mm().get_flag("side_cat_at", 0.0)) >= 14.0, "steps": func(): return ["side_cat.16"]},
	]


func house() -> SafehouseInterior:
	return scenes.house() as SafehouseInterior


func _in_the_room() -> bool:
	var h := house()
	var p := player()
	return h != null and p != null and Rect2(h.chou_point(0, 0).x - 0.1, h.chou_point(0, 0).z, SafehouseInterior.CHOU.x, SafehouseInterior.CHOU.y).has_point(Vector2(p.global_position.x, p.global_position.z)) \
		and absf(p.global_position.y - 1.0 - h.level(SafehouseInterior.CHOU_STOREY)) < 1.4


#region What stands where
func sync() -> void:
	var h := house()
	if h == null or _playing:
		return
	var door = h.doors.get("chou")
	var asked := flag("side_cat_asked")
	if door and asked and door.is_locked:
		door.unlock_door() if door.has_method("unlock_door") else door.set("is_locked", false)
	elif door and !asked and !door.is_locked and !flag("side_cat_done"):
		door.is_locked = true
	var gone : bool = !(basket.where() is bool and basket.where() == false) or flag("side_cat_done")
	# The General.
	var want := &"studio" if flag("side_cat_done") else &"" if gone else &"table"
	if cat and is_instance_valid(cat) and cat.get_meta(&"at", &"") != want:
		cat.queue_free()
		cat = null
		_purr = null
	if (cat == null or !is_instance_valid(cat)) and want != &"":
		cat = HouseCat.make(region, _table() if want == &"table" else _rack(), -PI * 0.5, &"sit" if want == &"table" else &"loaf")
		cat.set_meta(&"at", want)
		if want == &"studio":
			_purrs()
	_lulus_cat()
	# On the door.
	if note == null and door:
		note = StoryKit.prop(door, "ChouNote", door.global_transform * Vector3(-0.045, 1.50, 0.5), "Read the note", &"side_cat_note", _at_the_note, "", Vector3(0.03, 0.34, 0.26))
		note.collision_layer = 2
		var paper := StreetKit.single("door_note", Color.WHITE, -0.3)
		note.add_child(paper)
		paper.rotation.y = -PI * 0.5
		paper.position.x = 0.012
	if note:
		note.set("text", "Write something under it" if flag("side_cat_talked") and !_note_written() else "Read the note")
		note.set("interaction_text", note.get("text"))
		note.emit_signal(&"object_state_updated", note.get("text"))
		_writing()
	# In the room.
	var floor_y := 0.012
	if bowl == null:
		bowl = StoryKit.prop(region, "GeneralsBowl", h.chou_point(3.35, 3.62, 0.06), "Look at the bowl", &"side_cat_bowl", _at_the_bowl, "cat_bowl", Vector3(0.2, 0.12, 0.2))
	bowl.collision_layer = 3 if asked else 0
	if seat == null and asked and !flag("side_cat_talked"):
		seat = StoryKit.prop(region, "ChouSeat", h.chou_point(SafehouseInterior.CHOU_SEAT.x, SafehouseInterior.CHOU_SEAT.y, 0.5), "Sit down in the dark and wait", &"side_cat_seat", _wait_here, "", Vector3(0.5, 0.9, 0.5))
	if seat:
		seat.collision_layer = 3 if flag("side_cat_bowl") and !flag("side_cat_talked") else 0
	if crate == null and !gone and asked:
		crate = StoryKit.prop(region, "ChouBasket", h.chou_point(0.42, 1.95, floor_y + 0.13), "Put the General in the basket", &"side_cat_crate", _into_the_basket, "basket_shop", Vector3(0.46, 0.26, 0.32), PI * 0.5)
	if crate:
		if gone:
			crate.queue_free()
			crate = null
		else:
			crate.collision_layer = 3 if _note_written() else 0


func _table() -> Vector3:
	return house().chou_point(SafehouseInterior.CHOU_TABLE.x, SafehouseInterior.CHOU_TABLE.y, 0.765)


func _studio_floor() -> float:
	return AnheLanes.walkup_levels(4)[3]


## The top of Lulu's transmitter.
func _rack() -> Vector3:
	return Vector3(AnheLanes.STUDIO.end.x - 0.36, _studio_floor() + 1.805, AnheLanes.STUDIO_DESK_Z + 3.2)


## Lulu's own cat is under the desk as long as he is on the transmitter: two eyes.
func _lulus_cat() -> void:
	var anhe = region.get("anhe") if region else null
	var hers : StaticBody3D = anhe.get("cat") if anhe else null
	if hers and is_instance_valid(hers):
		hers.visible = !flag("side_cat_here")
		hers.collision_layer = 0 if flag("side_cat_here") else 1
	if flag("side_cat_here") and eyes == null:
		eyes = look("cat_eyes", Vector3(AnheLanes.STUDIO.end.x - 0.40, _studio_floor() + 0.03, AnheLanes.STUDIO_DESK_Z + 1.12), -PI * 0.5)
		var shine := StandardMaterial3D.new()
		shine.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		shine.vertex_color_use_as_albedo = true
		(eyes as GeometryInstance3D).material_override = shine
		empty = look("basket_shop", Vector3(AnheLanes.STUDIO.end.x - 1.35, _studio_floor() + 0.02, AnheLanes.STUDIO_DESK_Z + 2.75), 0.5)


func _note_written() -> bool:
	return NOTES.keys().any(func(k): return flag(k))


## Zhen's line under Mrs. Chou's; the day after, one more in another hand.
func _writing() -> void:
	for n in _written:
		if is_instance_valid(n):
			n.queue_free()
	_written.clear()
	for k in NOTES:
		if flag(k):
			_write("chou_line_safe" if k == "side_cat_note_safe" else "chou_line_kao", -0.195)
	if flag("side_cat_note_kao") and flag("side_cat_done") and scenes.hours() - float(mm().get_flag("side_cat_at", 0.0)) >= 14.0:
		_write("chou_line_sat", -0.246)


func _write(part: String, y: float) -> void:
	var n := StreetKit.single(part, Color.WHITE, -0.4)
	note.add_child(n)
	n.position = Vector3(0.008, y, 0)
	n.rotation.y = -PI * 0.5
	_written.append(n)
#endregion


#region The third floor
func _at_the_note(_pic) -> void:
	if _playing:
		return
	if flag("side_cat_talked") and !_note_written():
		var pick := await choose("A pen on a string", "What do you write under it?", [["side_cat_note_safe", "\"%s\"" % NOTES["side_cat_note_safe"]], ["side_cat_note_kao", "\"%s\"" % NOTES["side_cat_note_kao"]]])
		if pick != "":
			put(pick)
			hint("There is a shopping basket by the door, inside.")
		return
	page("Mrs. Chou, 3F", Discoveries.ENTRIES[&"n_stairwell"].text)


func _at_the_bowl(_pic) -> void:
	if _playing or flag("side_cat_bowl"):
		hint("Rice and half a fish. The bowl has been washed.")
		return
	_playing = true
	await say(["side_cat.03"])
	_playing = false
	put("side_cat_bowl")
	hint("Fresh rice, fresh fish, the bowl washed. Somebody has been here.")


## Until half past ten. Steps on the stairs, one at a time, with a rest on every landing.
func _wait_here(_pic) -> void:
	var h := house()
	var kao := scenes.who(&"uncle_kao")
	if _playing or h == null or kao == null:
		return
	_playing = true
	scenes.hold_kao = true
	var p := player()
	var door = h.doors["chou"]
	var torch := OmniLight3D.new()
	var saucer := look("saucer_fish", kao.global_position, 0.0, Color.WHITE, kao)
	await dark(func():
		var clock := RadioSchedule.hour(get_tree())
		TimeSkip.skip(get_tree(), 0.4 if clock >= 22.4 or clock < 4.0 else 22.5 - clock)
		p.global_position = h.chou_point(SafehouseInterior.CHOU_SEAT.x - 0.75, SafehouseInterior.CHOU_SEAT.y - 0.45, 1.0)
		var to : Vector3 = h.chou_point(0.6, 0.75, 1.0) - p.global_position
		p.global_rotation.y = atan2(-to.x, -to.z)
		if door.is_open:
			door.close_door(p)
		kao.set_mode(&"Wait")
		StoryKit.pose(kao, &"")
		kao.global_position = h.landing_point(SafehouseInterior.CHOU_STOREY) + Vector3(0.1, 0.1, -0.1)
		StoryKit.face(kao, h.chou_point(1.5, 0.75))
		torch.light_color = Color(1.0, 0.87, 0.66)
		torch.light_energy = 1.1
		torch.omni_range = 4.5
		kao.add_child(torch)
		torch.position = Vector3(0, 1.35, 0) - kao.global_basis.z * 0.0
		sound(region, "res://assets/Audio/Story/steps_rest.ogg", h.landing_point(SafehouseInterior.CHOU_STOREY) + Vector3(0, -2.0, 2.0), 6.0)
		await StoryKit.wait(get_tree(), 6.0), 1.4, 2.2)
	_saucer(kao, saucer, true)
	await StoryKit.wait(get_tree(), 5.0)
	if !door.is_open:
		door.open_door(kao)
	put("side_cat_waited")
	kao.walk_to(h.chou_point(1.15, 1.0))
	await _until_near(kao, h.chou_point(1.15, 1.0), 0.6, 4.0)
	if kao.global_position.distance_to(h.chou_point(1.15, 1.0)) > 1.0:   # (the doorway is narrow)
		kao.global_position = h.chou_point(0.95, 0.9, 0.1)
	StoryKit.face(kao, p.global_position)
	var heard := await say(["side_cat.04", "side_cat.05", "side_cat.06", _across_the_table.bind(kao), 2.5, func(): _saucer(kao, saucer, false), "side_cat.07", "side_cat.08", "side_cat.09", 1.0, "side_cat.10"], {&"uncle_kao": kao})
	if is_instance_valid(torch):
		torch.queue_free()
	if heard:
		put("side_cat_talked")
	scenes.hold_kao = false
	if is_instance_valid(kao):
		kao.walk_to(SmallScenes.KAO_DOWN)
	_playing = false
	sync()


func _until_near(who: Node3D, at: Vector3, r: float, limit: float) -> void:
	var t := 0.0
	while t < limit and is_instance_valid(who) and Vector2(who.global_position.x - at.x, who.global_position.z - at.z).length() > r:
		await get_tree().create_timer(0.1).timeout
		t += 0.1


## In his hand, or put down before the General.
func _saucer(kao: Survivor, saucer: Node3D, held: bool) -> void:
	if !is_instance_valid(saucer) or !is_instance_valid(kao):
		return
	var ahead : Vector3 = (player().global_position - kao.global_position) * Vector3(1, 0, 1)
	ahead = ahead.normalized()
	if held:
		saucer.global_position = kao.global_position + ahead * 0.34 + ahead.cross(Vector3.UP) * 0.16 + Vector3(0, 1.02, 0)
	else:
		saucer.reparent(region)
		saucer.global_position = Vector3(kao.global_position.x, house().level(SafehouseInterior.CHOU_STOREY) + 0.02, kao.global_position.z) + ahead * 0.5
		saucer.global_rotation = Vector3.ZERO


## Across the table, down a chair, and against his leg with his whole weight.
func _across_the_table(kao: Survivor) -> void:
	var h := house()
	if cat == null or !is_instance_valid(cat):
		return
	var k := kao.global_position
	var y := h.level(SafehouseInterior.CHOU_STOREY) + 0.015
	var side := (h.chou_point(2.2, 2.4) - k) * Vector3(1, 0, 1)
	var leg := Vector3(k.x, y, k.z) + side.normalized() * 0.34
	await cat.go([h.chou_point(2.98, 2.75, 0.765), h.chou_point(2.60, 2.75, 0.49), h.chou_point(2.12, 2.55, 0.015), leg + side.normalized() * 0.4, leg])
	if is_instance_valid(cat):
		var tw := cat.create_tween()
		tw.tween_property(cat, "rotation:z", 0.13, 0.5)
		_purrs()


func _purrs() -> void:
	if cat == null or (_purr and is_instance_valid(_purr)):
		return
	_purr = sound(cat, HouseCat.PURR, cat.global_position, 1.6)
	if _purr.stream is AudioStreamOggVorbis:
		(_purr.stream as AudioStreamOggVorbis).loop = true


func _into_the_basket(_pic) -> void:
	if _playing or !_note_written():
		return
	if cat and is_instance_valid(cat):
		cat.sing(12.0)
	basket.take()
	hint("The General has both your hands. Lulu's studio, in the Anhe lanes. He is not going to be quiet about it.")
#endregion


#region On the way
func tick(dt: float) -> void:
	_at_home_since += dt
	if _playing or flag("side_cat_done"):
		_radio_by_the_chair()
		return
	if flag("side_cat_asked") and !flag("side_cat_door") and !scenes.busy() and note and near(note.global_position, 1.9):
		_playing = true
		if await say(["side_cat.02"]):
			put("side_cat_door")
		_playing = false
		return
	var w : Variant = basket.where()
	var p := player()
	if p == null:
		return
	if (w is bool and w) or w is Array:
		_sing_in -= dt
		if _sing_in <= 0.0:
			_sing_in = EVERY * randf_range(0.8, 1.2)
			var at := p.global_position + Vector3(0, 0.6, 0) if w is bool else Vector3(w[0], w[1] + 0.3, w[2])
			sound(region, HouseCat.SONGS[randi() % 3], at, 7.0)
			NoiseSystem.emit_noise(at, 22.0, 0.8, NoiseEvent.Type.VOICE, p)
		var at_ := p.global_position if w is bool else Vector3(w[0], w[1] + 1.0, w[2])
		if AnheLanes.STUDIO.has_point(Vector2(at_.x, at_.z)) and absf(at_.y - 1.0 - _studio_floor()) < 1.6 and !scenes.busy() and near(at_, 6.0) and scenes.who(_lulu()) != null:
			_at_lulus()
	elif flag("a2_studio_done") and scenes.night() and !scenes.busy() and p.global_position.distance_to(_table()) < 55.0:
		_sing_in -= dt
		if _sing_in <= 0.0:
			_sing_in = randf_range(45.0, 80.0)
			if cat and is_instance_valid(cat):
				cat.sing(16.0)
	# Somebody on the stairs, listening: the first night after Ah-Hui has said so.
	if open() and flag("side_cat_asked") and !flag("side_cat_waited") and !flag("side_cat_stairs") and scenes.night() and !scenes.at_home() and !scenes.in_lobby() and !_in_the_room() \
			and p.global_position.distance_to(house().landing_point(1)) > 22.0:
		put("side_cat_stairs")
		for s in [1, 2]:
			StoryKit.infected(region, house().landing_point(s) + Vector3(0.2 * s, 0.1, 0.2))


func _lulu() -> StringName:
	return &"dj_lulu_room"


## He looks round, and takes the warm transmitter. There is nobody else to be seen.
func _at_lulus() -> void:
	_playing = true
	var y := _studio_floor() + 0.02
	var down := Vector3(AnheLanes.STUDIO.end.x - 1.35, y, AnheLanes.STUDIO_DESK_Z + 2.75)
	if !await say(["side_cat.11"]):
		_playing = false
		return
	basket.gone()
	put("side_cat_here")
	_lulus_cat()
	if cat and is_instance_valid(cat):
		cat.queue_free()
	cat = HouseCat.make(region, down + Vector3(-0.1, 0.12, 0), -PI * 0.5, &"sit")
	cat.set_meta(&"at", &"studio")
	await StoryKit.wait(get_tree(), 1.2)
	var desk := Vector3(AnheLanes.STUDIO.end.x - 0.62, _studio_floor() + 0.82, AnheLanes.STUDIO_DESK_Z + 1.72)
	await cat.go([down + Vector3(-0.65, 0, -0.35)], &"sit")
	await StoryKit.wait(get_tree(), 1.6)
	if is_instance_valid(cat):
		await cat.go([Vector3(desk.x - 0.75, y, desk.z), desk, _rack()], &"loaf")
	if is_instance_valid(cat):
		cat.rotation.y = -PI * 0.5
		_purrs()
	await say([2.0, "side_cat.12", "side_cat.13"])
	put("side_cat_at", scenes.hours())
	_playing = false
	put("side_cat_done")


## By Uncle Kao's chair, at night: it's for the news.
func _radio_by_the_chair() -> void:
	var want : bool = flag("side_cat_done") and flag("side_cat_note_safe") and scenes.night()
	if want and radio == null:
		radio = look("radio_small", HomeThings.SEAT + Vector3(0.42, 0.0, 0.34), -PI * 0.5 - 0.4)
		var a := sound(radio, "res://assets/Audio/Taiwan/radio_shop.ogg", radio.global_position, 1.8, -8.0)
		if a.stream is AudioStreamOggVorbis:
			(a.stream as AudioStreamOggVorbis).loop = true
	elif !want and radio:
		radio.queue_free()
		radio = null
#endregion
