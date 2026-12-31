class_name AssetRegister
extends RefCounted
## WP-100 (D-169): the asset register (assets/licenses.json) and what is built from it.
## - audit(): every media file in the project matched to exactly one entry; entries that match nothing; licences
##   outside the allowed set; licence files that are missing.
## - credits_text(): the credits (the project, assets by group, code, Godot's licence and its components), as
##   BBCode for the credits screen or plain text for CREDITS.md.

const PATH := "res://assets/licenses.json"
const MEDIA := ["png", "jpg", "jpeg", "webp", "svg", "glb", "gltf", "bin", "obj", "mtl", "fbx", "blend", "wav", "ogg", "mp3",
	"otf", "ttf", "ttc", "woff", "woff2", "hdr", "exr"]
## Not part of the project's content: Godot's cache, git, the QA's logs and delivered checkpoints.
const SKIP_DIRS := [".godot", ".git", ".qa_logs", "deliveries", ".import"]
const GROUP_ORDER := ["Models", "Textures", "Images", "Audio", "Voices", "Fonts"]


static func load_register() -> Dictionary:
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return {}
	var d = JSON.parse_string(f.get_as_text())
	return d if d is Dictionary else {}


## Every media file under the project root (paths relative to res://).
static func media_files(dir := "") -> PackedStringArray:
	var out : PackedStringArray = []
	var da := DirAccess.open("res://" + dir)
	if da == null:
		return out
	da.include_hidden = false
	for sub in da.get_directories():
		if sub in SKIP_DIRS or sub.begins_with("."):
			continue
		out.append_array(media_files(dir.path_join(sub) if dir != "" else sub))
	for file in da.get_files():
		if file.get_extension().to_lower() in MEDIA:
			out.append(dir.path_join(file) if dir != "" else file)
	return out


## A register path: "*" and "?" stay within one folder; a last part "*" takes the folder and everything below it.
## ("assets/Models/*.glb" is the files in assets/Models only; "assets/Models/Pack/*" the whole pack.)
static func path_matches(pattern: String, path: String) -> bool:
	var ps := pattern.split("/")
	var fs := path.split("/")
	var deep := ps[ps.size() - 1] == "*"
	var n := ps.size() - 1 if deep else ps.size()
	if (deep and fs.size() <= n) or (!deep and fs.size() != n):
		return false
	for i in n:
		if !fs[i].match(ps[i]):
			return false
	return true


static func _matches(entry: Dictionary, path: String) -> bool:
	for ex in entry.get("exclude", []):
		if path_matches(String(ex), path):
			return false
	for p in entry.get("paths", []):
		if path_matches(String(p), path):
			return true
	return false


## The entries [param path] belongs to (one, if the register is right).
static func entries_for(reg: Dictionary, path: String) -> Array:
	var out := []
	for e in reg.get("assets", []):
		if _matches(e, path):
			out.append(e)
	return out


## {files, per_entry: key -> count, unmatched: [], ambiguous: [], stale: [], bad_licence: [], missing_files: []}.
static func audit() -> Dictionary:
	var reg := load_register()
	var files := media_files()
	var per := {}
	var unmatched := []
	var ambiguous := []
	for e in reg.get("assets", []):
		per[e.key] = 0
	for path in files:
		var es := entries_for(reg, path)
		if es.is_empty():
			unmatched.append(path)
		elif es.size() > 1:
			ambiguous.append("%s: %s" % [path, es.map(func(x): return x.key)])
		for e in es:
			per[e.key] += 1
	var stale := []
	var bad := []
	var missing := []
	var allowed : Array = reg.get("allowed_licences", [])
	for e in reg.get("assets", []):
		if per[e.key] == 0:
			stale.append(e.key)
		if !(String(e.get("licence", "")) in allowed):
			bad.append("%s: %s" % [e.key, e.get("licence", "")])
		if e.has("licence_file") and !FileAccess.file_exists("res://" + String(e.licence_file)):
			missing.append(String(e.licence_file))
		if String(e.get("licence", "")).begins_with("CC-BY") and (!e.get("attribution_required", false) or String(e.get("credit", "")) == ""):
			bad.append("%s: CC BY without its credit" % e.key)
		if String(e.get("licence", "")) == "OFL-1.1" and !e.has("licence_file"):
			bad.append("%s: an OFL font without its licence file" % e.key)
	for c in reg.get("code", []):
		if c.has("licence_file") and !FileAccess.file_exists("res://" + String(c.licence_file)):
			missing.append(String(c.licence_file))
	return {"files": files.size(), "per_entry": per, "unmatched": unmatched, "ambiguous": ambiguous, "stale": stale,
		"bad_licence": bad, "missing_files": missing}


## Godot's own licence and its components' copyright lines and licences (from the running engine).
static func engine_notices(bbcode: bool) -> String:
	var lines : PackedStringArray = []
	var h := func(t: String) -> String: return ("[b]%s[/b]" % t) if bbcode else ("### " + t)
	lines.append(h.call("Godot Engine"))
	lines.append("This game uses the Godot Engine, available under the following licence:")
	lines.append("")
	lines.append(Engine.get_license_text().replace("[", "[lb]") if bbcode else Engine.get_license_text())
	lines.append("")
	lines.append(h.call("Godot Engine third-party components"))
	for comp in Engine.get_copyright_info():
		for part in comp.get("parts", []):
			var who := ", ".join(PackedStringArray(part.get("copyright", [])))
			lines.append("%s: %s (%s)" % [comp.get("name", "?"), who, part.get("license", "?")])
	lines.append("")
	lines.append(h.call("Licence texts"))
	var info := Engine.get_license_info()
	var names := info.keys()
	names.sort()
	for n in names:
		lines.append(("[i]%s[/i]" % n) if bbcode else ("#### " + String(n)))
		var body := String(info[n]).strip_edges()
		lines.append(body.replace("[", "[lb]") if bbcode else body)
		lines.append("")
	return "\n".join(lines)


## The credits: the project, assets by group, code, then (with [param engine]) Godot's notices.
static func credits_text(bbcode: bool, engine := true) -> String:
	var reg := load_register()
	var p : Dictionary = reg.get("project", {})
	var out : PackedStringArray = []
	var h1 := func(t: String) -> String: return ("[font_size=34][b]%s[/b][/font_size]" % t) if bbcode else ("# " + t)
	var h2 := func(t: String) -> String: return ("[font_size=24][b]%s[/b][/font_size]" % t) if bbcode else ("## " + t)
	out.append(h1.call(String(p.get("title", "Escape from Taiwan"))))
	for t in p.get("team", []):
		out.append(String(t))
	out.append("")
	if p.has("disclaimer"):
		out.append(("[i]%s[/i]" if bbcode else "_%s_") % String(p.disclaimer))
		out.append("")
	var groups := {}
	for e in reg.get("assets", []):
		if !e.get("ship", true) or !e.has("credit"):
			continue
		var g := String(e.get("group", "Other"))
		if !groups.has(g):
			groups[g] = []
		if !(String(e.credit) in groups[g]):
			groups[g].append(String(e.credit))
	for g in GROUP_ORDER + groups.keys().filter(func(k): return !(k in GROUP_ORDER)):
		if !groups.has(g):
			continue
		out.append(h2.call(g))
		for c in groups[g]:
			out.append(("- " if !bbcode else "") + c)
		out.append("")
	out.append(h2.call("Code"))
	for c in reg.get("code", []):
		out.append("%s%s by %s, %s (%s)" % ["- " if !bbcode else "", c.name, c.author, c.licence, c.get("url", "")])
		if c.has("note") and !String(c.note).begins_with("Its full"):
			out.append(("  " if !bbcode else "    ") + String(c.note))
	out.append("")
	out.append(h2.call("Made by the project"))
	out.append("The fictional brands, item icons, generated textures, ambience, the garbage-truck tune and the button glyphs were made for this game.")
	out.append("")
	out.append(notices(bbcode))
	if engine:
		out.append(engine_notices(bbcode))
	return "\n".join(out)


## The full texts that must travel with the game: the MIT notices of the code and the fonts' OFL (each file once).
static func notices(bbcode: bool) -> String:
	var reg := load_register()
	var out : PackedStringArray = []
	out.append(("[font_size=24][b]%s[/b][/font_size]" if bbcode else "## %s") % "Licences of the code and fonts")
	var seen := {}
	var items := []
	for c in reg.get("code", []):
		if c.has("licence_file"):
			items.append([String(c.name), String(c.licence_file)])
	for e in reg.get("assets", []):
		if e.has("licence_file") and String(e.get("licence", "")) == "OFL-1.1":
			items.append([String(e.get("credit", e.key)).get_slice(",", 0), String(e.licence_file)])
	for it in items:
		if seen.has(it[1]):
			continue
		seen[it[1]] = true
		var f := FileAccess.open("res://" + it[1], FileAccess.READ)
		if f == null:
			continue
		out.append(("[i]%s[/i]" if bbcode else "### %s") % it[0])
		var body := f.get_as_text().strip_edges()
		out.append(body.replace("[", "[lb]") if bbcode else body)
		out.append("")
	return "\n".join(out)
