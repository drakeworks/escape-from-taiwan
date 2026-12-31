extends Node
## EFTSave autoload (WP-041, D-055): the game save version, the migration hook and autosaves.
## - Every save carries {"version": VERSION} under the extension key "eft_save". This provider is
##   applied first (priority -100) and migrates the other providers' data in place before they read it.
## - Saves without the key predate WP-041 (version 0); they need no changes today.
## - Autosave: after a region change (a TEMP transition) in story mode, to slot AUTOSAVE_SLOT. The
##   safehouse bed saves to the active slot (WP-035).
## Format and version rules: documentation/project/TECHNICAL_ARCHITECTURE.md, "Save format".

signal migrated(from_version: int, to_version: int)
signal autosaved(slot: String, reason: String)

## Bump when a provider changes the shape of its saved data, and add a step to MIGRATIONS.
const VERSION := 2
const SAVE_KEY := "eft_save"
const AUTOSAVE_SLOT := "autosave"

## from_version -> method name that upgrades extension data from that version to the next.
const MIGRATIONS := {0: "_migrate_0_to_1", 1: "_migrate_1_to_2"}

## Version of the save loaded last (VERSION after a migration); -1 before any load.
var loaded_version := -1
var autosave_on_region_change := true
## Slot autosaves write to (tests use a per-process name).
var autosave_slot := AUTOSAVE_SLOT


func _ready() -> void:
	CogitoSceneManager.register_save_provider(self)
	CogitoSceneManager.scene_changed.connect(_on_scene_changed)


#region Save provider
func get_save_key() -> String:
	return SAVE_KEY


func get_save_priority() -> int:
	return -100   # first: migrations must run before the other providers read their data


func get_save_data() -> Variant:
	return {"version": VERSION, "saved_unix": int(Time.get_unix_time_from_system()), "slot": CogitoSceneManager._active_slot, "line": line()}


## What the menu says of a save made now: "Day 3, Taipei" (WP-207).
static func line() -> String:
	var here := RegionManager.current()
	var day := "Day %d" % (int(float(WorldEvents.state().get("hours", 0.0)) / 24.0) + 1)
	return day + (", " + here.title if here and here.title != "" else "")


## The save to go on with (WP-207): the newest of the menu's slots and the autosave, as {"slot": to load, "active": where saves
## go then, "state"}; {} when there is none. The autosave made on the way between regions could not be reached from the menu.
func newest() -> Dictionary:
	var best := {}
	for slot : String in ["A", "B", "C", autosave_slot]:
		var st := CogitoPlayerState.load_from_slot(slot)
		if st == null or (!best.is_empty() and st.player_state_savetime <= (best.state as CogitoPlayerState).player_state_savetime):
			continue
		var from := slot
		if slot == autosave_slot:
			from = String((st.extension_data.get(SAVE_KEY, {}) as Dictionary).get("slot", "A"))
			if from == "" or from == autosave_slot:
				from = "A"
		best = {"slot": slot, "active": from, "state": st}
	return best


func apply_save_data(data: Variant) -> void:
	var v := int(data.get("version", 0)) if typeof(data) == TYPE_DICTIONARY else 0
	_upgrade(v)


## The loaded save has no "eft_save" data: it was written before WP-041 (version 0).
func reset_save_data() -> void:
	_upgrade(0)
#endregion


#region Migration
func _upgrade(from: int) -> void:
	loaded_version = from
	if from > VERSION:
		push_warning("EFTSave: save version %d is newer than this build (%d); loading it as is" % [from, VERSION])
		return
	if from == VERSION:
		return
	var ext : Dictionary = CogitoSceneManager._player_state.extension_data if CogitoSceneManager._player_state else {}
	migrate(from, ext)


## Upgrades [param ext] (the save's extension data, edited in place) from [param from] to VERSION.
func migrate(from: int, ext: Dictionary) -> void:
	for v in range(from, VERSION):
		if MIGRATIONS.has(v):
			call(MIGRATIONS[v], ext)
	ext[SAVE_KEY] = {"version": VERSION}
	loaded_version = VERSION
	migrated.emit(from, VERSION)


func _migrate_0_to_1(_ext: Dictionary) -> void:
	pass   # version 1 only adds the version marker: every pre-WP-041 save loads unchanged


## Version 2 (WP-062): region-scoped data carries its region. Saves before it were all in Taipei.
func _migrate_1_to_2(ext: Dictionary) -> void:
	if ext.has("population") and !ext.has("population@taipei"):
		ext["population@taipei"] = ext["population"]
		ext.erase("population")
#endregion


#region Autosave
## Saves to [member autosave_slot] unless saving is off (free roam) or there is no player.
func autosave(reason: String) -> bool:
	if !CogitoSceneManager.saving_enabled or GameMode.is_free_roam() or !is_instance_valid(CogitoSceneManager._current_player_node):
		return false
	CogitoSceneManager.save_game(autosave_slot)
	autosaved.emit(autosave_slot, reason)
	return true


func _on_scene_changed(_scene: Node) -> void:
	if autosave_on_region_change and CogitoSceneManager.last_load_mode == CogitoSceneManager.CogitoSceneLoadMode.TEMP:
		# Deferred: the player and providers of the new region finish their _ready first.
		(func(): autosave("region change")).call_deferred()
#endregion
