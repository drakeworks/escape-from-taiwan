class_name DrawReach
extends Node
## How far things are worth drawing (0249, KI-078). The sun's shadows reach 500 m, for Taipei 101's own, and every scooter, sign and tin
## within them was drawn once or twice more for a shadow nobody can see: 60 % of a street's draw calls and triangles. Here a thing throws a
## shadow only as far as its height is worth (a car 60 m, a house of ten metres 200 m); what is inside a building or under the ground
## throws none, and is not drawn from the other end of the district either. RegionManager gives one to each region's scene.

const LEAST := 60.0                 # metres, however low the thing
const PER_METRE := 20.0             # of its height
const A_FRAME := 120                # how many are looked at each frame
const INSIDE := ["Interiors"]       # nodes whose things stand indoors (Taipei 101's floors)
const INSIDE_REACH := 170.0
const MANY := 4                     # materials: from here on one shape for the shadow
## Clear glass casts no shadow, and a wire's would be dashes.
const CLEAR := ["glass_clear", "cable"]
const CUT_OUT := ["leaf", "fence", "foliage"]
## Wider than this (m) and a thing is never culled as hidden: Godot 4.2 takes the depth of the box's nearest point for the whole box, and
## a district's walls seen through a narrow opening were then hidden by themselves (the market from under the freeway).
const WIDE := 40.0
const UNDER := -0.4                 # metres: what ends below this is underground
const UNDER_REACH := 130.0

var _things : Array[GeometryInstance3D] = []
var _modes := PackedInt32Array()
var _next := 0
var counted := 0


static func attach(scene: Node) -> DrawReach:
	var r := DrawReach.new()
	r.name = "DrawReach"
	scene.add_child(r)
	return r


func _ready() -> void:
	for n in get_parent().find_children("*", "GeometryInstance3D", true, false):
		_take(n)
	get_tree().node_added.connect(_on_added)


func _on_added(n: Node) -> void:
	if n is GeometryInstance3D and n.name != &"OneShadow" and get_parent().is_ancestor_of(n):
		_take.call_deferred(n)   # once it has its mesh and its place


func _take(n) -> void:
	if !is_instance_valid(n) or !(n as Node).is_inside_tree() or n is Label3D:
		return
	var g := n as GeometryInstance3D
	_look_at(g)
	if g.has_meta(&"corners"):
		g.remove_meta(&"corners")


func _look_at(g: GeometryInstance3D) -> void:
	var box := g.global_transform * g.get_aabb()
	if g is MeshInstance3D and (g as MeshInstance3D).skin or maxf(box.size.x, box.size.z) > WIDE:
		g.ignore_occlusion_culling = true   # nobody is to be missing at a wall's edge, and no wide thing behind its own walls
	var inside := false
	var q := g.get_parent()
	while q and q != get_parent():
		inside = inside or String(q.name) in INSIDE
		q = q.get_parent()
	var under := box.size != Vector3.ZERO and box.end.y < UNDER
	if inside or under:
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if g.visibility_range_end <= 0.0:
			g.visibility_range_end = (UNDER_REACH if under else INSIDE_REACH) + box.size.length() * 0.5
		return
	if g.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF or g.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
		return
	if g is MeshInstance3D and (g as MeshInstance3D).mesh is ArrayMesh and (g as MeshInstance3D).mesh.get_surface_count() >= MANY and !(g as MeshInstance3D).skin:
		var one := _one_shadow(g as MeshInstance3D)
		if one:
			g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			g.add_child(one)
			g = one
	_things.append(g)
	_modes.append(g.cast_shadow)
	counted += 1


## A building of thirty materials was drawn thirty times for its shadow: here all of it at once, seen by the sun only. Null when part of
## it is cut out by a picture (leaves, wire fences) and its shadow must be too.
static func _one_shadow(mi: MeshInstance3D) -> MeshInstance3D:
	var mesh := mi.mesh as ArrayMesh
	var held : Dictionary = mi.get_meta(&"corners", {})   # MeshKit's: nothing has to be read back from the graphics card
	var all := PackedVector3Array()
	for k in mesh.get_surface_count():
		if mesh.surface_get_primitive_type(k) != Mesh.PRIMITIVE_TRIANGLES:
			return null
		var m := mi.get_active_material(k)
		if m is ShaderMaterial and (m as ShaderMaterial).shader and CLEAR.any(func(c: String) -> bool: return (m as ShaderMaterial).shader.resource_path.contains(c)):
			continue   # glass (KI-090: the mall's roof of it kept the sun out)
		if m is ShaderMaterial and (m as ShaderMaterial).shader and CUT_OUT.any(func(c: String) -> bool: return (m as ShaderMaterial).shader.resource_path.contains(c)):
			return null
		if m is BaseMaterial3D:
			if (m as BaseMaterial3D).transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR or (m as BaseMaterial3D).transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_HASH:
				return null
			if (m as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				continue   # glass
		if held.has(mesh.surface_get_name(k)):
			all.append_array(held[mesh.surface_get_name(k)])
			continue
		var a := mesh.surface_get_arrays(k)
		var v : PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		if a[Mesh.ARRAY_INDEX] == null:
			all.append_array(v)
		else:
			for i : int in a[Mesh.ARRAY_INDEX] as PackedInt32Array:
				all.append(v[i])
	if all.is_empty():
		return null
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = all
	var shape := ArrayMesh.new()
	shape.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var out := MeshInstance3D.new()
	out.name = "OneShadow"
	out.mesh = shape
	out.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	out.visibility_range_begin = mi.visibility_range_begin
	out.visibility_range_end = mi.visibility_range_end
	return out


## How far off a thing of this [param box] still throws a shadow.
static func reach(box: AABB) -> float:
	return maxf(LEAST, box.size.y * PER_METRE)


func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or _things.is_empty():
		return
	look(cam.global_position, A_FRAME)


func look(eye: Vector3, n: int) -> void:
	for i in mini(n, _things.size()):
		if _next >= _things.size():
			_next = 0
		var g = _things[_next]
		if !is_instance_valid(g):
			var last := _things.size() - 1   # the last takes its place, unless it is gone as well
			if _next != last and is_instance_valid(_things[last]):
				_things[_next] = _things[last]
				_modes[_next] = _modes[last]
			_things.remove_at(last)
			_modes.remove_at(last)
			if _things.is_empty():
				return
			continue
		if (g as Node).is_inside_tree():
			var box : AABB = g.global_transform * g.get_aabb()
			var off := eye.distance_to(eye.clamp(box.position, box.end))
			var far := off > reach(box)
			if _modes[_next] == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
				g.visible = !far
			else:
				var want : int = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if far else _modes[_next]
				if g.cast_shadow != want:
					g.cast_shadow = want
		_next += 1
