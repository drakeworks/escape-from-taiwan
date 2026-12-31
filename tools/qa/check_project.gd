extends Node
## Headless project check: parses every GDScript, verifies every scene/resource
## loads and that all of their dependencies exist, then instantiates every scene.
## Usage: godot --headless --path . res://tools/qa/check_project.tscn

const SKIP_DIRS := ["res://.godot", "res://.git", "res://.qa_logs", "res://addons/input_helper/views"]

var failures: Array[String] = []
var counts := {"gd": 0, "tscn": 0, "tres": 0}


func _ready() -> void:
	var files: Array[String] = []
	_collect("res://", files)
	files.sort()
	for f in files:
		if f.ends_with(".gd"):
			_check_script(f)
	for f in files:
		if f.ends_with(".tscn") or f.ends_with(".tres"):
			_check_resource(f)
	for f in failures:
		print("FAIL ", f)
	print("CHECK scripts=%d scenes=%d resources=%d failures=%d" % [counts.gd, counts.tscn, counts.tres, failures.size()])
	if failures.is_empty():
		print("CHECK OK")
	get_tree().quit(0 if failures.is_empty() else 1)


func _collect(dir: String, out: Array[String]) -> void:
	if dir.trim_suffix("/") in SKIP_DIRS:
		return
	var d := DirAccess.open(dir)
	if d == null:
		return
	for sub in d.get_directories():
		_collect(dir.path_join(sub), out)
	for file in d.get_files():
		out.append(dir.path_join(file))


func _check_script(path: String) -> void:
	counts.gd += 1
	# A script already pulled in as a dependency of an earlier one is cached
	# and compiled. Giving a second GDScript that path fails ("Another resource
	# is loaded from path") and Godot 4.2 can then crash compiling it (seen at
	# checkpoint 0099), so check the cached copy instead.
	if ResourceLoader.has_cached(path):
		var cached := ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REUSE) as GDScript
		if cached == null or not cached.can_instantiate():
			failures.append("parse error (cached): " + path)
		return
	var script := GDScript.new()
	script.source_code = FileAccess.get_file_as_string(path)
	script.resource_path = path
	var err := script.reload()
	if err != OK:
		failures.append("parse error (%s): %s" % [error_string(err), path])


func _check_resource(path: String) -> void:
	counts[path.get_extension()] += 1
	for dep in ResourceLoader.get_dependencies(path):
		# Format: "uid://...::Type::res://path" or plain path.
		var dep_path: String = dep.get_slice("::", dep.get_slice_count("::") - 1)
		if dep_path.begins_with("res://") and not ResourceLoader.exists(dep_path) and not FileAccess.file_exists(dep_path):
			failures.append("missing dependency %s in %s" % [dep_path, path])
	var res := ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REUSE)
	if res == null:
		failures.append("cannot load: " + path)
		return
	if res is PackedScene:
		var inst: Node = (res as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_DISABLED)
		if inst == null:
			failures.append("cannot instantiate: " + path)
		else:
			inst.free()
