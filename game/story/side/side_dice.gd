class_name SideDice
extends SideStory
## WP-215: Dice for Sausages (story pack, side_dice). In the camp at the night market, at night: a charcoal grill, a china bowl, four dice. One sausage, one
## tin; or roll for it. A-Tu has never lost, but to a tired woman in a thin coat, who has won four nights running. With those dice.
## - "You've got a jacket and a job. You lose. She's got nothing. She wins. That's how my dice work." Put another tin down, and lose (side_dice_lose), or
##   ask for honest ones (side_dice_honest): then she loses, too; until somebody gives him his old dice back.
## - Afterwards a sausage on the house, once a day; he has to lose for it first.

const G := NightMarket.G
const CART := Vector3(-672.4, G, -6.9)
const YAW := PI                                       # its front to the street, north
const TU := Vector3(-670.95, G, -6.45)                # at the cart's end, behind his bowl: before the grill the hood hid his face
const HER := Vector3(-671.2, G, -8.5)
const HER_WAY := [Vector3(-680.0, G, -10.6), Vector3(-671.2, G, -8.5)]
const BOWL := Vector3(-1.52, 0.70, 0.42)              # beside the cart, on a folding table of its own; in the cart's metres
const WATCHES := 60.0
const WINS := [[6, 6, 6, 6], [6, 6, 5, 5], [6, 6, 4, 3], [5, 5, 6, 4]]

var tu : Survivor
var her : Survivor
var dice : Array[Node3D] = []
var _goes := 0
var _stood := 0.0
var _state := -1
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	id = &"side_dice"
	_rng.randomize()


func _hour() -> float:
	return RadioSchedule.hour(get_tree())


func night() -> bool:
	return _hour() >= 18.5 or _hour() < 3.0


## The night it is (one that goes on after midnight is still the same).
func _night() -> int:
	return int(floorf((float(Household.state().get("day", 0)) * 24.0 + _hour() - 12.0) / 24.0))


func ready_() -> bool:
	return flag("a3_crossed") and !flag("a4_last_night_started")


func can_start() -> bool:
	return ready_() and night() and tu != null and player() != null and player().global_position.distance_to(CART) < 9.0


func on_cart(p: Vector3) -> Vector3:
	return CART + Basis(Vector3.UP, YAW) * p


#region What is there
func sync() -> void:
	if region == null or _playing or GameMode.is_free_roam():
		return
	var on := ready_() and night()
	var seen := flag("side_dice_seen")
	var done := flag("side_dice_done")
	var honest := flag("side_dice_honest") and !flag("side_dice_lose")
	mark(&"side_dice_cart", CART + Vector3(0, 1.3, -0.8))
	show_if(&"cart", on, "cart_grill", CART, YAW, Color(0.72, 0.16, 0.12))
	show_if(&"board", on, "sausage_board", on_cart(Vector3(0, 1.86, 0.62)), YAW)
	show_if(&"bowl", on, "dice_bowl", on_cart(BOWL), YAW)
	_solid(on)
	_glow(on)
	if on:
		tu = somebody(tu, "ATu", "A-Tu", &"a_tu", &"character.a_tu", TU, CART + Vector3(0, 0, -4.0))
		if dice.is_empty():
			for k in 4:
				var d := look("die", on_cart(BOWL) + Vector3(-0.09 + 0.022 * k, 0.034, 0.145))
				d.scale = Vector3.ONE * 1.35
				dice.append(d)
	else:
		for v in [tu, her]:
			if v and is_instance_valid(v):
				v.queue_free()
		tu = null
		her = null
		for d in dice:
			if is_instance_valid(d):
				d.queue_free()
		dice.clear()
	var tins := StoryKit.count(get_tree(), &"canned_food")
	offer(&"roll", on and !(seen and !done), on_cart(BOWL) + Vector3(0, 0.10, 0), "Roll (one tin; you have %d)" % tins, &"side_dice_cart", _roll, "", Vector3(0.45, 0.30, 0.45))
	offer(&"back", on and done and honest and int(mm().get_flag("side_dice_night", _night())) < _night(), on_cart(Vector3(-0.35, 1.0, 0.45)), "Give A-Tu his old dice back", &"side_dice_cart", _old_dice, "", Vector3(0.7, 0.5, 0.4))
	if on and done and honest and int(mm().get_flag("side_dice_night", _night())) < _night():   # she stands by the cart, and does not roll
		her = somebody(her, "TiredWoman", "A woman", &"", &"character.neighbour_woman", HER, CART)


## The coals, and a bulb on a wire over the bowl.
func _glow(on: bool) -> void:
	for v : Array in [[&"coals", Vector3(0, 1.02, 0.10), Color(1.0, 0.42, 0.14), 0.9, 1.8], [&"bulb", Vector3(-1.0, 1.95, 0.75), Color(1.0, 0.80, 0.52), 1.5, 4.6]]:
		var l : OmniLight3D = shown.get(v[0])
		if on and (l == null or !is_instance_valid(l)):
			l = OmniLight3D.new()
			l.light_color = v[2]
			l.light_energy = v[3]
			l.omni_range = v[4]
			l.light_specular = 0.3
			region.add_child(l)
			l.global_position = on_cart(v[1])
			shown[v[0]] = l
		elif !on and l:
			if is_instance_valid(l):
				l.queue_free()
			shown.erase(v[0])


func _solid(on: bool) -> void:
	var b : StaticBody3D = shown.get(&"cart_body")
	if on and (b == null or !is_instance_valid(b)):
		b = StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(2.2, 0.9, 1.25)
		cs.shape = bs
		b.add_child(cs)
		region.add_child(b)
		b.global_position = CART + Vector3(0, 0.45, 0)
		var small := CollisionShape3D.new()
		var ss := BoxShape3D.new()
		ss.size = Vector3(0.42, 0.68, 0.42)
		small.shape = ss
		b.add_child(small)
		small.position = on_cart(BOWL) - b.global_position - Vector3(0, 0.36, 0)
		shown[&"cart_body"] = b
	elif !on and b:
		if is_instance_valid(b):
			b.queue_free()
		shown.erase(&"cart_body")
#endregion


func tick(dt: float) -> void:
	if player() == null or _playing:
		return
	var state := int(ready_() and night()) + 2 * mini(StoryKit.count(get_tree(), &"canned_food"), 50) + 128 * _night()
	if state != _state:
		_state = state
		sync()
	if tu == null or !is_instance_valid(tu) or !(open() or can_start()):
		return
	var close := player().global_position.distance_to(on_cart(BOWL)) < 3.4
	if !flag("side_dice_hello"):
		if close:
			_hello()
	elif !flag("side_dice_seen"):
		_stood = _stood + dt if close else 0.0
		if close and (_goes >= 3 or _stood >= WATCHES):
			_she_rolls()
	elif !flag("side_dice_done") and close:
		_how_they_work()


#region The dice
## Four of them, ringing in the bowl, till they show [param faces].
func _throw(faces: Array, blown := false) -> void:
	var in_bowl := on_cart(BOWL) + Vector3(0, 0.066, 0)
	if blown:
		await StoryKit.wait(get_tree(), 0.5)
	SideStory.sound(region, "res://assets/Audio/Story/dice_bowl.ogg", in_bowl, 2.2, 0.0)
	for k in dice.size():
		var d := dice[k]
		var a := TAU * k / 4.0 + _rng.randf() * 0.8
		var rest := in_bowl + Vector3(cos(a) * 0.026, 0.0, sin(a) * 0.026)
		var tw := d.create_tween()
		tw.tween_property(d, "global_position", in_bowl + Vector3(cos(a) * 0.05, 0.10, sin(a) * 0.05), 0.16)
		tw.tween_method(func(t: float):
			var q := a + t * TAU * 2.4 * (1.0 - 0.45 * t)
			var r := 0.072 * (1.0 - t) + 0.026 * t
			d.global_position = in_bowl + Vector3(cos(q) * r, 0.045 * absf(sin(t * 14.0)) * (1.0 - t) + 0.018 * (1.0 - t), sin(q) * r)
			d.rotation = Vector3(q * 3.1, q * 2.3, t * 21.0), 0.0, 1.0, 1.35)
		tw.tween_callback(func():
			d.global_position = rest + Vector3(0, 0.0, 0)
			d.basis = Basis(Vector3.UP, a) * SideDice.showing(int(faces[k]))
			d.scale = Vector3.ONE * 1.35)
	await StoryKit.wait(get_tree(), 0.1 if StorySequence.fast else 1.9)


## How a die (the part) lies when it shows [param n]: its one is on top, six below, two before, five behind, three to the right, four to the left.
static func showing(n: int) -> Basis:
	match n:
		1: return Basis()
		6: return Basis(Vector3.RIGHT, PI)
		2: return Basis(Vector3.RIGHT, -PI * 0.5)
		5: return Basis(Vector3.RIGHT, PI * 0.5)
		3: return Basis(Vector3.BACK, PI * 0.5)
	return Basis(Vector3.BACK, -PI * 0.5)


## Four dice are worth: a pair, and what the others add up to (the lowest pair is thrown out); no pair, nothing.
static func worth(f: Array) -> int:
	var s := f.duplicate()
	s.sort()
	if s[0] == s[3]:
		return 100 + int(s[0])
	if s[0] == s[1] and s[2] == s[3]:
		return int(s[2]) * 2
	for i in 3:
		if s[i] == s[i + 1]:
			var rest := 0
			for k in 4:
				if k != i and k != i + 1:
					rest += int(s[k])
			return rest
	return 0


func _his(than: int) -> Array:
	for f : Array in [[2, 2, 6, 6], [6, 6, 6, 6]] if than < 100 else [[6, 6, 6, 6]]:
		if worth(f) > than:
			return f
	return [6, 6, 6, 6]


func _any() -> Array:
	for i in 40:
		var f := [_rng.randi_range(1, 6), _rng.randi_range(1, 6), _rng.randi_range(1, 6), _rng.randi_range(1, 6)]
		if worth(f) > 2:
			return f
	return [2, 2, 3, 4]
#endregion


#region What happens
func _hello() -> void:
	_playing = true
	if !mm().is_active(id) and !over():
		(get_parent() as SideStories).start(id)
	StoryKit.turn(tu, player().global_position)
	var ok := await say(["side_dice.01"], {&"a_tu": tu})
	_playing = false
	if ok:
		put("side_dice_hello")
	ask_sync()


func _roll(_pic) -> void:
	if _playing:
		return
	if StoryKit.count(get_tree(), &"canned_food") < 1:
		hint("One tin of food a go.")
		return
	_playing = true
	StoryKit.take(get_tree(), &"canned_food", 1)
	_goes += 1
	_stood = 0.0
	var mine := _any()
	await _throw(mine)
	hint("%d." % worth(mine) if worth(mine) < 100 else "Four of a kind!")
	await StoryKit.wait(get_tree(), 0.9)
	var honest := flag("side_dice_honest") and !flag("side_dice_lose")
	var win := honest and _rng.randf() < 0.5
	var house := flag("side_dice_lose") and int(mm().get_flag("side_dice_house", -1)) != _night()
	var his := [1, 1, 1, 2] if win else _his(worth(mine))
	StoryKit.pose(tu, &"show")
	if !win or !flag("side_dice_done"):
		say(["side_dice.02"], {&"a_tu": tu})
	await _throw(his, true)
	StoryKit.pose(tu, &"")
	await StoryKit.wait(get_tree(), 1.2)
	if win:
		StoryKit.give(get_tree(), &"grilled_sausage", 2)
		hint("Yours: two sausages.")
	elif house:   # he has to lose for it first
		put("side_dice_house", _night())
		StoryKit.give(get_tree(), &"grilled_sausage", 1)
		hint("You lose. And there is a sausage in your hand; he looks the other way.")
	else:
		hint("His. He keeps the tin.")
		if !flag("side_dice_seen") and _goes == 2:
			await say(["side_dice.03", "side_dice.04"], {&"a_tu": tu})
	_playing = false
	ask_sync()


## Once. Two sausages. She says nothing, and goes.
func _she_rolls() -> void:
	_playing = true
	if _goes < 2:
		await say(["side_dice.03", "side_dice.04"], {&"a_tu": tu})
	var woman := StoryKit.npc(region, "TiredWoman", "A woman", &"", HER_WAY[0], &"character.neighbour_woman", Color(0.90, 0.88, 0.86))
	woman.walk_to(HER)
	await StoryKit.wait(get_tree(), 0.3 if StorySequence.fast else 6.5)
	if woman.global_position.distance_to(HER) > 1.2:
		woman.global_position = HER
	StoryKit.face(woman, on_cart(BOWL))
	await _throw([3, 3, 6, 6])
	StoryKit.pose(woman, &"show")
	await StoryKit.wait(get_tree(), 1.6)
	StoryKit.pose(woman, &"")
	woman.walk_to(HER_WAY[0])
	put("side_dice_seen")
	_playing = false
	await StoryKit.wait(get_tree(), 1.0)
	if !_playing:
		await _how_they_work()
	await StoryKit.wait(get_tree(), 0.2 if StorySequence.fast else 5.0)
	if woman and is_instance_valid(woman):
		woman.queue_free()


func _how_they_work() -> void:
	_playing = true
	StoryKit.turn(tu, player().global_position)
	var ok := await say([1.0, "side_dice.05", "side_dice.06", 1.5, "side_dice.07"], {&"a_tu": tu})
	if !ok:
		_playing = false
		return
	var said := await choose("A-Tu", "That's how my dice work.", [["lose", "Put another tin down, and lose."], ["honest", "\"Honest dice, please.\""]])
	if said == "":
		_playing = false
		return
	if said == "lose":
		StoryKit.take(get_tree(), &"canned_food", 1)
		await _throw([1, 1, 1, 2])
		await _throw([6, 6, 6, 6], true)
		await say(["side_dice.08"], {&"a_tu": tu})
	else:
		await say(["side_dice.09"], {&"a_tu": tu})
	_playing = false
	put("side_dice_" + said)
	put("side_dice_night", _night())
	put("side_dice_done")
	ask_sync()


func _old_dice(_pic) -> void:
	if _playing:
		return
	_playing = true
	StoryKit.turn(tu, player().global_position)
	await say(["side_dice.08"], {&"a_tu": tu})
	_playing = false
	put("side_dice_lose")
	put("side_dice_house", _night())
	if her and is_instance_valid(her):
		StoryKit.pose(her, &"show")
	hint("She rolls. Two sausages.")
	ask_sync()
#endregion
