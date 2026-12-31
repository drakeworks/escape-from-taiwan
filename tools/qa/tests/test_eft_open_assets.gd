extends "res://tools/qa/test_case.gd"
## WP-179: the open-licence packs taken in by tools/assets/intake.py: every file of assets/open/index.json is there and
## loads, every model has faces, a material and no more triangles than the index says, every material its colour,
## normal and roughness, every sound a length; and nothing lies in assets/open that the index does not name.

func run() -> void:
	var ix : Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/open/index.json"))
	var bad := []
	var counts := {}
	for k in ix:
		var e : Dictionary = ix[k]
		var kind : String = String(k).get_slice("/", 0)
		counts[kind] = int(counts.get(kind, 0)) + 1
		var path := "res://assets/open/" + String(k)
		if kind in ["materials", "decals"]:
			var name_ : String = path.get_file()
			for m in (["color"] if kind == "decals" else ["color", "normal", "rough"]):
				var f := "%s/%s_%s.%s" % [path, name_, m, "png" if kind == "decals" else "jpg"]
				if !ResourceLoader.exists(f) or !(load(f) is Texture2D):
					bad.append(f)
		elif String(k).get_extension() in ["glb", "gltf"]:
			var ps := load(path) as PackedScene
			if ps == null:
				bad.append(k)
				continue
			if kind == "animations":
				var a := ps.instantiate()
				var ap := a.find_children("*", "AnimationPlayer", true, false)
				if ap.is_empty() or (ap[0] as AnimationPlayer).get_animation_list().size() < 40:
					bad.append("%s: clips" % k)
				a.free()
				continue
			var n := ps.instantiate()
			var tris := 0
			for mi in n.find_children("*", "MeshInstance3D", true, false):
				var mesh : Mesh = (mi as MeshInstance3D).mesh
				for s in mesh.get_surface_count():
					tris += (mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
					if mesh.surface_get_material(s) == null:
						bad.append("%s: no material" % k)
			if tris == 0 or tris > int(e.triangles) * 1.05 + 4:
				bad.append("%s: %d triangles, %d noted" % [k, tris, int(e.triangles)])
			n.free()
		elif String(k).ends_with(".ogg"):
			var s := load(path) as AudioStream
			if s == null or s.get_length() < 0.02:
				bad.append(k)
		elif !ResourceLoader.exists(path):
			bad.append(k)
	check(ix.size() > 600 and counts.size() >= 11, "the index names what was taken in %s" % [counts])
	check(bad.is_empty(), "all of it loads and is as noted %s" % [bad.slice(0, 12)])
	var stray := []
	_walk("res://assets/open", ix, stray)
	check(stray.is_empty(), "nothing there that the index does not name %s" % [stray.slice(0, 12)])


func _walk(dir: String, ix: Dictionary, stray: Array) -> void:
	for d in DirAccess.get_directories_at(dir):
		_walk(dir.path_join(d), ix, stray)
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".import") or f == "index.json" or dir.ends_with("/textures") or ix.has(dir.path_join(f.get_basename() + ".gltf").trim_prefix("res://assets/open/")):
			continue
		var rel := dir.path_join(f).trim_prefix("res://assets/open/")
		if !ix.has(rel) and !ix.has(rel.get_base_dir()):
			stray.append(rel)
