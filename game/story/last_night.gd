extends Node
## WP-082 stage 5a (checkpoint 0139, D-152): the last night (the bible's Act 4, beat 2). Autoload "LastNight", story
## mode only. Penglai Security strikes wherever Zhen is, once:
## - The chosen route's needs are met (all but those checked when leaving): Zhen says "One way out" (a4_last_night.01,
##   once; flag a4_way_out).
## - Then the first night (19:00 to 05:00) Zhen is in a region (the WorldRoot above the player), out of dialogue: Commander Ko and his team (TEAM
##   guards) arrive [constant SPAWN_MIN]-[constant SPAWN_MAX] m away on the navigation mesh, hostile and told where Zhen
##   is; mission a4_last_night, "The Last Night", begins (flag a4_last_night_started).
## - WP-212 stage 3 (D-285): they walk up to Zhen with their rifles held, and Ko speaks first (.02-.03). Every one of them wears a
##   blue band. With A-Ming's band (a3_blue_band) Zhen can ask him how long he has worn his: with the trial schedule too
##   (a2_evidence_3) Ko asks Victor what happens on day ten, counts, and takes his men away to look for a door with a lock
##   (a4_ko_left, and a4_ko_down for the mission); without it, or if Zhen says nothing, shoots or runs, it is a fight (.04). A third of
##   Ko's health left: .05. Ko dead: a4_ko_down.
## - Then Victor Tsai steps out of the SUV and his men hold their fire. Zhen within [constant VICTOR_RANGE] m: his offer (.06), for
##   himself and three hundred and forty others, until Dr. Lin asks him how many days (a4_victor.*; on the phone, or from the back
##   of his own car if Zhen gave her up). It is the tenth. Zhen's choice (VICTOR_CHOICES):
##   - the deal: Zhen's blood for a guaranteed cabin (.deal; a4_victor_deal: the bitter version of any ending, WP-089);
##     Victor drives off;
##   - kill him (a4_victor_killed);
##   - leave him to the infected (.left; a4_victor_left): the dead come for the headlights;
##   - hand him to Colonel Ho with the evidence (.arrest, Ho on the radio .arrest_ho; a4_victor_arrested), with a dose in him, so that
##     he lives to answer for it: only with evidence 1-3 and the Port Authority no worse than neutral; otherwise refused and offered again.
##   - [constant TURN_AFTER] seconds without an answer: nobody has to choose any more (a4_victor_turned).
##   Every fate but the deal gives evidence 4, his orders (a4_evidence_4). Then the night is over (a4_victor_done,
##   a4_last_night_done). Walking away from the offer: it is made again when Zhen comes back. A load before the
##   choice: the SUV and Victor come again the next night, without Ko.
## - **The call** (WP-212): once the way out is said, the line to Los Angeles holds for a minute ([method call_home]; flags a4_mum_told
##   or a4_mum_lied, a4_mum_called).
## - Leaving the region mid-strike (travel, a load): the strike is gone and comes again the next night.
## - Routes.departure_gap holds every route until the night is over (Routes.LAST_NIGHT_FLAG).
## Ko and his team are PenglaiGuards (Ko: ko_senses, three times a guard's health); saved as dead by their ids
## (penglai_dead_ln_*) like any guard. [member auto] false (tests) waits for check().

static var auto := true

const MISSION := &"a4_last_night"
const NIGHT := "19-5"
const TEAM := 4
const SPAWN_MIN := 28.0
const SPAWN_MAX := 42.0
const TALK_RANGE := 9.5
const STAND_OFF := 7.0         # where they stop, from Zhen
const PARLEY_PATIENCE := 45    # seconds they wait for a word with him
const TURN_AFTER := 60         # seconds Victor has left once he has counted
const TURNED_LEAVE := 60.0
const LAMP := Vector3(0.66, 0.78, 0.16)   # the SUV's headlights: aside, up, back from its nose
const RING := "res://assets/Audio/Story/phone_ring.ogg"
const LINE_CUT := "res://assets/Audio/Story/line_cut.ogg"
const CALL_CLEAR := 24.0       # no infected this near while the phone rings
const CALL_PATIENCE := 90      # seconds a due strike waits for that minute
const KO_SENSES := "res://game/characters/penglai/ko_senses.tres"
const GUARD_SENSES := "res://game/characters/penglai/guard_senses.tres"
## Stage 5b: Victor.
const VICTOR_RANGE := 8.0
const VICTOR_CHOICES := ["Take his deal: your blood for a cabin", "Kill him", "Leave him to the infected", "Hand him to Colonel Ho, with the evidence"]
const EVIDENCE := ["a1_evidence_1", "a2_evidence_2", "a2_evidence_3"]   # Colonel Ho's three (the fourth is Victor's own)
const LEFT_WAVE := 3

var state := ""   # "", "strike", "victor", "turning", "done"
var ko : PenglaiGuard
var team : Array[PenglaiGuard] = []
var vehicle : StaticBody3D
var victor : Survivor
## The open offer (tests): its DialogueBox; the infected that came for Victor.
var box : DialogueBox
var left_infected : Array = []
var _offering := false
var spoken : Array[String] = []
var sequence : StorySequence
var _scene : Node
var _timer := 0.0
var _talked := false
## They have come to talk first (rifles held). _waited: seconds since they came.
## What was begun in one region (or before a load) must not go on in the next: this outlives them. A wait that ends in another life than it began in
## never ends (0257: Commander Ko's men were on their way out of a night that a load had begun again, and took the new Ko with them).
signal _never
var _life := 0
var parley := false:
	set(v):   # (while they talk the street is theirs: with the dead walking about, a stray one ended the talk for them)
		var pop := PopulationManager.find(get_tree()) if v != parley and is_inside_tree() else null
		parley = v
		if pop:
			pop.hush(v)
var _waited := 0
## Victor has counted (his offer is made in full once); the seconds he has left.
var _counted := false
var left_to_him := 0
var turned : Infected
## The call from Los Angeles is on the line.
var calling := false
var _call_id := 0
var _held := 0
var _hurt_said := false


func _ready() -> void:
	if CogitoSceneManager.has_signal(&"new_game_started"):
		CogitoSceneManager.new_game_started.connect(reset)


func _process(delta: float) -> void:
	if !auto:
		return
	_timer += delta
	if _timer < 1.0:
		return
	_timer = 0.0
	check()


func mm() -> Node:
	return get_node_or_null(^"/root/MissionManager")


func flag(f: String) -> bool:
	var m := mm()
	return m != null and bool(m.get_flag(f, false))


## Once a second: the way out said, the strike begun, Ko's words; also after a scene change.
func check() -> void:
	var gm := get_node_or_null(^"/root/GameMode")
	var routes := get_node_or_null(^"/root/Routes")
	if mm() == null or routes == null or (gm and !gm.is_story()):
		return
	var scene := _world()
	if scene != _scene:
		_scene = scene
		if calling:   # it rings again wherever he is next
			_call_id += 1
			calling = false
			if is_instance_valid(sequence):
				sequence.stop()
		_life += 1
		if state in ["strike", "victor", "turning"]:   # left mid-strike: it comes again (without Ko if he is dead)
			state = ""
		ko = null
		victor = null
		vehicle = null
		turned = null
		if is_in_group(&"story_sequence"):
			remove_from_group(&"story_sequence")
		_offering = false
		parley = false
		team.clear()
	if flag("a4_last_night_done"):
		state = "done"
		if !calling and flag("a4_way_out") and routes.committed != &"" and _can_call():   # there was no quiet minute before it
			call_home()
		return
	# Once it has begun it runs its course, whatever has been lost since (WP-197: a need no longer met, after a load
	# between Ko and Victor, and Victor never came).
	if routes.committed == &"" or !(flag("a4_last_night_started") or routes.is_ready(routes.committed)):
		return
	if !flag("a4_way_out"):
		mm().set_flag("a4_way_out", true)
		_say(["a4_last_night.01"])
		return
	if state == "strike":
		_watch()
		return
	if state == "victor":
		_victor_watch()
		return
	if state == "turning" or calling:
		return
	if !flag("a4_last_night_started") and _can_call():
		call_home()
		return
	if _can_strike():
		if !flag("a4_mum_called") and !flag("a4_last_night_started") and _held < CALL_PATIENCE:   # a quiet minute for the phone first, if there is to be one
			_held += 1
			return
		strike()


## The region Zhen is in: the WorldRoot above the player (null between scenes).
func _world() -> Node:
	var n : Node = StoryKit.player(get_tree())
	while n != null and !(n is WorldRoot):
		n = n.get_parent()
	return n


func _can_strike() -> bool:
	var p := StoryKit.player(get_tree())
	if p == null or _scene == null or DialogueBox.current(get_tree()) != null:
		return false
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	var hour := float(env.get("time_of_day")) if env else 12.0
	return Routes.in_hours(NIGHT, hour)


## Ko and his team arrive; the mission begins.
func strike() -> bool:
	var p := StoryKit.player(get_tree()) as Node3D
	var at := spawn_point(p)
	if at == Vector3.INF:
		return false
	state = "strike"
	_talked = false
	_hurt_said = false
	_counted = false
	_waited = 0
	parley = !flag("a4_ko_down")
	spoken.clear()
	team.clear()
	_vehicle(at, p.global_position)
	if flag("a4_ko_left"):   # he and his men have gone to look for a door with a lock; Victor has had to drive himself
		ko = null
		_victor_comes("Headlights. One car, and one man getting out of it.")
		return true
	ko = _guard("ln_ko", at, KO_SENSES, p)
	if ko:
		ko.damageable.died.connect(func(_info): _ko_died())
	var map := p.get_world_3d().navigation_map
	var dir := Vector3(p.global_position.x - at.x, 0, p.global_position.z - at.z).normalized()
	var side := Vector3(-dir.z, 0, dir.x)
	for k in TEAM:
		# In a line abreast with Ko, 2.5 m apart (not behind him, where the SUV stands).
		var off := side * (2.5 * float(k / 2 + 1) * (1.0 if k % 2 == 0 else -1.0))
		var g := _guard("ln_team_%d" % k, NavigationServer3D.map_get_closest_point(map, at + off), GUARD_SENSES, p)
		if g:
			team.append(g)
	var m := mm()
	if !m.is_active(MISSION) and !m.is_completed(MISSION):
		m.start(MISSION)
	m.set_flag("a4_last_night_started", true)
	StoryKit.hint(get_tree(), "Headlights, then boots on the road. Penglai Security. They are walking, and their rifles are down.")
	_walk_up(p.global_position)
	if ko == null:   # killed in an earlier strike (saved): the night is over
		_ko_died()
	return true


## A point on the navigation mesh [constant SPAWN_MIN]-[constant SPAWN_MAX] m from [param p] with a path to Zhen;
## Vector3.INF if none.
func spawn_point(p: Node3D) -> Vector3:
	var map := p.get_world_3d().navigation_map
	for k in 16:
		var a := float(k) * TAU / 16.0 + 0.4
		for r in [35.0, SPAWN_MIN + 2.0, SPAWN_MAX - 2.0]:
			var q : Vector3 = p.global_position + Vector3(cos(a), 0, sin(a)) * float(r)
			var n := NavigationServer3D.map_get_closest_point(map, q)
			var d := Vector2(n.x - p.global_position.x, n.z - p.global_position.z).length()
			if d < SPAWN_MIN or d > SPAWN_MAX or absf(n.y - p.global_position.y) > 4.0:
				continue
			var path := NavigationServer3D.map_get_path(map, n, p.global_position, true)
			if path.size() > 0 and path[path.size() - 1].distance_to(p.global_position) < 2.5:
				return n
	return Vector3.INF


## Penglai's black SUV where the team gets out, its headlights on Zhen (the picture check: the strike came out of
## the dark unseen). Its own node in the region: it goes with the region.
func _vehicle(at: Vector3, toward: Vector3) -> void:
	var dir := Vector3(toward.x - at.x, 0, toward.z - at.z).normalized()
	var v := StaticBody3D.new()
	v.name = "LastNight_SUV"
	# (the street's own car, black, its nose to -z; it was a stack of boxes until WP-212)
	var car := VehicleModels.leave(v, null, Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO), "suv", "", Color(0.035, 0.037, 0.042))
	var nose := -(car.mesh as Mesh).get_aabb().end.z
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(1.0, 0.97, 0.85)
	glow.emission_enabled = true
	glow.emission = Color(1.0, 0.95, 0.82)
	glow.emission_energy_multiplier = 9.0
	for x in [-LAMP.x, LAMP.x]:
		var lens := MeshInstance3D.new()
		var disc := SphereMesh.new()
		disc.radius = 0.085
		disc.height = 0.17
		disc.material = glow
		lens.mesh = disc
		lens.scale = Vector3(1.5, 0.85, 0.5)
		lens.position = Vector3(x, LAMP.y, nose + LAMP.z)
		v.add_child(lens)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(2.0, 1.9, 4.8)
	cs.shape = bs
	cs.position = Vector3(0, 1.0, 0)
	v.add_child(cs)
	for x in [-LAMP.x, LAMP.x]:
		var sl := SpotLight3D.new()
		sl.position = Vector3(x, LAMP.y, nose - 0.12)
		sl.light_color = Color(1.0, 0.95, 0.85)
		sl.light_energy = 6.0
		sl.spot_range = 45.0
		sl.spot_angle = 22.0
		sl.rotation.x = -0.06
		v.add_child(sl)
	_scene.add_child(v)
	v.global_position = _room_for_it(at, dir)
	v.rotation.y = atan2(-dir.x, -dir.z)
	vehicle = v


## Behind the team, its nose toward Zhen, where a car fits: on the road's own height and in nobody's wall (it hung over the ground on
## the navigation mesh, and stood half in a container: the pictures).
func _room_for_it(at: Vector3, dir: Vector3) -> Vector3:
	var world := (_scene as Node3D).get_world_3d()
	var map := world.navigation_map
	var side := Vector3(-dir.z, 0, dir.x)
	var box := BoxShape3D.new()
	box.size = Vector3(2.3, 1.2, 5.2)
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = box
	q.collision_mask = 1
	var first := Vector3.INF
	for off in [[9.0, 0.0], [9.0, 1.8], [9.0, -1.8], [7.0, 0.0], [7.0, 2.4], [7.0, -2.4], [11.0, 0.0], [11.0, 3.2], [11.0, -3.2], [5.0, 0.0], [5.0, 3.2], [5.0, -3.2]]:
		var want : Vector3 = at - dir * float(off[0]) + side * float(off[1])
		var c := NavigationServer3D.map_get_closest_point(map, want)
		if Vector2(c.x - want.x, c.z - want.z).length() > 1.5:
			continue
		var ray := PhysicsRayQueryParameters3D.create(c + Vector3(0, 1.0, 0), c - Vector3(0, 1.5, 0), 1)
		var hit := world.direct_space_state.intersect_ray(ray)
		if !hit.is_empty():
			c = hit.position
		if first == Vector3.INF:
			first = c
		q.transform = Transform3D(Basis(Vector3.UP, atan2(-dir.x, -dir.z)), c + Vector3(0, 0.95, 0))
		if world.direct_space_state.intersect_shape(q, 1).is_empty():
			return c
	return first if first != Vector3.INF else NavigationServer3D.map_get_closest_point(map, at - dir * 5.0)


func _guard(id: String, at: Vector3, senses: String, p: Node3D) -> PenglaiGuard:
	if flag("penglai_dead_" + id):
		return null
	var g := (load("res://game/characters/penglai/penglai_guard.tscn") as PackedScene).instantiate() as PenglaiGuard
	g.name = "LastNight_" + id
	g.settings = load(senses) as InfectedSettings
	g.faction = &"penglai"
	g.save_id = id
	g.radio_range = 60.0
	g.position = at
	_scene.add_child(g)
	BlueLine.wear(g)
	if parley or flag("a4_ko_down"):
		g.hold_fire = true
	else:
		g.provoked = true
		g.alert_to(p.global_position, p)
	return g


## They come up to Zhen in a line, [constant STAND_OFF] m off, and stop.
func _walk_up(zhen: Vector3) -> void:
	var map := (_scene as Node3D).get_world_3d().navigation_map
	for g in [ko] + team:
		if !is_instance_valid(g):
			continue
		var from : Vector3 = g.global_position
		var d := Vector3(from.x - zhen.x, 0, from.z - zhen.z)
		var to := NavigationServer3D.map_get_closest_point(map, zhen + d.normalized() * (STAND_OFF + (0.0 if g == ko else 1.6)))
		g.post = to
		g.post_facing = -d.normalized()
		g.move_to(to)


## During the strike: first the talk ([method _parley]); then the fight, Ko's words when he is close and when he is hurt.
func _watch() -> void:
	if !is_instance_valid(ko) or ko.is_dead:
		return
	var p := StoryKit.player(get_tree()) as Node3D
	if p == null:
		return
	var d := ko.global_position.distance_to(p.global_position)
	if parley:
		_waited += 1
		if !is_instance_valid(ko) or ko.is_dead or ([ko] + team).any(func(g): return is_instance_valid(g) and g.provoked):
			open_fire()   # he has answered
		elif !_talked and d < TALK_RANGE:
			_parley()
		elif !_talked and _waited > PARLEY_PATIENCE or d > SPAWN_MAX + 12.0:
			open_fire()
		elif !_talked and _waited % 6 == 0:   # he has moved: after him
			_walk_up(p.global_position)
		return
	if !_talked and d < 25.0:
		_talked = true
		_say(["a4_last_night.02", "a4_last_night.03", "a4_last_night.04"])
	if !_hurt_said and ko.health.value_current < ko.health.value_max / 3.0:
		_hurt_said = true
		_say(["a4_last_night.05"])


## Ko's terms, and what Zhen has to say about bands.
func _parley() -> void:
	_talked = true
	var p := StoryKit.player(get_tree())
	_light_on(ko, 1.2)
	for g in [ko] + team:
		if is_instance_valid(g):
			g.stop()
			StoryKit.turn(g, p.global_position)
	await _say_wait(["a4_last_night.02", "a4_last_night.03"])
	if !parley:
		return
	if flag("a3_blue_band"):
		var pick := await _choose("Commander Ko", "He holds out a hand, as if for a parcel. There is a blue band on his wrist. There is one on every wrist behind him.",
				["Hold up A-Ming's band: \"How long have you been wearing that, Commander?\"", "Say nothing."])
		if !parley:
			return
		if pick == 0:
			await _say_wait(["a4_ko.zhen_1", 0.4, "a4_ko.01", "a4_ko.zhen_2", 1.4])
			if !parley:
				return
			if flag("a2_evidence_3"):
				await _say_wait(["a4_ko.zhen_3", 1.4, "a4_ko.03", 1.0, "a4_ko.victor_1", 0.8, "a4_ko.04", 2.2, "a4_ko.05", 1.4, "a4_ko.06"])
				if parley:
					_stand_aside()
				return
			await _say_wait(["a4_ko.02"])   # a band proves nothing; Penglai's own schedule would
			if parley:
				open_fire()
			return
	await _say_wait(["a4_last_night.04"])
	if parley:
		open_fire()


## No more words.
func open_fire() -> void:
	if !parley:
		return
	parley = false
	if is_instance_valid(box):
		box.dialogue.end()
	if is_instance_valid(sequence) and !(spoken.size() > 0 and spoken[-1] == "a4_last_night.04"):
		sequence.stop()
	var p := StoryKit.player(get_tree())
	for g in [ko] + team:
		if is_instance_valid(g) and !g.is_dead:
			g.hold_fire = false
			g.provoked = true
			g.alert_to(p.global_position, p)


## A little light on who speaks, from the side Zhen stands on: against the headlights one saw a shape.
func _light_on(who: Node3D, energy: float) -> void:
	var p := StoryKit.player(get_tree())
	if who == null or p == null:
		return
	var o := OmniLight3D.new()
	o.light_color = Color(1.0, 0.93, 0.80)
	o.light_energy = energy
	o.omni_range = 6.0
	o.omni_attenuation = 1.2
	who.add_child(o)
	o.global_position = who.global_position + (p.global_position - who.global_position).normalized() * 1.9 + Vector3(0, 2.2, 0)


## The rifles go down. Seven days, and six: they have somewhere to be.
func _stand_aside() -> void:
	parley = false
	var m := mm()
	m.set_flag("a4_ko_left", true)
	m.set_flag("a4_ko_down", true)
	var men := [ko] + team
	await _say_wait(["a4_ko.07"])
	var p := StoryKit.player(get_tree())
	if state != "strike" or p == null or !is_instance_valid(vehicle):
		return
	var map := (_scene as Node3D).get_world_3d().navigation_map
	var dir := (vehicle.global_position - p.global_position) * Vector3(1, 0, 1)
	var away := NavigationServer3D.map_get_closest_point(map, vehicle.global_position + dir.normalized() * 45.0)
	for g in men:
		if is_instance_valid(g) and !g.is_dead:
			g.post = away
			g.move_to(away)
	_gone(men, away)
	team.clear()
	ko = null
	_victor_comes("They walk past the car without looking into it. Its rear door opens, and Victor Tsai steps out, alone.")


## Whoever has walked off is gone once he is out of sight, or far enough.
func _gone(men: Array, away: Vector3) -> void:
	for k in 60:
		await get_tree().create_timer(1.0).timeout
		var p := StoryKit.player(get_tree())
		var left := 0
		for g in men:
			if !is_instance_valid(g):
				continue
			if g.is_dead:
				continue
			if p == null or k > 40 or g.global_position.distance_to(away) < 3.0 or g.global_position.distance_to(p.global_position) > 55.0:
				g.queue_free()
			else:
				left += 1
		if left == 0:
			return


func _ko_died() -> void:
	if state != "strike":
		return
	if is_instance_valid(sequence) and spoken.size() > 0 and String(spoken[-1]).begins_with("a4_last_night.0") and spoken[-1] != "a4_last_night.03":
		sequence.stop()   # a dead man's words stop with him
	parley = false
	mm().set_flag("a4_ko_down", true)
	for g in team:   # "Enough."
		if is_instance_valid(g) and !g.is_dead:
			g.hold_fire = true
			g.provoked = false   # (a guard once provoked never stood down: they went on shooting while Victor talked)
			g.stand_down()
	_victor_comes("Commander Ko is down. The SUV's rear door opens, and Victor Tsai steps out, alone, his hands open. His men lower their rifles.")


func _victor_comes(seen: String) -> void:
	state = "victor"
	_offering = false
	var p := StoryKit.player(get_tree()) as Node3D
	var at : Vector3 = vehicle.global_position + vehicle.global_transform.basis.z * -3.4 if is_instance_valid(vehicle) else p.global_position + Vector3(10, 0, 0)   # before its lamps
	var map := p.get_world_3d().navigation_map
	at = NavigationServer3D.map_get_closest_point(map, at)
	victor = StoryKit.npc(_scene, "VictorTsai", "Victor Tsai", &"victor_room", at, &"character.victor")
	BlueLine.wear(victor)   # he took it first: he believed in it
	_light_on(victor, 1.0)
	StoryKit.face(victor, p.global_position)
	var ot := ObjectiveTarget.new()
	ot.target_id = &"a4_victor"
	victor.add_child(ot)
	StoryKit.hint(get_tree(), seen)


## Victor waits by the SUV; Zhen close: his offer and the choice.
func _victor_watch() -> void:
	if _counted and left_to_him > 0:   # (not while a fate is being carried out: 0 then)
		left_to_him -= 1
		if left_to_him == 25:
			StoryKit.hint(get_tree(), "Victor looks at his watch.")
		if left_to_him == 0:
			_victor_turns()
			return
	if _offering or !is_instance_valid(victor):
		return
	var p := StoryKit.player(get_tree()) as Node3D
	if p and p.global_position.distance_to(victor.global_position) < VICTOR_RANGE:
		offer()


## Victor's offer (.06) and Zhen's choice; then his fate.
func offer() -> void:
	if _offering or state != "victor":
		return
	_offering = true
	StoryKit.face(victor, StoryKit.player(get_tree()).global_position)
	if !_counted:
		var lin := ["a4_victor.lin_car", "a4_victor.lin_car_2"] if flag("a2_lin_given") else ["a4_victor.lin_phone", "a4_victor.lin_phone_2"]
		await _say_wait(["a4_last_night.06", 0.5, "a4_victor.01", "a4_victor.zhen_1", "a4_victor.02", 1.0, lin[0], 1.6, "a4_victor.03", 0.8, lin[1], 1.2, "a4_victor.04", 1.6,
				"a4_victor.05", 1.0, "a4_victor.06"])
		if state != "victor":
			return
		_counted = true
		left_to_him = TURN_AFTER
	else:
		await _say_wait(["a4_victor.06"])
	if state != "victor":
		return
	var options := VICTOR_CHOICES.duplicate()
	var have := evidence_count()
	options[3] = "%s (%d of 3)" % [options[3], have]
	var pick := await _choose("Victor Tsai", "\"Your blood for a guaranteed cabin. You, and one person of your choice.\"", options)
	if state != "victor" or !is_instance_valid(victor):
		return
	var had := left_to_him
	left_to_him = 0
	match pick:
		0:
			await _deal()
		1:
			_kill()
		2:
			await _leave()
		3:
			if have < EVIDENCE.size() or _port_authority_hostile():
				_say(["a4_last_night.proof"])
				StoryKit.hint(get_tree(), "Colonel Ho needs the evidence (%d of 3), and a Port Authority that will listen." % have)
				_offering = false
				left_to_him = maxi(had, 20)
				return
			await _arrest()
		_:
			_say(["a4_last_night.wait"])
			_offering = false
			left_to_him = maxi(had, 20)
			return
	_victor_done()


func evidence_count() -> int:
	var n := 0
	for f in EVIDENCE:
		if flag(f):
			n += 1
	return n


func _port_authority_hostile() -> bool:
	var fa := get_node_or_null(^"/root/Factions")
	return fa != null and fa.is_hostile(&"port_authority")


func _deal() -> void:
	mm().set_flag("a4_victor_deal", true)
	await _say_wait(["a4_last_night.deal"])
	StoryKit.hint(get_tree(), "In the back of the SUV a medic runs one line from Zhen's arm into Victor's, and fills a cooler besides. Then an envelope: a cabin, guaranteed. The SUV drives off.")
	for n in [victor, vehicle]:
		if is_instance_valid(n):
			n.queue_free()
	for g in team:
		if is_instance_valid(g) and !g.is_dead:
			g.queue_free()


func _kill() -> void:
	mm().set_flag("a4_victor_killed", true)
	_take_orders()
	victor.story_npc = false
	victor.protected = false
	victor.damageable.apply_damage(DamageInfo.new(100000.0, DamageInfo.Type.BULLET))
	StoryKit.hint(get_tree(), "One shot. Victor Tsai goes down in his own headlights. In his jacket: his own orders, signed. Evidence 4.")


func _leave() -> void:
	mm().set_flag("a4_victor_left", true)
	_take_orders()
	StoryKit.hint(get_tree(), "Zhen takes the keys, the rifles and the papers in Victor's jacket (his own orders: evidence 4), and walks away. The SUV's headlights stay on.")
	await _say_wait(["a4_last_night.left"])
	var pop := PopulationManager.find(get_tree())
	if pop and is_instance_valid(victor):
		var map := victor.get_world_3d().navigation_map
		for k in LEFT_WAVE:
			var a := float(k) * TAU / LEFT_WAVE
			var q : Vector3 = victor.global_position + Vector3(cos(a), 0, sin(a)) * 22.0
			var inf := pop.spawn_at(NavigationServer3D.map_get_closest_point(map, q))
			if inf:
				inf.perception.notice_hit(victor.global_position)
				left_infected.append(inf)
	if is_instance_valid(victor):
		victor.protected = false
		victor.story_npc = false
	var ns := get_node_or_null(^"/root/NoiseSystem")
	if ns and is_instance_valid(victor):
		ns.emit_noise(victor.global_position, 60.0, 1.0, NoiseEvent.Type.SCREAM, victor)


func _arrest() -> void:
	mm().set_flag("a4_victor_arrested", true)
	_take_orders()
	await _say_wait(["a4_last_night.arrest"])
	if StoryKit.take(get_tree(), &"suppressant", 1) > 0:
		StoryKit.hint(get_tree(), "One of your doses goes into Victor's arm: he is to live to answer for it. Then the Port Authority's channel. Colonel Ho answers himself.")
	else:
		StoryKit.hint(get_tree(), "Zhen ties Victor's hands and calls the Port Authority. Ho's medic will bring a dose: he is to live to answer for it. Colonel Ho answers himself.")
	await _say_wait(["a4_last_night.arrest_ho"])
	StoryKit.hint(get_tree(), "By morning Ho's men have him, and the evidence with him: all four pieces.")


## Nobody chose. He breaks off in the middle of a sentence, as A-Ming did.
func _victor_turns() -> void:
	state = "turning"
	add_to_group(&"story_sequence")   # nobody has anything to remark
	if is_instance_valid(box):
		box.dialogue.end()
	var scene := _scene
	StoryKit.face(victor, StoryKit.player(get_tree()).global_position)
	await _say_wait(["a4_victor.07"])
	if _scene != scene or !is_instance_valid(victor):
		return
	var lies := await Turning.fall(victor)
	if lies.is_empty() or _scene != scene:
		return
	await StoryKit.wait(get_tree(), 2.6)
	if _scene != scene:
		return
	if is_instance_valid(victor):
		victor.queue_free()
	victor = null
	mm().set_flag("a4_victor_turned", true)
	turned = Turning.rise(scene, "VictorTurned", &"character.infected_victor", lies[0], lies[1], 1.5)
	_light_on(turned, 0.8)
	while _scene == scene and is_instance_valid(turned) and !turned.is_dead:
		var p := StoryKit.player(get_tree())
		if p and p.global_position.distance_to(turned.global_position) > TURNED_LEAVE:
			break
		await get_tree().create_timer(0.4).timeout
	if _scene != scene:
		return
	_take_orders()
	if is_in_group(&"story_sequence"):
		remove_from_group(&"story_sequence")
	StoryKit.hint(get_tree(), "In the car: his briefcase, his own orders, signed. Evidence 4. The headlights stay on.")
	_victor_done()


func _take_orders() -> void:
	mm().set_flag("a4_evidence_4", true)
	Broadcast.begin(get_tree())   # WP-089 stage 3: all four pieces: to DJ Lulu


func _victor_done() -> void:
	var m := mm()
	m.set_flag("a4_victor_done", true)
	m.set_flag("a4_last_night_done", true)
	state = "done"
	_offering = false


func _say_wait(steps: Array) -> void:
	var life := _life
	_say(steps)
	await sequence.finished
	if life != _life:
		await _never


#region The call
func _can_call() -> bool:
	var p := StoryKit.player(get_tree()) as Node3D
	if flag("a4_mum_called") or p == null or _scene == null or p.has_meta(&"in_vehicle") or DialogueBox.current(get_tree()) != null \
			or get_tree().get_first_node_in_group(&"story_sequence") != null:
		return false
	for inf in EntityRegistry.get_entities(&"infected"):
		if inf is Node3D and is_instance_valid(inf) and !bool(inf.get("is_dead")) and (inf as Node3D).global_position.distance_to(p.global_position) < CALL_CLEAR:
			return false
	return true


## The phone rings, once in two weeks. "Are you sick?"
func call_home() -> void:
	calling = true
	_call_id += 1
	var id := _call_id
	var ring := _tone(RING)
	StoryKit.hint(get_tree(), "Your phone is ringing. It has not done that for two weeks.")
	await StoryKit.wait(get_tree(), 4.2)
	if is_instance_valid(ring):
		ring.queue_free()
	if id != _call_id:
		return
	await _say_wait(["phone_la.01", 0.8, "phone_la.zhen_1", 0.8, "phone_la.02", "phone_la.zhen_2", 0.5, "phone_la.03"])
	var pick := -1
	while id == _call_id and pick < 0:
		pick = await _choose("Mom", "Zhen-wen. Are you sick?", ["Tell her: \"I was bitten, Mom. The first night.\"", "\"No, Mom. I'm fine.\""])
		if pick < 0:
			await get_tree().create_timer(0.8).timeout
	if id != _call_id:
		return
	await _say_wait(["phone_la.zhen_tell", 1.8, "phone_la.04"] if pick == 0 else ["phone_la.zhen_lie", 1.4, "phone_la.05"])
	if id != _call_id:
		return
	await _say_wait([1.4, "phone_la.06"])
	if id != _call_id:
		return
	if pick == 0:
		mm().set_flag("a4_mum_told", true)
	else:
		mm().set_flag("a4_mum_lied", true)
	mm().set_flag("a4_mum_called", true)
	calling = false
	var cut := _tone(LINE_CUT)
	StoryKit.hint(get_tree(), "The line is gone.")
	await StoryKit.wait(get_tree(), 3.0)
	if is_instance_valid(cut):
		cut.queue_free()


func _tone(path: String) -> AudioStreamPlayer:
	var a := AudioStreamPlayer.new()
	a.bus = VoiceLibrary.bus()
	a.stream = load(path)
	a.volume_db = -6.0
	add_child(a)
	a.play()
	return a
#endregion


## Offers [param options]; the index picked, or -1 if the box closed without one.
func _choose(speaker: String, question: String, options: Array) -> int:
	var d := DialogueDefinition.new()
	d.id = &"victor_offer"
	d.speaker = speaker
	var n := DialogueNode.new()
	n.id = &"start"
	n.text = question
	for i in options.size():
		var ch := DialogueChoice.new()
		ch.text = options[i]
		ch.next = StringName("o%d" % i)
		n.choices.append(ch)
		var e := DialogueNode.new()
		e.id = StringName("o%d" % i)
		d.nodes.append(e)
	d.nodes.append(n)
	box = DialogueBox.open(d, self, null)
	var picked := [-1]
	var life := _life
	box.dialogue.node_entered.connect(func(x: DialogueNode):
		if x.id != &"start":
			picked[0] = int(String(x.id).substr(1))
			box.dialogue.end.call_deferred())
	await box.closed
	if life != _life:
		await _never
	box = null
	return picked[0]


func _say(steps: Array) -> void:
	var sp := {&"zhen": StoryKit.player(get_tree())}
	if is_instance_valid(ko):
		sp[&"ko_room"] = ko
	if is_instance_valid(vehicle):   # from inside it: Victor before he gets out, Dr. Lin if Zhen gave her up
		sp[&"victor_room"] = vehicle
		sp[&"dr_lin_room"] = vehicle
	if is_instance_valid(victor):
		sp[&"victor_room"] = victor
	sequence = StorySequence.play(self, steps, sp)
	sequence.line_started.connect(func(id: String): spoken.append(id))


## Tests and a new game: forget the strike (its nodes go with their scene).
func reset() -> void:
	state = ""
	ko = null
	victor = null
	vehicle = null
	box = null
	left_infected.clear()
	turned = null
	if is_in_group(&"story_sequence"):
		remove_from_group(&"story_sequence")
	_offering = false
	parley = false
	calling = false
	_call_id += 1
	_counted = false
	left_to_him = 0
	_held = 0
	team.clear()
	spoken.clear()
	_scene = null
