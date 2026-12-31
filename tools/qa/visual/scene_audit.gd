extends Node
## WP-193 stage 1: the scene audit. Loads each region and checks its 3D content for faults a player would see,
## without rendering, and writes a JSON + Markdown report naming the node path, position and reason of each
## finding. See scene_audit.md for the checks, thresholds and how to read the report.
##
##   timeout 1500 godot --headless --path . res://tools/qa/visual/scene_audit.tscn -- <out_dir> [--only <region>]
##   ... -- <out_dir> --selftest     (planted fixture: each check must catch its plant and pass its control)
##
## Godot 4.2's headless (dummy) renderer keeps no MultiMesh data: every instance transform reads back as the
## identity. Headless runs therefore skip MultiMesh instances in the geometric checks (the report says so). For
## full coverage (cars, litter, trees, lamps are MultiMesh) run the same command under a virtual display with
## the software Vulkan driver; the tool turns the render loop off, so nothing is drawn:
##   VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json xvfb-run -a -s "-screen 0 320x240x24" \
##     godot --path . --resolution 320x240 res://tools/qa/visual/scene_audit.tscn -- <out_dir>

const ALLOW_PATH := "res://tools/qa/visual/scene_audit_allow.json"
const KeeperScript := preload("res://tools/qa/headless_mesh_keeper.gd")

const REGIONS := [
	["taipei", "res://game/world/regions/taipei/taipei_region.tscn"],
	["songshan", "res://game/world/regions/songshan/songshan_region.tscn"],
	["keelung", "res://game/world/regions/keelung/keelung_region.tscn"],
	["tamsui", "res://game/world/regions/tamsui/tamsui_region.tscn"],
	["new_taipei", "res://game/world/regions/new_taipei/new_taipei_landing.tscn"],
]
const CATS := ["floating", "buried", "overlap", "coplanar", "inverted", "texel_density", "invisible_collision", "missing_material"]

## Taipei 101's interiors stream by floor (T101FloorStreamer). At street level only T:1 and P:1 exist; these are
## forced in as well, so the mall, a few office storeys, the observatory and the parking are audited too.
const TAIPEI_FLOORS := ["P:-1", "P:1", "P:2", "P:3", "P:4", "P:5", "T:-1", "T:1", "T:2", "T:3", "T:4", "T:5",
	"T:12", "T:35", "T:60", "T:85", "T:89", "T:91", "K:-2", "K:-3"]

# Thresholds (metres unless noted).
const FLOAT_GAP := 0.15
const BURY_FRAC := 0.25
const BURY_MIN := 0.05
const OWN_FOOT := 0.13
const OVERLAP_FRAC := 0.30
const COPLANAR_EPS := 0.002
const COPLANAR_MIN_AREA := 0.01      # m2 of overlapping coplanar area per node pair
const COPLANAR_MIN_FACE := 0.0005    # m2: smaller triangles are ignored
const PROP_MAX_XZ := 15.0
const PROP_MAX_Y := 10.0
const ASM_MAX_XZ := 7.0              # several meshes under one parent are one prop up to this size
const ASM_MAX_Y := 5.0
const ASM_MAX_PARTS := 40
const TEXEL_RATIO := 4.0
const INVIS_GROW := 0.03
const INVIS_COLUMN := 3.0
const BIG_MESH_TRIS := 1500
const INVERT_SAMPLE := 300
const TEXEL_SAMPLE := 200

var out_dir := "/tmp/scene_audit"
var only := ""
var allow : Dictionary = {}
var mm_readable := false
var keeper : Node = null

# Per-audit state.
var _scene : Node
var _region := ""
var _counts := {}
var _findings : Array = []
var _allowed : Array = []
var _timings := {}
var _mesh_cache := {}
var _visuals : Array = []
var _labels : Array = []
var _shapes : Array = []
var _shape_key := {}
var _shape_hash : SHash
var _vis_hash : SHash
var _units : Array = []
var _space : PhysicsDirectSpaceState3D
var _rq : PhysicsRayQueryParameters3D
var _pq : PhysicsPointQueryParameters3D
var _ray_mask := 0xFFFFFFFF
var _player_mask := 1
var _ignore_bodies := {}
var _mat_ids := {}
var _face_axis_cache := {}


## Uniform grid over x/z; entries larger than 64 cells go to a list every query returns.
class SHash:
	var cell := 8.0
	var cells := {}
	var big : Array = []

	func _init(c: float) -> void:
		cell = c

	func insert(i: int, bb: AABB) -> void:
		var a := Vector2i(floori(bb.position.x / cell), floori(bb.position.z / cell))
		var e := bb.end
		var b := Vector2i(floori(e.x / cell), floori(e.z / cell))
		if (b.x - a.x + 1) * (b.y - a.y + 1) > 64:
			big.append(i)
			return
		for x in range(a.x, b.x + 1):
			for z in range(a.y, b.y + 1):
				var k := Vector2i(x, z)
				if cells.has(k):
					cells[k].append(i)
				else:
					cells[k] = [i]

	func query(bb: AABB) -> Array:
		var seen := {}
		var a := Vector2i(floori(bb.position.x / cell), floori(bb.position.z / cell))
		var e := bb.end
		var b := Vector2i(floori(e.x / cell), floori(e.z / cell))
		for x in range(a.x, b.x + 1):
			for z in range(a.y, b.y + 1):
				var k := Vector2i(x, z)
				if cells.has(k):
					for i in cells[k]:
						seen[i] = true
		for i in big:
			seen[i] = true
		return seen.keys()


## --skip a,b: checks left out. --within x0,z0,x1,z1: the coplanar check looks at faces in this rectangle only (Taipei's, since WP-208, need more than
## 8 GB at once: run it in quarters, each to its own folder).
var skip : Array = []
var within := Rect2()


func _ready() -> void:
	preload("res://tools/qa/visual/hands_off.gd").if_asked(get_tree())
	_main.call_deferred()


func _main() -> void:
	var args := OS.get_cmdline_user_args()
	var selftest := false
	var floors := true
	var i := 0
	while i < args.size():
		var a : String = args[i]
		if a == "--only" and i + 1 < args.size():
			only = args[i + 1]
			i += 2
			continue
		if a == "--skip" and i + 1 < args.size():
			skip = Array((args[i + 1] as String).split(","))
			i += 2
			continue
		if a == "--within" and i + 1 < args.size():
			var w := (args[i + 1] as String).split_floats(",")
			within = Rect2(w[0], w[1], w[2] - w[0], w[3] - w[1])
			i += 2
			continue
		if a == "--selftest":
			selftest = true
		elif a == "--no-floors":
			floors = false
		elif !a.begins_with("--"):
			out_dir = a
		i += 1
	DirAccess.make_dir_recursive_absolute(out_dir)
	if DisplayServer.get_name() != "headless":
		RenderingServer.render_loop_enabled = false   # only the RenderingDevice's MultiMesh storage is wanted
	_setup_game()
	mm_readable = _probe_multimesh()
	print("SCENE AUDIT renderer=", DisplayServer.get_name(), " multimesh_readable=", mm_readable)
	allow = _load_allow()
	if KeeperScript.active():
		keeper = KeeperScript.new()
		keeper.name = "HeadlessMeshKeeper"
		get_tree().root.add_child(keeper)
	var code := 0
	if selftest:
		code = await _selftest()
	else:
		await _regions(floors)
	if is_instance_valid(keeper):
		keeper.before_quit()
	await get_tree().process_frame
	get_tree().quit(code)


func _setup_game() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	XinyiSouth.auto_start_missions = false
	FamiWayPrologue.auto_run = false
	Act1Director.auto_run = false
	Act2Director.auto_run = false
	Act3Director.auto_run = false
	Act3Tamsui.auto_run = false
	Act3Keelung.auto_run = false
	StorySequence.fast = false
	TaipeiRegion.story_clock = false
	get_node("/root/EFTSave").autosave_on_region_change = false


func _probe_multimesh() -> bool:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = BoxMesh.new()
	mm.instance_count = 1
	mm.set_instance_transform(0, Transform3D(Basis(), Vector3(1, 2, 3)))
	return mm.get_instance_transform(0).origin.is_equal_approx(Vector3(1, 2, 3))


func _load_allow() -> Dictionary:
	var txt := FileAccess.get_file_as_string(ALLOW_PATH)
	var d = JSON.parse_string(txt) if txt != "" else null
	if !(d is Dictionary):
		push_warning("scene_audit: no allow file at " + ALLOW_PATH)
		return {"skip_subtrees": [], "allow": []}
	return d


# --------------------------------------------------------------------------------------------- regions

func _regions(floors: bool) -> void:
	for reg in REGIONS:
		if only != "" and reg[0] != only:
			continue
		var t0 := Time.get_ticks_msec()
		print("SCENE AUDIT loading ", reg[0])
		var scene := (load(reg[1]) as PackedScene).instantiate()
		get_tree().root.add_child(scene)
		get_tree().current_scene = scene
		RegionManager._set_current(RegionManager.region_for_scene(reg[1]))
		var settle := await _settle()
		_quiet()
		var notes : Array = ["settled after %d ms at %d nodes" % [settle[0], settle[1]]]
		var streamer := get_tree().get_first_node_in_group(&"t101_streamer")
		if streamer:
			var before : Array = streamer.loaded.keys()
			if floors:
				for k in TAIPEI_FLOORS:
					if !streamer.forced.has(k):
						streamer.forced.append(k)
				streamer.load_now(TAIPEI_FLOORS)
				for f in 30:
					await get_tree().physics_frame
			notes.append("Taipei 101 floor streamer: loaded at street level %s; audited %s" % [str(before), str(streamer.loaded.keys())])
		else:
			notes.append("no streamer: the whole region is instanced at once")
		for f in 10:
			await get_tree().physics_frame
		var res := _audit(scene, reg[0])
		res["notes"] = notes + res.get("notes", [])
		res["load_and_settle_ms"] = Time.get_ticks_msec() - t0
		_write_region(reg[0], res)
		get_tree().current_scene = null
		scene.queue_free()
		_reset_state()
		for f in 20:
			await get_tree().process_frame
	_write_combined()


## Waits until the node count stops changing (regions build over several frames). Returns [ms, nodes].
func _settle() -> Array:
	var t0 := Time.get_ticks_msec()
	for f in 60:
		await get_tree().physics_frame
	var last := -1
	var stable := 0
	for k in 60:
		for f in 15:
			await get_tree().physics_frame
		var n := get_tree().get_node_count()
		stable = stable + 1 if n == last else 0
		last = n
		if stable >= 3:
			break
	return [Time.get_ticks_msec() - t0, last]


func _quiet() -> void:
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var w := Weather.find(get_tree())
	if w:
		w.set_state(Weather.State.CLEAR, true)
		w.set_process(false)


func _reset_state() -> void:
	_mesh_cache.clear()
	_visuals.clear()
	_labels.clear()
	_shapes.clear()
	_shape_key.clear()
	_units.clear()
	_mat_ids.clear()
	_ignore_bodies.clear()
	_face_axis_cache.clear()
	_face_key_cache.clear()
	_opp_grids.clear()


# --------------------------------------------------------------------------------------------- audit

func _audit(scene: Node, region: String) -> Dictionary:
	_reset_state()
	_scene = scene
	_region = region
	_counts = {}
	_findings = []
	_allowed = []
	_timings = {}
	_space = (scene as Node3D).get_world_3d().direct_space_state
	var player := get_tree().get_first_node_in_group("Player") as CollisionObject3D
	_player_mask = player.collision_mask if player else 1
	_counts["player_collision_mask"] = _player_mask
	_ray_mask = _player_mask
	_rq = PhysicsRayQueryParameters3D.new()
	_rq.collision_mask = _ray_mask
	_rq.hit_from_inside = false
	_pq = PhysicsPointQueryParameters3D.new()
	_pq.collision_mask = _ray_mask
	var t := Time.get_ticks_msec()
	_collect(scene)
	_index()
	_timings["collect"] = Time.get_ticks_msec() - t
	t = Time.get_ticks_msec()
	_build_units()
	_timings["units"] = Time.get_ticks_msec() - t
	t = Time.get_ticks_msec()
	if !("floating" in skip): _check_support()
	_timings["floating_buried"] = Time.get_ticks_msec() - t
	t = Time.get_ticks_msec()
	if !("overlap" in skip): _check_overlap()
	_timings["overlap"] = Time.get_ticks_msec() - t
	t = Time.get_ticks_msec()
	if !("coplanar" in skip): _check_coplanar()
	_timings["coplanar"] = Time.get_ticks_msec() - t
	t = Time.get_ticks_msec()
	if !("inverted" in skip): _check_inverted()
	_timings["inverted"] = Time.get_ticks_msec() - t
	t = Time.get_ticks_msec()
	if !("texel_density" in skip): _check_texel()
	_timings["texel_density"] = Time.get_ticks_msec() - t
	t = Time.get_ticks_msec()
	if !("invisible_collision" in skip): _check_invisible()
	_timings["invisible_collision"] = Time.get_ticks_msec() - t
	t = Time.get_ticks_msec()
	if !("missing_material" in skip): _check_materials()
	_timings["missing_material"] = Time.get_ticks_msec() - t
	var per_cat := {}
	for c in CATS:
		per_cat[c] = {"findings": 0, "allowed": 0}
	for f in _findings:
		per_cat[f.category].findings += 1
	for f in _allowed:
		per_cat[f.category].allowed += 1
	_findings.sort_custom(func(a, b): return a.category < b.category or (a.category == b.category and a.value > b.value))
	_allowed.sort_custom(func(a, b): return a.category < b.category or (a.category == b.category and a.value > b.value))
	var notes := []
	if !mm_readable:
		notes.append("MultiMesh instance transforms are not readable with this renderer (headless dummy): MultiMesh instances were left out of floating, buried, overlap, coplanar and invisible-collision checks. Run under xvfb with lavapipe for full coverage (see scene_audit.md).")
	print("SCENE AUDIT %s: %s" % [region, JSON.stringify(per_cat)])
	return {"region": region, "scene": scene.scene_file_path, "renderer": DisplayServer.get_name(), "multimesh_readable": mm_readable,
		"counts": _counts, "per_category": per_cat, "timings_ms": _timings, "findings": _findings, "allowed": _allowed, "notes": notes}


func _count(k: String, n := 1) -> void:
	_counts[k] = _counts.get(k, 0) + n


func _path(n: Node) -> String:
	if n == _scene:
		return "."
	return String(_scene.get_path_to(n)) if _scene.is_ancestor_of(n) else String(n.get_path())


static func _v(p: Vector3) -> Array:
	return [snappedf(p.x, 0.01), snappedf(p.y, 0.01), snappedf(p.z, 0.01)]


## Adds a finding, or an allowed finding when an allow entry matches its category and one of its paths.
func _add(cat: String, sub: String, path: String, pos: Vector3, reason: String, value: float, other := "", extra := {}) -> void:
	var f := {"category": cat, "subtype": sub, "path": path, "position": _v(pos), "reason": reason, "value": snappedf(value, 0.0001)}
	if other != "":
		f["other_path"] = other
	for k in extra:
		f[k] = extra[k]
	var why := _allow_reason(cat, sub, path, other)
	if why != "":
		f["allowed_by"] = why
		_allowed.append(f)
	else:
		_findings.append(f)


func _allow_reason(cat: String, sub: String, path: String, other: String) -> String:
	var lp := path.to_lower()
	var lo := other.to_lower()
	for e in allow.get("allow", []):
		var cats : Array = e.get("categories", [])
		if !cats.is_empty() and !cats.has(cat):
			continue
		if e.has("subtype") and e.subtype != sub:
			continue
		if e.has("regions") and !(e.regions as Array).has(_region):
			continue
		var pat := String(e.get("match", "")).to_lower()
		if pat == "":
			continue
		if e.has("match_both") and other != "":
			var pat2 := String(e.match_both).to_lower()
			if (lp.contains(pat) and lo.contains(pat2)) or (lo.contains(pat) and lp.contains(pat2)):
				return "%s: %s" % [e.match + "+" + e.match_both, e.get("reason", "")]
			continue
		if lp.contains(pat) or (e.get("either", false) and lo.contains(pat)):
			return "%s: %s" % [e.match, e.get("reason", "")]
	return ""


# --------------------------------------------------------------------------------------------- collect

func _skip_subtree(n: Node) -> bool:
	if n is CharacterBody3D or n is CanvasLayer or n is Control:
		return true
	for s in allow.get("skip_subtrees", []):
		if String(n.name) == String(s.get("name", "")):
			return true
	return false


func _collect(root: Node) -> void:
	var stack : Array = [root]
	while !stack.is_empty():
		var n : Node = stack.pop_back()
		if n != root and _skip_subtree(n):
			_count("skipped_subtrees (characters, player, UI, weather; see allow file)")
			if n is CollisionObject3D:
				_ignore_bodies[n.get_instance_id()] = true
			for b in n.find_children("*", "CollisionObject3D", true, false):
				_ignore_bodies[b.get_instance_id()] = true
			continue
		if n is MeshInstance3D:
			_add_mi(n)
		elif n is MultiMeshInstance3D:
			_add_mmi(n)
		elif n is Label3D:
			if (n as Label3D).is_visible_in_tree():
				_labels.append(n)
		elif n is CSGShape3D:
			_count("csg_shapes_not_checked")
		if n is CollisionObject3D:
			_add_body(n)
		for c in n.get_children():
			stack.append(c)


func _effective_mats(g: GeometryInstance3D, mesh: Mesh) -> Array:
	var out := []
	for s in mesh.get_surface_count():
		var m : Material = g.material_override
		if m == null and g is MeshInstance3D:
			m = (g as MeshInstance3D).get_surface_override_material(s)
		if m == null:
			m = mesh.surface_get_material(s)
		out.append(m)
	return out


func _mat_id(m: Material) -> int:
	if m == null:
		return 0
	var id := m.get_instance_id()
	if !_mat_ids.has(id):
		_mat_ids[id] = _mat_ids.size() + 1
	return _mat_ids[id]


func _add_mi(mi: MeshInstance3D) -> void:
	if !mi.is_visible_in_tree() or mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
		_count("meshes_hidden_skipped")
		return
	if mi.mesh == null or mi.mesh.get_surface_count() == 0:
		_count("meshes_empty_skipped")
		return
	if mi.visibility_range_begin > 0.0:
		_count("far_lod_skipped")
		return
	var xf := mi.global_transform
	_visuals.append({"kind": "mi", "node": mi, "idx": -1, "mesh": mi.mesh, "xf": xf, "aabb": xf * mi.mesh.get_aabb(),
		"path": _path(mi), "mats": _effective_mats(mi, mi.mesh), "geo": true})
	_count("mesh_instances_examined")


func _add_mmi(mmi: MultiMeshInstance3D) -> void:
	if !mmi.is_visible_in_tree() or mmi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
		_count("multimesh_hidden_skipped")
		return
	var mm := mmi.multimesh
	if mm == null or mm.mesh == null or mm.mesh.get_surface_count() == 0 or mm.transform_format != MultiMesh.TRANSFORM_3D:
		_count("multimesh_empty_skipped")
		return
	if mmi.visibility_range_begin > 0.0 or String(mmi.name).ends_with("_far"):
		_count("far_lod_skipped")
		return
	var n := mm.instance_count if mm.visible_instance_count < 0 else mini(mm.visible_instance_count, mm.instance_count)
	var mats := _effective_mats(mmi, mm.mesh)
	var gxf := mmi.global_transform
	var path := _path(mmi)
	_count("multimesh_nodes_examined")
	if !mm_readable:
		_visuals.append({"kind": "mm", "node": mmi, "idx": -1, "mesh": mm.mesh, "xf": gxf, "aabb": gxf * mm.mesh.get_aabb(),
			"path": path, "mats": mats, "geo": false})
		_count("multimesh_instances_unreadable", n)
		return
	var maabb := mm.mesh.get_aabb()
	for j in n:
		var xf := gxf * mm.get_instance_transform(j)
		_visuals.append({"kind": "mm", "node": mmi, "idx": j, "mesh": mm.mesh, "xf": xf, "aabb": xf * maabb,
			"path": "%s#%d" % [path, j], "mats": mats, "geo": true})
	_count("multimesh_instances_examined", n)


func _add_body(b: CollisionObject3D) -> void:
	if b is Area3D:
		return
	if _ignore_bodies.has(b.get_instance_id()):
		return
	var bxf := b.global_transform
	var path := _path(b)
	for owner_id in b.get_shape_owners():
		if b.is_shape_owner_disabled(owner_id):
			continue
		var oxf := bxf * b.shape_owner_get_transform(owner_id)
		for k in b.shape_owner_get_shape_count(owner_id):
			var sh := b.shape_owner_get_shape(owner_id, k)
			var si := b.shape_owner_get_shape_index(owner_id, k)
			var local = _shape_local_aabb(sh)
			if local == null:
				_count("shapes_unsupported_kind")
				continue
			var key := "%d:%d" % [b.get_instance_id(), si]
			_shape_key[key] = _shapes.size()
			_shapes.append({"body": b, "shape": sh, "xf": oxf, "local": local, "aabb": oxf * (local as AABB), "si": si, "key": key,
				"path": path, "layer": b.collision_layer, "concave": sh is ConcavePolygonShape3D, "static": b is StaticBody3D or b is AnimatableBody3D})


func _shape_local_aabb(sh: Shape3D):
	if sh is BoxShape3D:
		var s : Vector3 = (sh as BoxShape3D).size
		return AABB(-s * 0.5, s)
	if sh is SphereShape3D:
		var r : float = (sh as SphereShape3D).radius
		return AABB(Vector3(-r, -r, -r), Vector3(r, r, r) * 2.0)
	if sh is CapsuleShape3D:
		var c := sh as CapsuleShape3D
		return AABB(Vector3(-c.radius, -c.height * 0.5, -c.radius), Vector3(c.radius * 2.0, c.height, c.radius * 2.0))
	if sh is CylinderShape3D:
		var c := sh as CylinderShape3D
		return AABB(Vector3(-c.radius, -c.height * 0.5, -c.radius), Vector3(c.radius * 2.0, c.height, c.radius * 2.0))
	if sh is ConvexPolygonShape3D:
		return _points_aabb((sh as ConvexPolygonShape3D).points)
	if sh is ConcavePolygonShape3D:
		return _points_aabb((sh as ConcavePolygonShape3D).get_faces())
	return null


static func _points_aabb(pts: PackedVector3Array):
	if pts.is_empty():
		return null
	var lo := pts[0]
	var hi := pts[0]
	for p in pts:
		lo = Vector3(minf(lo.x, p.x), minf(lo.y, p.y), minf(lo.z, p.z))
		hi = Vector3(maxf(hi.x, p.x), maxf(hi.y, p.y), maxf(hi.z, p.z))
	return AABB(lo, hi - lo)


func _index() -> void:
	_shape_hash = SHash.new(8.0)
	for i in _shapes.size():
		_shape_hash.insert(i, _shapes[i].aabb)
	_vis_hash = SHash.new(8.0)
	for i in _visuals.size():
		if _visuals[i].geo:
			_vis_hash.insert(i, _visuals[i].aabb)
	_count("collision_shapes_indexed", _shapes.size())
	_count("label3d_examined", _labels.size())


# --------------------------------------------------------------------------------------------- mesh data

## Triangle soup of a mesh in its own space, per surface: {v, n, uv} expanded from indices; plus a lazy grid.
func _mesh_info(mesh: Mesh) -> Dictionary:
	var id := mesh.get_instance_id()
	if _mesh_cache.has(id):
		return _mesh_cache[id]
	var info := {"surfs": [], "tris": 0, "aabb": mesh.get_aabb(), "grid": null, "axis": null}
	for s in mesh.get_surface_count():
		var sd := {"v": PackedVector3Array(), "n": PackedVector3Array(), "uv": PackedVector2Array(), "name": ""}
		var tri := true
		if mesh is ArrayMesh:
			tri = (mesh as ArrayMesh).surface_get_primitive_type(s) == Mesh.PRIMITIVE_TRIANGLES
			sd.name = (mesh as ArrayMesh).surface_get_name(s)
		if mesh is ImmediateMesh:
			tri = false
		if tri:
			var a := mesh.surface_get_arrays(s)
			if a.size() > Mesh.ARRAY_INDEX and a[Mesh.ARRAY_VERTEX] != null:
				var verts : PackedVector3Array = a[Mesh.ARRAY_VERTEX]
				var norms : PackedVector3Array = a[Mesh.ARRAY_NORMAL] if a[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
				var uvs : PackedVector2Array = a[Mesh.ARRAY_TEX_UV] if a[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
				var idx = a[Mesh.ARRAY_INDEX]
				if idx != null and (idx as PackedInt32Array).size() > 0:
					var ii : PackedInt32Array = idx
					var v := PackedVector3Array()
					v.resize(ii.size())
					var hn := norms.size() == verts.size()
					var hu := uvs.size() == verts.size()
					var nn := PackedVector3Array()
					var uu := PackedVector2Array()
					if hn:
						nn.resize(ii.size())
					if hu:
						uu.resize(ii.size())
					for k in ii.size():
						var q := ii[k]
						v[k] = verts[q]
						if hn:
							nn[k] = norms[q]
						if hu:
							uu[k] = uvs[q]
					sd.v = v
					sd.n = nn
					sd.uv = uu
				else:
					var cnt := verts.size() - verts.size() % 3
					sd.v = verts.slice(0, cnt)
					sd.n = norms.slice(0, cnt) if norms.size() == verts.size() else PackedVector3Array()
					sd.uv = uvs.slice(0, cnt) if uvs.size() == verts.size() else PackedVector2Array()
		info.surfs.append(sd)
		info.tris += (sd.v as PackedVector3Array).size() / 3
	_mesh_cache[id] = info
	return info


## Grid of a big mesh's triangles in mesh space: Vector3i cell -> flat [surface, first vertex] pairs.
func _mesh_grid(info: Dictionary) -> Dictionary:
	if info.grid != null:
		return info.grid
	var bb : AABB = info.aabb
	var cs := maxf(maxf(bb.size.x, maxf(bb.size.y, bb.size.z)) / 32.0, 1.0)
	var cells := {}
	for s in info.surfs.size():
		var v : PackedVector3Array = info.surfs[s].v
		for k in range(0, v.size(), 3):
			var p0 := v[k]
			var p1 := v[k + 1]
			var p2 := v[k + 2]
			var lo := Vector3(minf(p0.x, minf(p1.x, p2.x)), minf(p0.y, minf(p1.y, p2.y)), minf(p0.z, minf(p1.z, p2.z)))
			var hi := Vector3(maxf(p0.x, maxf(p1.x, p2.x)), maxf(p0.y, maxf(p1.y, p2.y)), maxf(p0.z, maxf(p1.z, p2.z)))
			var a := Vector3i((lo / cs).floor())
			var b := Vector3i((hi / cs).floor())
			for x in range(a.x, b.x + 1):
				for y in range(a.y, b.y + 1):
					for z in range(a.z, b.z + 1):
						var key := Vector3i(x, y, z)
						if cells.has(key):
							cells[key].append(s)
							cells[key].append(k)
						else:
							cells[key] = [s, k]
	info.grid = {"cs": cs, "cells": cells}
	return info.grid


## Does any triangle of the candidate visuals (not in [param excl]) intersect [param box] (in the space of
## [param frame], which maps box space to world)? With [param outer], a triangle lying flat on a face of
## [param outer] and facing into it (a neighbour's surface touching it: the ground under a collider, a wall
## behind one) does not count.
func _any_tri(frame: Transform3D, box: AABB, outer, excl: Dictionary, cand: Array) -> bool:
	var inv := frame.affine_inverse()
	var wbox := frame * box
	var c := box.get_center()
	var h := box.size * 0.5
	for vi in cand:
		if excl.has(vi):
			continue
		var vis : Dictionary = _visuals[vi]
		if !vis.geo or !(vis.aabb as AABB).intersects(wbox):
			continue
		var info := _mesh_info(vis.mesh)
		var m : Transform3D = inv * (vis.xf as Transform3D)
		var flip := m.basis.determinant() < 0.0
		if info.tris > BIG_MESH_TRIS:
			var g := _mesh_grid(info)
			var lbox : AABB = (vis.xf as Transform3D).affine_inverse() * wbox
			var cs : float = g.cs
			var a := Vector3i((lbox.position / cs).floor())
			var b := Vector3i((lbox.end / cs).floor())
			var ia : AABB = info.aabb
			a = a.clamp(Vector3i((ia.position / cs).floor()), Vector3i((ia.end / cs).floor()))
			b = b.clamp(Vector3i((ia.position / cs).floor()), Vector3i((ia.end / cs).floor()))
			var cells : Dictionary = g.cells
			for x in range(a.x, b.x + 1):
				for y in range(a.y, b.y + 1):
					for z in range(a.z, b.z + 1):
						var key := Vector3i(x, y, z)
						if !cells.has(key):
							continue
						var lst : Array = cells[key]
						for q in range(0, lst.size(), 2):
							var v : PackedVector3Array = info.surfs[lst[q]].v
							var k : int = lst[q + 1]
							if _tri_counts(m * v[k], m * v[k + 1], m * v[k + 2], c, h, outer, flip):
								return true
		else:
			for sd in info.surfs:
				var v : PackedVector3Array = sd.v
				for k in range(0, v.size(), 3):
					if _tri_counts(m * v[k], m * v[k + 1], m * v[k + 2], c, h, outer, flip):
						return true
	return false


func _tri_counts(a: Vector3, b: Vector3, d: Vector3, c: Vector3, h: Vector3, outer, flip: bool) -> bool:
	if !_tri_box(c, h, a, b, d):
		return false
	if outer == null:
		return true
	var ob : AABB = outer
	var n := (d - a).cross(b - a)
	if flip:
		n = -n
	var ln := n.length()
	if ln < 1e-9:
		return false
	n /= ln
	for ax in 3:
		for side in [-1.0, 1.0]:
			var plane : float = ob.end[ax] if side > 0.0 else ob.position[ax]
			if absf(a[ax] - plane) < INVIS_GROW and absf(b[ax] - plane) < INVIS_GROW and absf(d[ax] - plane) < INVIS_GROW:
				if n[ax] * side < -0.5:
					return false
	return true


## Triangle / axis-aligned box overlap (separating axes, Akenine-Moller).
static func _tri_box(c: Vector3, h: Vector3, a: Vector3, b: Vector3, d: Vector3) -> bool:
	var v0 := a - c
	var v1 := b - c
	var v2 := d - c
	if minf(v0.x, minf(v1.x, v2.x)) > h.x or maxf(v0.x, maxf(v1.x, v2.x)) < -h.x:
		return false
	if minf(v0.y, minf(v1.y, v2.y)) > h.y or maxf(v0.y, maxf(v1.y, v2.y)) < -h.y:
		return false
	if minf(v0.z, minf(v1.z, v2.z)) > h.z or maxf(v0.z, maxf(v1.z, v2.z)) < -h.z:
		return false
	var e0 := v1 - v0
	var e1 := v2 - v1
	var e2 := v0 - v2
	var n := e0.cross(e1)
	if absf(n.dot(v0)) > h.x * absf(n.x) + h.y * absf(n.y) + h.z * absf(n.z) + 1e-7:
		return false
	for e in [e0, e1, e2]:
		if !_sep(Vector3(0, -e.z, e.y), v0, v1, v2, h):
			return false
		if !_sep(Vector3(e.z, 0, -e.x), v0, v1, v2, h):
			return false
		if !_sep(Vector3(-e.y, e.x, 0), v0, v1, v2, h):
			return false
	return true


static func _sep(ax: Vector3, v0: Vector3, v1: Vector3, v2: Vector3, h: Vector3) -> bool:
	var p0 := ax.dot(v0)
	var p1 := ax.dot(v1)
	var p2 := ax.dot(v2)
	var r := h.x * absf(ax.x) + h.y * absf(ax.y) + h.z * absf(ax.z)
	return !(minf(p0, minf(p1, p2)) > r + 1e-6 or maxf(p0, maxf(p1, p2)) < -r - 1e-6)


static func _vol(bb: AABB) -> float:
	return maxf(bb.size.x, 0.01) * maxf(bb.size.y, 0.01) * maxf(bb.size.z, 0.01)


# --------------------------------------------------------------------------------------------- units (props)

## Props: each small MeshInstance3D, merged with its siblings up to the highest parent that is still one small
## object (a scooter of 13 meshes is one prop); and each MultiMesh instance.
func _build_units() -> void:
	var sub := {}
	for vi in _visuals.size():
		var v : Dictionary = _visuals[vi]
		if v.kind != "mi":
			continue
		var p : Node = v.node
		while p != null and p != _scene:
			var id := p.get_instance_id()
			if sub.has(id):
				sub[id][0] = (sub[id][0] as AABB).merge(v.aabb)
				sub[id][1] += 1
				sub[id][2].append(vi)
			else:
				sub[id] = [v.aabb, 1, [vi]]
			p = p.get_parent()
	var by_root := {}
	for vi in _visuals.size():
		var v : Dictionary = _visuals[vi]
		if !v.geo:
			continue
		var bb : AABB = v.aabb
		if maxf(bb.size.x, bb.size.z) > PROP_MAX_XZ or bb.size.y > PROP_MAX_Y:
			_count("large_meshes_not_props")
			continue
		if v.kind == "mm":
			var mesh_aabb : AABB = (v.mesh as Mesh).get_aabb()
			_units.append({"root": null, "parts": [vi], "aabb": bb, "frame": v.xf, "local": mesh_aabb, "path": v.path})
			_count("prop_units_multimesh")
			continue
		var r : Node = v.node
		var p : Node = r.get_parent()
		while p is Node3D and p != _scene and sub.has(p.get_instance_id()) and p.get_child_count() <= 60:
			var s : Array = sub[p.get_instance_id()]
			var sbb : AABB = s[0]
			if s[1] > ASM_MAX_PARTS or maxf(sbb.size.x, sbb.size.z) > ASM_MAX_XZ or sbb.size.y > ASM_MAX_Y:
				break
			r = p
			p = p.get_parent()
		var rid := r.get_instance_id()
		if by_root.has(rid):
			continue
		by_root[rid] = true
		var parts : Array = sub[rid][2] if sub.has(rid) else [vi]
		var frame : Transform3D = (r as Node3D).global_transform
		var inv := frame.affine_inverse()
		var local := AABB()
		var first := true
		for pi in parts:
			var pv : Dictionary = _visuals[pi]
			var lb : AABB = (inv * (pv.xf as Transform3D)) * (pv.mesh as Mesh).get_aabb()
			local = lb if first else local.merge(lb)
			first = false
		var ubb : AABB = sub[rid][0] if sub.has(rid) else bb
		_units.append({"root": r, "parts": parts, "aabb": ubb, "frame": frame, "local": local, "path": _path(r)})
		_count("prop_units_meshinstance")


func _own_shapes(u: Dictionary) -> Dictionary:
	var own := {}
	var bb : AABB = u.aabb
	var g := bb.grow(0.3)
	var uvol := _vol(bb)
	var root : Node = u.root
	for si in _shape_hash.query(g):
		var s : Dictionary = _shapes[si]
		if root != null and (root == s.body or root.is_ancestor_of(s.body)):
			own[s.key] = true
			continue
		var sb : AABB = s.aabb
		if !g.intersects(sb):
			continue
		# A collider no wider than the prop (plus 30 cm) that spans at least 30% of its height is its own
		# (bollards, cars and crates in shared collider bodies); a wider one is the ground or a neighbour.
		var fits := sb.position.x >= g.position.x and sb.end.x <= g.end.x and sb.position.z >= g.position.z and sb.end.z <= g.end.z
		var vover := minf(sb.end.y, bb.end.y) - maxf(sb.position.y, bb.position.y)
		if fits and vover >= 0.3 * bb.size.y and sb.end.y <= g.end.y:
			own[s.key] = true
			continue
		var svol := _vol(sb)
		if svol > 3.0 * uvol + 0.05:
			continue
		if sb.position.y < bb.position.y - 0.1 or sb.end.y < bb.position.y + 0.3 * bb.size.y:
			continue
		if _vol(g.intersection(sb)) >= 0.6 * svol:
			own[s.key] = true
	return own


func _shape_of(r: Dictionary):
	var key := "%d:%d" % [r.collider_id, r.shape]
	return _shapes[_shape_key[key]] if _shape_key.has(key) else null


func _ray(from: Vector3, to: Vector3, own: Dictionary, back: bool) -> Dictionary:
	_rq.hit_back_faces = back
	var dir := (to - from).normalized()
	for it in 10:
		_rq.from = from
		_rq.to = to
		var r := _space.intersect_ray(_rq)
		_count("rays_cast")
		if r.is_empty():
			return {}
		var key := "%d:%d" % [r.collider_id, r.shape]
		if !own.has(key) and !_ignore_bodies.has(r.collider_id):
			return r
		from = r.position + dir * 0.01
		if (to - from).dot(dir) <= 0.0:
			return {}
	return {}


## Is the hit a ground-like surface for the prop: a trimesh, or a convex shape that covers the prop's footprint
## and whose top is below the prop's top (the ground it sank into, not a wall it stands against)?
func _groundlike(r: Dictionary, u: Dictionary) -> bool:
	var s = _shape_of(r)
	if s == null:
		return true
	if s.concave:
		return true
	var sb : AABB = s.aabb
	var ub : AABB = u.aabb
	if sb.end.y > ub.end.y + 0.05:
		return false
	return sb.size.x >= 0.9 * ub.size.x and sb.size.z >= 0.9 * ub.size.z and sb.size.x * sb.size.z >= 1.5 * maxf(ub.size.x * ub.size.z, 0.01)


func _check_support() -> void:
	for u in _units:
		var own := _own_shapes(u)
		u["own"] = own
		var bb : AABB = u.aabb
		var bottom := bb.position.y
		var h := bb.size.y
		var c := bb.get_center()
		var yc := bottom + clampf(h * 0.5, 0.05, 1.0)
		var excl := {}
		for pi in u.parts:
			excl[pi] = true
		_count("support_units_checked")
		# Floating: the lowest gap under five footprint points.
		var pts := [Vector2(c.x, c.z)]
		for dx in [-0.25, 0.25]:
			for dz in [-0.25, 0.25]:
				pts.append(Vector2(c.x + dx * bb.size.x, c.z + dz * bb.size.z))
		var min_gap := INF
		var hit_any := false
		var below := {}
		for p in pts:
			var r := _ray(Vector3(p.x, yc, p.y), Vector3(p.x, bottom - 30.0, p.y), own, false)
			if r.is_empty():
				continue
			hit_any = true
			var gap := bottom - (r.position as Vector3).y
			if gap < min_gap:
				min_gap = gap
				below = r
		if !hit_any or min_gap > FLOAT_GAP:
			_floating(u, own, excl, hit_any, min_gap, below)
		# Buried: the ground under the centre against the prop's height.
		_buried(u, own)


func _floating(u: Dictionary, own: Dictionary, excl: Dictionary, hit_any: bool, gap: float, below: Dictionary) -> void:
	var bb : AABB = u.aabb
	var c := bb.get_center()
	var bottom := bb.position.y
	# Attached to a wall or hung from a ceiling: a collider within 8 cm beside or above it.
	var mid := Vector3(c.x, bottom + bb.size.y * 0.5, c.z)
	for d in [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]:
		var reach : float = absf((bb.size * 0.5).dot(d)) + 0.08
		var r := _ray(mid, mid + d * reach, own, true)
		if !r.is_empty():
			_count("floating_skipped_attached_to_wall")
			return
	if !_ray(Vector3(c.x, bb.end.y - 0.01, c.z), Vector3(c.x, bb.end.y + 0.08, c.z), own, true).is_empty():
		_count("floating_skipped_hung_from_above")
		return
	# Resting on a visible surface that has no collider (a kerb or slab drawn but not solid).
	var sup := AABB(Vector3(c.x - bb.size.x * 0.4, bottom - FLOAT_GAP, c.z - bb.size.z * 0.4), Vector3(bb.size.x * 0.8, FLOAT_GAP + 0.02, bb.size.z * 0.8))
	if _any_tri(Transform3D.IDENTITY, sup, null, excl, _vis_hash.query(sup)):
		_count("floating_skipped_rests_on_mesh_without_collider")
		return
	# Touching another mesh (a bracket sign on a wall mesh, a lamp on its post): attached.
	var side := bb.grow(0.05)
	if _any_tri(Transform3D.IDENTITY, side, null, excl, _vis_hash.query(side)):
		_count("floating_skipped_touches_other_mesh")
		return
	if hit_any:
		_add("floating", "gap", u.path, Vector3(c.x, bottom, c.z), "bottom is %.2f m above the nearest collider below (%s; all 5 footprint rays), touches no wall, ceiling or other mesh" % [gap, _hit_desc(below)],
			gap, "", {"size": _v(bb.size)})
	else:
		_add("floating", "nothing_below", u.path, Vector3(c.x, bottom, c.z), "no collider within 30 m below any footprint point and no mesh under it", 30.0, "", {"size": _v(bb.size)})


func _buried(u: Dictionary, own: Dictionary) -> void:
	var bb : AABB = u.aabb
	var c := bb.get_center()
	var bottom := bb.position.y
	var h := bb.size.y
	if h > 3.0:
		_count("buried_skipped_taller_than_3m (spans floors: escalators, shells)")
		return
	if minf(bb.size.x, bb.size.z) < 0.05:
		_count("buried_skipped_flat_vertical (posters, bands on walls)")
		return
	var inside := false
	var surface := ""
	_pq.position = Vector3(c.x, bottom + minf(0.02, h * 0.2), c.z)
	for r in _space.intersect_point(_pq, 16):
		var key := "%d:%d" % [r.collider_id, r.shape]
		if own.has(key) or _ignore_bodies.has(r.collider_id):
			continue
		if _groundlike({"collider_id": r.collider_id, "shape": r.shape}, u):
			inside = true
			surface = "inside " + _hit_desc({"collider_id": r.collider_id, "shape": r.shape, "collider": r.collider})
			break
	var y_u := NAN
	if !inside and h > 0.04:
		var up := _ray(Vector3(c.x, bottom + 0.005, c.z), Vector3(c.x, bottom + h * 0.6, c.z), own, true)
		if !up.is_empty() and _groundlike(up, u):
			y_u = (up.position as Vector3).y
			surface = _hit_desc(up)
	if !inside and is_nan(y_u):
		return
	var sunk := 0.0
	var by := surface
	var dn := _ray(Vector3(c.x, bb.end.y - 0.001, c.z), Vector3(c.x, bottom + 0.001, c.z), own, false)
	if !dn.is_empty() and _groundlike(dn, u):
		sunk = (dn.position as Vector3).y - bottom
		by = _hit_desc(dn)
	elif inside:
		sunk = h
	else:
		sunk = y_u - bottom
	if sunk > maxf(BURY_FRAC * h, BURY_MIN):
		# What it is sunk in stands on the same foot: that is its own solid block (a stall's, a car's), kept in another node.
		var foot := _ray(Vector3(c.x, bottom + minf(sunk * 0.5, 0.4), c.z), Vector3(c.x, bottom - 0.35, c.z), own, true)
		if !foot.is_empty() and absf((foot.position as Vector3).y - bottom) < OWN_FOOT:
			_count("buried_skipped_in_its_own_solid (which stands on the same foot)")
			return
		_add("buried", "sunk", u.path, Vector3(c.x, bottom, c.z), "%.0f%% of its %.2f m height (%.2f m) is below the surface under its centre (%s)" % [100.0 * sunk / maxf(h, 0.001), h, sunk, by],
			sunk / maxf(h, 0.001), "", {"size": _v(bb.size)})


func _hit_desc(r: Dictionary) -> String:
	var s = _shape_of(r)
	if s == null:
		return "collider %s" % str(r.get("collider"))
	return "%s [shape %d] %s" % [s.path, s.si, (s.shape as Shape3D).get_class()]


# --------------------------------------------------------------------------------------------- overlap

func _check_overlap() -> void:
	var solid : Array = []
	for i in _units.size():
		if !(_units[i].own as Dictionary).is_empty():
			solid.append(i)
	_count("overlap_solid_units", solid.size())
	var h := SHash.new(6.0)
	for k in solid.size():
		h.insert(k, _units[solid[k]].aabb)
	for k in solid.size():
		var a : Dictionary = _units[solid[k]]
		for m in h.query(a.aabb):
			if m <= k:
				continue
			var b : Dictionary = _units[solid[m]]
			if !(a.aabb as AABB).intersects(b.aabb):
				continue
			var ra : Node = a.root
			var rb : Node = b.root
			if ra != null and rb != null and (ra.is_ancestor_of(rb) or rb.is_ancestor_of(ra)):
				continue
			_count("overlap_pairs_tested")
			var frac := _obb_overlap(a, b)
			if frac < OVERLAP_FRAC:
				continue
			# Boxes are loose (a tree's box is mostly air under its canopy): the other's triangles must pass
			# through the inner 80% of each box.
			if !_tris_inside(a, b) or !_tris_inside(b, a):
				_count("overlap_box_only_no_triangle_contact")
				continue
			var p := (a.aabb as AABB).intersection(b.aabb).get_center()
			_add("overlap", "interpenetrate", a.path, p, "%.0f%% of the smaller prop's box is inside the other (%s), and each one's triangles pass through the other's inner box" % [frac * 100.0, b.path], frac, b.path)


## Do [param other]'s triangles pass through the inner 80% of [param u]'s oriented box?
func _tris_inside(u: Dictionary, other: Dictionary) -> bool:
	var l : AABB = u.local
	var inner := AABB(l.position + l.size * 0.1, l.size * 0.8)
	return _any_tri(u.frame, inner, null, {}, other.parts)


## Fraction of the smaller oriented box inside the other, sampled on a 5x5x5 grid.
func _obb_overlap(a: Dictionary, b: Dictionary) -> float:
	var va := _vol(AABB(Vector3.ZERO, (a.frame as Transform3D).basis.get_scale() * (a.local as AABB).size))
	var vb := _vol(AABB(Vector3.ZERO, (b.frame as Transform3D).basis.get_scale() * (b.local as AABB).size))
	var s : Dictionary = a if va <= vb else b
	var o : Dictionary = b if va <= vb else a
	var sl : AABB = s.local
	var ol : AABB = (o.local as AABB).grow(-0.01)
	var m : Transform3D = (o.frame as Transform3D).affine_inverse() * (s.frame as Transform3D)
	var inside := 0
	for x in 5:
		for y in 5:
			for z in 5:
				var p := sl.position + sl.size * Vector3((x + 0.5) / 5.0, (y + 0.5) / 5.0, (z + 0.5) / 5.0)
				if ol.has_point(m * p):
					inside += 1
	return inside / 125.0


# --------------------------------------------------------------------------------------------- coplanar

## Faces of a mesh whose normal is along a mesh axis (box faces), per surface: PackedInt32Array of first vertices.
func _axis_faces(info: Dictionary) -> Array:
	if info.axis != null:
		return info.axis
	var out := []
	for sd in info.surfs:
		var v : PackedVector3Array = sd.v
		var lst := PackedInt32Array()
		for k in range(0, v.size(), 3):
			var n := (v[k + 2] - v[k]).cross(v[k + 1] - v[k])
			var l := n.length()
			if l < 2.0 * COPLANAR_MIN_FACE:
				continue
			n /= l
			if absf(n.x) > 0.999 or absf(n.y) > 0.999 or absf(n.z) > 0.999:
				lst.append(k)
		out.append(lst)
	info.axis = out
	return out


func _check_coplanar() -> void:
	var f_owner := PackedInt32Array()
	var f_mat := PackedInt32Array()
	var f_off := PackedFloat32Array()
	var f_poly : Array = []
	var f_box : Array = []
	var groups := {}
	for vi in _visuals.size():
		var vis : Dictionary = _visuals[vi]
		if !vis.geo:
			continue
		var info := _mesh_info(vis.mesh)
		var axf := _axis_faces(info)
		var xf : Transform3D = vis.xf
		var flip := xf.basis.determinant() < 0.0
		for s in axf.size():
			var lst : PackedInt32Array = axf[s]
			if lst.is_empty():
				continue
			var v : PackedVector3Array = info.surfs[s].v
			var mid := _mat_id(vis.mats[s])
			for k in lst:
				var A := xf * v[k]
				if within.has_area() and !within.has_point(Vector2(A.x, A.z)):
					continue
				var B := xf * v[k + 1]
				var C := xf * v[k + 2]
				var n := (C - A).cross(B - A)
				var l := n.length()
				if l < 2.0 * COPLANAR_MIN_FACE:
					continue
				n /= l
				if flip:
					n = -n
				var ax := 0
				if absf(n.y) > 0.999:
					ax = 1
				elif absf(n.z) > 0.999:
					ax = 2
				elif absf(n.x) <= 0.999:
					continue
				var side := 1 if n[ax] > 0.0 else 0
				var off := (A[ax] + B[ax] + C[ax]) / 3.0
				var u := (ax + 1) % 3
				var w := (ax + 2) % 3
				var poly := PackedVector2Array([Vector2(A[u], A[w]), Vector2(B[u], B[w]), Vector2(C[u], C[w])])
				var key := Vector3i(ax * 2 + side, floori(off / COPLANAR_EPS), 0)
				var fi := f_owner.size()
				f_owner.append(vi)
				f_mat.append(mid)
				f_off.append(off)
				f_poly.append(poly)
				var lo := Vector2(minf(poly[0].x, minf(poly[1].x, poly[2].x)), minf(poly[0].y, minf(poly[1].y, poly[2].y)))
				var hi := Vector2(maxf(poly[0].x, maxf(poly[1].x, poly[2].x)), maxf(poly[0].y, maxf(poly[1].y, poly[2].y)))
				f_box.append(Rect2(lo, hi - lo))
				if groups.has(key):
					groups[key].append(fi)
				else:
					groups[key] = [fi]
	_count("coplanar_axis_faces_examined", f_owner.size())
	var agg := {}
	var hidden_area := 0.0
	_opp_grids.clear()
	var levels := LEVELS
	for key in groups:
		var g0 : Array = groups[key]
		var nxt := Vector3i(key.x, key.y + 1, 0)
		var g1 : Array = groups[nxt] if groups.has(nxt) else []
		var faces : Array = g0 + g1
		if faces.size() < 2:
			continue
		var owners := {}
		for fi in faces:
			owners[f_owner[fi]] = true
		if owners.size() < 2:
			var mats := {}
			for fi in faces:
				mats[f_mat[fi]] = true
			if mats.size() < 2:
				continue
		_count("coplanar_plane_groups_compared")
		var n0 := g0.size()
		# Hierarchical grid: each face goes in the level whose cell is at least its size.
		var grids := []
		for L in levels:
			grids.append({})
		var flevel := PackedInt32Array()
		flevel.resize(faces.size())
		for i in faces.size():
			var r : Rect2 = f_box[faces[i]]
			var ext := maxf(r.size.x, r.size.y)
			var lv := 0
			while lv < levels.size() - 1 and ext > levels[lv]:
				lv += 1
			flevel[i] = lv
			var L : float = levels[lv]
			var a := Vector2i(floori(r.position.x / L), floori(r.position.y / L))
			var b := Vector2i(floori(r.end.x / L), floori(r.end.y / L))
			for x in range(a.x, b.x + 1):
				for y in range(a.y, b.y + 1):
					var ck := Vector2i(x, y)
					if grids[lv].has(ck):
						grids[lv][ck].append(i)
					else:
						grids[lv][ck] = [i]
		for i in faces.size():
			var fi : int = faces[i]
			var r : Rect2 = f_box[fi]
			var seen := {}
			for lv in range(flevel[i], levels.size()):
				var L : float = levels[lv]
				var a := Vector2i(floori(r.position.x / L), floori(r.position.y / L))
				var b := Vector2i(floori(r.end.x / L), floori(r.end.y / L))
				var gd : Dictionary = grids[lv]
				for x in range(a.x, b.x + 1):
					for y in range(a.y, b.y + 1):
						var ck := Vector2i(x, y)
						if !gd.has(ck):
							continue
						for j in gd[ck]:
							if j == i or seen.has(j):
								continue
							if flevel[j] == flevel[i] and j < i:
								continue
							seen[j] = true
							if i >= n0 and j >= n0:
								continue   # both in the next bin: compared at that bin's turn
							var fj : int = faces[j]
							var oi : int = f_owner[fi]
							var oj : int = f_owner[fj]
							var same_mat := f_mat[fi] == f_mat[fj]
							if oi == oj and same_mat:
								continue
							if absf(f_off[fi] - f_off[fj]) > COPLANAR_EPS:
								continue
							var rj : Rect2 = f_box[fj]
							if !r.intersects(rj):
								continue
							var clip := Geometry2D.intersect_polygons(f_poly[fi], f_poly[fj])
							var area := 0.0
							for pg in clip:
								var pa := absf(_poly_area(pg))
								if pa < 1e-6:
									continue
								# Hidden when a third surface faces the other way on the same plane (the ground's top
								# under two props' bottoms): the side these faces look at is inside a solid.
								var cen := Vector2()
								for q in pg:
									cen += q
								cen /= pg.size()
								if _opposite_covers(key, cen, f_off[fi], f_box, f_poly, f_off, groups):
									hidden_area += pa
									continue
								area += pa
							if area < 1e-5:
								continue
							var pk := Vector3i(mini(oi, oj), maxi(oi, oj), 1 if same_mat else 0)
							if agg.has(pk):
								agg[pk][0] += area
								if area > agg[pk][2]:
									agg[pk][1] = fi
									agg[pk][2] = area
							else:
								agg[pk] = [area, fi, area]
	_count("coplanar_overlapping_node_pairs", agg.size())
	_counts["coplanar_hidden_area_m2 (contact faces against an opposite surface)"] = snappedf(hidden_area, 0.01)
	for key in groups:
		for f in groups[key]:
			_face_axis_cache[f] = key.x / 2
			_face_key_cache[f] = key.x
	for pk in agg:
		var tot : float = agg[pk][0]
		if tot < COPLANAR_MIN_AREA:
			continue
		var fi : int = agg[pk][1]
		var va : Dictionary = _visuals[pk.x]
		var vb : Dictionary = _visuals[pk.y]
		var p := _face_point(fi, f_off, f_poly)
		var same : bool = pk.z == 1
		var sub := "same_node_different_material" if pk.x == pk.y else ("same_material" if same else "different_material")
		var mats := _mat_desc(va, vb, pk.x == pk.y)
		var gk : int = _face_key_cache.get(fi, 2)
		var facing : String = ["-X", "+X", "-Y", "+Y", "-Z", "+Z"][gk]
		var nrm := Vector3()
		nrm[gk / 2] = 1.0 if gk % 2 == 1 else -1.0
		if _faces_unseen(p, nrm):
			_count("coplanar_skipped_unseen (faces a solid, or faces down onto nothing)")
			continue
		_add("coplanar", sub, va.path, p, "%.3f m2 of faces within 2 mm of each other, both facing %s (%s): z-fighting" % [tot, facing, mats], tot, "" if pk.x == pk.y else vb.path, {"facing": facing})


const LEVELS := [1.0, 8.0, 64.0, 512.0, 8192.0]
var _opp_grids := {}
var _face_key_cache := {}


## Is point [param pt] of plane group [param key] covered by a face of the opposite facing on the same plane?
func _opposite_covers(key: Vector3i, pt: Vector2, off: float, f_box: Array, f_poly: Array, f_off: PackedFloat32Array, groups: Dictionary) -> bool:
	var opp_side := (key.x / 2) * 2 + (1 - key.x % 2)
	for db in [-1, 0, 1]:
		var ok := Vector3i(opp_side, key.y + db, 0)
		if !groups.has(ok):
			continue
		if !_opp_grids.has(ok):
			var grids := []
			for L in LEVELS:
				grids.append({})
			for fi in groups[ok]:
				var r : Rect2 = f_box[fi]
				var ext := maxf(r.size.x, r.size.y)
				var lv := 0
				while lv < LEVELS.size() - 1 and ext > LEVELS[lv]:
					lv += 1
				var L : float = LEVELS[lv]
				for x in range(floori(r.position.x / L), floori(r.end.x / L) + 1):
					for y in range(floori(r.position.y / L), floori(r.end.y / L) + 1):
						var ck := Vector2i(x, y)
						if grids[lv].has(ck):
							grids[lv][ck].append(fi)
						else:
							grids[lv][ck] = [fi]
			_opp_grids[ok] = grids
		var gs : Array = _opp_grids[ok]
		for lv in LEVELS.size():
			var L : float = LEVELS[lv]
			var ck := Vector2i(floori(pt.x / L), floori(pt.y / L))
			if !gs[lv].has(ck):
				continue
			for fi in gs[lv][ck]:
				if absf(f_off[fi] - off) > COPLANAR_EPS:
					continue
				if !(f_box[fi] as Rect2).grow(0.001).has_point(pt):
					continue
				var t : PackedVector2Array = f_poly[fi]
				if Geometry2D.point_is_inside_triangle(pt, t[0], t[1], t[2]):
					return true
	return false


## Can nobody see this side of a face at [param p]: is the point 2 cm in front of it inside a collider, or does
## it face down with no collider below within 30 m (the underside of the world)?
func _faces_unseen(p: Vector3, n: Vector3) -> bool:
	_pq.position = p + n * 0.02
	_pq.collision_mask = 0xFFFFFFFF
	var inside := !_space.intersect_point(_pq, 1).is_empty()
	_pq.collision_mask = _ray_mask
	if inside:
		return true
	if n.y < -0.5:
		_rq.collision_mask = 0xFFFFFFFF
		_rq.hit_back_faces = true
		_rq.from = p - Vector3(0, 0.01, 0)
		_rq.to = p - Vector3(0, 30.0, 0)
		var r := _space.intersect_ray(_rq)
		_rq.collision_mask = _ray_mask
		if r.is_empty():
			return true
	return false


func _face_point(fi: int, f_off: PackedFloat32Array, f_poly: Array) -> Vector3:
	var ax : int = _face_axis_cache.get(fi, 1)
	var poly : PackedVector2Array = f_poly[fi]
	var c2 := (poly[0] + poly[1] + poly[2]) / 3.0
	var p := Vector3()
	p[ax] = f_off[fi]
	p[(ax + 1) % 3] = c2.x
	p[(ax + 2) % 3] = c2.y
	return p


func _mat_desc(va: Dictionary, vb: Dictionary, same_node: bool) -> String:
	var a := _mats_names(va)
	var b := _mats_names(vb)
	return ("surfaces %s" % a) if same_node else ("%s vs %s" % [a, b])


func _mats_names(v: Dictionary) -> String:
	var info := _mesh_info(v.mesh)
	var names := []
	for s in info.surfs.size():
		var nm : String = info.surfs[s].name
		if nm == "":
			var m : Material = v.mats[s]
			nm = m.resource_name if m and m.resource_name != "" else ("mat%d" % _mat_id(m))
		names.append(nm)
	return "[%s]" % ", ".join(names.slice(0, 4))


static func _poly_area(p: PackedVector2Array) -> float:
	var a := 0.0
	for i in p.size():
		var q := p[(i + 1) % p.size()]
		a += p[i].x * q.y - q.x * p[i].y
	return a * 0.5


# --------------------------------------------------------------------------------------------- inverted

func _check_inverted() -> void:
	var users := {}
	var mirrored := {}
	for vi in _visuals.size():
		var v : Dictionary = _visuals[vi]
		var id := (v.mesh as Mesh).get_instance_id()
		if !users.has(id):
			users[id] = [vi]
		else:
			users[id].append(vi)
		if v.geo and (v.xf as Transform3D).basis.determinant() < 0.0:
			if v.kind == "mm":
				var nid : int = (v.node as Node).get_instance_id()
				if !mirrored.has(nid):
					mirrored[nid] = [vi, 0]
				mirrored[nid][1] += 1
			else:
				_count("inverted_mirrored_nodes_ok (Godot flips culling for mirrored nodes)")
	for nid in mirrored:
		var v : Dictionary = _visuals[mirrored[nid][0]]
		var mm : MultiMesh = (v.node as MultiMeshInstance3D).multimesh
		var two_sided := true
		for m in v.mats:
			if !(m is BaseMaterial3D and (m as BaseMaterial3D).cull_mode == BaseMaterial3D.CULL_DISABLED):
				two_sided = false
		_add("inverted", "mirrored_multimesh_instances" if !two_sided else "mirrored_multimesh_instances_two_sided", _path(v.node), (v.xf as Transform3D).origin,
			"%d of %d MultiMesh instances have a negative-determinant (mirrored) transform, e.g. #%d: Godot flips culling per node, not per instance, so they draw inside out%s" % [mirrored[nid][1], mm.instance_count, v.idx,
			" (the material is double-sided, so only the lighting is wrong)" if two_sided else ""], mirrored[nid][1])
	for id in users:
		var vi : int = users[id][0]
		var v : Dictionary = _visuals[vi]
		var info := _mesh_info(v.mesh)
		_count("inverted_meshes_examined")
		for s in info.surfs.size():
			var sd : Dictionary = info.surfs[s]
			var vv : PackedVector3Array = sd.v
			var nn : PackedVector3Array = sd.n
			if nn.size() != vv.size() or vv.is_empty():
				_count("inverted_surfaces_without_normals")
				continue
			var ntri := vv.size() / 3
			var step := maxi(1, ntri / INVERT_SAMPLE)
			var tested := 0
			var bad := 0
			var first_bad := -1
			for t in range(0, ntri, step):
				var k := t * 3
				var fn := (vv[k + 2] - vv[k]).cross(vv[k + 1] - vv[k])
				var vn := nn[k] + nn[k + 1] + nn[k + 2]
				if fn.length_squared() < 1e-12 or vn.length_squared() < 1e-6:
					continue
				tested += 1
				if fn.normalized().dot(vn.normalized()) < -0.2:
					bad += 1
					if first_bad < 0:
						first_bad = k
			_count("inverted_triangles_sampled", tested)
			if tested >= 1 and bad >= maxi(1, int(tested * 0.2)):
				var m : Material = v.mats[s] if s < (v.mats as Array).size() else null
				var two_sided := m is BaseMaterial3D and (m as BaseMaterial3D).cull_mode == BaseMaterial3D.CULL_DISABLED
				var p : Vector3 = (v.xf as Transform3D) * ((vv[first_bad] + vv[first_bad + 1] + vv[first_bad + 2]) / 3.0)
				var nm : String = sd.name if sd.name != "" else "surface %d" % s
				_add("inverted", "winding_vs_normal" if !two_sided else "winding_vs_normal_two_sided", v.path, p,
					"%d of %d sampled triangles of %s wind against their vertex normals (%s); %d node(s) use this mesh" % [bad, tested, nm,
					"double-sided material: drawn, but lit from the wrong side" if two_sided else "back-face culled: seen from the normal's side it is see-through", users[id].size()],
					float(bad) / tested, "", {"mesh_users": users[id].size()})


# --------------------------------------------------------------------------------------------- texel density

func _check_texel() -> void:
	var rows := []
	var seen := {}
	for vi in _visuals.size():
		var v : Dictionary = _visuals[vi]
		var xf : Transform3D = v.xf
		var scale := pow(absf(xf.basis.determinant()), 1.0 / 3.0)
		for s in (v.mats as Array).size():
			var m = v.mats[s]
			if !(m is BaseMaterial3D):
				continue
			var bm := m as BaseMaterial3D
			var tex := bm.albedo_texture
			if tex == null:
				continue
			if bm.uv1_triplanar:
				_count("texel_triplanar_skipped")
				continue
			if tex.get_width() == 0:
				continue
			var key := "%d:%d:%d:%.2f" % [(v.mesh as Mesh).get_instance_id(), s, bm.get_instance_id(), scale]
			if seen.has(key):
				continue
			seen[key] = true
			var d := _surface_density(_mesh_info(v.mesh).surfs[s], xf.basis, bm, tex)
			if d.is_empty():
				continue
			_count("texel_surfaces_examined")
			rows.append([d.median, d.zero, v, s, d.pos, d.area, tex.get_width() * tex.get_height()])
	if rows.is_empty():
		return
	# The median weighted by world area: what most of the region's visible surface looks like.
	var vals := []
	var total := 0.0
	for r in rows:
		if r[0] > 0.0:
			vals.append([r[0], r[5]])
			total += r[5]
	vals.sort_custom(func(a, b): return a[0] < b[0])
	var med := 0.0
	var acc := 0.0
	for vw in vals:
		acc += vw[1]
		if acc >= total * 0.5:
			med = vw[0]
			break
	_counts["texel_region_median_px_per_m (area-weighted)"] = snappedf(med, 0.1)
	for r in rows:
		var v : Dictionary = r[2]
		var info := _mesh_info(v.mesh)
		var nm : String = info.surfs[r[3]].name if info.surfs[r[3]].name != "" else "surface %d" % r[3]
		var p : Vector3 = (v.xf as Transform3D) * r[4]
		var path : String = v.path if v.kind == "mi" else _path(v.node)
		if r[1] > 0.5 and r[6] <= 128 * 128:
			_count("texel_palette_models_skipped (collapsed UVs on a small palette texture, by design)")
			continue
		if r[1] > 0.5:
			_add("texel_density", "collapsed_uv", path, p, "%s: most triangles have (near) zero UV area: the texture is smeared into streaks" % nm, 1.0)
			continue
		if med <= 0.0 or r[0] <= 0.0:
			continue
		var ratio : float = r[0] / med
		if ratio > TEXEL_RATIO:
			_add("texel_density", "dense", path, p, "%s: %.0f texels/m, %.1fx the region median %.0f (texture tiled very small)" % [nm, r[0], ratio, med], ratio)
		elif ratio < 1.0 / TEXEL_RATIO:
			_add("texel_density", "sparse", path, p, "%s: %.1f texels/m, 1/%.1f of the region median %.0f (texture stretched, blurry)" % [nm, r[0], 1.0 / ratio, med], 1.0 / ratio)


func _surface_density(sd: Dictionary, basis: Basis, bm: BaseMaterial3D, tex: Texture2D) -> Dictionary:
	var vv : PackedVector3Array = sd.v
	var uu : PackedVector2Array = sd.uv
	if vv.is_empty() or uu.size() != vv.size():
		return {}
	var ntri := vv.size() / 3
	var step := maxi(1, ntri / TEXEL_SAMPLE)
	var sc := Vector2(bm.uv1_scale.x, bm.uv1_scale.y)
	var texels := float(tex.get_width() * tex.get_height())
	var ds := []
	var zero := 0
	var pos := Vector3()
	var area := 0.0
	for t in range(0, ntri, step):
		var k := t * 3
		var a := basis * vv[k]
		var wa := (basis * vv[k + 2] - a).cross(basis * vv[k + 1] - a).length() * 0.5
		if wa < 1e-4:
			continue
		area += wa * step
		var u0 := uu[k] * sc
		var e1 := uu[k + 1] * sc - u0
		var e2 := uu[k + 2] * sc - u0
		var ua := absf(e1.x * e2.y - e1.y * e2.x) * 0.5
		if ua < 1e-9:
			zero += 1
			continue
		ds.append(sqrt(ua * texels / wa))
		if ds.size() == 1:
			pos = (vv[k] + vv[k + 1] + vv[k + 2]) / 3.0
	var n := ds.size() + zero
	if n == 0:
		return {}
	ds.sort()
	return {"median": ds[ds.size() / 2] if !ds.is_empty() else 0.0, "zero": float(zero) / n, "pos": pos, "area": area}


# --------------------------------------------------------------------------------------------- invisible collision

func _check_invisible() -> void:
	for s in _shapes:
		if !s.static:
			continue
		if (int(s.layer) & _player_mask) == 0:
			_count("invisible_shapes_not_blocking_player")
			continue
		var box : AABB = s.local
		_count("invisible_shapes_examined")
		var body : Node = s.body
		var hidden := body is Node3D and !(body as Node3D).is_visible_in_tree()
		var cols := []
		var nx := 1 if s.concave else clampi(ceili(box.size.x / INVIS_COLUMN), 1, 6)
		var nz := 1 if s.concave else clampi(ceili(box.size.z / INVIS_COLUMN), 1, 6)
		for ix in nx:
			for iz in nz:
				var p := box.position + Vector3(box.size.x * ix / nx, 0.0, box.size.z * iz / nz)
				cols.append(AABB(p, Vector3(box.size.x / nx, box.size.y, box.size.z / nz)).grow(INVIS_GROW))
		var xf : Transform3D = s.xf
		var cand := _vis_hash.query((s.aabb as AABB).grow(INVIS_GROW))
		var empty := []
		for col in cols:
			if !_any_tri(xf, col, box, {}, cand):
				empty.append(col)
		if empty.is_empty():
			continue
		var area := 0.0
		for e in empty:
			area += (e as AABB).size.x * (e as AABB).size.z
		var p : Vector3 = xf * (empty[0] as AABB).get_center()
		var whole := empty.size() == cols.size()
		var what := "%s %s" % [(s.shape as Shape3D).get_class(), str(_v((s.local as AABB).size))]
		if hidden:
			_add("invisible_collision", "hidden_node", "%s [shape %d]" % [s.path, s.si], p,
				"%s blocks the player (layer %d) while its node is hidden (visible = false on it or a parent): its meshes are not drawn but it still collides" % [what, s.layer], area, "", {"shape_size": _v((s.local as AABB).size)})
			continue
		_add("invisible_collision", "whole" if whole else "partial", "%s [shape %d]" % [s.path, s.si], p,
			("%s blocks the player (layer %d) with no visible triangle inside it" % [what, s.layer]) if whole else
			("%s: %d of %d columns (%.1f m2 of footprint) have no visible triangle: an invisible wall section" % [what, empty.size(), cols.size(), area]),
			area, "", {"shape_size": _v((s.local as AABB).size)})


# --------------------------------------------------------------------------------------------- materials, labels

func _check_materials() -> void:
	var seen_nodes := {}
	for v in _visuals:
		var node : Node = v.node
		var nid := node.get_instance_id()
		if seen_nodes.has(nid):
			continue
		seen_nodes[nid] = true
		var info := _mesh_info(v.mesh)
		var p : Vector3 = (v.aabb as AABB).get_center()
		var path : String = v.path if v.kind == "mi" else _path(node)
		for s in (v.mats as Array).size():
			_count("material_surfaces_examined")
			var m : Material = v.mats[s]
			var nm : String = info.surfs[s].name if s < info.surfs.size() and info.surfs[s].name != "" else "surface %d" % s
			if m == null:
				if s < info.surfs.size() and (info.surfs[s].v as PackedVector3Array).size() >= 3:
					var vv : PackedVector3Array = info.surfs[s].v
					p = (v.xf as Transform3D) * ((vv[0] + vv[1] + vv[2]) / 3.0)
				_add("missing_material", "no_material", path, p, "%s has no material (mesh, override or surface override): drawn in the engine's default grey" % nm, 1.0)
				continue
			if m is ShaderMaterial and (m as ShaderMaterial).shader == null:
				_add("missing_material", "no_shader", path, p, "%s: ShaderMaterial without a shader" % nm, 1.0)
				continue
			if m is BaseMaterial3D:
				var bm := m as BaseMaterial3D
				for slot in [["albedo", bm.albedo_texture], ["normal", bm.normal_texture if bm.normal_enabled else null],
						["emission", bm.emission_texture if bm.emission_enabled else null], ["orm", bm.orm_texture if m is ORMMaterial3D else null]]:
					var tex = slot[1]
					if tex == null:
						continue
					_count("material_textures_examined")
					if (tex as Texture2D).get_width() == 0 or (tex.resource_path != "" and !tex.resource_path.contains("::") and !ResourceLoader.exists(tex.resource_path)):
						_add("missing_material", "texture_failed", path, p, "%s: %s texture %s has no image (failed to load)" % [nm, slot[0], tex.resource_path if tex.resource_path != "" else "<embedded>"], 1.0)
	var fallback := ThemeDB.fallback_font
	for l in _labels:
		var lab := l as Label3D
		var p := lab.global_position
		if lab.text.strip_edges() == "":
			_add("missing_material", "empty_label", _path(lab), p, "visible Label3D with no text", 1.0)
			continue
		var font : Font = lab.font if lab.font != null else fallback
		var missing := {}
		for i in lab.text.length():
			var ch := lab.text.unicode_at(i)
			if ch <= 32 or ch == 0x3000 or (ch >= 0x200B and ch <= 0x200F):
				continue
			if !font.has_char(ch):
				missing[String.chr(ch)] = true
		if !missing.is_empty():
			_add("missing_material", "missing_glyphs", _path(lab), p, "Label3D \"%s\": %d character(s) not in its font %s (%s): tofu boxes unless the OS supplies a fallback font" % [lab.text.replace("\n", " ").left(40),
				missing.size(), font.resource_path.get_file() if font.resource_path != "" else font.get_class(), "".join(missing.keys()).left(20)], missing.size())


# --------------------------------------------------------------------------------------------- reports

func _write_region(region: String, res: Dictionary) -> void:
	var f := FileAccess.open(out_dir.path_join("region_%s.json" % region), FileAccess.WRITE)
	f.store_string(JSON.stringify(res, " "))
	f.close()


func _write_combined() -> void:
	var regions := {}
	for reg in REGIONS:
		var p := out_dir.path_join("region_%s.json" % reg[0])
		if FileAccess.file_exists(p):
			var d = JSON.parse_string(FileAccess.get_file_as_string(p))
			if d is Dictionary:
				regions[reg[0]] = d
	var st = null
	if FileAccess.file_exists(out_dir.path_join("selftest.json")):
		st = JSON.parse_string(FileAccess.get_file_as_string(out_dir.path_join("selftest.json")))
		if st is Dictionary:
			st.erase("fixture_report")
	var all := {"tool": "tools/qa/visual/scene_audit.gd (WP-193 stage 1)", "generated": Time.get_datetime_string_from_system(true),
		"thresholds": {"float_gap_m": FLOAT_GAP, "bury_fraction": BURY_FRAC, "bury_min_m": BURY_MIN, "overlap_fraction": OVERLAP_FRAC,
			"coplanar_eps_m": COPLANAR_EPS, "coplanar_min_area_m2": COPLANAR_MIN_AREA, "texel_ratio": TEXEL_RATIO, "prop_max_xz_m": PROP_MAX_XZ},
		"regions": regions, "selftest": st}
	var f := FileAccess.open(out_dir.path_join("report.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(all, " "))
	f.close()
	var md := FileAccess.open(out_dir.path_join("report.md"), FileAccess.WRITE)
	md.store_string(_markdown(regions, st))
	md.close()
	print("SCENE AUDIT report -> ", out_dir.path_join("report.md"))


func _markdown(regions: Dictionary, st) -> String:
	var s := "# Scene audit (WP-193 stage 1)\n\nGenerated %s by `tools/qa/visual/scene_audit.gd`. Allowed findings matched an entry in `scene_audit_allow.json` (reason given) and are listed in report.json under `allowed`.\n\n" % Time.get_datetime_string_from_system(true)
	if st is Dictionary:
		s += "Self-test: **%s** (%d/%d expectations, renderer %s, MultiMesh readable %s).\n\n" % ["PASS" if st.pass else "FAIL", st.passed, st.total, st.renderer, st.multimesh_readable]
	s += "## Findings per category (allowed in brackets)\n\n| region | " + " | ".join(CATS) + " |\n|---|" + "---|".repeat(CATS.size()) + "\n"
	for r in regions:
		var row : String = "| %s |" % r
		for c in CATS:
			var pc : Dictionary = regions[r].per_category[c]
			row += " %d (%d) |" % [pc.findings, pc.allowed]
		s += row + "\n"
	s += "\n## What was examined\n\n"
	for r in regions:
		var d : Dictionary = regions[r]
		s += "### %s\n\nRenderer `%s`, MultiMesh readable: %s. Timings (ms): %s.\n\n" % [r, d.renderer, d.multimesh_readable, JSON.stringify(d.timings_ms)]
		for n in d.get("notes", []):
			s += "- %s\n" % n
		var keys : Array = (d.counts as Dictionary).keys()
		keys.sort()
		s += "\n| count | value |\n|---|---|\n"
		for k in keys:
			s += "| %s | %s |\n" % [k, d.counts[k]]
		s += "\n"
	s += "## Findings (top 25 per category and region)\n\n"
	for r in regions:
		var d : Dictionary = regions[r]
		s += "### %s\n\n" % r
		for c in CATS:
			var lst := (d.findings as Array).filter(func(f): return f.category == c)
			if lst.is_empty():
				continue
			s += "#### %s (%d)\n\n| subtype | path | position | reason |\n|---|---|---|---|\n" % [c, lst.size()]
			for f in lst.slice(0, 25):
				var other : String = (" / `" + f.other_path + "`") if f.has("other_path") else ""
				s += "| %s | `%s`%s | %s | %s |\n" % [f.subtype, f.path, other, str(f.position), String(f.reason).replace("|", "/")]
			s += "\n"
	return s


# --------------------------------------------------------------------------------------------- self-test

## One planted fault per category plus clean controls, built in code; each check must report its plant and
## none of its controls.
func _selftest() -> int:
	var root := Node3D.new()
	root.name = "Fixture"
	get_tree().root.add_child(root)
	_build_fixture(root)
	for f in 10:
		await get_tree().physics_frame
	var res := _audit(root, "selftest")
	var exp := [
		["floating", "PlantFloat", true], ["floating", "CleanCrate", false], ["floating", "CleanDecal", false], ["floating", "PlantDecal", false],
		["buried", "PlantBuried", true], ["buried", "CleanCrate", false], ["buried", "CleanPairA", false], ["buried", "PlantDecal", false],
		["overlap", "PlantOverlapA", true], ["overlap", "CleanPairA", false],
		["coplanar", "PlantDecal", true], ["coplanar", "CleanDecal", false], ["coplanar", "CleanPairA", false],
		["inverted", "PlantInverted", true], ["inverted", "CleanTri", false], ["inverted", "CleanCrate", false],
		["texel_density", "PlantTexel", true], ["texel_density", "CleanTex*", false],
		["invisible_collision", "PlantInvisibleWall", true], ["invisible_collision", "PlantPartialWall", true], ["invisible_collision", "CleanCrate", false],
		["invisible_collision", "Ground", false], ["invisible_collision", "CleanWall", false],
		["missing_material", "PlantGrey", true], ["missing_material", "PlantBadTex", true], ["missing_material", "PlantEmptyLabel", true],
		["missing_material", "PlantGlyphLabel", true], ["missing_material", "CleanLabel", false], ["missing_material", "CleanCrate", false],
	]
	if mm_readable:
		exp.append(["floating", "PlantFloatMM#0", true])
		exp.append(["floating", "PlantFloatMM#1", false])
		exp.append(["overlap", "PlantOverlapMM#0", true])
	var results := []
	var passed := 0
	for e in exp:
		var hit := false
		for f in res.findings:
			if f.category == e[0] and (_st_match(f.path, e[1]) or _st_match(f.get("other_path", ""), e[1])):
				hit = true
		var ok : bool = hit == e[2]
		if ok:
			passed += 1
		results.append({"category": e[0], "node": e[1], "expect_finding": e[2], "found": hit, "ok": ok})
		print("  %s %-20s %-22s expect %-5s got %s" % ["ok  " if ok else "FAIL", e[0], e[1], str(e[2]), str(hit)])
	# The hanging lamp and the boundary wall are caught, but allowed by the allow file.
	for e in [["floating", "HangLamp"], ["invisible_collision", "StoryBoundary"]]:
		var al := false
		for f in res.allowed:
			if f.category == e[0] and _st_match(f.path, e[1]):
				al = true
		results.append({"category": e[0], "node": e[1], "expect": "allowed by the allow file", "found": al, "ok": al})
		print("  %s %-20s %-22s expect allowed got %s" % ["ok  " if al else "FAIL", e[0], e[1], str(al)])
		if al:
			passed += 1
	var total := exp.size() + 2
	var st := {"pass": passed == total, "passed": passed, "total": total, "multimesh_readable": mm_readable, "renderer": DisplayServer.get_name(),
		"results": results, "fixture_report": res}
	var f := FileAccess.open(out_dir.path_join("selftest.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(st, " "))
	f.close()
	print("SCENE AUDIT SELFTEST %s %d/%d (multimesh %s)" % ["PASS" if st.pass else "FAIL", passed, total, "checked" if mm_readable else "not readable: MultiMesh plants skipped"])
	_write_combined()
	root.queue_free()
	return 0 if st.pass else 1


## A finding's path names fixture node [param name]: its first segment (without " [shape n]") is the name, or
## starts with it when the name ends in "*".
static func _st_match(path: String, name: String) -> bool:
	var seg := path.get_slice(" [", 0).get_slice("/", 0)
	return seg.begins_with(name.trim_suffix("*")) if name.ends_with("*") else seg == name


func _mat(c: Color, tex: Texture2D = null, uv := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	if tex:
		m.albedo_texture = tex
		m.uv1_scale = Vector3(uv, uv, uv)
	return m


func _box(parent: Node, name: String, size: Vector3, centre: Vector3, mat: Material, collide: bool) -> MeshInstance3D:
	var holder := Node3D.new()
	holder.name = name
	parent.add_child(holder)
	holder.position = centre
	var mi := MeshInstance3D.new()
	mi.name = "Mesh"
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	holder.add_child(mi)
	if collide:
		var body := StaticBody3D.new()
		body.name = "Body"
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = size
		cs.shape = sh
		body.add_child(cs)
		holder.add_child(body)
	return mi


## A 1 m square facing +Y (two triangles, normals up), wound like MeshKit, or against its normals.
func _quad_mesh(winding_ok: bool) -> ArrayMesh:
	var a := Vector3(-0.5, 0, -0.5)
	var b := Vector3(0.5, 0, -0.5)
	var c := Vector3(0.5, 0, 0.5)
	var d := Vector3(-0.5, 0, 0.5)
	var v := PackedVector3Array()
	for t in [[a, b, c], [a, c, d]]:
		var p0 : Vector3 = t[0]
		var p1 : Vector3 = t[1]
		var p2 : Vector3 = t[2]
		var ok := (p2 - p0).cross(p1 - p0).dot(Vector3.UP) > 0.0
		if ok != winding_ok:
			var tmp := p1
			p1 = p2
			p2 = tmp
		v.append_array([p0, p1, p2])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	for p in v:
		n.append(Vector3.UP)
		uv.append(Vector2(p.x, p.z))
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_TEX_UV] = uv
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


func _build_fixture(root: Node3D) -> void:
	var img := Image.create(256, 256, false, Image.FORMAT_RGB8)
	img.fill(Color(0.6, 0.5, 0.4))
	var tex := ImageTexture.create_from_image(img)
	var grey := _mat(Color(0.5, 0.5, 0.5))
	var red := _mat(Color(0.8, 0.1, 0.1))
	var blue := _mat(Color(0.1, 0.2, 0.8))
	# Ground: a 60 m slab whose top is y = 0, drawn and solid.
	_box(root, "Ground", Vector3(60, 1, 60), Vector3(0, -0.5, 0), grey, true)
	# Controls.
	_box(root, "CleanCrate", Vector3(1, 1, 1), Vector3(0, 0.5, 0), red, true)
	_box(root, "CleanPairA", Vector3(1, 1, 1), Vector3(14, 0.5, 0), red, true)
	_box(root, "CleanPairB", Vector3(1, 1, 1), Vector3(15.2, 0.5, 0), blue, true)
	for i in 6:
		_box(root, "CleanTex%d" % i, Vector3(1, 1, 1), Vector3(-20 + i * 2.0, 0.5, -15), _mat(Color.WHITE, tex, 1.0), true)
	# Floating crate (bottom 0.5 m up) and a lamp hung in the air (allowed by the allow file's "Lamp" entry).
	_box(root, "PlantFloat", Vector3(1, 1, 1), Vector3(5, 1.0, 0), red, true)
	_box(root, "HangLamp", Vector3(0.4, 0.4, 0.4), Vector3(5, 3.0, 5), red, false)
	# Buried crate: half below the ground.
	_box(root, "PlantBuried", Vector3(1, 1, 1), Vector3(8, 0.0, 0), red, true)
	# Two solid crates through each other.
	_box(root, "PlantOverlapA", Vector3(1, 1, 1), Vector3(10, 0.5, 4), red, true)
	_box(root, "PlantOverlapB", Vector3(1, 1, 1), Vector3(10.3, 0.5, 4.1), blue, true)
	# Walls with a poster: one exactly on the face (z-fights), one 1 cm proud of it (clean).
	_box(root, "PlantWall", Vector3(2, 2, 0.2), Vector3(-10, 1, 0), grey, true)
	_box(root, "CleanWall", Vector3(2, 2, 0.2), Vector3(-6, 1, 0), grey, true)
	var q := QuadMesh.new()
	q.size = Vector2(1, 1)
	var decal := MeshInstance3D.new()
	decal.name = "PlantDecal"
	decal.mesh = q
	decal.material_override = blue
	root.add_child(decal)
	decal.position = Vector3(-10, 1.2, 0.1)
	var decal2 := MeshInstance3D.new()
	decal2.name = "CleanDecal"
	decal2.mesh = q
	decal2.material_override = blue
	root.add_child(decal2)
	decal2.position = Vector3(-6, 1.2, 0.11)
	# Inverted: a quad wound against its normals; the control is wound like MeshKit. 2 cm above the ground.
	var inv := MeshInstance3D.new()
	inv.name = "PlantInverted"
	inv.mesh = _quad_mesh(false)
	inv.material_override = red
	root.add_child(inv)
	inv.position = Vector3(0, 0.02, 10)
	var ok := MeshInstance3D.new()
	ok.name = "CleanTri"
	ok.mesh = _quad_mesh(true)
	ok.material_override = red
	root.add_child(ok)
	ok.position = Vector3(3, 0.02, 10)
	# Texel density: the same box and texture, tiled 20 times as often.
	_box(root, "PlantTexel", Vector3(1, 1, 1), Vector3(-8, 0.5, -15), _mat(Color.WHITE, tex, 20.0), true)
	# Invisible collision: a wall with no mesh; a 9 m wall drawn only on its first 3 m; a boundary (allowed).
	var wall := StaticBody3D.new()
	wall.name = "PlantInvisibleWall"
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(4, 2, 0.3)
	cs.shape = bs
	wall.add_child(cs)
	root.add_child(wall)
	wall.position = Vector3(20, 1, 10)
	var pw := _box(root, "PlantPartialWall", Vector3(9, 2, 0.3), Vector3(20, 1, 16), grey, true)
	var pbm := BoxMesh.new()
	pbm.size = Vector3(3, 2, 0.3)
	pw.mesh = pbm
	pw.position = Vector3(-3, 0, 0)
	var bnd := StaticBody3D.new()
	bnd.name = "StoryBoundary"
	var cs2 := CollisionShape3D.new()
	var bs2 := BoxShape3D.new()
	bs2.size = Vector3(4, 2, 0.3)
	cs2.shape = bs2
	bnd.add_child(cs2)
	root.add_child(bnd)
	bnd.position = Vector3(20, 1, -10)
	# Missing material: no material; a texture with no image; an empty label; CJK in the default font.
	var g := _box(root, "PlantGrey", Vector3(1, 1, 1), Vector3(-15, 0.5, 8), null, true)
	g.material_override = null
	_box(root, "PlantBadTex", Vector3(1, 1, 1), Vector3(-17, 0.5, 8), _mat(Color.WHITE, ImageTexture.new(), 1.0), true)
	for l in [["PlantEmptyLabel", "  "], ["PlantGlyphLabel", "出口 EXIT"], ["CleanLabel", "EXIT 42"]]:
		var lab := Label3D.new()
		lab.name = l[0]
		lab.text = l[1]
		root.add_child(lab)
		lab.position = Vector3(-15, 2, 12)
	# MultiMesh: instance 0 floats 0.6 m up, instance 1 rests on the ground.
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var mb := BoxMesh.new()
	mb.size = Vector3(0.5, 0.5, 0.5)
	mm.mesh = mb
	mm.instance_count = 2
	mm.set_instance_transform(0, Transform3D(Basis(), Vector3(25, 0.85, 0)))
	mm.set_instance_transform(1, Transform3D(Basis(), Vector3(27, 0.25, 0)))
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "PlantFloatMM"
	mmi.multimesh = mm
	mmi.material_override = red
	root.add_child(mmi)
	# A solid MultiMesh crate (its collider in a shared body, like RouteDressing's cars) through a crate.
	var mm2 := MultiMesh.new()
	mm2.transform_format = MultiMesh.TRANSFORM_3D
	var mb2 := BoxMesh.new()
	mb2.size = Vector3(1, 1, 1)
	mm2.mesh = mb2
	mm2.instance_count = 1
	mm2.set_instance_transform(0, Transform3D(Basis(), Vector3(30.3, 0.5, 0)))
	var mmi2 := MultiMeshInstance3D.new()
	mmi2.name = "PlantOverlapMM"
	mmi2.multimesh = mm2
	mmi2.material_override = blue
	root.add_child(mmi2)
	var shared := StaticBody3D.new()
	shared.name = "SharedColliders"
	root.add_child(shared)
	var sh := BoxShape3D.new()
	sh.size = Vector3(1, 1, 1)
	var oid := shared.create_shape_owner(shared)
	shared.shape_owner_add_shape(oid, sh)
	shared.shape_owner_set_transform(oid, Transform3D(Basis(), Vector3(30.3, 0.5, 0)))
	_box(root, "OverlapTarget", Vector3(1, 1, 1), Vector3(30, 0.5, 0.1), red, true)
