class_name VoiceLibrary
extends RefCounted
## Spoken lines (WP-142, D-107). The script is game/audio/voice/voice_lines.csv; tools/voice/generate_voice.py
## makes one .ogg per line and lists them in voice_manifest.json, which this reads. A line id is
## "<dialogue id>.<node id>" for dialogue (e.g. survivor_intro.start); other lines use their own dotted ids.

const MANIFEST := "res://game/audio/voice/voice_manifest.json"
const LINES_CSV := "res://game/audio/voice/voice_lines.csv"
const CAST_CSV := "res://game/audio/voice/voice_cast.csv"
const BUS := &"Voice"

static var _manifest : Dictionary = {}
static var _loaded := false


static func manifest() -> Dictionary:
	if !_loaded:
		_loaded = true
		var f := FileAccess.open(MANIFEST, FileAccess.READ)
		if f:
			var d = JSON.parse_string(f.get_as_text())
			_manifest = d if d is Dictionary else {}
	return _manifest


static func dialogue_line_id(dialogue_id: StringName, node_id: StringName) -> String:
	return "%s.%s" % [dialogue_id, node_id]


static func has_line(line_id: String) -> bool:
	return manifest().has(line_id)


## The line's audio, or null when it has none yet.
static func stream(line_id: String) -> AudioStream:
	var e = manifest().get(line_id)
	if !(e is Dictionary) or !ResourceLoader.exists(e.get("file", "")):
		return null
	return load(e["file"]) as AudioStream


## A line's manifest entry: file, character, speaker (subtitle name), subtitle, seconds; {} if unknown.
static func line(line_id: String) -> Dictionary:
	var e = manifest().get(line_id)
	return e if e is Dictionary else {}


## The voice bus (added if a project layout lacks it), so voices get their own volume.
static func bus() -> StringName:
	if AudioServer.get_bus_index(BUS) == -1:
		AudioServer.add_bus()
		var i := AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, BUS)
		AudioServer.set_bus_send(i, &"Master")
	return BUS


#region Script files (tests and tools)
## Rows of a voice CSV as dictionaries keyed by the header.
static func read_csv(path: String) -> Array[Dictionary]:
	var out : Array[Dictionary] = []
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return out
	var header := f.get_csv_line()
	if !header.is_empty():
		header[0] = header[0].trim_prefix("﻿")
	while !f.eof_reached():
		var row := f.get_csv_line()
		if row.size() < header.size():
			continue
		var d := {}
		for i in header.size():
			d[header[i]] = row[i]
		out.append(d)
	return out


## Same string as line_hash() in tools/voice/generate_voice.py; change both together.
static func line_hash(line: Dictionary, cast_row: Dictionary) -> String:
	var spoken : String = line["tts_text"] if line["tts_text"] != "" else line["text"]
	var speed : String = String(line.get("speed", "")).strip_edges()   # WP-171 (D-243): a line's own pace
	if speed == "":
		speed = cast_row["speed"]
	return "|".join([cast_row["voice"], speed, cast_row["pitch"], cast_row["filter"], spoken]).md5_text()
#endregion
