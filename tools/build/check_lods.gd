extends SceneTree
## WP-222: whether the imported models still have their levels of detail (a --headless import drops them: tools/build/import_project.sh). Needs a renderer.
## godot --path . --script res://tools/build/check_lods.gd : prints LODS OK, or LODS LOST and the models. build.py asks before every export.
const PEOPLE := "res://assets/people/"


func _init() -> void:
	_check()
	quit()


func _check() -> void:
	var lost := []
	var seen := 0
	for f in DirAccess.get_files_at(PEOPLE):
		if f.ends_with(".gltf.import"):
			seen += 1
			var least := _levels(PEOPLE + f.trim_suffix(".import"))
			if least < 3:
				lost.append("%s (%d)" % [f.trim_suffix(".gltf.import"), least])
	print("LODS OK: %d people, three lighter versions each" % seen if lost.is_empty() and seen > 0 else "LODS LOST: %s" % [lost])


## The fewest levels any surface of a model has.
func _levels(path: String) -> int:
	var s := (load(path) as PackedScene).instantiate()
	var least := 99
	for mi: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false):
		if mi.name == &"Teeth" and !mi.visible:
			continue          # (WP-234: hidden, but for a mouth that speaks near the camera)
		for d: Dictionary in (mi.mesh as ArrayMesh).get("_surfaces"):
			least = mini(least, (d.get("lods", []) as Array).size() / 2)
	s.free()
	return least
