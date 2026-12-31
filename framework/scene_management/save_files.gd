class_name SaveFiles
## Writes save files so that a crash, a full disk or a pulled plug in the middle leaves the earlier save whole: the new file
## is written beside the old one and takes its place only when it is complete; a player state's former file is kept as
## "<file>.old" and read if the new one cannot be.

const WRITING := "user://_writing.res"


## Saves [param res] to [param path]; [param keep_old] keeps the file it replaces. Returns the error, OK when it is in place.
static func write(res: Resource, path: String, keep_old := false) -> Error:
	var err := ResourceSaver.save(res, WRITING)
	if err != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(WRITING))
		return err
	var from := ProjectSettings.globalize_path(WRITING)
	var to := ProjectSettings.globalize_path(path)
	if keep_old and FileAccess.file_exists(path):
		if FileAccess.file_exists(path + ".old"):
			DirAccess.remove_absolute(to + ".old")
		DirAccess.rename_absolute(to, to + ".old")
	elif FileAccess.file_exists(path):
		DirAccess.remove_absolute(to)
	return DirAccess.rename_absolute(from, to)


## Loads [param path], or the kept former file when it is missing or damaged; null when neither can be read.
static func read(path: String) -> Resource:
	var res : Resource = null
	if _whole(path):
		res = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
	if res == null and FileAccess.file_exists(path + ".old"):
		push_warning("SaveFiles: %s cannot be read; the save before it is used" % path)
		DirAccess.copy_absolute(ProjectSettings.globalize_path(path + ".old"), ProjectSettings.globalize_path(WRITING))
		if _whole(WRITING):
			res = ResourceLoader.load(WRITING, "", ResourceLoader.CACHE_MODE_IGNORE)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(WRITING))
	return res


## Looks at a binary resource's first and last bytes ("RSRC" at both ends, or "RSCC" when compressed) before the engine
## reads it: a cut-off file makes the engine print errors, or worse.
static func _whole(path: String) -> bool:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null or f.get_length() < 64:
		return false
	var head := f.get_buffer(4).get_string_from_ascii()
	f.seek_end(-4)
	return head in ["RSRC", "RSCC"] and f.get_buffer(4).get_string_from_ascii() == head
