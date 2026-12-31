extends "res://tools/qa/test_case.gd"
## WP-180 (KI-011, D-249): saves keep their items when files move.
## COGITO saves hold item resources by their res:// path, so moving or renaming an item file empties that slot in
## every existing save. This test:
## - reads every save fixture (tools/qa/fixtures/saves) and checks that each res:// path it holds, as a dependency
##   or as a string inside it, still exists;
## - checks the item files against the frozen list tools/qa/fixtures/item_paths.txt (id and path): a listed item
##   whose file has gone or moved fails; a new item not yet listed fails with the line to add.
## A move that must happen needs a path alias or a save migration first (DEVELOPMENT_RULES, KI-011).

const SAVES := "res://tools/qa/fixtures/saves"
const LIST := "res://tools/qa/fixtures/item_paths.txt"


func _files(dir: String, ext: String, out: Array) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(ext):
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		_files(dir.path_join(d), ext, out)


## Every "res://..." string anywhere inside a value (dictionaries, arrays, resources' stored properties).
static func paths_in(v, out: Dictionary, depth := 0) -> void:
	if depth > 12:
		return
	match typeof(v):
		TYPE_STRING, TYPE_STRING_NAME:
			var s := String(v)
			if s.begins_with("res://"):
				out[s] = true
		TYPE_DICTIONARY:
			for k in v:
				paths_in(k, out, depth + 1)
				paths_in(v[k], out, depth + 1)
		TYPE_ARRAY:
			for e in v:
				paths_in(e, out, depth + 1)
		TYPE_OBJECT:
			if v is Resource:
				var r := v as Resource
				if r.resource_path.begins_with("res://") and !r.resource_path.contains("::"):
					out[r.resource_path] = true
					return   # an external resource: its own file is checked, not walked
				for p in r.get_property_list():
					if p.usage & PROPERTY_USAGE_STORAGE and p.name != "script":
						paths_in(r.get(p.name), out, depth + 1)


static func exists(path: String) -> bool:
	var p := path.split("::")[0]
	return ResourceLoader.exists(p) or FileAccess.file_exists(p)


func run() -> void:
	# 1. The save fixtures.
	var saves := []
	_files(SAVES, ".res", saves)
	check(saves.size() >= 8, "save fixtures found: %d" % saves.size())
	var held := {}
	var missing := []
	for s in saves:
		var found := {}
		for d in ResourceLoader.get_dependencies(s):
			var parts := String(d).split("::")
			found[parts[-1] if parts[-1].begins_with("res://") else parts[0]] = true
		var res := ResourceLoader.load(s, "", ResourceLoader.CACHE_MODE_IGNORE)
		paths_in(res, found)
		for p in found:
			held[p] = true
			if !exists(p):
				missing.append("%s holds %s" % [s.get_file(), p])
	check(held.size() > 10 and missing.is_empty(),
		"every path the save fixtures hold still exists (%d paths; missing: %s)" % [held.size(), missing])
	var item_paths_in_saves := held.keys().filter(func(p): return String(p).begins_with(ItemDatabase.ROOT))
	check(item_paths_in_saves.size() >= 5, "the fixtures hold item paths (%d), so a moved item would be caught" % item_paths_in_saves.size())

	# 2. The frozen list of item files.
	var listed := {}
	for line in FileAccess.get_file_as_string(LIST).split("\n"):
		var l := line.strip_edges()
		if l == "" or l.begins_with("#"):
			continue
		var parts := l.split(" ", false)
		listed[parts[0]] = parts[1]
	var now := {}
	for id in ItemDatabase.ids():
		now[String(id)] = ItemDatabase.get_item(id).resource_path
	var gone := []
	for id in listed:
		if !now.has(id):
			gone.append("%s (was %s)" % [id, listed[id]])
		elif now[id] != listed[id]:
			gone.append("%s moved: %s -> %s" % [id, listed[id], now[id]])
	check(listed.size() >= 50 and gone.is_empty(),
		"no listed item file has moved or gone (%d listed; %s). Saves would lose these: alias or migrate first (KI-011)" % [listed.size(), gone])
	var unlisted := []
	for id in now:
		if !listed.has(id):
			unlisted.append("%s %s" % [id, now[id]])
	check(unlisted.is_empty(), "every item file is in item_paths.txt (add these lines: %s)" % [unlisted])
