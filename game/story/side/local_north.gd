class_name LocalNorth
extends SideStory
## WP-215: the small local things in the north (story pack, part D; in Taipei they are [LocalThings]'): Zhen's umbrella from behind, in the rain, on
## Tamsui's promenade; folded, in somebody's hand, in the queue in Keelung; it cannot be reached, and nobody says a word about it until Songshan
## ([SideRice]). And the green bags: on the generator of Keelung's terminal, under the windscreen of Amy's plane.

const PIER_WAY := Vector3(40.0, 0.0, 34.0)           # where the promenade meets the way up to the old street
const CORNER := [Vector3(40.0, 0.0, 8.0), Vector3(31.0, 0.0, 3.0)]
const STARTS := [Vector3(64.0, 0.0, 37.0), Vector3(16.0, 0.0, 37.0)]
const SOMEBODY := 2                                  # in the long line (BlueLine.LONG)

var bag : StaticBody3D
var held : Node3D
var walker : HumanoidVisual
var _again := 0.0
var _seen := 0.0


func _init() -> void:
	id = &"local_north"


func where() -> StringName:
	return scenes.region_id if scenes else &""


## It is about, and he has not got it back.
func about() -> bool:
	return flag("side_umbrella_gone") and !flag("side_umbrella_back")


func sync() -> void:
	if region == null or GameMode.is_free_roam():
		return
	match where():
		&"keelung":
			_on_the_genset()
			_in_the_queue()
		&"songshan":
			_on_the_plane()


func tick(dt: float) -> void:
	if player() == null:
		return
	match where():
		&"tamsui":
			_on_the_promenade(dt)
		&"keelung":
			_on_the_genset()
			_in_the_queue()


#region The green bags
func _green(at: Vector3, yaw: float, parent: Node3D, lean := 0.0) -> void:
	bag = StoryKit.prop(parent, "GreenBag", at + Vector3(0, 0.05, 0), "A green bag", StringName("green_bag_" + String(where())), func(_pic): hint("A green bag of coconut puffs. In date."), "bag_good",
		Vector3(0.15, 0.10, 0.20), yaw)
	bag.collision_layer = 2
	bag.rotation.z = lean


func _on_the_genset() -> void:
	if bag and is_instance_valid(bag):
		return
	var g := region.get_node_or_null(^"TerminalGenset") as Node3D
	if g:
		_green(set_on(g.global_position + Vector3(0.45, 0.6, 0.05), 0.5, 1.0), 0.5, region)


## Under the windscreen, over the instruments: a nose that points north.
func _on_the_plane() -> void:
	var plane : Node3D = region.get("plane")
	if plane == null or (bag and is_instance_valid(bag)):
		return
	_green(SongshanRegion.PLANE + Vector3(0.12, 1.775, -1.60), PI * 0.5, region, 0.0)
	bag.reparent(plane)   # it flies with it
#endregion


#region The umbrella
## Folded, hanging from the hand of [param v].
static func in_hand(v: HumanoidVisual) -> Node3D:
	var hand : Node3D = v.socket(&"hand_l") if v else null
	if hand == null:
		return null
	var n := StreetKit.single("umbrella_su", Color.WHITE, -0.3)
	n.name = "Umbrella"
	hand.add_child(n)
	n.position = Vector3(0.0, 0.84, 0.09)   # (a hand's +y goes along its fingers)
	n.rotation = Vector3(PI + 0.06, 0.0, 0.0)
	return n


func _in_the_queue() -> void:
	if held and is_instance_valid(held):
		if !about():
			held.queue_free()
		return
	held = null
	var d := get_tree().get_first_node_in_group(&"act3_keelung") as Act3Keelung
	if !about() or d == null or d.line == null or d.line.long_line.size() <= SOMEBODY:
		return
	var who : Survivor = d.line.long_line[SOMEBODY]
	if is_instance_valid(who) and who.humanoid and who.humanoid.visual:
		held = LocalNorth.in_hand(who.humanoid.visual)


## In the rain: somebody ahead of him, going away along the river, up to the old street and round the corner. He comes from where Zhen does not look.
func _on_the_promenade(dt: float) -> void:
	if walker and is_instance_valid(walker):
		var cam := get_viewport().get_camera_3d()
		if cam and walker.global_position.distance_to(cam.global_position) < 45.0 and cam.is_position_in_frustum(walker.global_position + Vector3(0, 1.5, 0)):
			_seen += dt
			if _seen > 2.0 and !flag("side_umbrella_seen_2"):
				put("side_umbrella_seen_2")
		return
	_again -= dt
	if !about() or flag("side_umbrella_seen_2") or _again > 0.0:
		return
	var w := Weather.find(get_tree())
	var p := player().global_position
	if w == null or w.rain < 0.35 or !TamsuiRegion.PROMENADE.has_point(Vector2(p.x, p.z)):
		return
	for s : Vector3 in STARTS:
		var d := p.distance_to(s)
		if d < 14.0 or d > 55.0 or signf(p.x - s.x) != signf(s.x - PIER_WAY.x) or _in_sight(s):
			continue   # (he goes away from Zhen, not to him)
		_again = 90.0
		_seen = 0.0
		_goes(s)
		return


func _in_sight(at: Vector3) -> bool:
	var cam := get_viewport().get_camera_3d()
	return cam != null and cam.is_position_in_frustum(at + Vector3(0, 1.2, 0)) and at.distance_to(cam.global_position) < 40.0


func _goes(from: Vector3) -> void:
	var map := region.get_world_3d().navigation_map
	var way := [from]
	for to : Vector3 in [PIER_WAY] + CORNER:
		var path := NavigationServer3D.map_get_path(map, way[-1], to, true)
		for k in range(1, path.size()):
			way.append(path[k])
	LocalThings.umbrella_goes_by(region, way, &"character.neighbour", 1.45)
	walker = region.get_node_or_null(^"UmbrellaMan") as HumanoidVisual
#endregion
