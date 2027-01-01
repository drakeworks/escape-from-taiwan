class_name StoryKit
## Small helpers for story scenes (WP-071): the player, hints, items, story extras, fades.

const SURVIVOR_SCENE := "res://game/characters/survivor/survivor.tscn"
const INFECTED_SCENE := "res://game/characters/infected/infected.tscn"


static func player(tree: SceneTree) -> Node3D:
	return tree.get_first_node_in_group(&"Player") as Node3D


## What stops Zhen but not his look: a rail nobody sees must not hide what is behind it from "interact" either.
static func see_through(body: CollisionObject3D) -> void:
	while is_instance_valid(body) and body.is_inside_tree():
		var p := player(body.get_tree())
		var pic = p.get("player_interaction_component") if p else null
		if pic and pic.get("interaction_raycast"):
			(pic.interaction_raycast as RayCast3D).add_exception(body)
			return
		await body.get_tree().create_timer(0.3).timeout


static func hint(tree: SceneTree, text: String) -> void:
	var p := player(tree)
	var pic = p.get("player_interaction_component") if p else null
	if text != "" and pic and pic.has_method("send_hint"):
		pic.send_hint(null, text)


## Puts [param n] of an item into the player's inventory (dropped at their feet if it does not fit).
static func give(tree: SceneTree, item_id: StringName, n := 1) -> bool:
	var p := player(tree)
	var slot := ItemDatabase.make_slot(item_id, n)
	if slot == null:
		push_warning("StoryKit: no item %s" % item_id)
		return false
	if p and "inventory_data" in p and p.inventory_data and p.inventory_data.pick_up_slot_data(slot):
		return true
	put_down(tree, item_id, n)
	return true


## Puts the item into the player's hand, from his bag (given first if he has none).
static func put_in_hand(tree: SceneTree, item_id: StringName) -> void:
	if count(tree, item_id) == 0:
		give(tree, item_id)
	var p := player(tree)
	var inv = p.get("inventory_data") if p else null
	if inv == null:
		return
	for i in inv.inventory_slots.size():
		var s = inv.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == item_id:
			inv.use_slot_data(i)
			return


## What does not fit in the bag goes to the player's feet, and he is told (WP-242: a gift in a talk, a thing made at the bench, a plank pulled off a door,
## hot noodles and a mission's reward were gone for good when the bag was full).
static func put_down(tree: SceneTree, item_id: StringName, n := 1) -> void:
	var p := player(tree)
	var item := ItemDatabase.get_item(item_id)
	if p == null or item == null or n <= 0:
		return
	ItemDatabase.spawn_pickup(item_id, n, p.get_parent(), p.global_position + Vector3(0, 0.3, 0))
	# Said after whatever the giver says (the mission bot's plane never left: the drums lay at its feet, and nobody told it).
	var what : String = item.name
	tree.create_timer(2.6).timeout.connect(func(): hint(tree, "No room in your bag: the %s is on the ground at your feet." % what.to_lower()))


## [param at], or a hand's breadth over whatever is there now: something put down a little inside a table's top fell through it,
## and lay out of reach under it (the forklift's keys, 0250 to 0252, found by the mission bot).
static func on_top(world: Node3D, at: Vector3) -> Vector3:
	var q := PhysicsRayQueryParameters3D.create(at + Vector3(0, 0.6, 0), at + Vector3(0, -0.8, 0), 1)
	var hit := world.get_world_3d().direct_space_state.intersect_ray(q)
	return Vector3(at.x, maxf(at.y, (hit.position as Vector3).y + 0.16), at.z) if !hit.is_empty() else at


## A thing that belongs to the story stays where it was laid ([param at]): if it is not within a hand's reach of there a moment later (it was laid while
## the table was not solid yet, or somebody ran into it), it is put back and held. The forklift's keys were gone once in a dozen games (0260, the bot).
static func keep(thing: Node3D, at: Vector3) -> void:
	for wait in [40, 400]:
		for k in wait:
			await thing.get_tree().physics_frame
			if !is_instance_valid(thing) or !thing.is_inside_tree():
				return
		if thing.global_position.distance_to(at) > 0.9 or thing.global_position.y < at.y - 0.45:
			var up := thing.get_parent() as Node3D
			if thing is RigidBody3D:
				(thing as RigidBody3D).freeze = true
				(thing as RigidBody3D).linear_velocity = Vector3.ZERO
			thing.global_position = on_top(up, at) - Vector3(0, 0.12, 0) if up else at


## Takes up to [param n] of an item from the player's inventory (WP-078); returns how many it took.
static func take(tree: SceneTree, item_id: StringName, n := 1) -> int:
	var p := player(tree)
	var inv = p.get("inventory_data") if p else null
	if inv == null:
		return 0
	var taken := 0
	for i in inv.inventory_slots.size():
		if taken >= n:
			break
		var s = inv.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == item_id:
			var t := mini(s.quantity, n - taken)
			s.quantity -= t
			taken += t
			if s.quantity <= 0:
				inv.inventory_slots[i] = null
	inv.inventory_updated.emit(inv)
	return taken


static func count(tree: SceneTree, item_id: StringName) -> int:
	var mm := tree.root.get_node_or_null(^"MissionManager")
	return mm.count_item(item_id) if mm else 0


## A story extra: a passive, unhurtable survivor body with a name, model and voice (StoryNPC rules in
## Survivor.story_npc). [param model]: a character catalog id (character.survivor_a/b/c, humanoid_base).
static func npc(parent: Node, node_name: String, display: String, voice: StringName, pos: Vector3,
		model := &"character.survivor_a", tint := Color.WHITE, dialogue: DialogueDefinition = null) -> Survivor:
	var s := (load(SURVIVOR_SCENE) as PackedScene).instantiate() as Survivor
	s.name = node_name
	s.display_name = display
	s.voice_character = voice
	s.story_npc = true
	s.dialogue = dialogue
	s.position = pos
	s.set_meta(&"put_at", pos)   # (test_eft_people_stand: nobody is pushed up by what stands there)
	var h := s.get_node_or_null(^"Model/Humanoid")
	if h:
		h.set("catalog_id", model)
		h.set("tint", tint)
	parent.add_child(s)
	return s


## An infected at [param pos]; [param health_fraction] < 1 leaves it weakened.
static func infected(parent: Node, pos: Vector3, health_fraction := 1.0) -> Node3D:
	var inf := (load(INFECTED_SCENE) as PackedScene).instantiate() as Node3D
	inf.position = pos
	parent.add_child(inf)
	if health_fraction < 1.0:
		var hp = inf.get_node_or_null(^"Health")
		if hp and "value_max" in hp:
			hp.set_attribute(hp.value_max * health_fraction, hp.value_max)
	return inf


## Turns [param body] towards [param target] around Y. An agent looks along its facing node's -z (the
## model, which it turns as it walks): that node is turned, the body left square. (Until 0113 the body was
## turned with +z to the target, so a story character faced away, or anywhere once it had walked.)
static func face(body: Node3D, target: Vector3) -> void:
	var d := target - body.global_position
	d.y = 0.0
	if d.length() < 0.01:
		return
	var fn := body.get("facing_node") as Node3D
	if fn:
		body.rotation.y = 0.0
		fn.rotation.y = atan2(-d.x, -d.z)
	else:
		body.rotation.y = atan2(-d.x, -d.z)


## The same, but as people do it: over a moment (WP-214). Nothing for who is walking.
static func turn(body: Node3D, target: Vector3, seconds := 0.45) -> void:
	if body == null or !body.is_inside_tree() or body.get("is_moving") == true or body.get("humanoid") == null:
		return   # (a wireless, or a truck somebody shouts out of, does not turn round to whom it speaks)
	if (body.get("humanoid") as HumanoidCharacter).pose == &"sit":
		return   # (nor does who sits)
	var d := target - body.global_position
	d.y = 0.0
	if d.length() < 0.2:
		return
	var fn : Node3D = body.get("facing_node") if body.get("facing_node") else body
	var parent_yaw := fn.global_rotation.y - fn.rotation.y
	var to := wrapf(atan2(-d.x, -d.z) - parent_yaw, -PI, PI)
	var from := fn.rotation.y
	to = from + wrapf(to - from, -PI, PI)
	if absf(to - from) < 0.12:
		return
	fn.create_tween().tween_property(fn, ^"rotation:y", to, clampf(absf(to - from) * 0.4, 0.2, seconds * 2.0)).set_trans(Tween.TRANS_SINE)


## What [param body]'s hands do (HumanoidCharacter.set_pose): &"talk", &"fold", &"phone" or &"".
static func pose(body: Node, p: StringName) -> void:
	if body == null or !is_instance_valid(body):
		return
	var h := body.get("humanoid") as HumanoidCharacter
	if h:
		h.set_pose(p)


## A full-screen colour over everything (fades, the dream); returns the layer (free it to remove).
static func overlay(tree: SceneTree, color: Color, name := "StoryOverlay") -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.name = name
	layer.layer = 55
	var r := ColorRect.new()
	r.name = "Rect"
	r.color = color
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(r)
	tree.current_scene.add_child(layer)
	return layer


## Fades an overlay's colour to [param to] over [param seconds] (instant in fast mode).
static func fade(layer: CanvasLayer, to: Color, seconds: float) -> void:
	var r := layer.get_node(^"Rect") as ColorRect
	if StorySequence.fast or seconds <= 0.0:
		r.color = to
		return
	var tw := layer.create_tween()
	tw.tween_property(r, "color", to, seconds)
	await tw.finished


static func wait(tree: SceneTree, seconds: float) -> void:
	await tree.create_timer(StorySequence.FAST_LINE if StorySequence.fast else seconds).timeout


## A title card over a black screen ("End of Act 1"); free the layer to remove it.
static func card(tree: SceneTree, title: String, subtitle := "") -> CanvasLayer:
	var layer := overlay(tree, Color(0, 0, 0, 1), "StoryCard")
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	for t in [[title, 40, Color(1, 0.86, 0.55)], [subtitle, 20, Color(0.85, 0.85, 0.85)]]:
		if t[0] == "":
			continue
		var l := Label.new()
		l.text = t[0]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override(&"font_size", t[1])
		l.add_theme_color_override(&"font_color", t[2])
		box.add_child(l)
	layer.add_child(box)
	return layer


## A thing to use, standing under [param parent] with the middle of its box ([param size]) at [param at]: it asks [param text] and calls
## [param action] (t101_prop.gd), and carries the objective marker [param target]. What is seen is the street part [param look] (WP-204), its
## foot at the box's own ("mid": its middle at the box's), turned by [param yaw]; "" shows nothing.
static func prop(parent: Node, prop_name: String, at: Vector3, text: String, target: StringName, action: Callable, look: String, size: Vector3, yaw := 0.0, mid := false) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.name = prop_name
	b.set_script(load("res://game/world/regions/taipei/t101_prop.gd"))
	b.set("text", text)
	b.set("action", action)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	b.add_child(cs)
	if look != "":
		var mi := StreetKit.single(look, Color.WHITE, -0.3)
		mi.position.y = 0.0 if mid else -size.y * 0.5
		mi.rotation.y = yaw
		b.add_child(mi)
	var ot := ObjectiveTarget.new()
	ot.target_id = target
	b.add_child(ot)
	b.add_child(load("res://framework/interaction/components/BasicInteraction.tscn").instantiate())
	parent.add_child(b)
	b.global_position = at
	return b
