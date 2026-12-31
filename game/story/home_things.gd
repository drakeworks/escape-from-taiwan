class_name HomeThings
extends Node
## WP-213: the things the small scenes leave behind in Zhen's building: his cup with the tape on it, the bowl with the red thread, Jun's place at the table,
## Bea's photograph, Uncle Kao's stool. A child of [SmallScenes]; each is there exactly while the story's flags say so, so a load puts them back.
## Looks only (nothing to pick up), but for Dr. Lin's list, which one reads.

const G := SafehouseInterior.GROUND
## Uncle Kao's corner of the hall: his crate, the stool beside it, the wall somebody's shoulder went along.
const SEAT := Vector3(-31.6, G, 162.2)
const STOOL_AT := Vector3(-31.05, G, 161.55)
## Red plastic stools standing about the city, for whoever thinks of him (one can be taken along).
const STOOLS := [Vector3(-43.2, G, 139.4),   # (the first: before the FamiWay)
	 Vector3(-671.6, NightMarket.G, -12.9), Vector3(-628.0, AnheLanes.G, 150.6)]

var region : Node3D
## name -> the node standing there now.
var there := {}
var stools := {}
var _due := false
var _table := false          # everybody's bowls are out (while a scene at the table plays, and a while after)
var _table_left := 0.0
var _playing : AudioStreamPlayer3D          # the flat's radio, while a talk has it on
var _no_bag := false


func _ready() -> void:
	name = "HomeThings"
	var m := _mm()
	if m:
		m.flag_changed.connect(func(_f, _v): _ask())
	_ask.call_deferred()
	if !GameMode.is_free_roam():
		_stools.call_deferred()


## Each until it is taken (flag red_stool_<n>), or until he has one.
func _stools() -> void:
	var xs := region.find_child("XinyiSouth", true, false)
	var shop : Node3D = xs.get("store") if xs else null
	for i in STOOLS.size():
		if f("red_stool_%d" % i) or f("a1_stool_new"):
			continue
		var at : Vector3 = _on_top(shop.to_global(Vector3(3.3, 0.3, 1.5)) if i == 0 and shop else STOOLS[i])
		var b := StoryKit.prop(region, "RedStool%d" % i, at + Vector3(0, 0.25, 0), "A red plastic stool", &"", _take_stool.bind(i), "stool_whole", Vector3(0.36, 0.5, 0.36), i * 1.3)
		b.collision_layer = 2       # to be taken; a light stool stops nobody (the walkable mesh does not know of it: the snag sweep)
		stools[i] = b


func _take_stool(pic, i: int) -> void:
	if !StoryKit.give(get_tree(), &"red_stool", 1):
		return
	_mm().set_flag("red_stool_%d" % i, true)
	stools[i].queue_free()
	stools.erase(i)
	if pic and pic.has_method("send_hint"):
		pic.send_hint(null, "A red plastic stool. Uncle Kao has none." if f("a1_done") else "A red plastic stool.")


func _mm() -> Node:
	return get_node_or_null(^"/root/MissionManager")


func f(flag: String) -> bool:
	return bool(_mm().get_flag(flag, false)) if _mm() else false


func _house() -> Node:
	return SmallScenes.find(get_tree()).house() if is_inside_tree() and SmallScenes.find(get_tree()) else null


func _ask() -> void:
	if !_due and is_inside_tree():
		_due = true
		refresh.call_deferred()


## Bowls for everybody, for a while.
func lay_table(on: bool) -> void:
	_table = on
	_table_left = 90.0
	refresh()


func _process(delta: float) -> void:
	if _table:
		_table_left -= delta
		if _table_left <= 0.0 and !SmallScenes.find(get_tree()).at_home():
			_table = false
			refresh()


## Name -> [part, place, yaw, on top of what is there]: what should stand there by the flags.
func wanted() -> Dictionary:
	var out := {}
	var sh := _house()
	if sh == null or GameMode.is_free_roam():
		return out
	var at := func(u: float, v: float, y := 0.0) -> Vector3: return sh.flat_point(u, v, y)
	var shut := f("a2_kitchen_shut") and !f("a2_kitchen_open")
	if f("a1_rules_heard") and !f("a2_bowl_given"):
		out["cup"] = ["cup_tape", at.call(0.50, 5.50, 0.95), 2.4, true]
	if f("a2_bowl_given"):
		if _table:
			out["bowl"] = ["bowl_thread", at.call(2.0, 4.68, 0.76), 0.0, true]
		else:
			out["bowl"] = ["bowl_thread", at.call(0.50, 5.50, 0.95), 0.0, true]
		if f("a2_jun_alive") and !f("a2_done"):
			out["bin"] = ["bin_cup", at.call(0.78, 3.3), 0.4, false]
	if _table:   # the others' bowls
		var n := 0
		for p : Vector2 in [Vector2(1.42, 4.56), Vector2(1.45, 5.08), Vector2(1.84, 5.12)]:
			out["place_%d" % n] = ["place_laid", at.call(p.x, p.y, 0.76), n * 1.7, true]
			n += 1
	if f("a2_kitchen_open"):   # Jun's place, at every meal
		out["jun_place"] = ["place_laid", at.call(1.62, 4.42, 0.76), PI, true]
		out["jun_badge"] = ["badge_table", at.call(1.86, 4.42, 0.76), 0.2, true]
	# The lamp over the table; the radio on the television's cabinet, a green bag on it (gone for a day once Uncle Kao has been hungry: WP-215).
	out["lamp"] = ["lamp_table", at.call(1.72, 4.8, SafehouseInterior.SH - 0.012), 0.0, false]
	out["radio"] = ["radio_home", at.call(13.45, 1.70, 0.49), 0.12, true]
	if f("a1_done") and !_no_bag and !(f("heard_home_jun_kao_snack") and _hours() - float(_mm().get_flag("home_radio_off_at", 0.0)) < 16.0):
		out["radio_bag"] = ["bag_good", at.call(13.45, 1.70, 0.70), 0.3, false]
	if shut:
		out["badge"] = ["badge_nail", at.call(3.128, 3.86, 1.28), -PI * 0.5, false]
		out["curtain_a"] = ["curtain_kitchen", at.call(3.2, 4.6), PI * 0.5, false]
		out["curtain_b"] = ["curtain_kitchen", at.call(1.5, 3.0), 0.0, false]
		out["crackers"] = ["crackers", at.call(7.05, 4.16, 0.45), 0.3, true]
	if f("a2_maya_joined") and f("a2_bea_known"):
		var mid := 3.2 + (SafehouseInterior.W - 3.2) * 0.5
		var b2 := mid + (SafehouseInterior.W - mid) * 0.5
		out["bea"] = ["photo_bea", at.call(b2 + 0.95, SafehouseInterior.D - 0.16), PI, true]
	# WP-215: a bride, a groom and a ferry's pier in a frame; Zhen's umbrella, leaning by the living room's door as if it had never been anywhere else.
	if f("side_tickets_done"):
		out["wedding"] = ["photo_wedding", at.call(3.272, 5.60, 1.56), PI * 0.5, false]
	if f("side_envelope_yes"):   # Shu-fen, by the television; from the day Ah-Hui has asked about her, with a very small bowl
		out["shufen"] = ["photo_shufen", at.call(12.37, 1.83, 0.49), 0.20, true]
		if f("side_envelope_wife"):
			out["shufen_bowl"] = ["bowl_smallest", at.call(12.49, 1.87, 0.49), 0.0, true]
	if f("side_roach_done"):
		out["print"] = ["print_slipper", at.call(SideRoach.HIT.x, SideRoach.HIT.y, SideRoach.HIT.z), SideRoach.HIT_YAW, false]
	if f("side_umbrella_back"):
		out["umbrella"] = ["umbrella_su", at.call(3.41, 5.40), Vector3(0.0, 0.1, 0.17), false]
	# --- The hall downstairs ---
	if f("a1_done"):
		out["scrape"] = ["scrape_wall", Vector3(SafehouseInterior.X_IN + 0.012, G + 1.05, 161.6), PI * 0.5, false]
		if !f("a2_kao_along"):
			out["crate"] = ["crate_seat", SEAT, 0.12, false]
		var stool := "stool_whole" if f("a1_stool_new") else "stool_taped" if f("heard_home_hui_kao_stool") else "stool_broken"
		out["stool"] = [stool, STOOL_AT, 0.5, false]
		if f("a2_kao_along") and f("a2_done"):   # on the third step, facing the door: let them think he is coming back
			out["stool"] = [stool, Vector3(SafehouseInterior.CX0 + 0.75, G + 0.95, SafehouseInterior.LZ + 0.72), 0.0, true]
	return out


func _hours() -> float:
	return float(Household.state().get("hours", 0.0))


## Four point two, or four point five: the lamp goes round, the cups ring, nobody gets up.
func quake() -> void:
	var sh := _house()
	if sh == null:
		return
	SideStory.sound(region, "res://assets/Audio/Story/cups_ring.ogg", sh.flat_point(1.72, 4.8, 0.8), 5.0)
	var lamp : Node3D = there.get("lamp")
	if lamp and is_instance_valid(lamp):
		var tw := lamp.create_tween()
		tw.tween_method(func(t: float):
			var a := 0.34 * sin(minf(t / 0.7, 1.0) * PI * 0.5) * exp(-maxf(t - 1.8, 0.0) * 0.42)
			lamp.rotation = Vector3(sin(t * 3.6) * a, lamp.rotation.y, cos(t * 3.6) * a), 0.0, 9.0, 9.0)
		tw.tween_property(lamp, "rotation", Vector3.ZERO, 0.6)
	var p := StoryKit.player(get_tree())
	for n in p.get_children() if p else []:
		if n is CombatFeedback:
			(n as CombatFeedback).quake(0.012, 4.2)


## The flat's radio, on quietly (or it crackles and goes out); [param bag]: whether the green bag is on it.
func radio(on: bool, bag: bool) -> void:
	_no_bag = !bag
	refresh()
	var r : Node3D = there.get("radio")
	if r == null:
		return
	if on and (_playing == null or !is_instance_valid(_playing)):
		_playing = SideStory.sound(r, "res://assets/Audio/Taiwan/radio_shop.ogg", r.global_position + Vector3(0, 0.1, 0), 2.6, -6.0)
	elif !on:
		if _playing and is_instance_valid(_playing):
			_playing.queue_free()
		_playing = null
		SideStory.sound(r, "res://assets/Audio/Story/line_cut.ogg", r.global_position + Vector3(0, 0.1, 0), 2.6, -8.0)
		_no_bag = false


func refresh() -> void:
	_due = false
	if !is_inside_tree() or region == null:
		return
	var want := wanted()
	for k in there.keys():
		var n : Node3D = there[k]
		if !is_instance_valid(n) or !want.has(k) or n.get_meta(&"as") != [want[k][0], want[k][1]]:
			if is_instance_valid(n):
				n.queue_free()
			there.erase(k)
	for k in want:
		if there.has(k):
			continue
		var w : Array = want[k]
		var n := StreetKit.single(w[0], Color.WHITE, -0.3)
		n.name = "Home_" + String(k)
		n.set_meta(&"as", [w[0], w[1]])
		region.add_child(n)
		n.global_position = _on_top(w[1]) if w[3] else w[1]
		n.rotation = w[2] if w[2] is Vector3 else Vector3(0, w[2], 0)
		there[k] = n


## The top of whatever stands there (a table, a board, a step), from a little above it.
func _on_top(at: Vector3) -> Vector3:
	var q := PhysicsRayQueryParameters3D.create(at + Vector3(0, 0.5, 0), at + Vector3(0, -0.8, 0), 1)
	var hit := region.get_world_3d().direct_space_state.intersect_ray(q)
	return Vector3(at.x, (hit.position as Vector3).y, at.z) if !hit.is_empty() else at
