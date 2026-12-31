class_name SideTickets
extends SideStory
## WP-215: Two Tickets (story pack, side_tickets). A bride sits on the ferry's pier with two tickets; he went over to fetch his mother, and forgot his.
## - Every night at nine there is a light on the other side: two flashes, then two again. She puts her lamp out and hides from the looters.
## - Zhen waits with her. Looters don't wait. He answers with a rack of rockets over the water (side_tickets_fire: all Tamsui is invited, and comes along the
##   promenade in two waves), or fetches him in Captain Chen's small boat, which leaks on the left (side_tickets_boat, [RowAcross]).
## - He is there, wet to the knees; she gives him his ticket. On the next evening one round table on the pier. The red envelope: twelve hundred, or fourteen.
## - Afterwards: their photograph in the flat, her lamp on the pier every night, and at nine the other side answers.

const HERS := Vector3(39.0, 0.02, 88.5)
const GROOM := Vector3(40.25, 0.02, 87.9)
const LAMP := Vector3(39.75, 0.02, 88.9)
const FAR := Vector3(26.0, 8.6, 414.0)            # the light on the other side
const TABLE := Vector3(40.0, 0.02, 82.0)
const RACK := Vector3(41.4, 0.0, 91.15)           # at the pier's end, clear of its lamp
const HOLD := 180.0                                # seconds, till the boat is there
const BOAT_FROM := Vector3(66.0, TamsuiRegion.SEA_Y + 0.06, 236.0)
const BOAT_TO := Vector3(40.6, TamsuiRegion.SEA_Y + 0.06, 94.6)
const NINE := 21.0
const LANTERN_TOP := 0.0                           # of the part "lantern", over its origin
const SEATS := {&"zhen": 5, &"bride": 1, &"groom": 0, &"chen": 2, &"mrs_yeh": 6, &"mr_yeh": 7}   # places at the round table

var bride : Survivor
var groom : Survivor
var lamp : Node3D
var flame : OmniLight3D
var light : Node3D                   # on the other side
var tickets : Node3D
var raid : SideRaid
var boat : Node3D
var row : RowAcross
var oars : AudioStreamPlayer3D
var _burning := true
var _in_shoes := false
var _flash_t := 0.0
var _table : Array[Node] = []


func _init() -> void:
	id = &"side_tickets"


func can_start() -> bool:
	var p := player()
	return (mm().is_completed(&"a3_tamsui") or flag("a3_tamsui_done")) and p != null and _on_the_pier(p.global_position, 4.0)


func _on_the_pier(p: Vector3, more := 0.0) -> bool:
	return TamsuiRegion.PIER.grow(more).has_point(Vector2(p.x, p.z)) and p.y > -0.5 and p.y < 4.0


func _hour() -> float:
	return RadioSchedule.hour(get_tree())


func night() -> bool:
	return _hour() >= NINE or _hour() < 4.5


func chen() -> Survivor:
	var d := get_tree().get_first_node_in_group(&"act3_tamsui") as Act3Tamsui
	return d.chen if d and d.chen and is_instance_valid(d.chen) and d.chen.is_inside_tree() else null


#region Who is where
func sync() -> void:
	if region == null or _playing or raid != null or row != null or GameMode.is_free_roam():
		return
	if !(mm().is_completed(&"a3_tamsui") or flag("a3_tamsui_done")):
		return
	mark(&"side_tickets_pier", HERS + Vector3(0, 1.2, 0))
	mark(&"side_tickets_beach", _small_boat() + Vector3(0, 1.0, 0))
	var there := flag("side_tickets_met_groom")
	var done := flag("side_tickets_done")
	var shoes := there or flag("side_tickets_fire")
	if bride and is_instance_valid(bride) and shoes != _in_shoes:
		bride.queue_free()
		bride = null
	_in_shoes = shoes
	bride = somebody(bride, "YiChun", "Yi-chun", &"bride", &"character.bride" if shoes else &"character.bride_rain", HERS + (Vector3.ZERO if there else Vector3(0, 0, 0.05)),
		GROOM if there else HERS + Vector3(0.3, 0, 20.0), &"" if there else &"sit")
	show_if(&"case", true, "suitcase_red", HERS + (Vector3(-0.75, 0, 0.9) if there else Vector3(0, -0.02, 0.0)), 0.15)
	if there:
		groom = somebody(groom, "PoHan", "Po-han", &"groom", &"character.groom", GROOM, HERS)
	_lamp()
	if tickets == null and !there and bride and bride.humanoid and bride.humanoid.visual:
		var hand : Node3D = bride.humanoid.visual.socket(&"hand_r")
		if hand:
			tickets = StreetKit.single("tickets_two", Color.WHITE, -0.3)
			hand.add_child(tickets)
			tickets.position = Vector3(0.0, 0.09, 0.03)   # (a hand's +y goes along its fingers)
			tickets.rotation = Vector3(PI + 0.2, 0.0, 0.2)
	var met := flag("side_tickets_met")
	var lit := flag("side_tickets_light")
	var asked := flag("side_tickets_boat")
	offer(&"wait", met and !lit, HERS + Vector3(-1.3, 0.45, 0.2), "Wait with her", &"side_tickets_pier", _wait_for_nine, "", Vector3(1.1, 0.9, 0.9))
	offer(&"answer", lit and !there and !asked and !flag("side_tickets_fire"), LAMP + Vector3(0, 0.25, 0), "Answer him", &"side_tickets_pier", _answer, "", Vector3(0.7, 0.7, 0.7))
	offer(&"again", flag("side_tickets_fire") and !there, RACK + Vector3(0, 0.9, -0.8), "Fire the rack over the water", &"side_tickets_pier", _fire, "", Vector3(1.6, 1.2, 0.8))
	offer(&"small_boat", asked and !there, _small_boat() + Vector3(0, 0.5, 0), "Row across, by the light on the far side" if flag("side_tickets_lent") else "Ask Captain Chen for the small one", &"side_tickets_beach",
		_the_small_one, "", Vector3(2.2, 1.0, 1.8))
	show_if(&"rowboat", asked and !there, "boat_small", _small_boat(), 0.5)
	offer(&"stay", there and !done, LAMP + Vector3(0, 0.25, 0), "Stay for the wedding", &"side_tickets_pier", _saturday, "", Vector3(0.7, 0.7, 0.7))


func _small_boat() -> Vector3:
	var at := Vector3(-262.0, 0.0, 14.0)
	return Vector3(at.x, TamsuiRegion.sand_y(at.x) + 0.18, at.z)


## Her lamp stands by her and burns, but at nine (until somebody has told her about looters).
func _lamp() -> void:
	if lamp == null or !is_instance_valid(lamp):
		lamp = look("lamp_wharf", LAMP)
		flame = OmniLight3D.new()
		flame.light_color = Color(1.0, 0.74, 0.40)
		flame.omni_range = 7.0
		flame.position = Vector3(0, 0.26, 0)
		flame.shadow_enabled = false
		lamp.add_child(flame)
		var glow := MeshInstance3D.new()
		var ball := SphereMesh.new()
		ball.radius = 0.024
		ball.height = 0.062
		glow.mesh = ball
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(1.0, 0.82, 0.46)
		glow.material_override = m
		glow.position = Vector3(0, 0.112, 0)
		glow.name = "Flame"
		lamp.add_child(glow)
	_burn(_burning)


func _burn(on: bool) -> void:
	_burning = on
	if lamp and is_instance_valid(lamp):
		flame.light_energy = 1.9 if on else 0.0
		(lamp.get_node(^"Flame") as Node3D).visible = on


## The light on the other side, once: [param s] seconds.
func _glint(s: float) -> void:
	if light == null or !is_instance_valid(light):
		light = Node3D.new()
		light.name = "FarLight"
		region.add_child(light)
		light.global_position = FAR
		for q : Array in [[4.2, 1.0, 3.0], [17.0, 0.34, 1.0]]:
			var mi := MeshInstance3D.new()
			var mesh := QuadMesh.new()
			mesh.size = Vector2(q[0], q[0])
			var m := StandardMaterial3D.new()
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
			m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
			m.disable_fog = true
			m.albedo_texture = Steam.puff()
			m.albedo_color = Color(q[2], 0.93 * q[2], 0.74 * q[2], q[1])
			mesh.material = m
			mi.mesh = mesh
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			light.add_child(mi)
	light.visible = true
	await get_tree().create_timer(s).timeout
	if light and is_instance_valid(light):
		light.visible = false


## Two flashes; the dark; two flashes.
func _two_and_two() -> void:
	for k in 4:
		await _glint(0.5)
		if !is_inside_tree():
			return
		await get_tree().create_timer(0.45 if k != 1 else 3.2).timeout
#endregion


func tick(dt: float) -> void:
	if player() == null:
		return
	var p := player().global_position
	_nightly(dt, p)
	if _playing or raid != null or row != null:
		return
	if (open() or can_start()) and !flag("side_tickets_met") and _on_the_pier(p) and p.distance_to(HERS) < 11.0:
		_is_that_the_ferry()


## At nine, every night: the other side; her lamp goes out before it, and later it does not.
func _nightly(dt: float, p: Vector3) -> void:
	if !(mm().is_completed(&"a3_tamsui") or flag("a3_tamsui_done")) or _playing or row != null:
		return
	var h := _hour()
	var now := h >= NINE and h < NINE + 0.8
	var dark_ := now and !flag("side_tickets_light")
	if raid == null and lamp and _burning == dark_:
		_burn(!dark_)
	if !now or p.z < 0.0 or p.distance_to(HERS) > 220.0:
		return
	_flash_t -= dt
	if _flash_t <= 0.0:
		_flash_t = 14.0
		_two_and_two()


#region What happens
func _is_that_the_ferry() -> void:
	_playing = true
	if !mm().is_active(id) and !over():
		(get_parent() as SideStories).start(id)
	var ok := await say(["side_tickets.01", "side_tickets.02", "side_tickets.03", "side_tickets.04", 1.0, "side_tickets.05"], {&"bride": bride})
	_playing = false
	if ok:
		put("side_tickets_met")
	ask_sync()


## On the planks beside her, until nine. She puts the lamp out; two flashes; the dark; two flashes.
func _wait_for_nine(_pic) -> void:
	if _playing:
		return
	_playing = true
	var seat : Array[Seated] = []
	await dark(func():
		TimeSkip.skip(get_tree(), TimeSkip.hours_until(_hour(), NINE - 0.03))
		seat.append(Seated.down(player(), HERS + Vector3(-1.15, 0.98, 0.25), FAR, 0.80))
		if groom and is_instance_valid(groom):
			groom.queue_free()
		await StoryKit.wait(get_tree(), 1.0), 1.4, 2.0)
	await StoryKit.wait(get_tree(), 1.6)
	SideStory.sound(region, "res://assets/Audio/Story/lamp_clack.ogg", LAMP, 2.0, -8.0)
	_burn(false)
	await StoryKit.wait(get_tree(), 2.4)
	if !StorySequence.fast:
		await _two_and_two()
	else:
		_two_and_two()
	var ok := await say([2.0, "side_tickets.06", 1.5, "side_tickets.07"], {&"bride": bride})
	for s in seat:
		s.up()
	_playing = false
	if ok:
		put("side_tickets_light")
	ask_sync()


func _answer(_pic) -> void:
	if _playing:
		return
	_playing = true
	var caster = player().get_node_or_null(^"PowerCaster") if player() else null
	var can : bool = caster != null and caster.is_unlocked(&"beehive_blast")
	var said := await choose("The other side", "Two flashes. Then he waits.", [["fire", "Answer him with fireworks. All Tamsui will see it." if can else "(Fireworks. The aunties in Yonghe have some.)"],
		["boat", "Ask Captain Chen for his small boat."]])
	_playing = false
	match said:
		"fire":
			if !can:
				hint("The aunties in Yonghe have fireworks. Without them there is still a boat.")
				return
			_burn(true)
			put("side_tickets_fire")
			_fire(null)
		"boat":
			_burn(true)
			put("side_tickets_boat")
			hint("Captain Chen is by the Golden Harvest, on the beach.")
			ask_sync()


## She takes off the boots and puts on her shoes. Then the rack, over the water; and whoever has seen it comes.
func _fire(_pic) -> void:
	if _playing or raid != null:
		return
	_playing = true
	await dark(func():
		TimeSkip.skip(get_tree(), 0.02 if night() else TimeSkip.hours_until(_hour(), NINE))
		if bride and is_instance_valid(bride):
			bride.queue_free()
			bride = null
		_playing = false
		sync()
		_playing = true
		offer(&"again", false, Vector3.ZERO, "", &"", _fire)
		bride.set_physics_process(true)
		StoryKit.pose.call_deferred(bride, &"")
		await StoryKit.wait(get_tree(), 0.6), 0.9, 1.2)
	await say(["side_tickets.08"], {&"bride": bride})
	_rack()
	await StoryKit.wait(get_tree(), 5.1)
	_playing = false
	raid = SideRaid.new()
	raid.region = region
	raid.waves = [5, 7]
	raid.gap = 45.0
	raid.fast = StorySequence.fast
	raid.sources = [Vector3(-6.0, 0, 50.0), Vector3(88.0, 0, 50.0), Vector3(40.0, 0, 27.0)]
	raid.goal = Vector3(40.0, 0, 82.0)
	raid.call = Vector3(40.0, 1.0, 72.0)
	add_child(raid)
	raid.start()
	hint("Hold the end of the pier. Somebody out there has seen it, too.")
	_he_comes()


## A rack of rockets, over the river (Beehive Blast without the hands: it comes down at the pier's end).
func _rack() -> void:
	var fx = load("res://game/systems/powers/effects/beehive_blast.gd").new()
	fx.stand_at = RACK
	fx.over = 1.2                               # (the railing)
	fx.water = TamsuiRegion.SEA_Y
	fx.forward = Vector3(0, 0, 1)
	fx.definition = load("res://game/systems/powers/powers/beehive_blast.tres")
	region.add_child(fx)
	fx.global_position = RACK + Vector3(0, 0.9, 0)
	fx.begin()


## Three minutes; out of the dark a rowing boat, badly rowed.
func _he_comes() -> void:
	var need := 3.0 if StorySequence.fast else HOLD
	boat = look("boat_small", BOAT_FROM, 0.0)
	oars = AudioStreamPlayer3D.new()
	oars.stream = load("res://assets/Audio/Story/oars.ogg")
	oars.bus = &"World"
	oars.unit_size = 9.0
	boat.add_child(oars)
	oars.finished.connect(oars.play)
	oars.play()
	var rower := StoryKit.npc(region, "PoHanRows", "Po-han", &"groom", BOAT_FROM, &"character.groom")
	rower.set_physics_process(false)
	rower.collision_layer = 0
	StoryKit.pose.call_deferred(rower, &"sit")
	var t := 0.0
	while is_inside_tree() and raid != null and is_instance_valid(raid):
		await get_tree().process_frame
		t += get_process_delta_time()
		if player() == null or player().get("is_dead") == true:
			break
		var k := clampf(t / need, 0.0, 1.0)
		var at := BOAT_FROM.lerp(BOAT_TO, smoothstep(0.0, 1.0, k)) + Vector3(2.4 * sin(t * 0.31), 0.03 * sin(t * 1.3), 0)
		var way := (BOAT_TO - BOAT_FROM).normalized()
		boat.global_position = at
		boat.rotation = Vector3(0.02 * sin(t * 1.1), atan2(-way.z, way.x) + 0.30 * sin(t * 0.37), 0.03 * sin(t * 0.9))   # (the boat's bow is +x)
		rower.global_position = boat.to_global(Vector3(-0.22, 0.02, 0))   # (on the middle seat)
		rower.global_rotation.y = boat.global_rotation.y + PI * 0.5   # facing backwards, as one does
		if k >= 1.0 and (!raid.running or raid.alive.is_empty() and raid.wave >= 1):
			break
	var held : bool = player() != null and player().get("is_dead") != true
	if raid and is_instance_valid(raid):
		raid.stop()
		raid.queue_free()
	raid = null
	if held:
		await _there_he_is(func():
			rower.queue_free()
			boat.queue_free())
	else:
		rower.queue_free()
		boat.queue_free()
		ask_sync()


## Captain Chen, by the Golden Harvest; the boat that leaks on the left; the way across, and back with one man more.
func _the_small_one(_pic) -> void:
	if _playing:
		return
	if !flag("side_tickets_lent"):
		_playing = true
		var c := chen()
		if c:
			StoryKit.turn(c, player().global_position)
		var at : Node3D = c if c and c.global_position.distance_to(player().global_position) < 30.0 else shown.get(&"rowboat")
		var ok := await say(["side_tickets.09"], {&"captain_chen": at})
		_playing = false
		if ok:
			put("side_tickets_lent")
			hint("After nine there is a light to steer by." if !night() else "The light is there: two flashes, and two again.")
		ask_sync()
		return
	_playing = true
	row = RowAcross.new()
	row.region = region
	row.far_light = FAR
	row.home = HERS
	add_child(row)
	await dark(func():
		if !night():
			TimeSkip.skip(get_tree(), TimeSkip.hours_until(_hour(), NINE + 0.05))
		row.out()
		await StoryKit.wait(get_tree(), 0.8), 1.4, 2.0)
	var over_ := await row.rowed()
	if !over_:
		await dark(func():
			row.leave(_small_boat() + Vector3(1.8, 1.0, -1.8))
			row.queue_free()
			row = null
			await StoryKit.wait(get_tree(), 0.6), 1.0, 1.6)
		hint("She filled up. Dragged back onto the sand, she is as good as she was. Bail sooner.")
		_playing = false
		ask_sync()
		return
	await dark(func():
		row.back()
		await StoryKit.wait(get_tree(), 1.6), 1.4, 1.8)
	over_ = await row.rowed(true)
	await _there_he_is(func():
		row.leave(Vector3(40.9, 1.0, 85.6))
		row.queue_free()
		row = null)


func _there_he_is(clear: Callable) -> void:
	_playing = true
	await dark(func():
		clear.call()
		if tickets and is_instance_valid(tickets):
			tickets.queue_free()
			tickets = null
		put("side_tickets_groom_at", hours())
		mm().set_flag("side_tickets_met_groom", true)
		_burn(true)
		_playing = false
		sync()
		_playing = true
		if player().global_position.distance_to(GROOM) > 9.0:
			player().global_position = Vector3(40.9, 1.0, 85.6)
		var d := GROOM - player().global_position
		player().global_rotation.y = atan2(-d.x, -d.z)
		await StoryKit.wait(get_tree(), 0.6), 1.0, 1.6)
	var hand : Node3D = groom.humanoid.visual.socket(&"hand_l") if groom and groom.humanoid and groom.humanoid.visual else null
	await say([1.0, "side_tickets.10", "side_tickets.11", 1.0], {&"bride": bride, &"groom": groom})
	StoryKit.pose(bride, &"show")
	await say(["side_tickets.12"], {&"bride": bride, &"groom": groom})
	StoryKit.pose(bride, &"")
	if hand:
		var t := StreetKit.single("tickets_two", Color.WHITE, -0.3)
		hand.add_child(t)
		t.position = Vector3(0, 0.09, 0.03)
		t.rotation = Vector3(PI + 0.2, 0.0, 0.2)
	await say(["side_tickets.13"], {&"bride": bride, &"groom": groom})
	_playing = false
	hint("Saturday is tomorrow. At dusk, on the pier.")
	ask_sync()


## One round table with a red plastic cloth.
func _saturday(_pic) -> void:
	if _playing:
		return
	var since := hours() - float(mm().get_flag("side_tickets_groom_at", 0.0))
	if since < 10.0 or _hour() < 16.0 and _hour() > 4.0:
		hint("Saturday is tomorrow. At dusk, on the pier." if since < 10.0 else "At dusk, she says. Twenty tables, less nineteen.")
		return
	_playing = true
	var seat : Array[Seated] = []
	var guests := {}
	await dark(func():
		if _hour() < 18.6 and _hour() > 4.0:
			TimeSkip.skip(get_tree(), 18.6 - _hour())
		_lay(guests)
		seat.append(Seated.down(player(), _place(SEATS[&"zhen"]) + Vector3(0, 0.98, 0), TABLE + Vector3(0, 0, 0.6), 0.42))
		SideStory.sound(region, "res://assets/Audio/Story/cups_ring.ogg", TABLE, 3.0, -9.0)
		await StoryKit.wait(get_tree(), 1.4), 1.5, 2.2)
	_two_and_two()
	await StoryKit.wait(get_tree(), 3.0)
	var gift := ""
	for k in 3:
		gift = await choose("A red envelope", "Put something in the envelope.", [["1200", "Twelve hundred dollars."], ["1400", "Fourteen hundred dollars."]])
		if gift != "":
			break
	gift = "1200" if gift == "" else gift
	put("side_tickets_" + gift)
	Money.take(player().get("inventory_data"), Money.CASH, int(gift) / 100)   # (what he has of it; nobody counts at the table)
	if gift == "1400":
		await say(["side_tickets.14", "side_tickets.15"], {&"bride": guests[&"bride"], &"groom": guests[&"groom"]})
	_two_and_two()
	await say([2.5, "side_tickets.16", "side_tickets.17", "side_tickets.18", 2.5], {&"bride": guests[&"bride"], &"groom": guests[&"groom"]})
	ate(50.0, 30.0)
	await dark(func():
		for s in seat:
			s.up()
		for n in _table:
			if is_instance_valid(n):
				n.queue_free()
		_table.clear()
		for v : Survivor in [bride, groom]:
			v.visible = true
		_playing = false
		put("side_tickets_done")
		sync()
		await StoryKit.wait(get_tree(), 0.6), 1.4, 1.8)


## The place [param k] at the table.
func _place(k: int) -> Vector3:
	var t := deg_to_rad(22.5 + 45.0 * k)
	return TABLE + Vector3(cos(t), 0, sin(t)) * 1.06


func _lay(guests: Dictionary) -> void:
	_table.append(look("table_wedding", TABLE))
	_table.append(look("envelope_red", TABLE + Vector3(0.22, 0.757, 0.52), 0.5))
	# Lanterns over it, on two lines from rail to rail, on bamboo.
	var lines := MeshKit.new()
	var bamboo := StandardMaterial3D.new()
	bamboo.albedo_color = Color(0.50, 0.45, 0.24)
	bamboo.roughness = 0.6
	lines.set_material("bamboo", bamboo)
	var cord := StandardMaterial3D.new()
	cord.albedo_color = Color(0.09, 0.08, 0.07)
	lines.set_material("cord", cord)
	for k in 2:
		var z := 80.2 + k * 3.6
		var on := func(t: float) -> Vector3: return Vector3(lerpf(36.35, 43.65, t), 3.02 - 0.42 * 4.0 * t * (1.0 - t), z)
		for x : float in [36.35, 43.65]:
			lines.tube("bamboo", Vector3(x, 0.0, z), Vector3(x, 3.12, z), 0.024, 8)
		for i in 14:
			lines.tube("cord", on.call(i / 14.0), on.call((i + 1) / 14.0), 0.006, 5)
		for i in 6:
			var l := StreetKit.single("lantern", Color(0.86, 0.10, 0.07), 0.0)
			region.add_child(l)
			l.global_position = on.call((i + 0.5) / 6.0) - Vector3(0, LANTERN_TOP, 0)
			_table.append(l)
	var strung := MeshInstance3D.new()
	strung.mesh = lines.commit()
	region.add_child(strung)
	_table.append(strung)
	var warm := OmniLight3D.new()
	warm.light_color = Color(1.0, 0.72, 0.42)
	warm.light_energy = 2.2
	warm.omni_range = 9.0
	region.add_child(warm)
	warm.global_position = TABLE + Vector3(0, 2.6, 0)
	_table.append(warm)
	for v : Survivor in [bride, groom]:
		v.visible = false
	var come := [[&"bride", "Yi-chun", &"character.bride"], [&"groom", "Po-han", &"character.groom"]]
	if flag("a3_chen_hold_open"):
		come.append([&"captain_chen", "Captain Chen", &"character.captain_chen"])
	if flag("side_agei_done"):
		come.append([&"mrs_yeh", "Mrs. Yeh", &"character.mrs_yeh"])
		come.append([&"mr_yeh", "Mr. Yeh", &"character.mr_yeh"])
	for c : Array in come:
		var at := _place(SEATS[&"chen" if c[0] == &"captain_chen" else c[0]])
		var v := StoryKit.npc(region, "Guest" + String(c[0]).to_pascal_case(), c[1], c[0] if c[0] in [&"bride", &"groom"] else &"", at, c[2])   # (the others only eat)
		v.set_physics_process(false)
		v.collision_layer = 0
		StoryKit.face.call_deferred(v, TABLE)
		StoryKit.pose.call_deferred(v, &"sit")
		guests[c[0]] = v
		_table.append(v)
#endregion
