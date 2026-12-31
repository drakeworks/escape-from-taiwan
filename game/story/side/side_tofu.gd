class_name SideTofu
extends SideStory
## WP-215: Why They Avoid the Market (story pack, side_tofu). The dead keep away from the market after rain, and nobody knows why. Auntie Kuei knows: her
## oil is hot then. All week it has been cold.
## - Two pieces of wood for the fire, and the jar out of the tea shop behind her: older than Zhen, a cloth tied over it. Who runs or jumps with it gets it
##   down his front, and then everything keeps away from him for a day, people as well ([Reek]).
## - The oil talks; a haze goes down the street, and the three in the back lane turn round and leave. A box a day, to eat or to carry open ([TofuItemPD]).
## - Afterwards that end of the market is quiet at night, and the rumour has an answer.

const G := NightMarket.G
const CART := Vector3(-615.8, G, -10.1)
const YAW := 0.0
const KUEI := Vector3(-616.2, G, -11.25)
const JAR := Vector3(-607.4, G, -24.4)
const LANE := [Vector3(-612.2, G, 9.0), Vector3(-613.8, G, 12.5), Vector3(-611.8, G, 15.0)]
const OFF := Vector3(-613.0, G, 44.0)
const FIRE := Vector3(-0.42, 0.36, 0.72)            # its door, in the cart's own metres
const PAN := Vector3(-0.42, 1.04, 0.12)
const WOOD := 2
const QUIET_ZONES := [&"market_street_west", &"market_street_east", &"market_lane"]

var kuei : Survivor
var jar : InHands
var three : Array = []
var _fire : OmniLight3D
var _fry : AudioStreamPlayer3D
var _haze : CPUParticles3D
var _slopped := false
var _state := -1


func _init() -> void:
	id = &"side_tofu"


func _ready() -> void:
	super()
	jar = InHands.new()
	jar.name = "Jar"
	jar.region = region
	jar.key = "side_tofu_carried"
	jar.part = "jar_tofu"
	jar.words = "The jar"
	jar.full = "Heavy, and it moves inside. Don't run, and don't jump."
	jar.box = Vector3(0.38, 0.46, 0.38)
	jar.hold = Vector3(0, -0.62, -0.58)
	add_child(jar)


func _hour() -> float:
	return RadioSchedule.hour(get_tree())


func _day() -> int:
	return int(Household.state().get("day", 0))


func can_start() -> bool:
	var p := player()
	return flag("a2_market_done") and !(flag("a2_kitchen_shut") and !flag("a2_kitchen_open")) and p != null and p.global_position.distance_to(CART) < 14.0


#region What is there
func sync() -> void:
	if region == null or _playing or GameMode.is_free_roam():
		return
	var there := flag("a2_market_done")
	var met := flag("side_tofu_met")
	var got := flag("side_tofu_jar")
	var done := flag("side_tofu_done")
	mark(&"side_tofu_cart", CART + Vector3(0, 1.4, 0.8))
	mark(&"side_tofu_jar", JAR + Vector3(0, 0.6, 0))
	show_if(&"cart", there, "cart_tofu", CART, YAW, Color(0.20, 0.46, 0.30))
	_solid(there)
	if there:
		kuei = somebody(kuei, "AuntieKuei", "Auntie Kuei", &"auntie_kuei", &"character.kuei", KUEI, CART + Vector3(0, 0, 4.0))
	show_if(&"jar_there", there and !met, "jar_tofu", JAR)
	if met and !got and jar.where() is bool and !jar.carried():
		jar.put_at(JAR)
	offer(&"wood", met and !done and !flag("side_tofu_wood"), CART + Vector3(-0.42, 0.40, 0.86), "Wood for the fire (%d of %d)" % [mini(StoryKit.count(get_tree(), &"scrap_wood"), WOOD), WOOD], &"side_tofu_cart", _wood, "", Vector3(0.7, 0.5, 0.3))
	offer(&"jar", met and !got and jar.carried(), CART + Vector3(0.7, 0.95, 0.5), "Set the jar down", &"side_tofu_cart", _set_down, "", Vector3(0.8, 0.6, 0.5))
	show_if(&"jar_here", got, "jar_tofu", CART + Vector3(1.38, 0.0, -0.20), 0.5)
	offer(&"light", met and got and flag("side_tofu_wood") and !done, CART + Vector3(-0.42, 0.40, 0.86), "Light the fire", &"side_tofu_cart", _light, "", Vector3(0.7, 0.5, 0.3))
	offer(&"box", done and int(mm().get_flag("side_tofu_box_day", -1)) != _day(), CART + Vector3(0.86, 0.965, 0.44), "A box of stinky tofu", &"side_tofu_cart", _box, "tofu_open", Vector3(0.24, 0.16, 0.20))
	_burning(done)
	_zones(done)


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
		shown[&"cart_body"] = b


func _burning(on: bool) -> void:
	if on and (_fire == null or !is_instance_valid(_fire)):
		_fire = OmniLight3D.new()
		_fire.light_color = Color(1.0, 0.52, 0.18)
		_fire.light_energy = 1.3
		_fire.omni_range = 4.0
		region.add_child(_fire)
		_fire.global_position = CART + FIRE
		_fry = AudioStreamPlayer3D.new()
		_fry.stream = load("res://assets/Audio/Taiwan/frying.ogg")
		_fry.bus = &"World"
		_fry.unit_size = 4.0
		_fry.max_distance = 34.0
		_fire.add_child(_fry)
		_fry.position = Vector3(0, 0.7, -0.6)
		_fry.finished.connect(_fry.play)
		_fry.play()
		_haze = Steam.make(Vector3(0.28, 0.02, 0.24), 22, 0.75)
		_haze.color = Color(0.52, 0.52, 0.30, 0.34)
		_fire.add_child(_haze)
		_haze.position = PAN - FIRE
		_haze.emitting = true
	elif !on and _fire and is_instance_valid(_fire):
		_fire.queue_free()
		_fire = null


## That end of the market is quiet at night.
func _zones(done: bool) -> void:
	var pop := PopulationManager.find(get_tree())
	var on := !(done and (_hour() >= 18.0 or _hour() < 6.0))
	for z in QUIET_ZONES if pop else []:
		var zn := pop.zone(z)
		if zn and zn.enabled != on:
			zn.enabled = on


## Three of them, nearer than they should be.
func _in_the_lane() -> void:
	three = three.filter(func(i): return is_instance_valid(i) and !i.is_dead)
	var pop := PopulationManager.find(get_tree())
	if pop == null or !three.is_empty() or flag("side_tofu_done") or flag("side_tofu_three"):
		return
	put("side_tofu_three")
	for at : Vector3 in LANE:
		var inf := pop.spawn_at(at)
		if inf:
			three.append(inf)
#endregion


func tick(dt: float) -> void:
	if player() == null or _playing:
		return
	var p := player().global_position
	var state := int(_hour() >= 18.0 or _hour() < 6.0) + 2 * _day() + 4096 * mini(StoryKit.count(get_tree(), &"scrap_wood"), WOOD)
	if state != _state:
		_state = state
		sync()
	if (open() or can_start()) and !flag("side_tofu_met"):
		_in_the_lane()
		if kuei and is_instance_valid(kuei) and p.distance_to(CART + Vector3(0, 1, 1.4)) < 3.6:
			_cold_oil()
	if flag("side_tofu_done") and Reek.on and scenes.at_home() and !flag("side_tofu_home") and !scenes.busy():
		var hui := scenes.who(&"ah_hui")
		if hui and hui.global_position.distance_to(p) < 9.0:
			_take_that_outside(hui)


func _process(_dt: float) -> void:
	if !jar.carried() or _slopped or _playing:
		return
	var p := player()
	if p == null:
		return
	var v : Vector3 = p.get("velocity") if p.get("velocity") is Vector3 else Vector3.ZERO
	if Vector2(v.x, v.z).length() > 4.6 or v.y > 2.0:
		_slops()


#region What happens
func _cold_oil() -> void:
	_playing = true
	if !mm().is_active(id) and !over():
		(get_parent() as SideStories).start(id)
	StoryKit.turn(kuei, player().global_position)
	var ok := await say(["side_tofu.01", "side_tofu.02", "side_tofu.03", 0.8, "side_tofu.04", "side_tofu.05", "side_tofu.06"], {&"auntie_kuei": kuei})
	_playing = false
	if ok:
		put("side_tofu_met")
		hint("Two pieces of wood for the fire. And the jar, from the back of the tea shop behind her.")
	ask_sync()


func _wood(_pic) -> void:
	if StoryKit.count(get_tree(), &"scrap_wood") < WOOD:
		hint("Two pieces of scrap wood, for the fire.")
		return
	StoryKit.take(get_tree(), &"scrap_wood", WOOD)
	SideStory.sound(region, "res://assets/Audio/Story/chairs.ogg", CART + FIRE, 2.0, -8.0)
	put("side_tofu_wood")
	ask_sync()


func _set_down(_pic) -> void:
	jar.gone()
	put("side_tofu_jar")
	SideStory.sound(region, "res://assets/Audio/Story/tape_turn.ogg", CART, 2.0, -6.0)
	ask_sync()


## Down his front.
func _slops() -> void:
	_slopped = true
	SideStory.sound(region, "res://assets/Audio/Story/bail.ogg", player().global_position, 2.5, -2.0)
	Reek.start(get_tree(), 900.0, false)
	hint("It has slopped over. Down your front. Nothing will come near you for a while. Nobody, either.")
	if kuei and is_instance_valid(kuei) and kuei.global_position.distance_to(player().global_position) < 40.0:
		await say(["side_tofu.07"], {&"auntie_kuei": kuei})
	await StoryKit.wait(get_tree(), 20.0)
	_slopped = false


func _light(_pic) -> void:
	if _playing:
		return
	_playing = true
	offer(&"light", false, Vector3.ZERO, "", &"", _light)
	SideStory.sound(region, "res://assets/Audio/Story/lamp_clack.ogg", CART + FIRE, 2.5, -4.0)
	await StoryKit.wait(get_tree(), 1.0)
	_burning(true)
	_down_the_street()
	await StoryKit.wait(get_tree(), 1.5)
	for i in three:   # quite quickly
		if is_instance_valid(i) and !i.is_dead and i.current_state() not in MusicDirector.COMBAT_STATES:
			i.perception.notice_hit(OFF)
	var ok := await say([1.5, "side_tofu.08", "side_tofu.09"], {&"auntie_kuei": kuei})
	_playing = false
	if ok or true:
		put("side_tofu_done")
	StoryKit.give(get_tree(), &"stinky_tofu", 1)
	put("side_tofu_box_day", _day())
	hint("A box of stinky tofu. There is one more each day.")
	ask_sync()
	await StoryKit.wait(get_tree(), 1.0 if StorySequence.fast else 25.0)
	for i in three:
		if is_instance_valid(i) and !i.is_dead and i.global_position.distance_to(player().global_position) > 25.0:
			i.queue_free()


## A slow green-brown haze along the market, once.
func _down_the_street() -> void:
	var h := Steam.make(Vector3(2.5, 0.4, 2.2), 46, 3.2)
	h.name = "Haze"
	h.color = Color(0.42, 0.44, 0.20, 0.20)
	h.gravity = Vector3(0, 0.02, 0)
	region.add_child(h)
	h.global_position = CART + Vector3(0, 1.4, 0)
	h.emitting = true
	var tw := h.create_tween()
	tw.tween_property(h, "global_position", CART + Vector3(-2.0, 1.2, 14.0), 9.0)
	tw.tween_property(h, "global_position", CART + Vector3(22.0, 1.2, 1.0), 14.0)
	tw.tween_callback(func(): h.emitting = false)
	tw.tween_interval(6.0)
	tw.tween_callback(h.queue_free)


func _box(_pic) -> void:
	if StoryKit.give(get_tree(), &"stinky_tofu", 1):
		put("side_tofu_box_day", _day())
		ask_sync()


func _take_that_outside(hui: Survivor) -> void:
	_playing = true
	var who := {&"ah_hui": hui}
	var maya := scenes.who(&"maya")
	StoryKit.turn(hui, player().global_position)
	var ok := await say(["side_tofu.11", 1.0, "side_tofu.12"] + (["side_tofu.13"] if maya and maya.global_position.distance_to(hui.global_position) < 16.0 else []), who)
	_playing = false
	if ok:
		put("side_tofu_home")
#endregion
