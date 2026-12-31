class_name PopMachine
extends SideStory
## WP-215: the popped-rice machine (story pack, side_pop): an iron pot on a cart, a crank, a wire basket. One stands in the night market, one by the temple in
## Yonghe. Rice, ten seconds of turning, and one bang, louder than any gun: everybody dead within eighty metres goes to where it was, and there is a bag of
## popped rice. Everybody alive in earshot has their hands over their ears. Again after a day.

const PLACES := {&"taipei": [Vector3(-592.6, NightMarket.G, -10.2), 0.12], &"new_taipei": [Vector3(-183.0, YongheTown.G, 45.6), 0.0]}
const TURNS := 10.0
const LOUD := 80.0
const POT := Vector3(0, 0.98, 0.10)

var pot : Node3D
var _turning := false
var _crank : AudioStreamPlayer3D
var _state := -1


func _init() -> void:
	id = &"side_pop"


func here() -> Array:
	return PLACES.get(scenes.region_id if scenes else &"", [])


func on_it(p: Vector3) -> Vector3:
	return here()[0] + Basis(Vector3.UP, here()[1]) * p


func ready_() -> bool:
	return hours() - float(mm().get_flag("side_pop_at_%s" % scenes.region_id, -99.0)) >= 24.0


func sync() -> void:
	if region == null or here().is_empty() or GameMode.is_free_roam():
		return
	show_if(&"cart", true, "pop_cart", here()[0], here()[1])
	if !shown.has(&"body"):
		var b := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(1.4, 0.95, 0.80)
		cs.shape = bs
		b.add_child(cs)
		region.add_child(b)
		b.global_transform = Transform3D(Basis(Vector3.UP, here()[1]), on_it(Vector3(0, 0.475, -0.06)))
		shown[&"body"] = b
	if pot == null or !is_instance_valid(pot):
		pot = look("pop_pot", on_it(POT), here()[1])
	offer(&"crank", ready_() and !_turning, on_it(Vector3(-0.35, 0.98, 0.12)), "Put in rice, and turn", &"side_pop", _turn_it, "", Vector3(0.7, 0.5, 0.5), here()[1])


func tick(_dt: float) -> void:
	if here().is_empty():
		return
	var state := int(ready_()) + 2 * int(_turning)
	if state != _state:
		_state = state
		sync()


func _turn_it(_pic) -> void:
	if _turning:
		return
	_turning = true
	sync()
	_crank = SideStory.sound(region, "res://assets/Audio/Story/pop_crank.ogg", on_it(POT), 3.0, -4.0)
	hint("Ten seconds. Keep turning.")
	var t := 0.0
	var need := 1.2 if StorySequence.fast else TURNS
	while t < need and is_inside_tree():
		await get_tree().process_frame
		var dt := get_process_delta_time()
		t += dt
		pot.rotate_object_local(Vector3.RIGHT, dt * 5.2)
		if player() == null or player().global_position.distance_to(on_it(POT)) > 3.2:   # he let go
			_turning = false
			if _crank and is_instance_valid(_crank):
				_crank.queue_free()
			hint("It has to be turned for ten seconds without a stop.")
			sync()
			return
	if !is_inside_tree():
		return
	if _crank and is_instance_valid(_crank):
		_crank.queue_free()
	var near_ := _ears(true)
	await say(["side_pop.01"])
	_bang()
	put("side_pop_at_%s" % scenes.region_id, hours())
	_turning = false
	_state = -1
	sync()
	await StoryKit.wait(get_tree(), 1.6)
	_ears(false, near_)
	StoryKit.give(get_tree(), &"popped_rice", 1)
	if !flag("side_pop_used"):
		await say(["side_pop.02"])
		put("side_pop_used")


func _bang() -> void:
	var at := on_it(POT)
	SideStory.sound(region, "res://assets/Audio/Story/pop_bang.ogg", at, 26.0, 8.0)
	var s := Steam.make(Vector3(0.5, 0.3, 0.5), 60, 1.6)
	s.one_shot = true
	s.explosiveness = 0.9
	s.color = Color(0.96, 0.95, 0.92, 0.55)
	region.add_child(s)
	s.global_position = at + Vector3(0.6, 0.1, 0)
	s.emitting = true
	get_tree().create_timer(6.0).timeout.connect(s.queue_free)
	NoiseSystem.emit_noise(at, LOUD + 10.0, 1.0, NoiseEvent.Type.ALARM, region)
	for i in EntityRegistry.get_entities(&"infected"):   # and now they all look the same way
		if is_instance_valid(i) and !i.is_dead and i.is_inside_tree() and i.global_position.distance_to(at) < LOUD and i.perception.state != Perception.Alert.ALERTED:
			i.perception.notice_hit(at)
	for n in player().get_children():
		if n is CombatFeedback:
			(n as CombatFeedback).quake(0.02, 0.5)


## Hands over the ears of everybody alive in earshot.
func _ears(on: bool, who := []) -> Array:
	if !on:
		for v in who:
			if is_instance_valid(v) and v.humanoid:
				BodyPose.let_go(v.humanoid)
		return []
	for v in EntityRegistry.get_entities(&"survivor"):
		if !is_instance_valid(v) or !v.is_inside_tree() or v.is_dead or v.global_position.distance_to(on_it(POT)) > 26.0 or v.humanoid == null or v.humanoid.pose == &"sit":
			continue
		var p := BodyPose.hold(v.humanoid)
		if p == null:
			continue
		var f := p.forward()
		var r := p.right()
		for s : Array in [[".R", 1.0], [".L", -1.0]]:
			p.aim("UpperArm" + s[0], "LowerArm" + s[0], r * 0.86 * s[1] + Vector3.UP * 0.12 + f * 0.30)
			p.aim("LowerArm" + s[0], "Wrist" + s[0], Vector3.UP * 0.86 - r * 0.52 * s[1] - f * 0.05)
		who.append(v)
	return who
