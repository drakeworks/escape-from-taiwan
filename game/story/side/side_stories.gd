class_name SideStories
extends Node
## WP-215: which side story is offered, and when. A child of [SmallScenes], in every region that has any. The story pack's rules:
## - One at a time: none starts within twenty minutes of play of the last one that started ([constant SPACING]); of two that are ready the one that is
##   first in [constant ORDER] goes first. What Zhen finds by himself counts as a start too.
## - None starts while the hospital's clock is running, in a raid, inside the lab, or once the last night has begun. One that is open stays open.
## - A side story does not take the screen from the main one: it is in the journal, where Zhen can choose it. Old Lu's Post is shown when act 2's last
##   evening begins with it still open.

const SPACING := 1200.0
const ORDER : Array[StringName] = [&"side_lu", &"side_screens", &"side_cat", &"side_tofu", &"side_roach", &"side_envelope", &"side_order", &"side_class", &"side_dice", &"side_song",
	&"side_agei", &"side_tickets", &"side_ferry", &"side_table", &"side_vote", &"side_rice"]
## Region -> the scripts of its stories.
const HERE := {&"taipei": ["res://game/story/side/side_lu.gd", "res://game/story/side/side_cat.gd", "res://game/story/side/side_order.gd", "res://game/story/side/local_things.gd",
		"res://game/story/side/side_envelope.gd", "res://game/story/side/side_screens.gd", "res://game/story/side/side_tofu.gd", "res://game/story/side/side_vote.gd", "res://game/story/side/side_roach.gd", "res://game/story/side/side_dice.gd",
		"res://game/story/side/small_jokes.gd", "res://game/story/side/pop_machine.gd"],
	&"new_taipei": ["res://game/story/side/side_class.gd", "res://game/story/side/side_song.gd", "res://game/story/side/pop_machine.gd"],
	&"tamsui": ["res://game/story/side/side_agei.gd", "res://game/story/side/side_tickets.gd", "res://game/story/side/local_north.gd"],
	&"keelung": ["res://game/story/side/side_table.gd", "res://game/story/side/side_ferry.gd", "res://game/story/side/local_north.gd"],
	&"songshan": ["res://game/story/side/side_rice.gd", "res://game/story/side/local_north.gd"]}
const CLOCK := "side_clock"            # seconds of play in story mode
const LAST := "side_last_start"
const HOURS := "side_hours"            # hours of the game's own time, asleep or on the road too, in every region (the household's stand still while he is away)

var region : Node3D
var region_id := &"taipei"
var scenes : SmallScenes
var stories : Array[SideStory] = []
var _clock_since := 0.0


func _ready() -> void:
	name = "SideStories"
	add_to_group(TimeSkip.GROUP)
	for path : String in HERE.get(region_id, []):
		var s := (load(path) as GDScript).new() as SideStory
		s.region = region
		s.scenes = scenes
		add_child(s)
		stories.append(s)
		scenes.scenes.append_array(s.rows())


func mm() -> Node:
	return get_node_or_null(^"/root/MissionManager")


func flag(f: String) -> bool:
	return bool(mm().get_flag(f, false)) if mm() else false


func story(id: StringName) -> SideStory:
	for s in stories:
		if s.id == id:
			return s
	return null


static func hours(m: Node) -> float:
	return float(m.get_flag(HOURS, 0.0)) if m else 0.0


func on_time_skip(h: float, _real := 0.0) -> void:
	var m := mm()
	if m:
		CogitoSceneManager.set_global(m.FLAG_PREFIX + HOURS, hours(m) + h)


static func played(m: Node) -> float:
	return float(m.get_flag(CLOCK, 0.0)) if m else 0.0


## Called by [SmallScenes], twice a second.
func tick(dt: float) -> void:
	var m := mm()
	if m == null or GameMode.is_free_roam():
		return
	_clock_since += dt
	on_time_skip(dt * GameTime.hours_per_second(get_tree()))
	if _clock_since >= 5.0:
		CogitoSceneManager.set_global(m.FLAG_PREFIX + CLOCK, played(m) + _clock_since)   # (no signal: nobody waits for it)
		_clock_since = 0.0
	for s in stories:
		s.tick(dt)
	if !quiet_enough():
		return
	for id in ORDER:
		var s := story(id)
		if s and m.status(id) in [m.Status.AVAILABLE, m.Status.LOCKED] and !s.over() and s.can_start():
			if spaced():
				start(id)
			return   # (the next one waits for this one)


## Twenty minutes since the last one began.
func spaced() -> bool:
	var m := mm()
	return !m.get_flag(LAST, 0.0) or played(m) - float(m.get_flag(LAST, 0.0)) >= SPACING


## Nothing is on that a new story would get in the way of.
func quiet_enough() -> bool:
	if (flag("a2_power_heard") and !flag("a2_hospital_out")) or (flag("a2_lab_in") and !flag("a2_lab_done")) or flag("a4_last_night_started"):
		return false
	return !scenes.busy()


## Begins [param id]: into the journal, not onto the screen, unless there is nothing else there.
func start(id: StringName) -> bool:
	var m := mm()
	var was : StringName = m.tracked
	if m.is_active(id) or m.is_completed(id) or !m.start(id):
		return false
	m.set_flag(LAST, maxf(played(m), 1.0))
	if was != &"" and m.is_active(was):
		m.track(was)
	StoryKit.hint(get_tree(), "In the journal: %s" % m.definition(id).title)
	return true
