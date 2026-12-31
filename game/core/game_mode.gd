extends Node
## Autoload "GameMode": Story or Free Roam (decision D-024, WP-104).
##
## Free Roam is a debug mode for exploring the map: no enemies, no survival pressure, invulnerable,
## noclip, teleports, all cameras, no writes to save slots. Every system that spawns enemies or applies
## pressure must check [method is_free_roam] and stay inactive (DEVELOPMENT_RULES.md, "Game modes").

enum Mode { STORY, FREE_ROAM }

signal mode_changed(mode: Mode)

var mode : Mode = Mode.STORY


func set_mode(new_mode: Mode) -> void:
	if new_mode == mode:
		_apply()
		return
	mode = new_mode
	_apply()
	mode_changed.emit(mode)


func is_free_roam() -> bool:
	return mode == Mode.FREE_ROAM


func is_story() -> bool:
	return mode == Mode.STORY


func mode_name() -> String:
	return "Free Roam" if is_free_roam() else "Story"


func _apply() -> void:
	# Free roam never writes to save slots.
	CogitoSceneManager.saving_enabled = !is_free_roam()
