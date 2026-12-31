extends Node
## PlayLog autoload (WP-162, D-236): a small local log of each playthrough, so tuning (WP-166) works from numbers.
## Nothing leaves the computer. One JSON-lines file per new game in user://playlogs/ (on a Mac:
## ~/Library/Application Support/Godot/app_userdata/Escape from Taiwan/playlogs/). Each line:
##   {"at": play seconds since the new game, "event": ..., the event's fields}.
## Events: new_game (mode, difficulty), region (scene), act_end (a1_done, a2_done, a3_done), mission_done,
## mission_failed, death (region, place, cause, by), save, load, ending (route, good, score), to_menu and quit
## (the last region and place). Play seconds count only while a player is in the world, the game is not paused and no
## loading screen is up.
## Accessibility.play_log (on by default) turns it off; the Accessibility tab can open the folder.

const DIR := "user://playlogs"
const ACT_FLAGS := ["a1_done", "a2_done", "a3_done"]
const MAX_FRAME := 0.25   # seconds of play one frame can add
const CAUSES := ["blunt", "sharp", "bullet", "explosion", "fall", "bite", "environmental"]

## The current log's path ("" before the first new game of this run).
var path := ""
var play_seconds := 0.0
var _player : Node
var _death : Node


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var csm := get_node_or_null(^"/root/CogitoSceneManager")
	if csm:
		csm.new_game_started.connect(_on_new_game)
		csm.game_saved.connect(func(slot: String): write("save", {"slot": slot}))
		csm.game_loaded.connect(func(slot: String): _on_loaded(slot))
		csm.scene_changed.connect(_on_scene)
	var mm := get_node_or_null(^"/root/MissionManager")
	if mm:
		mm.flag_changed.connect(_on_flag)
		mm.mission_completed.connect(func(id: StringName): write("mission_done", {"mission": String(id)}))
		mm.mission_failed.connect(func(id: StringName, reason: String): write("mission_failed", {"mission": String(id), "reason": reason}))


func enabled() -> bool:
	var acc := get_node_or_null(^"/root/Accessibility")
	return acc == null or bool(acc.get("play_log"))


func _process(delta: float) -> void:
	# The player node changes on every region change, load and respawn: follow the scene manager's.
	var cur = CogitoSceneManager._current_player_node
	if is_instance_valid(cur) and cur != _player:
		_watch_player(cur)
	if path != "" and is_instance_valid(_player) and _player.is_inside_tree() and !get_tree().paused and !_loading():
		play_seconds += minf(delta, MAX_FRAME)   # a region's build blocks for seconds: one long frame, not play


## A loading screen is up (it is added as the current scene's last child): loading time is not play.
func _loading() -> bool:
	var sc := get_tree().current_scene
	if sc == null or sc.get_child_count() == 0:
		return false
	var last := sc.get_child(sc.get_child_count() - 1)
	return last.scene_file_path == CogitoSceneManager.loading_screen_scene.resource_path


func _on_new_game() -> void:
	if !enabled():
		path = ""
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	path = "%s/%s.jsonl" % [DIR, Time.get_datetime_string_from_system().replace(":", "-")]
	var n := 1
	while FileAccess.file_exists(path):
		n += 1
		path = "%s/%s_%d.jsonl" % [DIR, Time.get_datetime_string_from_system().replace(":", "-"), n]
	play_seconds = 0.0
	var acc := get_node_or_null(^"/root/Accessibility")
	write("new_game", {"mode": "free_roam" if GameMode.is_free_roam() else "story", "difficulty": String(acc.get("difficulty")) if acc else "normal",
		"version": String(ProjectSettings.get_setting("application/config/version", ""))})


## Writes one line to the current log (nothing before the first new game, or when the log is off).
func write(event: String, fields := {}) -> void:
	if path == "" or !enabled():
		return
	var line := {"at": snappedf(play_seconds, 0.1), "event": event, "wall": Time.get_datetime_string_from_system()}
	line.merge(fields)
	var f := FileAccess.open(path, FileAccess.READ_WRITE) if FileAccess.file_exists(path) else FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return
	f.seek_end()
	f.store_line(JSON.stringify(line))
	f.close()


func _region() -> String:
	var s := get_tree().current_scene
	return String(s.name) if s else ""


func _place() -> Array:
	if is_instance_valid(_player) and _player is Node3D:
		var g : Vector3 = (_player as Node3D).global_position
		return [snappedf(g.x, 0.1), snappedf(g.y, 0.1), snappedf(g.z, 0.1)]
	return []


func _on_scene(scene: Node) -> void:
	if scene == null:
		return
	if scene.scene_file_path.contains("main_menu"):
		write("to_menu", {"last_region": _region(), "last_place": _place()})
	else:
		write("region", {"scene": String(scene.name)})


func _on_loaded(slot: String) -> void:
	if path == "" and enabled():
		_on_new_game()   # a game continued from the menu: a log of its own, starting at the load
		write("continued", {"slot": slot})
		return
	write("load", {"slot": slot})


func _on_flag(flag: String, value: Variant) -> void:
	if flag in ACT_FLAGS and bool(value):
		write("act_end", {"flag": flag})


func _watch_player(p: Node) -> void:
	_player = p
	if is_instance_valid(_death) and _death.player_died.is_connected(_on_died):
		_death.player_died.disconnect(_on_died)
	_death = null
	if p:
		var found := p.find_children("*", "PlayerDeath", true, false)
		if !found.is_empty():
			_death = found[0]
			_death.player_died.connect(_on_died)


func _on_died(info) -> void:
	var cause := ""
	var by := ""
	if info:
		cause = CAUSES[clampi(int(info.type), 0, CAUSES.size() - 1)]
		if is_instance_valid(info.source):
			by = String(info.source.name)
	write("death", {"region": _region(), "place": _place(), "cause": cause, "by": by})


## EndCard reports the ending shown.
func ending(route: StringName, good: bool, score: int) -> void:
	write("ending", {"route": String(route), "good": good, "score": score})


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		write("quit", {"last_region": _region(), "last_place": _place()})
