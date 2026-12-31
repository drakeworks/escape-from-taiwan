class_name SideVote
extends SideStory
## WP-215: Vote for Number Three (story pack, side_vote). His posters have hung in Lane A since the first day. Now Mr. Hung comes himself, with a sash and a
## megaphone, bowing to every closed door. He belongs to no party, and nobody asks.
## - The streetlamp has been broken since before Zhen moved in: a battery, some tape; number three holds the ladder. It lights the lane from the shop to the
##   front door, and the dead do not like it.
## - The election, in the lobby that evening: a tissue box with a slit. Number three (side_vote_three), or, written in, Uncle Kao (side_vote_kao), who
##   was not even standing.
## - Afterwards the lamp burns every night, the sash is Uncle Kao's or Mr. Hung's, and at eight each morning the lane is reported on.

const G := XinyiSouthBuilder.GROUND
const POSTERS := [[Vector3(-34.16, G + 1.65, 171.6), -PI * 0.5], [Vector3(-45.84, G + 1.70, 168.4), PI * 0.5], [Vector3(-45.84, G + 1.62, 182.6), PI * 0.5], [Vector3(-43.84, G + 1.75, 137.2), PI * 0.5],
	[Vector3(-43.84, G + 1.70, 136.6), PI * 0.5]]
const LAMP := Vector3(-42.95, G, 130.0)               # XinyiSouthDressing's dead one
const ROUND := [Vector3(-40.6, G, 158.0), Vector3(-40.6, G, 146.0), Vector3(-39.4, G, 134.0), Vector3(-40.6, G, 122.0), Vector3(-39.6, G, 140.0)]
const BY_THE_LAMP := Vector3(-41.6, G, 131.3)
const BOX := Vector3(-31.25, G, 164.1)                 # the crate it stands on, in the lobby
const HUNG_AT := Vector3(-32.6, G, 164.6)
const STANDS := {&"ah_hui": Vector3(-32.9, G, 163.0), &"maya": Vector3(-32.6, G, 160.7), &"jun": Vector3(-31.9, G, 159.6), &"dr_lin_room": Vector3(-33.0, G, 161.8)}
const ZONE := &"xs_lane_a_north"
const MARKED := 60.0

var hung : Survivor
var ladder : Node3D
var light : SpotLight3D
var plate : MeshInstance3D
var _plate_mat : StandardMaterial3D
var _sash : Node3D
var _state := -1
var _leg := 0
var _call := 0.0
var _said_day := -1


func _init() -> void:
	id = &"side_vote"


func _hour() -> float:
	return RadioSchedule.hour(get_tree())


func _day() -> int:
	return int(Household.state().get("day", 0))


func by_day() -> bool:
	return _hour() >= 8.0 and _hour() < 17.5


func evening() -> bool:
	return _hour() >= 18.0 and _hour() < 23.0


func open_() -> bool:
	return flag("a3_done") and !flag("a4_last_night_started") and !(flag("a2_kitchen_shut") and !flag("a2_kitchen_open"))


func can_start() -> bool:
	return open_() and by_day() and hung != null and is_instance_valid(hung) and player() != null and player().global_position.distance_to(hung.global_position) < 30.0


#region Who is where
func sync() -> void:
	if region == null or _playing or GameMode.is_free_roam() or scenes.house() == null:
		return
	for k in POSTERS.size():
		show_if(StringName("poster_%d" % k), true, "poster_three", POSTERS[k][0], POSTERS[k][1])
	var met := flag("side_vote_met")
	var lamp := flag("side_vote_lamp")
	var done := flag("side_vote_done")
	mark(&"side_vote_lane", ROUND[1] + Vector3(0, 1.4, 0))
	mark(&"side_vote_lamp", LAMP + Vector3(0.3, 1.2, 0))
	mark(&"side_vote_box", BOX + Vector3(0, 1.2, 0))
	show_if(&"fuses", flag("a3_done"), "lamp_box", LAMP + Vector3(-0.92, 1.30, 0), PI * 0.5)
	offer(&"mend", met and !lamp, LAMP + Vector3(0.24, 0.42, 0), "Mend the streetlamp (a battery, duct tape)", &"side_vote_lamp", _mend, "", Vector3(0.45, 0.6, 0.6))
	show_if(&"ladder", met and !lamp, "ladder", LAMP + Vector3(0.62, 0, 0.10), PI * 0.5)
	_shine(lamp)
	show_if(&"crate", lamp and !done, "crate_seat", BOX, 0.1)
	show_if(&"crate_2", lamp and !done, "crate_seat", BOX + Vector3(0, 0.30, 0), 0.02)
	show_if(&"ballot", lamp and !done, "ballot_box", BOX + Vector3(0, 0.60, 0), 0.0)
	offer(&"vote", lamp and !done and evening() and hung != null, BOX + Vector3(0, 0.66, 0), "Vote", &"side_vote_box", _vote, "", Vector3(0.6, 0.5, 0.5))
	_he(met, lamp, done)
	_the_sash()


## By day in the lane; in the evening by the box; when it is over, each morning.
func _he(_met: bool, lamp: bool, done: bool) -> void:
	var want := Vector3.INF
	if open_() and !done:
		if lamp and evening():
			want = HUNG_AT
		elif by_day() and !lamp:
			want = BY_THE_LAMP if _met else ROUND[_leg % ROUND.size()]
	elif done and !flag("a4_last_night_started") and _hour() >= 7.8 and _hour() < 9.0:
		want = ROUND[_leg % ROUND.size()]
	if want == Vector3.INF:
		if hung and is_instance_valid(hung) and (StorySequence.fast or player() == null or player().global_position.distance_to(hung.global_position) > 22.0):
			hung.queue_free()
			hung = null
		return
	if hung == null or !is_instance_valid(hung):
		hung = StoryKit.npc(region, "MrHung", "Mr. Hung", &"mr_hung", want, &"character.hung")
		var hand : Node3D = hung.humanoid.visual.socket(&"hand_r") if hung.humanoid and hung.humanoid.visual else null
		if hand:
			var m := StreetKit.single("megaphone", Color.WHITE, -0.3)
			hand.add_child(m)
			m.position = Vector3(0.0, 0.10, 0.03)
			m.rotation = Vector3(-PI * 0.5, 0, 0)
	elif want == HUNG_AT and hung.global_position.distance_to(want) > 6.0:
		hung.global_position = want
		StoryKit.face.call_deferred(hung, BOX)


## Uncle Kao wears it, once he has won.
func _the_sash() -> void:
	if !flag("side_vote_kao") or (_sash and is_instance_valid(_sash)):
		return
	_sash = SideVote.sash_on(scenes.who(&"uncle_kao"))


static func sash_on(who: Survivor) -> Node3D:
	return sash(who.humanoid.visual) if who and who.humanoid and who.humanoid.visual else null


static func sash(v: Node3D) -> Node3D:
	var sk := v.find_children("*", "Skeleton3D", true, false)
	if sk.is_empty():
		return null
	var s := sk[0] as Skeleton3D
	for b in ["Torso", "Chest", "Spine2", "Spine1", "Abdomen"]:
		var i := s.find_bone(b)
		if i < 0:
			continue
		var on := BoneFollow.attach(s, b, "Sash")
		var n := StreetKit.single("sash_three", Color.WHITE, -0.3)
		on.add_child(n)
		var rest := s.get_bone_global_rest(i)
		n.transform = rest.affine_inverse() * Transform3D(Basis.IDENTITY.scaled(Vector3(1.02, 1.0, 1.06)), Vector3(rest.origin.x, rest.origin.y + 0.06, rest.origin.z))
		return on
	return null


## The lamp: its plate and its pool of light, as the others have (XinyiSouthDressing).
func _shine(on: bool) -> void:
	if on and (light == null or !is_instance_valid(light)):
		var head := LAMP + Vector3(0, 5.0 + 0.36, 0) + Vector3.RIGHT * XinyiSouthStreetKit.LAMP_REACH
		light = SpotLight3D.new()
		light.rotation = Vector3(-PI * 0.5, 0, 0)
		light.light_color = Color(1.0, 0.86, 0.62)   # (the old yellow kind)
		light.spot_range = 22.0
		light.spot_angle = 74.0
		light.spot_attenuation = 0.6
		light.shadow_enabled = false
		region.add_child(light)
		light.global_position = head - Vector3(0, 0.2, 0)
		plate = MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(0.44, 0.012, 0.15)
		_plate_mat = StandardMaterial3D.new()
		_plate_mat.albedo_color = Color(1.0, 0.92, 0.75)
		_plate_mat.emission_enabled = true
		_plate_mat.emission = Color(1.0, 0.84, 0.58)
		b.material = _plate_mat
		plate.mesh = b
		region.add_child(plate)
		plate.global_position = head - Vector3(0, 0.045, 0)
	var n := 0.0
	var env := get_tree().get_first_node_in_group(&"t101_lighting")
	if env:
		n = float(env.get("lamps"))
	if light and is_instance_valid(light):
		light.light_energy = 13.0 * n
		_plate_mat.emission_energy_multiplier = 4.5 * n
	var pop := PopulationManager.find(get_tree())
	var zone = pop.zone(ZONE) if pop else null
	if zone and on:
		zone.enabled = n < 0.5   # (the dead do not like it)
#endregion


func tick(dt: float) -> void:
	if player() == null or _playing:
		return
	_call -= dt
	var state := int(by_day()) + 2 * int(evening()) + 4 * int(_hour() >= 7.8 and _hour() < 9.0) + 8 * int(open_()) + 16 * int(hung != null) + 32 * int(_hour() * 6.0)
	if state != _state:
		_state = state
		sync()
	if hung == null or !is_instance_valid(hung):
		return
	var p := player().global_position
	var d := p.distance_to(hung.global_position)
	if !flag("side_vote_met"):
		if open_() and by_day():
			if d < 4.5:
				_number_three()
			elif d < 34.0 and _call <= 0.0:
				_call = 26.0
				_please()
			_goes_round()
	elif flag("side_vote_done") and _hour() >= 7.8 and _hour() < 9.0:
		if d < 26.0 and _said_day != _day() and _hour() >= 8.0:
			_said_day = _day()
			_reports()
		_goes_round()


## From door to door.
func _goes_round() -> void:
	if !hung.is_moving:
		_leg += 1
		hung.walk_to(ROUND[_leg % ROUND.size()])


#region What happens
func _please() -> void:
	StoryKit.pose(hung, &"show")
	await say(["side_vote.01"], {&"mr_hung_mega": hung})
	if hung and is_instance_valid(hung):
		StoryKit.pose(hung, &"")


func _number_three() -> void:
	_playing = true
	if !mm().is_active(id) and !over():
		(get_parent() as SideStories).start(id)
	hung.stop()
	StoryKit.turn(hung, player().global_position)
	var ok := await say(["side_vote.02", "side_vote.03", 0.8, "side_vote.04", "side_vote.05", "side_vote.06"], {&"mr_hung": hung})
	_playing = false
	if ok:
		put("side_vote_met")
		hung.walk_to(BY_THE_LAMP)
	ask_sync()


func _mend(_pic) -> void:
	if _playing:
		return
	if StoryKit.count(get_tree(), &"batteries") < 1 or StoryKit.count(get_tree(), &"duct_tape") < 1:
		hint("The fuse is black, and one wire is off. A battery to start it, and duct tape.")
		return
	StoryKit.take(get_tree(), &"batteries", 1)
	StoryKit.take(get_tree(), &"duct_tape", 1)
	_playing = true
	await dark(func():
		TimeSkip.skip(get_tree(), 0.5)
		if hung == null or !is_instance_valid(hung):
			hung = StoryKit.npc(region, "MrHung", "Mr. Hung", &"mr_hung", BY_THE_LAMP, &"character.hung")
		hung.global_position = BY_THE_LAMP
		StoryKit.face(hung, LAMP)
		player().global_position = LAMP + Vector3(1.9, 1.0, -1.4)
		var to := BY_THE_LAMP - player().global_position
		player().global_rotation.y = atan2(-to.x, -to.z)
		_shine(true)
		light.light_energy = 13.0
		_plate_mat.emission_energy_multiplier = 4.5
		await StoryKit.wait(get_tree(), 0.6), 1.0, 1.4)
	await say(["side_vote.07"], {&"mr_hung_mega": hung})
	await say(["side_vote.08"], {})
	_playing = false
	put("side_vote_lamp")
	hint("The election is this evening, in the lobby.")
	ask_sync()


## Everybody who lives in the house comes down.
func _vote(_pic) -> void:
	if _playing:
		return
	_playing = true
	var was := {}
	var kao := scenes.who(&"uncle_kao")
	await dark(func():
		for v : StringName in STANDS:
			var n := scenes.who(v)
			if n and n.protected and n.mode != &"Follow" and scenes.house() and n.global_position.distance_to(scenes.house().flat_point(6.0, 5.0)) < 16.0:
				was[n] = n.global_transform
				n.global_position = STANDS[v]
				StoryKit.face(n, BOX)
		StoryKit.face(hung, BOX)
		player().global_position = BOX + Vector3(-1.5, 1.0, -1.5)
		var to := BOX - player().global_position
		player().global_rotation.y = atan2(-to.x, -to.z)
		await StoryKit.wait(get_tree(), 0.8), 1.0, 1.4)
	var said := ""
	while said == "" and is_inside_tree():
		said = await choose("The ballot", "A slip of paper, and a pencil on a string.", [["three", "Number three."], ["kao", "Write in: Uncle Kao."]])
	SideStory.sound(region, "res://assets/Audio/Story/notes_count.ogg", BOX + Vector3(0, 0.6, 0), 1.5, -10.0)
	put("side_vote_" + said)
	var who := {&"mr_hung": hung, &"uncle_kao": kao}
	await StoryKit.wait(get_tree(), 1.2)
	if said == "three":
		await say(["side_vote.09", "side_vote.10", 2.0, "side_vote.11"], who)
	else:
		_the_sash()
		await say(["side_vote.12", "side_vote.13"], who)
	await dark(func():
		for n in was:
			if is_instance_valid(n):
				n.global_transform = was[n]
		_playing = false
		put("side_vote_done")
		sync()
		await StoryKit.wait(get_tree(), 0.4), 1.0, 1.4)


## At eight: and who is about within sixty metres is on the map till noon.
func _reports() -> void:
	StoryKit.pose(hung, &"show")
	await say(["side_vote.14" if flag("side_vote_three") else "side_vote.15"], {&"mr_hung": hung, &"mr_hung_mega": hung})
	if hung and is_instance_valid(hung):
		StoryKit.pose(hung, &"")
	put("side_vote_report", hours())


## The infected near the lane that his round has shown: for the map ([SideVote] asks; till noon).
static func reported(tree: SceneTree) -> Array:
	var m := tree.root.get_node_or_null(^"MissionManager")
	if m == null or !m.get_flag("side_vote_report", false) or RadioSchedule.hour(tree) >= 12.0 or RadioSchedule.hour(tree) < 7.8 or SideStories.hours(m) - float(m.get_flag("side_vote_report", 0.0)) > 5.0:
		return []
	return EntityRegistry.get_entities(&"infected").filter(func(i): return is_instance_valid(i) and i.is_inside_tree() and !i.is_dead and i.global_position.distance_to(Vector3(-40.0, i.global_position.y, 150.0)) < MARKED)
#endregion
