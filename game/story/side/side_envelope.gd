class_name SideEnvelope
extends SideStory
## WP-215: The Red Envelope (story pack, side_envelope). It lies in the middle of a clean pavement in Daan, where nothing else is. Who knows, knows; one can
## walk past it for the whole game.
## - Picked up: two old people in their best clothes, as fast as they can. Their daughter died at twenty-four; a girl who never married has no place on the
##   family altar. A picture, one stick of incense at New Year, and her name.
## - Taken (side_envelope_yes): Shu-fen's picture stands in the flat; Ah-Hui asks who that is on her shelf; and every third morning there is soup at the door,
##   for the son-in-law. Given back (side_envelope_no): the envelope lies there again, straightened.

const G := AnheLanes.G
const AT := Vector3(-632.8, G + 0.012, 149.65)            # on the pavement, where nothing else is
const GATE := Vector3(-633.1, G, 148.35)                  # theirs, on the lane
const SOUP_EVERY := 3

var liao : Survivor
var mrs : Survivor
var _step := Vector3.ZERO


func _init() -> void:
	id = &"side_envelope"


func can_start() -> bool:
	return false   # (into the journal only once he has picked it up)


func there() -> bool:
	return flag("a2_lab_done") and !(flag("a2_kitchen_shut") and !flag("a2_kitchen_open"))


func rows() -> Array[Dictionary]:
	return [
		{"id": &"side_envelope", "done": "side_envelope_wife", "after": ["side_envelope_done", "side_envelope_yes"], "near": [&"ah_hui", 5.0], "home": true, "quiet": 2.0,
			"when": func(): return !(flag("a2_kitchen_shut") and !flag("a2_kitchen_open")),
			"steps": func(): return ["side_envelope.15", "side_envelope.16", 2.5, "side_envelope.17"]},
	]


func _day() -> int:
	return int(Household.state().get("day", 0))


func sync() -> void:
	if region == null or _playing or GameMode.is_free_roam():
		return
	mark(&"side_envelope", AT + Vector3(0, 0.8, 0))
	var yes := flag("side_envelope_yes")
	offer(&"envelope", there() and !yes, AT + Vector3(0, 0.05 + 0.008, 0), "Pick it up", &"side_envelope", _pick_it_up, "envelope_red", Vector3(0.30, 0.10, 0.30), 0.0)
	var h = scenes.house()
	if h and yes:
		var d := _day() - int(mm().get_flag("side_envelope_day", _day()))
		var pot := d > 0 and d % SOUP_EVERY == 0 and int(mm().get_flag("side_envelope_soup", -1)) != _day()
		offer(&"soup", pot, _doorstep(h), "For our son-in-law. Too thin.", &"side_envelope_soup", _soup, "soup_door", Vector3(0.34, 0.24, 0.34), 1.9)


## Beside the flat's door, on the landing.
func _doorstep(h: Node) -> Vector3:
	if _step == Vector3.ZERO:   # (once: the ray would find the pot itself the next time)
		_step = set_on(Vector3(SafehouseInterior.CX1 - 0.32, h.level(SafehouseInterior.STOREY) + 0.05, SafehouseInterior.Z_IN + 1.52)) + Vector3(0, 0.12, 0)   # (a thing to use stands half its height over its floor)
	return _step


func tick(_dt: float) -> void:
	if player() == null or _playing:
		return
	if there() and !flag("side_envelope_taken") and !flag("side_envelope_passed") and player().global_position.distance_to(AT) < 3.2:
		put("side_envelope_passed")
		_playing = true
		await say(["side_envelope.01"])
		_playing = false
	var h = scenes.house()
	if h and flag("side_envelope_yes") and int(mm().get_flag("side_envelope_seen_day", -1)) != _day():
		put("side_envelope_seen_day", _day())
		sync()


func _pick_it_up(_pic) -> void:
	if _playing:
		return
	_playing = true
	offer(&"envelope", false, Vector3.ZERO, "", &"", _pick_it_up)
	var again := flag("side_envelope_no")
	if !again:
		page("Inside", "Twelve hundred dollars, a lock of hair in red thread, and a date of birth.")
		if !mm().is_active(id) and !over():
			(get_parent() as SideStories).start(id)
		put("side_envelope_taken")
	SideStory.sound(region, "res://assets/Audio/Taiwan/steel_door_slam_0.ogg", GATE + Vector3(0, 1, 0), 5.0, -4.0)
	mrs = StoryKit.npc(region, "MrsLiao", "Mrs. Liao", &"mrs_liao", GATE + Vector3(-0.35, 0, 0), &"character.mrs_liao")
	liao = StoryKit.npc(region, "MrLiao", "Mr. Liao", &"mr_liao", GATE + Vector3(0.55, 0, 0.1), &"character.mr_liao")
	var who := {&"mrs_liao": mrs, &"mr_liao": liao}
	await StoryKit.wait(get_tree(), 0.3)
	_come_to_him()
	if again:
		await StoryKit.wait(get_tree(), 1.6)   # (they only smile)
	else:
		await say(["side_envelope.02", "side_envelope.03", 1.0, "side_envelope.04", "side_envelope.05", 0.8, "side_envelope.06", "side_envelope.07", "side_envelope.08", "side_envelope.09", "side_envelope.10"], who)
	var said := ""
	while said == "" and is_inside_tree():
		said = await choose("Mrs. Liao", "Keep her picture. And say her name.", [["yes", "Take the picture."], ["no", "Give the envelope back."]])
	if said == "yes":
		put("side_envelope_day", _day())
		StoryKit.pose(mrs, &"show")
		await say([1.5, "side_envelope.11", "side_envelope.12"], who)
	elif !again:
		await say(["side_envelope.13", "side_envelope.14"], who)
	else:
		await say(["side_envelope.13"], who)
	put("side_envelope_" + said, true)
	if said == "yes" and flag("side_envelope_no"):
		put("side_envelope_no", false)
	put("side_envelope_done")
	if said == "no" and liao and is_instance_valid(liao):   # back on the pavement, and straight
		liao.walk_to(AT + Vector3(0.5, 0, 0.2))
		await StoryKit.wait(get_tree(), 1.8)
		StoryKit.pose(liao, &"kneel")
		await StoryKit.wait(get_tree(), 1.4)
	_playing = false
	sync()
	_go_home()


func _come_to_him() -> void:
	var p := player().global_position
	for v : Array in [[mrs, 1.15, -0.45], [liao, 1.35, 0.55]]:
		var w : Survivor = v[0]
		var to := (w.global_position - p)
		to.y = 0.0
		to = to.normalized()
		w.walk_to(Vector3(p.x, G, p.z) + to * float(v[1]) + to.cross(Vector3.UP) * float(v[2]), true)


func _go_home() -> void:
	var a := liao
	var b := mrs
	for v : Survivor in [a, b]:
		if v and is_instance_valid(v):
			StoryKit.pose(v, &"")
			v.walk_to(GATE)
	await StoryKit.wait(get_tree(), 0.3 if StorySequence.fast else 9.0)
	for v in [a, b]:
		if v and is_instance_valid(v):
			v.queue_free()


func _soup(_pic) -> void:
	put("side_envelope_soup", _day())
	ate(42.0, 25.0)
	SideStory.sound(region, "res://assets/Audio/Story/cups_ring.ogg", player().global_position, 1.6, -12.0)
	hint("Hot, with ginger. The pot goes back to the doorstep; somebody will fetch it.")
	ask_sync()
