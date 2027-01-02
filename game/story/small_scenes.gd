class_name SmallScenes
extends Node
## WP-213: the short scenes between the big ones, those of Taipei: who sees the bite and what they do about it, Uncle Kao's stool, what is said
## at home. Added by TaipeiRegion in story mode beside the act directors.
##
## Each scene is a row of [member scenes]: when it may start, and what is played. Twice a second, when nobody is speaking and no big scene is on, the
## first one that fits starts; when it has been heard to its end its flag is set. Walked away from (or cut short by a big scene) it is played again
## another time.
##   id        its name, for tests and logs
##   done      the flag it sets (it never starts once that is set)
##   after     flags that must be set; "a|b": either
##   without   flags that must not be
##   near      [voice character, metres]: Zhen is this close to them
##   who       the others who must be there, within 9 m of Zhen (their voice characters)
##   home      true: Zhen is in the flat; "lobby": in the hall downstairs
##   up        true: Uncle Kao has to be up in the flat for it: he comes up when nobody sees it, and goes down again
##   when      a Callable that must say true
##   wait      seconds since its flags were first seen set
##   back      true: Zhen has been out of the house since then
##   funny     true: not within a day of something sad (the pack's rule 5)
##   steps     a Callable that returns the StorySequence's steps
##   then      a Callable run when it has been heard
##   leash     metres from where it began before it stops (0: never)
##   mission   this mission is in the journal, not over
##   talk      true: a talk at home (WP-215): sixty quiet seconds, one a visit, nobody hungry; Uncle Kao comes up for his now and then
##   aside     true: one of the small local things: not more than one in five minutes
## The flags are the only thing saved. The things that go with them: [HomeThings].

const GAP := 5.0                       # seconds of quiet before one begins
const LEASH := 13.0
const FUNNY_AFTER := 24.0              # game hours after something sad
const TALK_QUIET := 60.0
const ASIDE_GAP := 300.0
const KAO_UP := Vector3(2.62, 0.0, 5.62)       # flat_point (u, v): by the kitchen's table
const KAO_DOWN := Vector3(-31.6, SafehouseInterior.GROUND, 162.2)
const TABLE := Vector2(1.72, 4.8)

## The QA runner turns this off; tests call tick() themselves.
static var auto_run := true

var region : Node3D
var region_id := &"taipei"
var stories : SideStories
var scenes : Array[Dictionary] = []
## What was played, in order (tests).
var played : Array[StringName] = []
var spoken : Array[String] = []
var current := &""
## A side story has fetched Uncle Kao: he is not moved from here meanwhile.
var hold_kao := false
var sequence : StorySequence
var things : HomeThings
var _seen := {}                        # flag -> the clock when it was first seen set
var _out_since := {}                   # scene id -> Zhen has been out of the house since its flags
var _clock := 0.0
var _quiet := 0.0
var _since := 0.0
var _talked := false                   # this visit
var _visits := 0
var _home_for := 0.0
var _was_home := false
var _aside_at := -1000.0
var _kao_comes := false                # on his way in by the door
var _kao_told := 0.0


func _ready() -> void:
	name = "SmallScenes"
	add_to_group(&"small_scenes")
	add_to_group(TimeSkip.GROUP)
	var m := mm()
	if m:
		m.flag_changed.connect(_on_flag)
	if region_id == &"taipei":
		_scenes()
		things = HomeThings.new()
		things.region = region
		add_child(things)
	stories = SideStories.new()   # (their scenes come after the story's own)
	stories.region = region
	stories.region_id = region_id
	stories.scenes = self
	add_child(stories)
	if region_id == &"taipei":
		HomeTalks.add_to(self)


static func find(tree: SceneTree) -> SmallScenes:
	return tree.get_first_node_in_group(&"small_scenes") as SmallScenes


func mm() -> Node:
	return get_node_or_null(^"/root/MissionManager")


func flag(f: String) -> bool:
	return bool(mm().get_flag(f, false)) if mm() else false


func house() -> Node:
	var xs := region.find_child("XinyiSouth", true, false) if region else null
	return xs.get("safehouse") if xs else null


## The living person with this voice (voice_cast.csv) in the region, or null.
func who(voice: StringName) -> Survivor:
	for s in EntityRegistry.get_entities(&"survivor"):
		var n := s as Survivor
		if n and is_instance_valid(n) and n.is_inside_tree() and !n.is_dead and n.voice_character == voice:
			return n
	return null


func at_home() -> bool:
	var sh := house()
	var p := StoryKit.player(get_tree())
	if sh == null or p == null:
		return false
	return (sh.flat_rect() as Rect2).has_point(Vector2(p.global_position.x, p.global_position.z)) and absf(p.global_position.y - 1.0 - sh.level(SafehouseInterior.STOREY)) < 1.5


func in_lobby() -> bool:
	var p := StoryKit.player(get_tree())
	return p != null and Rect2(SafehouseInterior.X_IN, SafehouseInterior.Z_IN, 9.0, SafehouseInterior.D).has_point(Vector2(p.global_position.x, p.global_position.z)) and p.global_position.y < SafehouseInterior.GROUND + 2.6


func night() -> bool:
	var h := RadioSchedule.hour(get_tree())
	return h >= 20.0 or h < 5.0


func hours() -> float:
	return float(Household.state().get("hours", 0.0))


func _on_flag(f: String, value: Variant) -> void:
	if f in ["a2_jun_gone", "a2_lin_given", "side_order_done"] and bool(value) and CogitoSceneManager.is_inside_tree():
		mm().set_flag("sad_at", hours())


## Something sad was less than a day ago.
func sad() -> bool:
	return flag("sad_at") and hours() - float(mm().get_flag("sad_at", 0.0)) < FUNNY_AFTER


#region What is played
func _scenes() -> void:
	scenes = [
		# --- The bite: who sees it ---
		{"id": &"a1_cup", "done": "a1_cup_seen", "after": ["a1_hui_home"], "without": ["a2_hui_knows", "a1_done"], "near": [&"ah_hui", 4.0], "home": true, "wait": 120.0,
			"steps": func(): return ["a1_cup.01", "a1_cup.02", "a1_cup.03", 0.6, "a1_cup.04", "a1_cup.05"]},
		{"id": &"a1_oil", "done": "a1_oil_seen", "after": ["a1_kao_pills_done", "a1_rage_done"], "without": ["a2_hui_knows", "a1_done"], "home": true, "who": [&"ah_hui"], "up": true,
			"steps": func(): return ["a1_oil.01", "a1_oil.02", "a1_oil.03", 0.8, func(): _look_to(&"uncle_kao"), "a1_oil.04", "a1_oil.05", "a1_oil.06"]},
		{"id": &"a1_sleeve", "done": "a1_sleeve_seen", "after": ["a1_rage_done"], "without": ["a1_done"], "near": [&"uncle_kao", 5.0], "home": "lobby", "when": func(): return !night(), "wait": 20.0,
			"steps": func(): return ["a1_sleeve.01", "a1_sleeve.02", 1.2, "a1_sleeve.03"]},
		# --- Uncle Kao's stool ---
		{"id": &"a1_stool", "done": "a1_stool_seen", "after": ["a1_done"], "near": [&"uncle_kao", 5.0], "home": "lobby", "quiet": 1.0,
			"steps": func(): return ["a1_stool.01", 1.8, "a1_stool.02", "a1_stool.03", 0.8, "a1_stool.04", "a1_stool.05"]},
		{"id": &"a1_stool_new", "done": "a1_stool_new", "after": ["a1_stool_seen"], "without": ["a2_kao_left"], "near": [&"uncle_kao", 6.0], "home": "lobby", "quiet": 0.5, "when": func(): return StoryKit.count(get_tree(), &"red_stool") > 0,
			"steps": func(): return ["a1_stool.06", 1.0, "a1_stool.07"], "then": func(): StoryKit.take(get_tree(), &"red_stool", 1)},
		# --- After the hospital ---
		{"id": &"a2_jun", "done": "a2_jun_told", "after": ["a2_hospital_done", "a2_jun_alive"], "near": [&"jun", 4.0], "home": true,
			"steps": func(): return ["a2_jun.01", "a2_jun.02", 1.0, "a2_jun.03", "a2_jun.04", "a2_jun.05", 1.4, "a2_jun.06"]},
		{"id": &"a2_bowl", "done": "a2_bowl_given", "after": ["a2_jun_told"], "who": [&"ah_hui"], "home": true, "wait": 45.0, "when": func(): return _by_the_table(3.0),
			"steps": func(): return [func(): things.lay_table(true), "a2_bowl.01", "a2_bowl.02", "a2_bowl.03"]},
		{"id": &"a2_kitchen_shut", "done": "a2_kitchen_shut", "after": ["a2_hospital_done", "a2_jun_gone"], "near": [&"maya", 6.5], "home": true, "quiet": 1.5,
			"steps": func(): return ["a2_kitchen.01"], "then": func(): mm().set_flag("a2_kitchen_shut_at", hours())},
		{"id": &"a2_kitchen", "done": "a2_kitchen_open", "after": ["a2_kitchen_shut"], "who": [&"ah_hui", &"maya"], "home": true, "up": true, "when": _day_two, "leash": 0.0,
			"steps": func(): return [func(): things.lay_table(true), "a2_kitchen.02", "a2_kitchen.03", 1.0, "a2_kitchen.04", 2.5, "a2_kitchen.05"],
			"then": func(): mm().set_flag("a2_bowl_given", true)},
		# --- Dr. Lin, after the choice ---
		{"id": &"a2_lin_flat", "done": "a2_lin_settled", "after": ["a2_lin_protect", "a2_lin_home"], "who": [&"ah_hui", &"dr_lin_room"], "home": true, "back": true,
			"steps": func(): return ["a2_lin_flat.01", "a2_lin_flat.02", 1.0, "a2_lin_flat.03"]},
	]


func _look_to(v: StringName) -> void:
	var p := StoryKit.player(get_tree())
	var n := who(v)
	if n and p:
		StoryKit.turn(n, p.global_position)


func _by_the_table(r: float) -> bool:
	var sh := house()
	var p := StoryKit.player(get_tree())
	if sh == null or p == null:
		return false
	var t : Vector3 = sh.flat_point(TABLE.x, TABLE.y)
	return Vector2(p.global_position.x - t.x, p.global_position.z - t.z).length() < r


## The kitchen opens again a day later, or when Zhen has slept.
func _day_two() -> bool:
	return hours() - float(mm().get_flag("a2_kitchen_shut_at", 0.0)) >= 24.0 or flag("a2_kitchen_slept")
#endregion


#region Choosing one
func _process(delta: float) -> void:
	_clock += delta
	_since += delta
	if _since < 0.5:
		return
	if auto_run:
		tick(_since)
	_since = 0.0


## One look round. [param dt]: the seconds since the last.
func tick(dt := 0.5) -> void:
	if region == null or mm() == null or GameMode.is_free_roam():
		return
	for s in scenes:   # when each scene's flags were first all there
		if !_seen.has(s.id) and _flags(s):
			_seen[s.id] = _clock
		if _seen.has(s.id) and !at_home() and !in_lobby():
			_out_since[s.id] = true
	var home := at_home()
	if home:
		_home_for += dt
	elif !in_lobby():
		if _was_home:
			_visits += 1
		_talked = false
		_home_for = 0.0
	_was_home = home or (_was_home and in_lobby())
	if stories:
		stories.tick(dt)
	if current != &"":
		return
	_kao_place()
	if _busy():
		_quiet = 0.0
		return
	_quiet += dt
	for s in scenes:
		if _ready_to(s):
			_play(s)
			return


func _flags(s: Dictionary) -> bool:
	if flag(s.done):
		return false
	for f : String in s.get("after", []):
		if !Array(f.split("|")).any(func(x): return flag(x)):
			return false
	for f : String in s.get("without", []):
		if flag(f):
			return false
	return true


## Whether [param s] could play but for Uncle Kao, who has to come up for it.
func _fits(s: Dictionary) -> bool:
	if !_seen.has(s.id) or !_flags(s) or _clock - float(_seen[s.id]) < float(s.get("wait", 0.0)):
		return false
	if s.get("back", false) and !_out_since.has(s.id):
		return false
	if s.get("funny", false) and sad():
		return false
	if s.has("mission") and !mm().is_active(s.mission):
		return false
	if s.get("aside", false) and !aside_free():
		return false
	if s.get("talk", false) and (_talked or Array(s.get("who", [])).any(func(v): return SmallScenes.hungry(v)) or (s.get("up", false) and hungry(&"uncle_kao"))):
		return false
	if s.has("when") and !(s.when as Callable).call():
		return false
	return true


## One of the small local things may speak: not more than one in five minutes.
func aside_free() -> bool:
	return _clock - _aside_at >= ASIDE_GAP


func aside_said() -> void:
	_aside_at = _clock


static func hungry(voice: StringName) -> bool:
	return Household.residents().has(voice) and Household.too_hungry(voice)


func _ready_to(s: Dictionary) -> bool:
	if _quiet < float(s.get("quiet", TALK_QUIET if s.get("talk", false) else GAP)) or !_fits(s):
		return false
	var here : Variant = s.get("home", false)
	if (here is bool and here and !at_home()) or (here is String and here == "lobby" and !in_lobby()):
		return false
	var p := StoryKit.player(get_tree())
	if p == null:
		return false
	if s.has("near"):
		var n := who(s.near[0])
		if n == null or n.global_position.distance_to(p.global_position) > float(s.near[1]) or absf(n.global_position.y - p.global_position.y) > 2.0:
			return false
	for v in Array(s.get("who", [])) + ([&"uncle_kao"] if s.get("up", false) else []):
		var n := who(v)
		if n == null or n.global_position.distance_to(p.global_position) > 9.5 or absf(n.global_position.y - p.global_position.y) > 2.0 or n.get("is_moving") == true:
			return false
	return true


## Something is going on: a big scene, a fight, a page or a talk open, somebody speaking.
func busy() -> bool:
	return _busy() or current != &""


func _busy() -> bool:
	var t := get_tree()
	for q in t.get_nodes_in_group(&"story_sequence"):
		if !q.is_queued_for_deletion():
			return true
	if DialogueBox.current(t) != null or t.paused:
		return true
	if big_scene():
		return true
	var p := StoryKit.player(t)
	if p == null or p.has_meta(&"in_vehicle") or p.get("is_dead") == true:
		return true
	var remarks = p.get("remarks")
	if remarks and String(remarks.get("speaking")) != "":
		return true
	for e in EntityRegistry.get_in_radius(&"infected", p.global_position, 14.0):
		if !e.get("is_dead") and e.has_method("current_state") and e.current_state() in [&"Chase", &"Attack"]:
			return true
	return false


## One of the story's big scenes is on, also between its lines.
func big_scene() -> bool:
	var t := get_tree()
	var a1 := t.get_first_node_in_group(&"act1_director")
	if a1 and String(a1.get("stage")) in ["knock", "door", "injection", "dream", "morning", "rage", "rage_after", "raid_wait", "raid", "escape", "end"]:
		return true
	var a2 := t.get_first_node_in_group(&"act2_director")
	if a2 and String(a2.get("stage")) in ["meeting", "night", "raid", "lab_escape", "lin_choice", "lin_home", "lin_radio", "lin_kao"]:
		return true
	if flag("a4_last_night_started") and !flag("a4_last_night_done"):
		return true
	return false


## Voice character -> who has it, of the people within [param r] of [param from]; Zhen too.
func speakers_round(from: Vector3, r: float) -> Dictionary:
	var sp := {&"zhen": StoryKit.player(get_tree())}
	for n in EntityRegistry.get_entities(&"survivor"):
		var v := n as Survivor
		if v and is_instance_valid(v) and v.voice_character != &"" and v.global_position.distance_to(from) < r:
			sp[v.voice_character] = v
	return sp


func _play(s: Dictionary) -> void:
	current = s.id
	var p := StoryKit.player(get_tree())
	var from := p.global_position
	sequence = StorySequence.play(self, (s.steps as Callable).call(), speakers_round(from, 16.0))
	sequence.small = true
	sequence.line_started.connect(func(id: String): spoken.append(id))
	var leash := float(s.get("leash", LEASH))
	var over := [false, false]   # (it is gone by the time one looks: what it says about itself is kept here)
	var q := sequence
	sequence.finished.connect(func():
		over[0] = true
		over[1] = q.cut)
	while is_inside_tree() and !over[0]:
		await get_tree().create_timer(0.25).timeout
		p = StoryKit.player(get_tree())
		if leash > 0.0 and p and is_instance_valid(q) and (p.global_position.distance_to(from) > leash or absf(p.global_position.y - from.y) > 2.4):
			q.stop()
	if !is_inside_tree():
		return
	if !over[1]:
		played.append(s.id)
		if s.get("talk", false):
			_talked = true
		if s.get("aside", false):
			_aside_at = _clock
		mm().set_flag(s.done, true)
		if s.has("then"):
			(s.then as Callable).call()
	current = &""
	_quiet = 0.0
#endregion


#region Uncle Kao, up for his tea
## Up while a scene that wants him there could play, down in the hall otherwise; never while Zhen can see him go.
func _kao_place() -> void:
	if hold_kao:
		return
	var kao := who(&"uncle_kao")
	var sh := house()
	var p := StoryKit.player(get_tree())
	if kao == null or sh == null or p == null or !kao.protected:
		return
	_kao_sits(kao)
	if kao.mode == &"Follow":
		return
	var up : bool = kao.global_position.y > sh.level(SafehouseInterior.STOREY) - 1.0
	var wanted := _kao_comes and _busy()   # (on his way he goes on, whoever says something meanwhile)
	if !_busy():
		for s in scenes:
			wanted = wanted or _wants_up(s)
	var home := at_home()
	var table : Vector3 = sh.flat_point(KAO_UP.x, KAO_UP.z)
	if wanted and home and _kao_comes and kao.global_position.distance_to(table) > 1.0:
		# The way through the door is there a moment after the door is open: asked too early it ends on the stairs. So he is told again, when he
		# has stopped (told in the middle of the doorway he would turn back: a way begins on the mesh behind him).
		if _clock - _kao_told > 2.0 and !kao.is_moving:
			_kao_told = _clock
			var door = sh.doors.get("flat")
			if door and !door.is_open and door.get("is_locked") != true:
				door.open_door(kao)
			kao.walk_to(table)
		return
	if _kao_comes:
		_kao_comes = false
		_squeeze(kao, false)
	if wanted and up and home and kao.global_position.distance_to(table) > 1.4:   # (he stopped half way: on he goes)
		_kao_comes = true
		_kao_told = -10.0
		_squeeze(kao, true)
		return
	if wanted == up and (!up or home or kao.global_position.distance_to(table) < 1.4):
		return
	if wanted:
		if home:   # Zhen is in already: he comes in by the door
			var door = sh.doors.get("flat")
			if door == null or door.get("is_locked") == true:
				return
			kao.global_position = sh.landing_point(SafehouseInterior.STOREY) + Vector3(0.0, 0.1, 0.5)
			if !door.is_open:
				door.open_door(kao)
			kao.walk_to(table)
			_kao_comes = true
			_kao_told = _clock
			_squeeze(kao, true)
		elif p.global_position.distance_to(kao.global_position) > 16.0 and p.global_position.distance_to(sh.flat_point(KAO_UP.x, KAO_UP.z)) > 16.0:
			kao.set_mode(&"Wait")
			kao.global_position = sh.flat_point(KAO_UP.x, KAO_UP.z, 0.1)
			StoryKit.face(kao, sh.flat_point(TABLE.x, TABLE.y))
	elif !home and absf(p.global_position.y - kao.global_position.y) > 5.0 and p.global_position.distance_to(KAO_DOWN) > 6.0:
		kao.set_mode(&"Wait")
		kao.global_position = KAO_DOWN + Vector3(0, 0.1, 0)
		kao.rotation.y = 0.0
		StoryKit.face(kao, KAO_DOWN + Vector3(-3, 0, 0))


## Whoever may be standing in the kitchen's doorway, he squeezes by.
func _squeeze(kao: Node3D, on: bool) -> void:
	var k := kao as Survivor
	k.set_in_the_way(!on)   # (else he keeps a polite metre from them, and never gets through)
	if !on:
		for b in k.get_collision_exceptions():
			k.remove_collision_exception_with(b)
		return
	for n in [StoryKit.player(get_tree())] + EntityRegistry.get_entities(&"survivor"):
		if n is CharacterBody3D and n != k:
			k.add_collision_exception_with(n)


## A scene that has to have him there gets him; for a talk he is up on every other visit, or comes by for his tea while Zhen is in: not while there is
## something to be said to him in the hall.
func _wants_up(s: Dictionary) -> bool:
	if !s.get("up", false) or !_fits(s):
		return false
	if !s.get("talk", false):
		return true
	for x in scenes:
		if x.get("home", false) is String and x.get("near", [&""])[0] == &"uncle_kao" and _fits(x):
			return false
	return _home_for > 35.0 if at_home() else _visits % 2 == 1


## Since the raid he sits, on a crate, facing the door.
func _kao_sits(kao: Survivor) -> void:
	if kao.humanoid == null:
		return
	var sits : bool = flag("a1_done") and kao.mode == &"Wait" and !kao.get("is_moving") and Vector2(kao.global_position.x - KAO_DOWN.x, kao.global_position.z - KAO_DOWN.z).length() < 0.5 \
		and absf(kao.global_position.y - KAO_DOWN.y) < 0.6 and kao.current_state() == &"Wait" and kao.nearest_infected(12.0) == null
	if sits and kao.humanoid.pose == &"":
		StoryKit.face(kao, KAO_DOWN + Vector3(-3, 0, -0.6))
		StoryKit.pose(kao, &"sit")
	elif !sits and kao.humanoid.pose == &"sit":
		StoryKit.pose(kao, &"")


func on_time_skip(h: float, _real: float) -> void:
	if h >= 4.0 and flag("a2_kitchen_shut"):
		mm().set_flag("a2_kitchen_slept", true)
#endregion
