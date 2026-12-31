class_name RouteDeparture
extends Node3D
## Where a route leaves from (WP-088 stage 2, D-145): a post the player uses, placed by its region in story mode
## (Keelung: the evacuation ship's gangway landing, the Orient Star's quay; Tamsui: the Golden Harvest's beach;
## the Nangang lab: by the bioreactor). Using it:
## - the route not known: a hint;
## - no route chosen yet: before Act 3 ends (Routes.can_choose), a hint that it is too soon; after,
##   "Choose this way off the island?" (final), then the journal says what it still needs;
## - another route chosen: a hint naming it;
## - this route chosen: what it still needs (the first need unmet, departure checks included), or "Leave now?",
##   then the final choice (FinalChoice, WP-089 stage 2), Routes.depart and the ending (EndCard).
## The plane's post is at Songshan Airport, in the flight school's hangar (WP-082 stage 4a, SongshanRegion).

const FONT := preload("res://assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf")   # (the engine's own has no Chinese)
const ICON_COLORS := {&"ship": Color(0.85, 0.85, 0.9), &"freighter": Color(0.85, 0.55, 0.2), &"boat": Color(0.3, 0.6, 0.85),
	&"plane": Color(0.9, 0.9, 0.3), &"stay": Color(0.05, 0.42, 0.45)}

const SIGN_ZH := {&"ship": "撤離船", &"freighter": "貨輪", &"boat": "漁船", &"plane": "小飛機", &"stay": "留下來"}

var route : StringName
var prop : StaticBody3D
## The last offer (tests): its DialogueBox while open.
var box : DialogueBox


## Puts a departure post for [param id] at [param at] (on the ground) under [param parent].
static func place(parent: Node, id: StringName, at: Vector3) -> RouteDeparture:
	var d := RouteDeparture.new()
	d.name = "Departure_" + String(id)
	d.route = id
	parent.add_child(d)
	d.global_position = at
	return d


func _ready() -> void:
	add_to_group(&"route_departure")
	var r := _routes()
	var def : RouteDefinition = r.definition(route) if r else null
	var title := def.title if def else String(route)
	prop = StaticBody3D.new()
	prop.name = "Post"
	prop.set_script(load("res://game/world/regions/taipei/t101_prop.gd"))
	prop.set("text", "The way out: " + title)
	prop.set("action", use)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.4, 1.7, 0.4)
	cs.shape = bs
	cs.position.y = 0.85
	prop.add_child(cs)
	_board(title)
	var ot := ObjectiveTarget.new()
	ot.target_id = StringName("route_" + String(route))
	prop.add_child(ot)
	prop.add_child(load("res://framework/interaction/components/BasicInteraction.tscn").instantiate())
	add_child(prop)


## The sign: a hand-painted board on two legs, the same on both sides (WP-198: it was a bare stick under floating words).
func _board(title: String) -> void:
	var board := Node3D.new()
	board.name = "Board"
	prop.add_child(board)
	var tone : Color = ICON_COLORS.get(route, Color.WHITE)
	var band := tone.darkened(0.45) if tone.get_luminance() > 0.45 else tone
	for part in [[Vector3(-0.42, 0.85, 0), Vector3(0.05, 1.7, 0.05), Color(0.36, 0.27, 0.18)], [Vector3(0.42, 0.85, 0), Vector3(0.05, 1.7, 0.05), Color(0.36, 0.27, 0.18)],
			[Vector3(0, 0.25, 0), Vector3(0.8, 0.05, 0.03), Color(0.33, 0.25, 0.17)], [Vector3(0, 1.32, 0), Vector3(1.0, 0.66, 0.03), Color(0.86, 0.84, 0.77)],
			[Vector3(0, 1.545, 0), Vector3(1.002, 0.21, 0.034), band], [Vector3(-0.42, 0.02, 0), Vector3(0.07, 0.04, 0.5), Color(0.33, 0.25, 0.17)],
			[Vector3(0.42, 0.02, 0), Vector3(0.07, 0.04, 0.5), Color(0.33, 0.25, 0.17)]]:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = part[1]
		var m := StandardMaterial3D.new()
		m.albedo_color = part[2]
		m.roughness = 0.9
		bm.material = m
		mi.mesh = bm
		mi.position = part[0]
		board.add_child(mi)
	for side in [1.0, -1.0]:
		for line in [[String(SIGN_ZH.get(route, "")), 1.545, 56, 0.003, Color(0.96, 0.95, 0.9)], [title, 1.205, _largest(title), 0.0036, Color(0.13, 0.13, 0.14)]]:
			var l := Label3D.new()
			l.text = line[0]
			l.font = FONT
			l.font_size = line[2]
			l.pixel_size = line[3]
			l.modulate = line[4]
			l.outline_size = 0
			l.shaded = true
			l.double_sided = false
			l.width = 0.86 / float(line[3])
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.position = Vector3(0, line[1], side * 0.0185)
			l.rotation.y = 0.0 if side > 0.0 else PI
			board.add_child(l)
	_face_player(board)


## The largest letters in which [param title] stays on the pale part of the board, 0.84 by 0.36 m (WP-238: two of the names ran up over the band).
func _largest(title: String) -> int:
	for px in range(40, 14, -2):
		var room := FONT.get_multiline_string_size(title, HORIZONTAL_ALIGNMENT_CENTER, 0.84 / 0.0036, px, -1, TextServer.BREAK_WORD_BOUND | TextServer.BREAK_MANDATORY)
		var widest := 0.0
		for word in title.split(" "):
			widest = maxf(widest, FONT.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x)
		if room.y * 0.0036 < 0.36 and widest * 0.0036 < 0.84:
			return px
	return 14


## Turned once to the side the player comes from, while still too far off to see it done.
func _face_player(board: Node3D) -> void:
	while is_inside_tree():
		var p := get_tree().get_first_node_in_group(&"Player") as Node3D
		if p and p.global_position.distance_to(global_position) < 45.0:
			var d := p.global_position - global_position
			board.global_rotation.y = atan2(d.x, d.z)
			return
		await get_tree().create_timer(0.5).timeout


func _routes() -> Node:
	return get_node_or_null(^"/root/Routes")


func use(_pic = null) -> void:
	var r := _routes()
	if r == null or r.departed != &"" or box != null:
		return
	var def : RouteDefinition = r.definition(route)
	if !r.is_known(route):
		StoryKit.hint(get_tree(), "Not a way off the island you know of yet.")
		return
	if r.committed == &"":
		if !r.can_choose():   # WP-082: not before Act 3 ends
			StoryKit.hint(get_tree(), "Too soon to choose. When the last ship is announced, every way out will be in sight.")
			return
		if await _confirm(def.title, "Choose this way off the island? Once chosen, the others are closed to you.", "Choose it"):
			r.commit(route)
			StoryKit.hint(get_tree(), "Chosen: %s. What it still needs is in the journal (J)." % def.title)
		return
	if r.committed != route:
		StoryKit.hint(get_tree(), "You chose %s." % r.definition(r.committed).title)
		return
	var gap : String = r.departure_gap(route)
	if gap != "":
		StoryKit.hint(get_tree(), "Not yet: %s." % gap)
		return
	if await _confirm(def.title, "Leave now? There is no coming back.", "Leave"):
		await FinalChoice.run(self, route)   # WP-089 stage 2: one place too few
		if r.depart(route) == "":
			var mm := get_node_or_null(^"/root/MissionManager")
			EndCard.show_for(get_tree(), Ending.NIGHT_SHIFT if mm and mm.get_flag("a4_zhen_stays", false) else route)   # WP-212: they leave, he does not


## Asks [param question] with [param yes] / "Not yet"; true for yes.
func _confirm(speaker: String, question: String, yes: String) -> bool:
	var d := DialogueDefinition.new()
	d.id = &"route_offer"
	d.speaker = speaker
	var n := DialogueNode.new()
	n.id = &"start"
	n.text = question
	for c in [["yes", yes], ["no", "Not yet"]]:
		var ch := DialogueChoice.new()
		ch.text = c[1]
		ch.next = StringName(c[0])
		n.choices.append(ch)
		var e := DialogueNode.new()
		e.id = StringName(c[0])
		d.nodes.append(e)
	d.nodes.append(n)
	box = DialogueBox.open(d, self, null)
	var picked := [""]
	box.dialogue.node_entered.connect(func(x: DialogueNode):
		if x.id != &"start":
			picked[0] = String(x.id)
			box.dialogue.end.call_deferred())
	await box.closed
	box = null
	return picked[0] == "yes"
