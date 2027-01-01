class_name FootstepSurfaces
extends RefCounted
## WP-092 stage 2 (D-176): what the ground under a foot is, and its footsteps. Eight surfaces (concrete, asphalt,
## tile, metal, wood, dirt, water, carpet), eight steps and a landing each (WP-172) (assets/Audio/Footsteps,
## tools/audio/make_footsteps.py). For a ray down from a foot, in order:
## 0. a rain puddle while the ground is wet (Weather.puddle_at);
## 1. a ground overlay at the contact (a MeshKit quad that does not collide: lanes, markings, rugs, puddles; within
##    OVERLAY_DY of the contact height): its material key;
## 2. the collision face's material key (MeshKit's surface_faces on a merged trimesh, by the ray's face_index);
## 3. a body's own "footstep_surface" meta (a builder's word for a whole body);
## 4. a vehicle (VehicleBody3D, RigidBody3D) is metal;
## 5. else under a roof tile, in the open concrete.
## A material key becomes a surface by the words in it (KEY_RULES; the first match wins).
## The player uses it through the framework detector's surface_resolver; landings through land().

const SURFACES := [&"concrete", &"asphalt", &"tile", &"metal", &"wood", &"dirt", &"water", &"carpet"]
const DIR := "res://assets/Audio/Footsteps/"
const STEPS := 8
const OVERLAY_DY := 0.25
const CELL := 8.0
## Words in a material key -> its surface (in order).
const KEY_RULES := [
	["puddle", &"water"], ["water", &"water"],
	["carpet", &"carpet"], ["rug", &"carpet"],
	["asphalt", &"asphalt"], ["road", &"asphalt"], ["marking", &"asphalt"], ["tarmac", &"asphalt"], ["runway", &"asphalt"],
	["wood", &"wood"], ["parquet", &"wood"], ["plank", &"wood"], ["timber", &"wood"], ["tatami", &"wood"],
	["metal", &"metal"], ["steel", &"metal"], ["iron", &"metal"], ["grate", &"metal"], ["alumin", &"metal"], ["chrome", &"metal"], ["container", &"metal"],
	["grass", &"dirt"], ["soil", &"dirt"], ["dirt", &"dirt"], ["mud", &"dirt"], ["earth", &"dirt"], ["gravel", &"dirt"], ["sand", &"dirt"], ["planter", &"dirt"], ["lawn", &"dirt"],
	["tile", &"tile"], ["marble", &"tile"], ["terrazzo", &"tile"], ["ceramic", &"tile"], ["granite", &"tile"], ["mosaic", &"tile"], ["linoleum", &"tile"], ["vinyl", &"tile"],
	["concrete", &"concrete"], ["paving", &"concrete"], ["stone", &"concrete"], ["cement", &"concrete"], ["kerb", &"concrete"], ["structure", &"concrete"],
	["floor", &"tile"],
]

static var _steps := {}       # surface -> AudioStreamRandomizer
static var _lands := {}       # surface -> AudioStream
static var _index := {}       # cell Vector2i -> [[Rect2, y, key, its node's id]] (world space)
static var _index_scene := 0  # the scene it is of (its id)
static var _index_nodes := 0  # which nodes are in it (a hash)
static var _known := {}       # node id -> the cells it is in


## A material key's surface ("" when no rule knows it).
static func classify(key: String) -> StringName:
	var k := key.to_lower()
	for r in KEY_RULES:
		if k.contains(r[0]):
			return r[1]
	return &""


static func steps(surface: StringName) -> AudioStreamRandomizer:
	if !_steps.has(surface):
		var r := AudioStreamRandomizer.new()
		r.random_pitch = 1.08
		r.random_volume_offset_db = 2.0
		r.playback_mode = AudioStreamRandomizer.PLAYBACK_RANDOM_NO_REPEATS
		for i in STEPS:
			var s := load("%s%s_%d.ogg" % [DIR, surface, i]) as AudioStream
			if s:
				r.add_stream(-1, s)
		_steps[surface] = r
	return _steps[surface]


static func land_stream(surface: StringName) -> AudioStream:
	if !_lands.has(surface):
		_lands[surface] = load("%s%s_land.ogg" % [DIR, surface])
	return _lands[surface]


## The surface under a downward ray's [param result] in [param tree]: [surface, why].
static func surface_of(tree: SceneTree, result: Dictionary) -> Array:
	if result.is_empty():
		return [&"concrete", "nothing"]
	var pos : Vector3 = result.position
	for w in tree.get_nodes_in_group(&"weather"):
		if w.has_method("puddle_at") and w.puddle_at(pos):
			return [&"water", "puddle"]
	var ov := overlay_at(tree, pos)
	if ov != "":
		var s := classify(ov)
		if s != &"":
			return [s, "overlay " + ov]
	var col = result.get("collider")
	if col is Object and is_instance_valid(col):
		if col.has_meta(&"surface_faces") and result.has("face_index"):
			var faces : PackedByteArray = col.get_meta(&"surface_faces")
			var keys : PackedStringArray = col.get_meta(&"surface_keys")
			var fi : int = result.face_index
			if fi >= 0 and fi < faces.size() and faces[fi] < keys.size():
				var s := classify(keys[faces[fi]])
				if s != &"":
					return [s, "face " + keys[faces[fi]]]
		if col.has_meta(&"footstep_surface"):
			return [StringName(col.get_meta(&"footstep_surface")), "body"]
		if col is VehicleBody3D or col is RigidBody3D:
			return [&"metal", "vehicle"]
	var ad := tree.root.get_node_or_null(^"AmbienceDirector")
	if ad and ad.under_roof(pos + Vector3(0, 0.3, 0)):
		return [&"tile", "indoors"]
	return [&"concrete", "outdoors"]


## The key of the ground overlay at [param pos] ("" none).
static func overlay_at(tree: SceneTree, pos: Vector3) -> String:
	_reindex(tree)
	var cell := Vector2i(floori(pos.x / CELL), floori(pos.z / CELL))
	var best := ""
	var best_y := -INF
	for o in _index.get(cell, []):
		var r : Rect2 = o[0]
		var y : float = o[1]
		if r.has_point(Vector2(pos.x, pos.z)) and absf(y - pos.y) <= OVERLAY_DY and y > best_y:
			best = o[2]
			best_y = y
	return best


## Lists the ground overlays of the whole scene, behind the cover of a region's loading: 50 to 75 ms, which the first footstep after a load had to wait for
## (WP-241, KI-109).
static func prepare(tree: SceneTree) -> void:
	_reindex(tree)
	for surface : StringName in SURFACES:   # and the first step on each kind of ground read its eight sounds from the disk
		steps(surface)


## Brings the list up to date: only what has come is entered and what has gone taken out. (Until 0271 all of it was made anew whenever a piece of the city or a
## storey of Taipei 101 came or went.)
static func _reindex(tree: SceneTree) -> void:
	var nodes := tree.get_nodes_in_group(&"surface_overlays")
	var scene := tree.current_scene.get_instance_id() if tree.current_scene else 0
	var ids := PackedInt64Array()   # (the nodes themselves will not do: a hash of them goes by their address, which the next one may get)
	for n in nodes:
		ids.append(n.get_instance_id())
	var which := hash(ids)
	if scene == _index_scene and which == _index_nodes:
		return
	if scene != _index_scene:
		_index.clear()
		_known.clear()
	_index_scene = scene
	_index_nodes = which
	var here := {}
	for n in nodes:
		if n is Node3D and n.is_inside_tree():
			here[n.get_instance_id()] = n
	for id : int in _known.keys():
		if !here.has(id):
			_take_out(id)
	for id : int in here:
		if !_known.has(id):
			_enter(here[id], id)


static func _take_out(id: int) -> void:
	for k : Vector2i in _known[id]:
		var left : Array = (_index[k] as Array).filter(func(o): return o[3] != id)
		if left.is_empty():
			_index.erase(k)
		else:
			_index[k] = left
	_known.erase(id)


static func _enter(n: Node3D, id: int) -> void:
	var cells := {}
	var xf := n.global_transform
	for o in n.get_meta(&"surface_overlays", []):
		var r : Rect2 = o[0]
		var y : float = o[1]
		var wr := Rect2()
		var first := true
		for c in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
			var w := xf * Vector3(c.x, y, c.y)
			if first:
				wr = Rect2(Vector2(w.x, w.z), Vector2.ZERO)
				first = false
			else:
				wr = wr.expand(Vector2(w.x, w.z))
		var wy := (xf * Vector3(r.get_center().x, y, r.get_center().y)).y
		var entry := [wr, wy, o[2], id]
		for cx in range(floori(wr.position.x / CELL), floori(wr.end.x / CELL) + 1):
			for cz in range(floori(wr.position.y / CELL), floori(wr.end.y / CELL) + 1):
				var k := Vector2i(cx, cz)
				if !_index.has(k):
					_index[k] = []
				_index[k].append(entry)
				cells[k] = true
	_known[id] = cells.keys()


## A resolver for FootstepSurfaceDetector.surface_resolver.
static func resolver(tree: SceneTree) -> Callable:
	return func(result: Dictionary) -> AudioStream: return steps(surface_of(tree, result)[0])
