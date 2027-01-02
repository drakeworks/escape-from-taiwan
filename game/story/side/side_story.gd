class_name SideStory
extends Node
## One of the story pack's side stories (WP-215 to WP-219; documentation/design/story_pack/scenes.md has their words). A child of [SideStories]; its mission
## is res://game/missions/side/<id>.tres, its flags are all that is saved. What a story has to do:
## - [method can_start]: whether it may be offered; [SideStories] decides when (one at a time, twenty minutes apart).
## - [method rows]: its scenes, as [SmallScenes] plays them; [method sync]: puts its things where the flags say (after a load, when a flag changes);
##   [method tick]: twice a second.

var id : StringName
var region : Node3D
var scenes : SmallScenes
var _due := false
## A scene is running: sync() waits, and comes when it is over (whatever changed meanwhile).
var _playing := false:
	set(v):
		var was := _playing
		_playing = v
		if was and !v:
			ask_sync()
var _marks := {}


func _ready() -> void:
	name = String(id).to_pascal_case()
	var m := mm()
	if m:
		m.flag_changed.connect(func(_f, _v): ask_sync())
		m.mission_started.connect(func(_i): ask_sync())
		m.mission_completed.connect(func(_i): ask_sync())
	ask_sync()


func mm() -> Node:
	return get_node_or_null(^"/root/MissionManager")


func flag(f: String) -> bool:
	return bool(mm().get_flag(f, false)) if mm() else false


func put(f: String, v: Variant = true) -> void:
	mm().set_flag(f, v)


## It is in the journal, not over.
func open() -> bool:
	return mm() != null and mm().is_active(id)


func over() -> bool:
	return flag(String(id) + "_done")


func can_start() -> bool:
	return false


func rows() -> Array[Dictionary]:
	return []


func sync() -> void:
	pass


func tick(_dt: float) -> void:
	pass


func ask_sync() -> void:
	if !_due and is_inside_tree():
		_due = true
		(func():
			_due = false
			if is_inside_tree() and mm():
				sync()).call_deferred()


## The hours of the game's time gone by, wherever he was ([SideStories]).
func hours() -> float:
	return SideStories.hours(mm())


func player() -> Node3D:
	return StoryKit.player(get_tree())


## Zhen is within [param r] metres of [param at], on the same floor.
func near(at: Vector3, r: float) -> bool:
	var p := player()
	return p != null and Vector2(p.global_position.x - at.x, p.global_position.z - at.z).length() < r and absf(p.global_position.y - at.y) < 2.4


## Plays [param steps] now, over whatever small talk there is (the people with their voices round Zhen speak them). True if heard to its end.
func say(steps: Array, speakers := {}) -> bool:
	await get_tree().process_frame   # (who was just put there sits down first)
	var sp := scenes.speakers_round(player().global_position, 18.0) if player() else {}
	sp.merge(speakers, true)
	var q := StorySequence.play(self, steps, sp)
	var cut := [false]
	q.line_started.connect(func(l: String): scenes.spoken.append(l))
	q.finished.connect(func(): cut[0] = q.cut)
	await q.finished
	return !cut[0]


## A page to read (a note, a card, a screen).
func page(title: String, text: String) -> void:
	var d = player().get("discoveries") if player() else null
	if d:
		d.show_card(title, text)


## He has eaten with them.
func ate(hunger: float, thirst: float) -> void:
	for a : Array in [["hunger", hunger], ["thirst", thirst]]:
		var need = player().get_attribute(a[0]) if player() and player().has_method("get_attribute") else null
		if need:
			need.add(a[1])


func hint(text: String) -> void:
	StoryKit.hint(get_tree(), text)


## A choice on the screen: [param choices] are [answer, text]. Returns the answer, or "" when it is put off (Escape).
func choose(speaker: String, text: String, choices: Array) -> String:
	var def := DialogueDefinition.new()
	def.id = StringName(String(id) + "_choice")
	def.speaker = speaker
	var ask := DialogueNode.new()
	ask.id = &"start"
	ask.text = text
	for c : Array in choices:
		var ch := DialogueChoice.new()
		ch.text = c[1]
		ch.next = StringName(c[0])
		ask.choices.append(ch)
		var n := DialogueNode.new()
		n.id = StringName(c[0])
		def.nodes.append(n)
	def.nodes.append(ask)
	var box := DialogueBox.open(def, self, null)
	if box == null:
		return ""
	var picked := [""]
	box.dialogue.node_entered.connect(func(n: DialogueNode):
		if n.id != &"start":
			picked[0] = String(n.id)
			box.dialogue.end.call_deferred())
	await box.closed
	return picked[0]


## A fade to black, [param what] in the dark, and back.
func dark(what: Callable, out := 1.2, back := 1.6) -> void:
	var cover := StoryKit.overlay(get_tree(), Color(0, 0, 0, 0), "SideFade")
	await StoryKit.fade(cover, Color(0, 0, 0, 1), out)
	await what.call()
	await StoryKit.fade(cover, Color(0, 0, 0, 0), back)
	cover.queue_free()


## A street part standing in the region at [param at] (looks only).
func look(part: String, at: Vector3, yaw := 0.0, own := Color.WHITE, parent: Node = null) -> Node3D:
	var n := StreetKit.single(part, own, -0.3)
	(parent if parent else region).add_child(n)
	n.global_position = at
	n.rotation.y = yaw
	return n


## Makes a thing's stuff one that is seen through: glass, a fine wire.
static func see_through(n: Node3D, c: Color, rough := 0.1) -> void:
	var g := n as GeometryInstance3D
	if g == null or g.material_override:
		return
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic_specular = 0.7
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	g.material_override = m
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## [param at], set down exactly on what is there (a table, a machine).
func set_on(at: Vector3, up := 0.5, down := 0.9) -> Vector3:
	var q := PhysicsRayQueryParameters3D.create(at + Vector3(0, up, 0), at + Vector3(0, -down, 0), 3)   # (a shop's counter is a thing to search: layer 2)
	var hit := region.get_world_3d().direct_space_state.intersect_ray(q)
	return Vector3(at.x, (hit.position as Vector3).y, at.z) if !hit.is_empty() else at


## A place for the journal's marker [param key].
func mark(key: StringName, at: Vector3) -> void:
	if _marks.has(key):
		return
	var n := Node3D.new()
	n.name = "Mark_" + String(key)
	var t := ObjectiveTarget.new()
	t.target_id = key
	n.add_child(t)
	region.add_child(n)
	n.global_position = at
	_marks[key] = n


## A noise from a place.
static func sound(parent: Node3D, file: String, at: Vector3, size := 5.0, db := 0.0) -> AudioStreamPlayer3D:
	var a := AudioStreamPlayer3D.new()
	a.stream = load(file)
	a.bus = &"World"
	a.unit_size = size
	Ear.level(a, db, 3.0)
	parent.add_child(a)
	a.global_position = at
	a.play()
	if !(a.stream is AudioStreamOggVorbis and (a.stream as AudioStreamOggVorbis).loop):
		a.finished.connect(a.queue_free)
	return a


#region Things to use, things that are there (made when they are wanted, gone when they are not: from sync)
var offers := {}                       # key -> StaticBody3D
var shown := {}                        # key -> Node3D


## Something Zhen can use, while [param on]: [param words] on the screen, [param act] when he does.
func offer(key: StringName, on: bool, at: Vector3, words: String, target: StringName, act: Callable, part := "", size := Vector3(0.5, 0.5, 0.5), yaw := 0.0) -> void:
	var b : StaticBody3D = offers.get(key)
	if on and (b == null or !is_instance_valid(b)):
		b = StoryKit.prop(region, "Side_%s_%s" % [id, key], at, words, target, act, part, size, yaw)
		if part == "" and absf(yaw) > 0.01:
			b.rotation.y = yaw
		b.collision_layer = 3 if part != "" else 2
		offers[key] = b
	elif !on and b:
		if is_instance_valid(b):
			b.queue_free()
		offers.erase(key)
	elif on:
		if b.global_position.distance_to(at) > 0.05:
			b.global_position = at
		if b.get("text") != words:
			b.set("text", words)
			b.set("interaction_text", words)
			b.emit_signal(&"object_state_updated", words)


## A thing that is there while [param on].
func show_if(key: StringName, on: bool, part: String, at: Vector3, yaw := 0.0, own := Color.WHITE) -> Node3D:
	var n : Node3D = shown.get(key)
	if on and (n == null or !is_instance_valid(n)):
		n = look(part, at, yaw, own)
		shown[key] = n
	elif on and n.global_position.distance_to(at) > 0.02:
		n.global_position = at
	elif !on and n:
		if is_instance_valid(n):
			n.queue_free()
		shown.erase(key)
		return null
	return n


## Somebody of the story's: made once, put at [param at] when he is somewhere else and Zhen does not see it (or [param now]).
func somebody(who: Survivor, node_name: String, display: String, voice: StringName, body: StringName, at: Vector3, looking_at: Vector3, how := &"", now := false) -> Survivor:
	if who == null or !is_instance_valid(who):
		who = StoryKit.npc(region, node_name, display, voice, at, body)
	elif who.global_position.distance_to(at) > 0.6:
		var p := player()
		if !now and p and (p.global_position.distance_to(who.global_position) < 26.0 or p.global_position.distance_to(at) < 14.0) and !StorySequence.fast:
			return who
		if who.mode == &"Follow":
			who.set_mode(&"Wait")
		who.global_position = at
		who.set_meta(&"put_at", at)
	else:
		return who
	who.set_physics_process(how != &"sit")
	who.collision_layer = 0 if how == &"sit" else 1
	StoryKit.face.call_deferred(who, looking_at)
	StoryKit.pose.call_deferred(who, how)
	return who
#endregion
