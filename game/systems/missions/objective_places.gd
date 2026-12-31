class_name ObjectivePlaces
extends RefCounted
## Where an objective's marker points (WP-197): the live node if there is one (an [ObjectiveTarget] or
## [ObjectiveArea]), else its known place in this region, else the road to the region it is in. Used by the
## mission tracker and the map. Until WP-197 a marker needed its live node: an objective in another region, in a
## Taipei 101 floor not yet streamed in, or without a node of its own showed nothing at all.

## Marker key -> its place in Taipei.
const TAIPEI := {
	&"home": Vector3(-25.0, 10.2, 159.85),              # the safehouse flat
	&"a1_door": Vector3(-27.1, 10.4, 155.5),            # the flat's door
	&"a1_clinic": Vector3(-82.5, 1.2, 104.6),           # the clinic's pharmacy, Xinyi Road
	&"a1_offices": Vector3(-14.0, 144.0, -12.0),        # Taipei 101, 33F (the height is set below)
	&"t101_radio": Vector3(12.0, 390.0, 12.0),          # Taipei 101, 89F
	&"a2_handle": Vector3(-343.2, -12.0, 78.7),         # the maintenance room's cabinet, MRT west tunnel
	&"a2_maya": Vector3(-686.5, 1.2, 0.2),              # the camp's clinic
	&"a2_barricade": Vector3(-659.0, 1.2, -10.0),        # the camp's barricade
	&"a2_jun": Vector3(-158.0, 1.4, 232.5),             # Xinyi General, radiology
	&"a2_hospital_front": Vector3(-156.0, 1.5, 208.5),
	&"a2_lab_gate": Vector3(0.0, 1.5, 0.0),             # set below
	&"side_lu_box_1": Vector3.ZERO, &"side_lu_box_2": Vector3.ZERO, &"side_lu_box_3": Vector3.ZERO, &"side_lu_hatch": Vector3.ZERO,   # (the tower's: below)
	&"side_cat_note": Vector3(-27.2, 7.9, 156.0),       # Mrs. Chou's door, 3F
	&"side_order_scooter": Vector3(-603.6, 1.1, 157.2), # Lane 78, Anhe: the rider's scooter
	&"side_order_bell": Vector3(-570.0, 13.6, 160.1),   # No. 21, the fifth floor
}
## Marker keys that belong to another region, for the road there.
const ELSEWHERE := {
	&"new_taipei": [&"a3_gate", &"a3_plaza", &"a3_incense_shop", &"a3_altar", &"a3_cot", &"a3_hives", &"a3_gate_hold", &"a3_amy",
		&"a3_trader", &"a3_park", &"a3_pump", &"a3_forklift", &"a3_parts", &"a3_truck", &"a4_pump_crate", &"side_class_chin", &"side_class_gate", &"side_class_room", &"side_class_temple", &"side_song_window", &"side_song_bao", &"side_song_yard", &"side_song_gate"],
	&"tamsui": [&"a3_chen", &"a3_chen_toolbox", &"a3_chen_rope", &"a3_chen_radio", &"a3_chen_errand", &"a3_chen_hatch", &"side_agei_shop", &"side_agei_room", &"side_tickets_pier", &"side_tickets_beach"],
	&"keelung": [&"a3_ho", &"a3_check", &"a3_berth", &"a3_fei", &"a3_orient", &"a3_harbour", &"a3_tunnel_east", &"a4_searchlight", &"a4_fei_pay", &"a3_wu", &"a3_line_radio", &"a3_line_berth",
		&"a4_cart", &"a4_genset", &"a4_infirmary", &"a4_bed_nine", &"side_table_lane", &"side_ferry_wall", &"side_ferry_stall", &"side_ferry_desk"],
	&"songshan": [&"a4_amy", &"a4_parts_cage", &"a4_avgas_pump", &"a4_engine", &"a4_wreck_0", &"side_rice_door", &"side_rice_kitchen", &"side_rice_truck"],
	&"taipei": [&"a4_lulu", &"a4_lab_generator", &"a4_lab_server", &"a2_pb7c", &"home", &"side_lu_box_1", &"side_lu_box_2", &"side_lu_box_3", &"side_lu_hatch", &"side_cat_note", &"side_order_scooter", &"side_order_door", &"side_order_bell"],
}
## The next region on the way out of each (the roads form a tree with Taipei in the middle).
const TOWARDS_TAIPEI := {&"tamsui": &"new_taipei", &"new_taipei": &"taipei", &"keelung": &"taipei", &"songshan": &"taipei"}


static func find(tree: SceneTree, key: StringName) -> Node3D:
	if key == &"":
		return null
	for n in tree.get_nodes_in_group(ObjectiveArea.GROUP):
		if n.marker_key() == key:
			return n as Node3D
	var rm := tree.root.get_node_or_null(^"RegionManager")
	var here : StringName = rm.current_id if rm else &""
	if here == &"taipei" and (TAIPEI.has(key) or key == &"a4_lulu"):
		return _pin(tree, key)
	var there := region_of(key)
	if there == &"" or there == here:
		return null
	var next := next_region(here, there)
	for x in tree.get_nodes_in_group(&"travel_exits"):
		if (x as TravelExit).destination == next:
			return x as Node3D
	return null


static func region_of(key: StringName) -> StringName:
	for r in ELSEWHERE:
		if (ELSEWHERE[r] as Array).has(key):
			return r
	return &"taipei" if TAIPEI.has(key) else &""


## The first region on the way from [param here] to [param there].
static func next_region(here: StringName, there: StringName) -> StringName:
	var step := there
	while step != &"" and step != here:
		var up : StringName = TOWARDS_TAIPEI.get(step, &"")
		if up == here:
			return step
		step = up
	return TOWARDS_TAIPEI.get(here, &"")


static func position_of(key: StringName) -> Vector3:
	match key:
		&"a1_offices":
			return T101Penglai.COLD_DOOR + Vector3(0, T101Spec.elevation(33) + 1.2, 1.0)
		&"t101_radio":
			return Vector3(12.0, T101Spec.elevation(89) + 1.2, 12.0)
		&"a2_lab_gate":
			var a := NangangLab.AREA
			return Vector3(a.position.x, 1.5, a.get_center().y)
		&"side_lu_box_1", &"side_lu_box_2", &"side_lu_box_3":
			return SideLu.box_place(int(String(key).right(1)))[0]
		&"side_lu_hatch":
			return Vector3(SideLu.ROOM.get_center().x + 0.4, T101Spec.elevation(-2) + 1.2, SideLu.ROOM.end.y + 0.1)
		&"a4_lulu":
			return Vector3(AnheLanes.STUDIO.get_center().x, AnheLanes.walkup_levels(4)[3] + 1.2, AnheLanes.STUDIO.get_center().y)
	return TAIPEI[key]


## A bare node at the key's place, kept under the region.
static func _pin(tree: SceneTree, key: StringName) -> Node3D:
	var scene := tree.current_scene
	if scene == null:
		return null
	var n := scene.get_node_or_null(NodePath("ObjectivePin_" + key)) as Node3D
	if n == null:
		n = Node3D.new()
		n.name = "ObjectivePin_" + key
		scene.add_child(n)
		n.global_position = position_of(key)
	return n
