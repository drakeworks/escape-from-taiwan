class_name ItemModels
extends RefCounted
## Which model shows an item (WP-200): one mesh an item in assets/items/, built by tools/assets/items. The pickup in
## the world (ItemLook), the icon (tools/assets/items/render_icons.gd) and the thing in the hand share it.

const DIR := "res://assets/items/"
const DEFINITIONS := "res://game/items/definitions/"
## Items whose model has another name.
const NAMED := {&"metal_pipe": "steel_pipe", &"wu_receipt": "receipt"}
## Made to be held: they point to -z from the hand, so on a shelf they lie on their side.
const HELD : Array[StringName] = [&"bamboo_spear", &"baseball_bat", &"chef_cleaver", &"crowbar", &"electrified_pipe", &"fire_extinguisher", &"flare_gun",
	&"gang_pistol", &"golf_umbrella", &"kitchen_knife", &"metal_pipe", &"mrt_hammer", &"nail_gun", &"nailed_bat", &"police_pistol", &"police_shotgun",
	&"pvc_cannon", &"slingshot", &"speargun", &"steering_wheel_lock", &"taped_cleaver", &"wok"]
## Held things that stand or lie as they are held.
const FLAT : Array[StringName] = [&"wok", &"fire_extinguisher", &"golf_umbrella", &"baseball_bat", &"nailed_bat", &"metal_pipe", &"electrified_pipe", &"bamboo_spear"]

static var _meshes := {}


static func path_of(id: StringName) -> String:
	return DIR + String(NAMED.get(id, String(id))) + ".gltf"


static func has(id: StringName) -> bool:
	return ResourceLoader.exists(path_of(id))


static func is_held(id: StringName) -> bool:
	return HELD.has(id)


## The item's mesh, its shared material on it, or null.
static func mesh(id: StringName) -> Mesh:
	if _meshes.has(id):
		return _meshes[id]
	var out : Mesh = null
	if has(id):
		var n := (load(path_of(id)) as PackedScene).instantiate()
		for mi : MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			out = mi.mesh
		n.free()
	_meshes[id] = out
	return out


## What flies out of a weapon that shoots [param ammo].
static func shot(ammo: StringName) -> Mesh:
	var id := StringName("shot_" + String(ammo))
	return mesh(id) if has(id) else mesh(&"shot_steel_balls")


## A node showing the item as it was modelled, or null.
static func show(id: StringName) -> MeshInstance3D:
	var m := mesh(id)
	if m == null:
		return null
	var out := MeshInstance3D.new()
	out.mesh = m
	return out


## How the item lies on a surface: turned, a little larger when it is tiny, its middle over the origin and its
## underside at y = [param floor_y].
static func lying(id: StringName, floor_y := 0.0) -> Transform3D:
	var m := mesh(id)
	if m == null:
		return Transform3D.IDENTITY
	var b := Basis.IDENTITY
	if is_held(id):
		b = Basis(Vector3.UP, PI * 0.5)
		if !FLAT.has(id):
			b = Basis(Vector3.RIGHT, PI * 0.5) * b
	var size := m.get_aabb().size
	b = b.scaled(Vector3.ONE * clampf(0.11 / maxf(size.x, maxf(size.y, size.z)), 1.0, 1.3))
	var box := Transform3D(b, Vector3.ZERO) * m.get_aabb()
	var c := box.get_center()
	return Transform3D(b, Vector3(-c.x, floor_y - box.position.y, -c.z))


static func bounds(n: Node3D) -> AABB:
	var out := AABB()
	var first := true
	for mi : MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false) + ([n] if n is MeshInstance3D else []):
		var b := mi.get_aabb() if mi == n else (n.global_transform.affine_inverse() * mi.global_transform) * mi.get_aabb()
		out = b if first else out.merge(b)
		first = false
	return out


## Every item there is a definition for.
static func items() -> Array[String]:
	var out : Array[String] = []
	for d in DirAccess.get_directories_at(DEFINITIONS):
		for f in DirAccess.get_files_at(DEFINITIONS + d):
			out.append(f.trim_suffix(".remap").get_basename())
	return out
