extends Node
## WP-230: one look for the whole interface. Panels made in code (the workbench, the trader, the journal, questions of the engine's own) have no theme of their own
## and came out in the engine's grey. The theme's entries are laid over the engine's default theme before the first of them is made, so that every control has them.
## Not the project setting gui/theme/custom: that is loaded before a fresh copy of the project has been imported, and says so in red.

const THEME := "res://framework/ui/theme/Cogito_Theme_A.tres"


func _init() -> void:
	var t := load(THEME) as Theme
	if t == null:
		return
	ThemeDB.get_default_theme().merge_with(t)
	ThemeDB.fallback_font = t.default_font
	ThemeDB.fallback_font_size = t.default_font_size
	# KI-093: a Label3D without a font of its own is written in the engine's own typeface, which has no Chinese and asks the computer for it: on a Mac that
	# gave solid bars. It gets the game's own characters behind it.
	var own := ThemeDB.get_default_theme().default_font
	if own != null and t.default_font != null:
		own.fallbacks = t.default_font.fallbacks
