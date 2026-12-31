class_name SideTable
extends SideStory
## WP-215: A Table for the Hungry (story pack, side_table). It should have been in the seventh month; but the good brothers came late this year, and it is
## Uncle Hsieh's family's turn. Nobody here says the word.
## - After nine in the night market: red cloth, twelve bowls, oranges, lanterns down to the harbour steps. Zhen whistles; one doesn't, at night.
## - Rice in the bowls (the chopsticks do not stand up in it), seven lanterns lit. At midnight one sits: twenty of them come up the street, past the table,
##   close enough to touch. Looked in the face too long, one leans closer; looked down at one's own bowl, it goes on. Whoever gets up has a fight.
## - They follow the lanterns down to the water and stand there. One bowl is left, for somebody who had no funeral.
## - Afterwards: no dead in the market at night; the table one door nearer to the sea each time, and the lanterns fewer.

const X := 57.35                       # the table's, by the arcade; its length lies along z
const FIRST_Z := 48.4
const DOOR := 4.6                      # from one door to the next
const DOORS := 7
const STEPS := Vector3(48.0, 0.02, -29.4)
const SPOTS := 20
const LANTERNS := [Vector3(58.35, 0, 42.0), Vector3(58.35, 0, 30.5), Vector3(58.35, 0, 19.0), Vector3(57.0, 0, 11.0), Vector3(53.6, 0, -11.2), Vector3(50.8, 0, -18.4), Vector3(48.9, 0, -25.2)]
const WAY := [Vector3(59.2, 0, 62.0), Vector3(59.3, 0, 48.0), Vector3(59.3, 0, 34.0), Vector3(59.3, 0, 18.0), Vector3(57.6, 0, 6.0), Vector3(54.4, 0, -8.0), Vector3(50.4, 0, -19.0)]
const BOWLS := 12
const LONG_LOOK := 3.0

var hsieh : Survivor
var dead : Procession
var lit := {}                          # lantern -> true (this evening's)
var bowls : Array[Node3D] = []
var _sitting := false
var _filled := 0
var _look := {}                        # infected -> seconds he has looked it in the face
var _seat : Seated
var _zone : InfectedSpawnZone
var _shown_for := -1


func _init() -> void:
	id = &"side_table"


func can_start() -> bool:
	return flag("a3_fei_met") and _open_hours() and _in_the_lane()


func _hour() -> float:
	return RadioSchedule.hour(get_tree())


func _open_hours() -> bool:
	return _hour() >= 21.0 or _hour() < 3.5


func _in_the_lane() -> bool:
	var p := player()
	return p != null and KeelungRegion.MARKET.grow(1.0).has_point(Vector2(p.global_position.x, p.global_position.z)) and absf(p.global_position.z - z_now()) < 24.0


## One door nearer to the water with every day that has gone by since the first.
func doors_on() -> int:
	if !flag("side_table_done"):
		return 0
	return clampi(int(floor((hours() - float(mm().get_flag("side_table_at", 0.0)) + 3.0) / 24.0)), 0, DOORS)


func z_now() -> float:
	return FIRST_Z - DOOR * doors_on()


func table() -> Vector3:
	return Vector3(X, 0.02, z_now())


## His place, and Zhen's: on the arcade's side, looking over the table at the street.
func _chair(k: int) -> Vector3:
	return table() + Vector3(-0.98, 0, 0.55 if k else -0.55)


func _bowl_at(k: int) -> Vector3:
	return table() + Vector3(-0.27 if k % 2 else 0.27, 0.757, -1.45 + (k / 2) * 0.58)


#region What stands there
func sync() -> void:
	if region == null or _playing or _sitting or GameMode.is_free_roam():
		return
	var done := flag("side_table_done")
	var there : bool = flag("a3_fei_met") and _open_hours()
	mark(&"side_table_lane", Vector3(X + 1.6, 1.2, FIRST_Z))
	show_if(&"table", there, "table_feast", table(), PI * 0.5)
	if there:
		hsieh = somebody(hsieh, "UncleHsieh", "Uncle Hsieh", &"uncle_hsieh", &"character.hsieh", _chair(0) + (Vector3(-0.1, 0, 0) if done else Vector3(0.1, 0, -1.9)), table() + Vector3(2.0, 0, 0), &"", true)
	elif hsieh and is_instance_valid(hsieh):
		hsieh.queue_free()
		hsieh = null
	for k in 2:
		show_if(StringName("stool_%d" % k), there, "stool_whole", _chair(k))
	_bowls(there)
	var laid := flag("side_table_laid")
	var met := flag("side_table_met")
	for k in LANTERNS.size():
		var at : Vector3 = LANTERNS[k]
		var on : bool = there and (at.z < z_now() - 1.5)
		var burns : bool = laid or done or lit.has(k)
		_lantern(k, on, burns)
		offer(StringName("light_%d" % k), on and met and !burns, at + Vector3(0.0, 0.9, 0), "Light the lantern", &"side_table_lane", _light.bind(k), "", Vector3(0.5, 1.2, 0.5))
	offer(&"rice", there and met and !laid and _filled < BOWLS, table() + Vector3(-0.3, 0.86, 0), "Rice in the bowls (%d of 12)" % _filled, &"side_table_lane", _rice, "", Vector3(0.7, 0.3, 3.2))
	offer(&"sit", there and laid and !done, _chair(1) + Vector3(0, 0.45, 0), "Sit down beside him", &"side_table_lane", _sit, "", Vector3(0.5, 0.9, 0.5))
	offer(&"greet", there and done and hsieh != null, table() + Vector3(-0.98, 1.1, -0.55), "Greet Uncle Hsieh", &"side_table_hsieh", _greet, "", Vector3(0.5, 1.5, 0.5))
	_nobody(there and done)


func _bowls(there: bool) -> void:
	for b in bowls:
		if is_instance_valid(b):
			b.queue_free()
	bowls.clear()
	if !there:
		return
	var full : int = BOWLS if flag("side_table_laid") or flag("side_table_done") else _filled
	for k in BOWLS:
		bowls.append(look("bowl_rice" if k < full else "bowl_empty", _bowl_at(k)))
		if k < full:
			bowls.append(look("chops_lie", _bowl_at(k) + Vector3(0.0, 0, 0.10)))
	if flag("side_table_done"):
		bowls.append(look("bowl_rice", table() + Vector3(-0.30, 0.757, 1.62)))


func _lantern(k: int, on: bool, burns: bool) -> void:
	var key := StringName("lantern_%d" % k)
	var was : Node3D = shown.get(key)
	if was and is_instance_valid(was) and was.get_meta(&"lit", false) != burns:
		show_if(key, false, "", Vector3.ZERO)
	var n := show_if(key, on, "lampion_lit" if burns else "lampion_off", LANTERNS[k], 0.4 * sin(k * 2.0))
	if n and burns and !n.has_meta(&"lit"):
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.56, 0.28)
		l.light_energy = 1.25
		l.omni_range = 5.5
		l.position = Vector3(0.16, 1.15, 0)
		l.shadow_enabled = false
		l.distance_fade_enabled = true
		l.distance_fade_begin = 60.0
		l.distance_fade_length = 12.0
		n.add_child(l)
	if n:
		n.set_meta(&"lit", burns)


## The street is empty at night.
func _nobody(yes: bool) -> void:
	var pop := PopulationManager.find(get_tree())
	if pop == null:
		return
	if _zone == null:
		_zone = pop.zone(&"kl_market")
	if _zone == null or _zone.enabled != yes:
		return
	_zone.enabled = !yes
	if yes and !KeelungRegion.MARKET.grow(12.0).has_point(Vector2(player().global_position.x, player().global_position.z)):   # (he does not see them go)
		pop.unregister_zone(_zone)
		pop.register_zone(_zone)
#endregion


func tick(_dt: float) -> void:
	if player() == null or _sitting:
		return
	var state := int(_open_hours()) * 10 + doors_on()
	if state != _shown_for and !_playing:
		_shown_for = state
		sync()
	if _playing:
		return
	if (open() or can_start()) and !flag("side_table_met") and hsieh and near(table() + Vector3(1.2, 1.0, 0), 7.5):
		_dont_whistle()


#region What happens
func _dont_whistle() -> void:
	_playing = true
	if !mm().is_active(id) and !over():
		(get_parent() as SideStories).start(id)
	SideStory.sound(region, "res://assets/Audio/Story/whistle_two.ogg", player().global_position + Vector3(0, 0.6, 0), 4.0)
	await StoryKit.wait(get_tree(), 0.9)
	StoryKit.turn(hsieh, player().global_position)
	var ok := await say(["side_table.01", "side_table.02", "side_table.03", "side_table.04"], {&"uncle_hsieh": hsieh})
	_playing = false
	if ok:
		put("side_table_met")
	ask_sync()


## Three bowls at a time. In the first one Zhen stands the chopsticks up.
func _rice(_pic) -> void:
	if _playing:
		return
	_filled = mini(_filled + 3, BOWLS)
	SideStory.sound(region, "res://assets/Audio/Story/cups_ring.ogg", table() + Vector3(0, 0.8, 0), 1.6, -14.0)
	if _filled == 3 and !flag("side_table_chops"):
		_playing = true
		var up := look("chops_up", _bowl_at(0))
		_bowls(true)
		if hsieh:
			StoryKit.turn(hsieh, _bowl_at(0))
		var ok := await say([0.6, "side_table.05"], {&"uncle_hsieh": hsieh})
		up.queue_free()
		_playing = false
		if ok:
			put("side_table_chops")
	sync()
	_all_laid()


func _light(_pic, k: int) -> void:
	lit[k] = true
	SideStory.sound(region, "res://assets/Audio/Story/lamp_clack.ogg", LANTERNS[k] + Vector3(0, 1.0, 0), 2.0, -10.0)
	sync()
	_all_laid()


func _all_laid() -> void:
	var left := LANTERNS.size() - lit.size()
	if _filled < BOWLS or left > 0:
		hint("Twelve bowls, seven lanterns: %d and %d to go." % [BOWLS - _filled, left])
		return
	if _playing or flag("side_table_laid"):
		return
	_playing = true
	while hsieh and player().global_position.distance_to(hsieh.global_position) > 9.0 and is_inside_tree() and !StorySequence.fast:   # (he says it when Zhen is back at the table)
		await get_tree().create_timer(0.4).timeout
	var ok := await say(["side_table.06", "side_table.07", "side_table.08"], {&"uncle_hsieh": hsieh})
	_playing = false
	if ok:
		put("side_table_laid")
		hint("At midnight they come. Sit down beside him.")
	ask_sync()


## Midnight. He strikes a small gong, once.
func _sit(_pic) -> void:
	if _playing or _sitting:
		return
	_sitting = true
	_look.clear()
	dead = Procession.new()
	dead.region = region
	dead.way = WAY
	dead.places = func(k: int) -> Vector3: return Vector3(45.2 + (k % 5) * 1.35 + 0.2 * sin(k * 2.0), 0.05, -28.6 + (k / 5) * 1.35)
	dead.at_last = STEPS + Vector3(0, 0, -30.0)
	add_child(dead)
	await dark(func():
		TimeSkip.skip(get_tree(), TimeSkip.hours_until(_hour(), 23.98))
		offer(&"sit", false, Vector3.ZERO, "", &"", _sit)
		_seat = Seated.down(player(), _chair(1) + Vector3(0, 0.98, 0), table() + Vector3(2.0, 0, 0.55), 0.42)
		hsieh.set_physics_process(false)
		hsieh.collision_layer = 0
		hsieh.global_position = _chair(0)
		StoryKit.face(hsieh, table() + Vector3(2.0, 0, -0.55))
		StoryKit.pose(hsieh, &"sit")
		for k in SPOTS:
			dead.add(Vector3(59.0 + 0.9 * sin(k * 2.3), 0.05, 60.0 + k * 0.95))
		await StoryKit.wait(get_tree(), 1.0), 1.4, 2.4)
	SideStory.sound(region, "res://assets/Audio/Story/gong_small.ogg", table() + Vector3(0, 0.9, -1.66), 7.0, 0.0)
	hint("Sit still, and mind your own bowl. (%s: get up)" % InputLabels.label(&"jump"))
	_vigil()


## About ninety seconds. Some of them stop.
func _vigil() -> void:
	var whispered := false
	var stopped := {}
	var t := 0.0
	var jump := true
	while is_inside_tree() and _sitting:
		await get_tree().physics_frame
		if dead == null or !is_instance_valid(dead):
			return
		var dt := get_physics_process_delta_time()
		t += dt
		var up : bool = Input.is_action_pressed(&"jump") and !jump
		jump = Input.is_action_pressed(&"jump")
		if up or player() == null or player().get("is_dead") == true:
			_gets_up()
			return
		var cam := player().get_node_or_null(^"Neck/Head/Eyes/Camera") as Camera3D
		for k in dead.crowd.size():
			var inf := dead.crowd[k]
			if !is_instance_valid(inf) or inf.is_dead:
				continue
			var at := inf.global_position
			if k % 3 == 0 and !stopped.has(inf) and at.z < z_now() + 1.6 and at.z > z_now() - 1.6:
				stopped[inf] = true
				dead.pause(inf, 5.5 + 1.5 * sin(k), _bowl_at((k * 5) % 12))
				if !whispered and hsieh:
					whispered = true
					_whisper()
			if cam == null or at.distance_to(cam.global_position) > 4.2:
				if _look.has(inf):
					_away(inf)
				continue
			var to : Vector3 = (at + Vector3(0, 1.5, 0) - cam.global_position).normalized()
			if to.dot(-cam.global_basis.z) > 0.965:
				_look[inf] = float(_look.get(inf, 0.0)) + dt
				if _look[inf] > LONG_LOOK:
					if !dead.paused(inf) or float(_look[inf]) - dt <= LONG_LOOK:
						dead.pause(inf, 3.0, player().global_position)
					if inf.humanoid:   # closer
						inf.humanoid.rotation.x = lerpf(inf.humanoid.rotation.x, -0.34, dt * 1.6)
			elif _look.has(inf):
				_away(inf)
		if dead.there() >= dead.living().size() or t > 150.0:
			break
	if is_inside_tree() and _sitting:
		_they_followed()


func _away(inf: Infected) -> void:
	_look.erase(inf)
	if inf.humanoid:
		var tw := inf.humanoid.create_tween()
		tw.tween_property(inf.humanoid, "rotation:x", 0.0, 0.8)


func _whisper() -> void:
	await StoryKit.wait(get_tree(), 1.4)
	if _sitting:
		await say(["side_table.09"], {&"uncle_hsieh": hsieh})


## He got up. They are as they always are.
func _gets_up() -> void:
	_sitting = false
	if _seat and is_instance_valid(_seat):
		_seat.up()
	_seat = null
	var p := player().global_position
	for inf in dead.living():
		if inf.global_position.distance_to(p) < 22.0:
			if inf.humanoid:
				inf.humanoid.rotation.x = 0.0
			dead.wake(inf, p)
	hint("\"Tomorrow,\" says Uncle Hsieh. \"We try again tomorrow.\"")
	var gone := dead
	dead = null
	get_tree().create_timer(120.0).timeout.connect(func():
		if is_instance_valid(gone):
			gone.queue_free())
	StoryKit.pose(hsieh, &"")
	put("side_table_tries", int(mm().get_flag("side_table_tries", 0)) + 1)
	ask_sync()


func _they_followed() -> void:
	_playing = true
	put("side_table_sat")
	await say([2.0, "side_table.10", "side_table.11", 1.2, "side_table.12"], {&"uncle_hsieh": hsieh})
	var who := [["grandpa", "Grandpa."], ["porter", "The porter from the first night."]]
	if flag("a3_blue_band"):
		who.append(["ming", "A-Ming."])
	var said := ""
	while said == "" and is_inside_tree():
		said = await choose("Uncle Hsieh", "Somebody who had no funeral.", who)
	put("side_table_" + said)
	var bowl := look("bowl_rice", table() + Vector3(-0.30, 0.757, 1.62))
	var line : String = {"grandpa": "side_table.13", "ming": "side_table.16", "porter": "side_table.15" if flag("a2_jun_told") else "side_table.14"}[said]
	await say([0.6, line, 1.5, "side_table.17", 2.5], {&"uncle_hsieh": hsieh})
	ate(30.0, 0.0)
	await dark(func():
		bowl.queue_free()
		if _seat and is_instance_valid(_seat):
			_seat.up()
		_seat = null
		if dead:
			dead.queue_free()
			dead = null
		StoryKit.pose(hsieh, &"")
		hsieh.collision_layer = 1
		put("side_table_at", hours())
		_sitting = false
		_playing = false
		put("side_table_done")
		sync()
		await StoryKit.wait(get_tree(), 0.6), 1.4, 1.8)


func _greet(_pic) -> void:
	if _playing:
		return
	_playing = true
	StoryKit.turn(hsieh, player().global_position)
	var left := DOORS - doors_on()
	if left == DOORS - 1 or !flag("side_table_greeted"):
		await say(["side_table.18"], {&"uncle_hsieh": hsieh})
		put("side_table_greeted")
	else:
		hint("Uncle Hsieh nods. %s" % ("%d more doors, and then it is the sea." % left if left > 1 else "One more door." if left == 1 else "The table stands at the water."))
		await StoryKit.wait(get_tree(), 1.5)
	_playing = false
#endregion
